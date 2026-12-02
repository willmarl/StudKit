"""Generate icon candidates with ComfyUI (Flux 2 Klein 9B) through HallPass.

usage:
  python -I gen_icons.py PROMPTS.json OUTDIR [name ...] [--attempt N] [--batch 4] [--force]

PROMPTS.json  {"template": "... {subject} ... {details} ...", "icons": [
                 {"name": "coin", "subject": "...", "details": "...",
                  "seed": 123, "pick": 2, "tail": "optional replacement for the template's last sentence"}]}
OUTDIR        candidates land in OUTDIR/<name>/a<attempt>_<i>.png (i = batch index 0..3),
              one log line per batch in OUTDIR/gen_log.jsonl (prompt, seed, GPU seconds).

The seed is the icon's "seed" when set (the recorded winner, so a re-run reproduces it), else
derived from the name and --attempt. "pick" is the batch index of the kept candidate.

Only the standard library is used. One lease for the whole run: acquired at start, heartbeat in a
background thread, released in `finally` (stop_on_release false). One ComfyUI job at a time.

The HallPass URL comes from the HALLPASS environment variable, else the first line of
~/.hallpass/url.txt (your own machine's setting; nothing machine-specific lives in the repo).
"""
import json, os, sys, threading, time, urllib.parse, urllib.request, zlib


def hallpass_url():
    url = os.environ.get("HALLPASS", "").strip()
    if not url:
        path = os.path.join(os.path.expanduser("~"), ".hallpass", "url.txt")
        if os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                url = f.readline().strip()
    if not url:
        sys.exit("gen_icons: no HallPass URL. Set HALLPASS or put it in ~/.hallpass/url.txt "
                 "(e.g. http://<host>:18341).")
    return url.rstrip("/")


HALLPASS = hallpass_url()
HERE = os.path.dirname(os.path.abspath(__file__))
WORKFLOW = os.path.join(HERE, "workflow_flux2.json")
TAIL = "Clean cel-shaded game asset, vibrant saturated colors, no ground, no dirt, no shadow, no text."


def call(url, body=None, timeout=60):
    data = None if body is None else json.dumps(body).encode()
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        raw = r.read()
    return json.loads(raw) if raw[:1] in (b"{", b"[") else raw


def prompt_text(template, icon):
    text = template.format(subject=icon["subject"], details=icon["details"])
    if icon.get("tail"):
        text = text.replace(TAIL, icon["tail"])
    return text


def seed_for(icon, attempt):
    if "seed" in icon and attempt == 1:
        return int(icon["seed"])
    return zlib.crc32(icon["name"].encode()) * 100 + attempt


class Lease:
    def __init__(self, holder):
        self.holder, self.id, self.endpoint, self._stop = holder, None, None, threading.Event()

    def __enter__(self):
        r = call(f"{HALLPASS}/v1/acquire", {"app_id": "comfyui", "holder": self.holder, "ttl_sec": 600,
                                            "ensure_running": True, "wait": True}, timeout=900)
        self.id, self.endpoint = r["lease_id"], r["endpoint"].rstrip("/")
        print("lease", self.id, self.endpoint, "evicted:", r.get("evicted"), flush=True)
        threading.Thread(target=self._beat, daemon=True).start()
        return self

    def _beat(self):
        while not self._stop.wait(150):
            try:
                call(f"{HALLPASS}/v1/heartbeat", {"lease_id": self.id, "ttl_sec": 600}, timeout=20)
            except Exception as ex:  # keep trying; the ttl covers a missed beat
                print("heartbeat error", ex, flush=True)

    def __exit__(self, *exc):
        self._stop.set()
        if self.id:
            try:
                call(f"{HALLPASS}/v1/release", {"lease_id": self.id, "stop_on_release": False}, timeout=30)
                print("lease released", flush=True)
            except Exception as ex:
                print("RELEASE FAILED", self.id, ex, flush=True)
        return False


def run_batch(endpoint, workflow, text, seed, batch, prefix):
    wf = json.loads(json.dumps(workflow))
    wf["5"]["inputs"]["text"] = text
    wf["8"]["inputs"]["seed"] = seed
    wf["4"]["inputs"]["batch_size"] = batch
    wf["10"]["inputs"]["filename_prefix"] = prefix
    pid = call(f"{endpoint}/prompt", {"prompt": wf, "client_id": "icon-gen"})["prompt_id"]
    t0 = time.time()
    while True:
        time.sleep(2)
        h = call(f"{endpoint}/history/{pid}")
        if pid in h and h[pid].get("status", {}).get("completed") is not None:
            entry = h[pid]
            break
        if time.time() - t0 > 900:
            raise TimeoutError(pid)
    status = entry["status"]
    if status.get("status_str") != "success":
        raise RuntimeError(f"comfy job failed: {status}")
    stamps = {m[0]: m[1].get("timestamp") for m in status.get("messages", []) if isinstance(m[1], dict)}
    gpu = None
    if stamps.get("execution_start") and stamps.get("execution_success"):
        gpu = (stamps["execution_success"] - stamps["execution_start"]) / 1000.0
    images = []
    for out in entry["outputs"].values():
        images += out.get("images", [])
    blobs = []
    for im in images:
        q = urllib.parse.urlencode({"filename": im["filename"], "subfolder": im["subfolder"], "type": im["type"]})
        blobs.append(call(f"{endpoint}/view?{q}", timeout=120))
    return blobs, gpu, time.time() - t0


def main(argv):
    args, names, attempt, batch, force = [], [], 1, 4, False
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == "--attempt":
            attempt = int(argv[i + 1]); i += 2; continue
        if a == "--batch":
            batch = int(argv[i + 1]); i += 2; continue
        if a == "--force":
            force = True; i += 1; continue
        args.append(a); i += 1
    prompts_path, outdir, names = args[0], args[1], set(args[2:])
    spec = json.load(open(prompts_path, encoding="utf-8"))
    workflow = json.load(open(WORKFLOW, encoding="utf-8"))
    icons = [ic for ic in spec["icons"] if not names or ic["name"] in names]
    todo = [ic for ic in icons if force or not os.path.exists(os.path.join(outdir, ic["name"], f"a{attempt}_0.png"))]
    print(f"{len(todo)} batches to run (attempt {attempt})", flush=True)
    if not todo:
        return
    log = open(os.path.join(outdir, "gen_log.jsonl"), "a", encoding="utf-8")
    with Lease("icon-set") as lease:
        for ic in todo:
            text, seed = prompt_text(spec["template"], ic), seed_for(ic, attempt)
            d = os.path.join(outdir, ic["name"]); os.makedirs(d, exist_ok=True)
            try:
                blobs, gpu, wall = run_batch(lease.endpoint, workflow, text, seed, batch, f"icons/{ic['name']}_a{attempt}")
            except Exception as ex:
                print("FAILED", ic["name"], ex, flush=True)
                continue
            for k, b in enumerate(blobs):
                open(os.path.join(d, f"a{attempt}_{k}.png"), "wb").write(b)
            log.write(json.dumps({"name": ic["name"], "attempt": attempt, "seed": seed, "batch": batch,
                                  "gpu_s": gpu, "wall_s": round(wall, 1), "prompt": text}) + "\n"); log.flush()
            print(f"{ic['name']} a{attempt} seed {seed}: {len(blobs)} imgs, gpu {gpu}s wall {wall:.1f}s", flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
