"""Roblox thumbnails and icons from any image model on Atlas Cloud (one API key, any model).

usage:
  python gen_images.py JOB.json OUTDIR [name ...] [--attempt N] [--dry-run]

JOB.json (see example_job.json):
  {"model": "nb2",                         # a preset below, or any Atlas Cloud model id
   "items": [{"name": "hero", "type": "thumbnail",   # thumbnail (16:9) | icon (1:1)
              "subject": "...", "scene": "...", "extras": "...", "text": "",
              "refs": [{"path": "ref.png", "role": "subject"}],   # subject | style | composition
              "count": 4, "seed": 1234, "model": "nbpro"}]}       # per-item overrides

What it does per item: fills prompts/<type>.md's template (and its defaults) with the item's
fields, adds one line per reference image saying what it is for (the same idea as ForgeGUI's
reference roles), uploads the references once (cached by hash in OUTDIR/uploads.json), sends
`count` requests (seed, seed+1, ...), downloads each result to OUTDIR/<name>/a<attempt>_<k>.png,
logs model, prompt, seed and prediction id to OUTDIR/gen_log.jsonl, and makes a contact sheet
OUTDIR/<name>/a<attempt>_sheet.png when ffmpeg is on PATH. Re-running an attempt skips takes
that already exist; a new --attempt gives new seeds.

--dry-run prints each composed prompt and request body and calls nothing (no key needed).

The API key: the ATLASCLOUD_API_KEY environment variable, or the first line of
~/.atlascloud/api-key (or api-key.txt). It is never printed or written anywhere. Keep it out of
every repo.

Presets pick the text-to-image model without references and the edit model with them:
  nb2       google/nano-banana-2/...        Gemini 3.1 Flash Image: fast, cheap, good default
  nb2-lite  google/nano-banana-2-lite/...   cheapest drafts
  nbpro     google/nano-banana-pro/...      Gemini 3 Pro Image: best text and reference fidelity
Any other model: give its full id (find it on atlascloud.ai/models); references are sent in
"images" either way. Only the standard library is used.
"""
import hashlib, json, os, re, shutil, subprocess, sys, time, urllib.error, urllib.request, uuid

API = "https://api.atlascloud.ai/api/v1/model"
HERE = os.path.dirname(os.path.abspath(__file__))
PROMPTS = os.path.join(HERE, "prompts")
TYPES = {"thumbnail": "16:9", "icon": "1:1"}
PRESETS = {"nb2": "google/nano-banana-2", "nb2-lite": "google/nano-banana-2-lite", "nbpro": "google/nano-banana-pro"}
UA = "thumbgen/1.0 (StudKit; python urllib)"  # (Atlas Cloud's Cloudflare rejects urllib's default agent: error 1010)
ROLE_LINES = {
    "subject": "Reference image {i} shows the main subject: keep its exact design, shape, colours and proportions.",
    "style": "Reference image {i} is the style reference: match its art style, rendering, lighting and colour palette, not its content.",
    "composition": "Reference image {i} shows the composition and camera to follow.",
}


class GenError(Exception):
    pass


def load_key():
    key = os.environ.get("ATLASCLOUD_API_KEY", "").strip()
    base = os.path.join(os.path.expanduser("~"), ".atlascloud", "api-key")
    for path in (base, base + ".txt"):
        if not key and os.path.isfile(path):
            with open(path, encoding="utf-8-sig") as f:
                key = f.readline().strip()
    if not key:
        sys.exit(f"No API key: set ATLASCLOUD_API_KEY or save it in {base}.txt (see this file's header).")
    return key


def template(kind):
    """The ```prompt block and the Defaults list of prompts/<kind>.md."""
    path = os.path.join(PROMPTS, f"{kind}.md")
    text = open(path, encoding="utf-8").read()
    m = re.search(r"```prompt\s*\n(.*?)\n```", text, re.S)
    if not m:
        raise GenError(f"{path} has no ```prompt block")
    defaults, rule_with, rule_without = {}, "", ""
    sec = text.split("## Defaults", 1)[1] if "## Defaults" in text else ""
    for line in sec.splitlines():
        d = re.match(r"- `(\w+)`(?: (with|without) `text`(?: set)?)?: (.*)$", line.strip())
        if not d:
            continue
        name, cond, value = d.groups()
        value = "" if value.strip() == "(empty)" else value.strip()
        if name == "text_rule":
            if cond == "with":
                rule_with = value
            else:
                rule_without = value
        else:
            defaults[name] = value
    return m.group(1).strip(), defaults, rule_with, rule_without


def compose(item):
    kind = item.get("type", "thumbnail")
    if kind not in TYPES:
        raise GenError(f"{item.get('name')}: type must be one of {', '.join(TYPES)}")
    body, defaults, rule_with, rule_without = template(kind)
    fields = dict(defaults)
    for k, v in item.items():
        if isinstance(v, str) and k not in ("name", "type", "model"):
            fields[k] = v
    text = fields.get("text", "").strip()
    fields["text_rule"] = rule_with.replace("{text}", text) if text else rule_without
    missing = [k for k in re.findall(r"\{(\w+)\}", body) if k not in fields]
    if missing:
        raise GenError(f"{item.get('name')}: missing fields {', '.join(sorted(set(missing)))}")
    prompt = re.sub(r"\{(\w+)\}", lambda m: fields[m.group(1)], body)
    roles = [ROLE_LINES.get(r.get("role", "subject"), ROLE_LINES["subject"]).replace("{i}", str(i + 1))
             for i, r in enumerate(item.get("refs", []))]
    if roles:
        prompt = prompt + " " + " ".join(roles)
    return re.sub(r"\s+", " ", prompt).strip(), TYPES[kind]


def model_id(name, has_refs):
    base = PRESETS.get(name)
    if base:
        return f"{base}/{'edit' if has_refs else 'text-to-image'}"
    return name


def call(key, method, url, body=None, timeout=120):
    data = None if body is None else json.dumps(body).encode()
    req = urllib.request.Request(url, data=data, method=method,
                                 headers={"Authorization": f"Bearer {key}", "Content-Type": "application/json", "User-Agent": UA})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:  # (never echoes the key)
        raise GenError(f"HTTP {e.code} from {url.split('/api/')[-1]}: {e.read().decode(errors='replace')[:300]}")


def upload(key, path, cache):
    digest = hashlib.sha256(open(path, "rb").read()).hexdigest()
    if digest in cache:
        return cache[digest]
    boundary = uuid.uuid4().hex
    name = os.path.basename(path)
    ctype = "image/png" if name.lower().endswith(".png") else "image/jpeg" if name.lower().endswith((".jpg", ".jpeg")) else "image/webp"
    head = (f"--{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"{name}\"\r\n"
            f"Content-Type: {ctype}\r\n\r\n").encode()
    body = head + open(path, "rb").read() + f"\r\n--{boundary}--\r\n".encode()
    req = urllib.request.Request(f"{API}/uploadMedia", data=body, method="POST",
                                 headers={"Authorization": f"Bearer {key}", "Content-Type": f"multipart/form-data; boundary={boundary}", "User-Agent": UA})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            url = json.loads(r.read())["data"]["download_url"]
    except urllib.error.HTTPError as e:
        raise GenError(f"upload {name}: HTTP {e.code}: {e.read().decode(errors='replace')[:300]}")
    cache[digest] = url
    return url


def generate(key, body):
    res = call(key, "POST", f"{API}/generateImage", body)
    pid = (res.get("data") or {}).get("id")
    if not pid:
        raise GenError(f"no prediction id: {json.dumps(res)[:300]}")
    for _ in range(150):  # up to ~5 minutes
        time.sleep(2)
        d = (call(key, "GET", f"{API}/prediction/{pid}").get("data") or {})
        status = d.get("status")
        if status in ("completed", "succeeded"):
            outs = d.get("outputs") or []
            if not outs:
                raise GenError(f"{pid}: finished with no output")
            return pid, outs[0]
        if status == "failed":
            raise GenError(f"{pid}: {d.get('error') or 'generation failed'}")
    raise GenError(f"{pid}: still running after 5 minutes")


def download(url, path):
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": UA}), timeout=120) as r:
        data = r.read()
    with open(path, "wb") as f:
        f.write(data)


def contact_sheet(files, out):
    if not shutil.which("ffmpeg") or len(files) < 2:
        return
    cols = 2 if len(files) <= 4 else 3
    rows = -(-len(files) // cols)
    args = ["ffmpeg", "-v", "error", "-y"]
    for f in files:
        args += ["-i", f]
    scaled = "".join(f"[{i}:v]scale=640:-2,setsar=1[s{i}];" for i in range(len(files)))
    joined = "".join(f"[s{i}]" for i in range(len(files)))
    args += ["-filter_complex", f"{scaled}{joined}concat=n={len(files)}:v=1:a=0,tile={cols}x{rows}:padding=4:color=white[o]",
             "-map", "[o]", "-frames:v", "1", out]
    subprocess.run(args, check=False)  # (a sheet is a convenience: a failure here never stops the run)


def main():
    argv = sys.argv[1:]
    dry = "--dry-run" in argv
    attempt = 1
    if "--attempt" in argv:
        attempt = int(argv[argv.index("--attempt") + 1])
    pos = [a for i, a in enumerate(argv) if not a.startswith("--") and (i == 0 or argv[i - 1] != "--attempt")]
    if len(pos) < 2:
        sys.exit(__doc__)
    job_path, outdir, only = pos[0], pos[1], set(pos[2:])
    job = json.load(open(job_path, encoding="utf-8"))
    job_dir = os.path.dirname(os.path.abspath(job_path))
    key = None if dry else load_key()
    os.makedirs(outdir, exist_ok=True)
    cache_path = os.path.join(outdir, "uploads.json")
    cache = json.load(open(cache_path)) if os.path.isfile(cache_path) else {}
    failures = 0
    for item in job.get("items", []):
        name = item["name"]
        if only and name not in only:
            continue
        prompt, aspect = compose(item)
        refs = [os.path.join(job_dir, r["path"]) for r in item.get("refs", [])]
        model = model_id(item.get("model") or job.get("model", "nb2"), bool(refs))
        count = int(item.get("count", job.get("count", 4)))
        seed0 = int(item.get("seed", int(hashlib.sha256(name.encode()).hexdigest()[:6], 16))) * 100 + attempt * 10
        print(f"\n== {name}: {model}, {aspect}, {count} take(s), seeds {seed0}..{seed0 + count - 1}")
        if dry:
            print("prompt:", prompt)
            print("refs:", refs or "none")
            continue
        for r in refs:
            if not os.path.isfile(r):
                raise GenError(f"{name}: reference not found: {r}")
        urls = [upload(key, r, cache) for r in refs]
        with open(cache_path, "w") as f:
            json.dump(cache, f, indent=1)
        folder = os.path.join(outdir, name)
        os.makedirs(folder, exist_ok=True)
        files = []
        for k in range(count):
            out = os.path.join(folder, f"a{attempt}_{k}.png")
            files.append(out)
            if os.path.isfile(out):
                print(f"  {out} exists, skipped")
                continue
            body = {"model": model, "prompt": prompt, "aspect_ratio": aspect, "resolution": item.get("resolution", job.get("resolution", "1k")),
                    "output_format": "png", "seed": seed0 + k}
            if urls:
                body["images"] = urls
            t0 = time.time()
            try:
                pid, url = generate(key, body)
                download(url, out)
            except GenError as e:
                failures += 1
                print(f"  take {k}: FAILED {e}")
                files.pop()
                continue
            print(f"  take {k}: {out} ({time.time() - t0:.0f} s)")
            with open(os.path.join(outdir, "gen_log.jsonl"), "a", encoding="utf-8") as log:
                log.write(json.dumps({"name": name, "attempt": attempt, "take": k, "model": model, "seed": seed0 + k,
                                      "aspect": aspect, "prediction": pid, "refs": refs, "prompt": prompt}) + "\n")
        contact_sheet([f for f in files if os.path.isfile(f)], os.path.join(folder, f"a{attempt}_sheet.png"))
    if failures:
        sys.exit(f"{failures} take(s) failed")


if __name__ == "__main__":
    try:
        main()
    except GenError as e:
        sys.exit(f"Error: {e}")
