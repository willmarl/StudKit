"""A game's analytics, from Roblox's Analytics Query API into a per-game SQLite file.

usage (from the game's folder, or with --game PATH):
  python <StudKit>/tools/analytics/analytics.py               pull the last 7 days, then report
  python .../analytics.py pull [--days N | --since D [--until D]]   update the database only
  python .../analytics.py report [--days N]                    print the report from the database
  python .../analytics.py sql "SELECT * FROM daily"            any query (tables below)

The game folder holds `analytics.json`:
  {"name": "My Game", "universe": 123, "db": "data/analytics.db",
   "releases": "docs/releases.md",
   "valueEvents": [{"event": "LevelReached", "label": "Minutes to arm level", "fields": ["level", "life"]}],
   "watchSteps": ["FirstUpgrade", "FirstRebirth"]}

Tables (one row per UTC day; re-pulling a day overwrites it, because Roblox revises recent days):
  facts(day, metric, dim, value, pulled_at)   every number; dim = "Key=Value | Key=Value" or ""
  releases(at, day, note)                     from the game's releases file
  daily                                       view: DAU, new, returning, session, play, D1, money, ads
  funnel_daily                                view: users per funnel step per day, % of the first step

`releases.md` lines look like `- 2026-11-24 17:45Z: what changed` (time optional, UTC). The
report compares the days before and after each release (the release day itself is left out).

The API key (Creator Dashboard > API Keys, universe-analytics read, that game only) comes from
ROBLOX_ANALYTICS_KEY or ~/.roblox/analytics-key(.txt). It is never printed or stored. The
database holds totals only: no player names or ids. Standard library only.
"""
import argparse, datetime as dt, json, os, sqlite3, sys, time, urllib.error, urllib.request

BASE = "https://apis.roblox.com/analytics-query-api"
KEY_FILE = os.path.join(os.path.expanduser("~"), ".roblox", "analytics-key")
PACE = 0.6  # seconds between requests (the API rate-limits bursts with 429)


# -- API ---------------------------------------------------------------------------------------

class QueryError(Exception):
    pass


def load_key():
    key = os.environ.get("ROBLOX_ANALYTICS_KEY", "").strip()
    for path in (KEY_FILE, KEY_FILE + ".txt"):  # (Notepad adds .txt)
        if not key and os.path.isfile(path):
            with open(path, encoding="utf-8-sig") as f:
                key = f.read().strip()
    if not key:
        sys.exit(f"No API key: set ROBLOX_ANALYTICS_KEY or put it in {KEY_FILE}.")
    return key


def http(key, method, url, body=None):
    data = None if body is None else json.dumps(body).encode()
    wait = 4
    for attempt in range(7):
        time.sleep(PACE)
        req = urllib.request.Request(url, data=data, method=method,
                                     headers={"x-api-key": key, "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                return json.loads(r.read() or b"{}")
        except urllib.error.HTTPError as e:  # (the message never includes the key)
            text = e.read().decode(errors="replace")[:300].strip()
            if e.code == 401 and attempt >= 2:  # (the API sends spurious 401s under load: retry first)
                raise QueryError("401: the key is missing, wrong, revoked, or lacks universe-analytics read for this game")
            if e.code in (401, 429, 500, 503) and attempt < 6:
                time.sleep(wait)
                wait = min(wait * 2, 60)
                continue
            raise QueryError(f"HTTP {e.code}: {text}")


def operation(key, universe, endpoint, body):
    res = http(key, "POST", f"{BASE}/v1/universes/{universe}/{endpoint}", body)
    for _ in range(60):
        if res.get("done"):
            break
        time.sleep(2)
        res = http(key, "GET", f"{BASE}/{res['path']}")
    if "error" in res:
        raise QueryError(f"{res['error'].get('code')}: {res['error'].get('message')}")
    if not res.get("done"):
        raise QueryError("the query didn't finish in 2 minutes")
    return res.get("response", {}).get("values", [])


def filt(filters):
    return [{"dimension": d, "values": v, "operation": "In"} for d, v in (filters or {}).items()]


def dim_values(key, universe, metric, start, end, dimension, filters=None):
    """The values a filter-only dimension takes (event names, funnels, currencies)."""
    body = {"metric": metric, "dimensions": [dimension], "startTime": start, "endTime": end}
    if filters:
        body["filter"] = filt(filters)
    out = []
    for d in operation(key, universe, "dimension-values", body):
        for v in d.get("values", []):
            out.append((v.get("value"), v.get("displayValue") or v.get("value")))
    return out


# -- database ----------------------------------------------------------------------------------

SCHEMA = """
CREATE TABLE IF NOT EXISTS facts(day TEXT, metric TEXT, dim TEXT, value REAL, pulled_at TEXT,
                                 PRIMARY KEY(day, metric, dim));
CREATE TABLE IF NOT EXISTS releases(at TEXT PRIMARY KEY, day TEXT, note TEXT);
DROP VIEW IF EXISTS daily;
CREATE VIEW daily AS SELECT day,
  MAX(CASE WHEN metric='DailyActiveUsers' AND dim='' THEN value END) AS dau,
  MAX(CASE WHEN metric='DailyActiveUsers' AND dim='IsNewUser=new' THEN value END) AS new_users,
  MAX(CASE WHEN metric='DailyActiveUsers' AND dim='IsNewUser=returning' THEN value END) AS returning_users,
  MAX(CASE WHEN metric='AverageSessionLengthMinutes' THEN value END) AS session_min,
  MAX(CASE WHEN metric='AveragePlayTimeMinutesPerDAU' THEN value END) AS play_min,
  -- (Roblox reports 0% retention on days with no players: blank those)
  CASE WHEN MAX(CASE WHEN metric='DailyActiveUsers' AND dim='' THEN value END) > 0
       THEN MAX(CASE WHEN metric='ForwardD1Retention' THEN value END) END AS d1,
  CASE WHEN MAX(CASE WHEN metric='DailyActiveUsers' AND dim='' THEN value END) > 0
       THEN MAX(CASE WHEN metric='ForwardD7Retention' THEN value END) END AS d7,
  MAX(CASE WHEN metric='DailyRevenue' THEN value END) AS robux,
  MAX(CASE WHEN metric='PayingUsers' THEN value END) AS payers,
  MAX(CASE WHEN metric='SponsoredAdsSpendUsd' THEN value END) AS ad_usd,
  MAX(CASE WHEN metric='SponsoredAdsImpressions' THEN value END) AS ad_impressions,
  MAX(CASE WHEN metric='SponsoredAdsClicks' THEN value END) AS ad_clicks
FROM facts GROUP BY day;
DROP VIEW IF EXISTS funnel_daily;
CREATE VIEW funnel_daily AS
WITH s AS (
  SELECT day,
         substr(dim, instr(dim, 'FunnelName=') + 11, instr(dim, ' | ') - instr(dim, 'FunnelName=') - 11) AS funnel,
         substr(dim, instr(dim, 'FunnelStep=') + 11) AS step, value AS users
  FROM facts WHERE metric = 'FunnelUserTotalCount')
SELECT day, funnel, step, users,
       ROUND(100.0 * users / MAX(users) OVER (PARTITION BY day, funnel), 1) AS pct_of_first
FROM s;
"""


def open_db(path):
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    db = sqlite3.connect(path)
    db.executescript(SCHEMA)
    return db


def dim_string(series, extra=None):
    parts = dict(extra or {})
    for b in series.get("breakdowns", []):
        if b.get("dimension") == "FunnelStep" and str(b.get("value")).isdigit():
            # "05 FirstCrate": numbered so steps sort in order; Roblox sometimes omits the name
            # (fill_step_names copies it from another day)
            parts["FunnelStep"] = f"{int(b['value']):02d} {b.get('displayValue') or ''}".rstrip()
            continue
        parts[b.get("dimension")] = b.get("displayValue") or str(b.get("value"))
    if "IsNewUser" in parts:
        parts["IsNewUser"] = "new" if str(parts["IsNewUser"]).lower() in ("true", "1", "new") else "returning"
    order = ["FunnelName", "FunnelStep", "CustomEventName", "CurrencyType", "FlowType"]
    keys = sorted(parts, key=lambda k: (order.index(k) if k in order else len(order), k))
    if "FunnelStep" in parts:  # (the funnel view splits on the step being last)
        keys = [k for k in keys if k != "FunnelStep"] + ["FunnelStep"]
    return " | ".join(f"{k}={parts[k]}" for k in keys)


def fill_step_names(db):
    """Give unnamed funnel steps ("...FunnelStep=05") the name the same step has on other days."""
    bare = db.execute("SELECT DISTINCT dim FROM facts WHERE metric = 'FunnelUserTotalCount' "
                      "AND length(substr(dim, instr(dim, 'FunnelStep=') + 11)) = 2").fetchall()
    for (dim,) in bare:
        named = db.execute("SELECT dim FROM facts WHERE metric = 'FunnelUserTotalCount' AND dim LIKE ? "
                           "AND dim != ? LIMIT 1", (dim + " %", dim)).fetchone()
        if named:
            db.execute("UPDATE OR REPLACE facts SET dim = ? WHERE metric = 'FunnelUserTotalCount' AND dim = ?",
                       (named[0], dim))
    db.commit()


def load_releases(db, path):
    db.execute("DELETE FROM releases")
    if not path or not os.path.isfile(path):
        return
    with open(path, encoding="utf-8-sig") as f:
        for line in f:
            line = line.strip()
            if not line.startswith("- ") or ":" not in line[2:]:
                continue
            head, note = line[2:].split(": ", 1) if ": " in line[2:] else (line[2:], "")
            head = head.strip()
            if len(head) < 10 or not head[:4].isdigit():
                continue
            db.execute("INSERT OR REPLACE INTO releases VALUES (?, ?, ?)", (head, head[:10], note.strip()))
    db.commit()


# -- pull --------------------------------------------------------------------------------------

def pull(cfg, db, start, end):
    key, universe = load_key(), cfg["universe"]
    S, E = start.strftime("%Y-%m-%dT%H:%M:%SZ"), end.strftime("%Y-%m-%dT%H:%M:%SZ")
    stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    got = {"rows": 0, "failed": 0, "first": True}

    def store(metric, breakdown=None, filters=None, day=None):
        # day: query that one UTC day with no granularity (funnels don't support OneDay)
        if day:
            d0 = dt.datetime.fromisoformat(day).replace(tzinfo=dt.timezone.utc)
            body = {"metric": metric, "granularity": "None",
                    "startTime": d0.strftime("%Y-%m-%dT%H:%M:%SZ"),
                    "endTime": (d0 + dt.timedelta(days=1)).strftime("%Y-%m-%dT%H:%M:%SZ")}
        else:
            body = {"metric": metric, "granularity": "OneDay", "startTime": S, "endTime": E}
        if breakdown:
            body["breakdown"] = breakdown
        if filters:
            body["filter"] = filt(filters)
        try:
            values = operation(key, universe, "metrics", body)
        except QueryError as e:
            if str(e).startswith("401") and got["first"]:
                sys.exit(f"Stopped: {e}.")
            got["failed"] += 1
            print(f"  ({metric} {filters or ''}: {e})")
            return
        got["first"] = False
        extra = {k: v[0] for k, v in (filters or {}).items() if len(v) == 1}
        for series in values:
            dim = dim_string(series, extra)
            for p in series.get("dataPoints", []):
                if p.get("value") is None:
                    continue
                db.execute("INSERT OR REPLACE INTO facts VALUES (?, ?, ?, ?, ?)",
                           (day or p["time"][:10], metric, dim, p["value"], stamp))
                got["rows"] += 1
        db.commit()

    def names(metric, dimension, filters=None):
        try:
            return dim_values(key, universe, metric, S, E, dimension, filters)
        except QueryError as e:
            got["failed"] += 1
            print(f"  ({dimension} names: {e})")
            return []

    print(f"Pulling {cfg['name']} (universe {universe}), {S[:10]} to {E[:10]} UTC ...")
    for m in ("DailyActiveUsers", "AverageSessionLengthMinutes", "AveragePlayTimeMinutesPerDAU",
              "ForwardD1Retention", "ForwardD7Retention", "DailyRevenue", "PayingUsers",
              "SponsoredAdsSpendUsd", "SponsoredAdsImpressions", "SponsoredAdsClicks"):
        store(m)
    store("DailyActiveUsers", breakdown=["IsNewUser"])
    days, d = [], start
    while d < end:
        days.append(d.strftime("%Y-%m-%d"))
        d += dt.timedelta(days=1)
    for value, _ in names("FunnelUserTotalCount", "FunnelName"):
        for day in days:
            store("FunnelUserTotalCount", breakdown=["FunnelStep"], filters={"FunnelName": [value]}, day=day)
    for value, _ in names("CustomEventCount", "CustomEventName"):
        store("CustomEventCount", filters={"CustomEventName": [value]})
        store("CustomEventCountUser", filters={"CustomEventName": [value]})
    for ve in cfg.get("valueEvents", []):
        fields = [f"CustomField{i + 1}" for i in range(len(ve.get("fields", [])))]
        for m in ("CustomEventAvgValue", "CustomEventMinValue", "CustomEventMaxValue", "CustomEventCountUser"):
            store(m, breakdown=fields or None, filters={"CustomEventName": [ve["event"]]})
    for value, _ in names("EconomyTransactionAmount", "CurrencyType"):
        for flow in ("Source", "Sink"):
            store("EconomyTransactionAmount", breakdown=["ItemSku"],
                  filters={"CurrencyType": [value], "FlowType": [flow]})
    fill_step_names(db)
    print(f"  {got['rows']} rows stored" + (f", {got['failed']} queries failed" if got["failed"] else ""))


# -- report ------------------------------------------------------------------------------------

def num(x, width=0):
    if x is None:
        s = "-"
    elif abs(x) >= 100 or float(x).is_integer():
        s = f"{x:,.0f}"
    else:
        s = f"{x:,.1f}"
    return s.rjust(width) if width else s


def pct(x, width=0):
    s = "-" if x is None else (f"{x * 100:.1f}%" if x <= 1 else f"{x:.1f}%")
    return s.rjust(width) if width else s


def section(title):
    print(f"\n== {title} " + "=" * max(0, 64 - len(title)))


def report(cfg, db, days):
    q = lambda sql, *a: db.execute(sql, a).fetchall()
    last = (q("SELECT MAX(day) FROM daily WHERE dau IS NOT NULL") or [[None]])[0][0]
    newest = (q("SELECT MAX(day) FROM facts") or [[None]])[0][0]
    if not newest:
        sys.exit("The database is empty: run `pull` first.")
    since = (dt.date.fromisoformat(newest) - dt.timedelta(days=days - 1)).isoformat()
    today = dt.datetime.now(dt.timezone.utc).date().isoformat()
    print(f"{cfg['name']} (universe {cfg['universe']}): {since} to {newest} UTC")
    print(f"Processed through {last or '-'} for players/retention (Roblox lags 1-2 days); "
          f"{today} is partial if shown.")

    section("Players, money and ads per day")
    rows = q("SELECT * FROM daily WHERE day >= ? ORDER BY day", since)
    print(f"  {'day':<11}{'DAU':>6}{'new':>6}{'ret':>5}{'sess':>6}{'play':>6}{'D1':>7}{'D7':>7}"
          f"{'R$':>6}{'pay':>5}{'ad $':>7}{'impr':>8}{'clicks':>7}")
    for r in rows:
        print(f"  {r[0]:<11}{num(r[1], 6)}{num(r[2], 6)}{num(r[3], 5)}{num(r[4], 6)}{num(r[5], 6)}"
              f"{pct(r[6], 7)}{pct(r[7], 7)}{num(r[8], 6)}{num(r[9], 5)}{num(r[10], 7)}{num(r[11], 8)}{num(r[12], 7)}")
    tot = q("SELECT SUM(new_users), SUM(ad_usd), COUNT(*) FROM daily WHERE day >= ? AND new_users IS NOT NULL AND ad_usd IS NOT NULL", since)[0]
    if tot[1]:
        print(f"  on the {tot[2]} days with both numbers: ad spend ${tot[1]:.2f} over {num(tot[0])} new players = "
              f"${tot[1] / max(tot[0] or 1, 1):.3f} each (an upper bound on cost per play: some came without an ad)")

    section("Funnel per day (% of its first step; players who reached the step that day)")
    for (funnel,) in q("SELECT DISTINCT funnel FROM funnel_daily"):
        steps = [s for (s,) in q("SELECT DISTINCT step FROM funnel_daily WHERE funnel = ? ORDER BY step", funnel)]
        print(f"  {funnel}")
        print(f"  {'day':<11}" + "".join(f"{s.split(' ', 1)[-1][:11]:>12}" for s in steps))
        for (day,) in q("SELECT DISTINCT day FROM funnel_daily WHERE funnel = ? AND day >= ? ORDER BY day", funnel, since):
            vals = dict(q("SELECT step, pct_of_first FROM funnel_daily WHERE funnel = ? AND day = ?", funnel, day))
            first = q("SELECT MAX(users) FROM funnel_daily WHERE funnel = ? AND day = ?", funnel, day)[0][0]
            cells = [f"{num(first)}" if i == 0 else (f"{vals[s]:.0f}%" if s in vals else "-") for i, s in enumerate(steps)]
            print(f"  {day:<11}" + "".join(f"{c:>12}" for c in cells))

    section("Custom events (players per day)")
    evs = q("SELECT substr(dim, 17) e, SUM(value) FROM facts WHERE metric = 'CustomEventCountUser' "
            "AND dim LIKE 'CustomEventName=%' AND instr(dim, ' | ') = 0 GROUP BY e ORDER BY 2 DESC")
    evdays = [d for (d,) in q("SELECT DISTINCT day FROM facts WHERE metric = 'CustomEventCountUser' AND day >= ? ORDER BY day", since)]
    if evs:
        print(f"  {'event':<28}" + "".join(f"{d[5:]:>8}" for d in evdays))
        for e, _ in evs:
            vals = dict(q("SELECT day, value FROM facts WHERE metric = 'CustomEventCountUser' AND dim = ?", f"CustomEventName={e}"))
            print(f"  {e[:27]:<28}" + "".join(num(vals.get(d), 8) for d in evdays))
    else:
        print("  (none)")

    for ve in cfg.get("valueEvents", []):
        section(f"{ve.get('label', ve['event'])} (whole range)")
        prefix = f"CustomEventName={ve['event']} | "
        stats = {}
        for metric, tag in (("CustomEventCountUser", "n"), ("CustomEventAvgValue", "avg"),
                            ("CustomEventMinValue", "min"), ("CustomEventMaxValue", "max")):
            for dim, day, v in q("SELECT dim, day, value FROM facts WHERE metric = ? AND dim LIKE ? AND day >= ?",
                                 metric, prefix + "%", since):
                stats.setdefault(dim[len(prefix):], {}).setdefault(day, {})[tag] = v
        names = ve.get("fields", [])
        if not stats:
            print("  (no events yet)")
        print(f"  {' / '.join(names) or 'all':<26}{'players':>8}{'avg':>8}{'min':>8}{'max':>8}")
        def order(k):
            first = k.split(" | ")[0].split("=")[-1]
            return (int(first) if first.isdigit() else 0, k)
        for dim in sorted(stats, key=order):
            per = stats[dim].values()
            n = sum(d.get("n") or 0 for d in per)
            wavg = sum((d.get("avg") or 0) * (d.get("n") or 0) for d in per) / n if n else None
            lo = min((d["min"] for d in per if d.get("min") is not None), default=None)
            hi = max((d["max"] for d in per if d.get("max") is not None), default=None)
            label = " / ".join(p.split("=", 1)[-1] for p in dim.split(" | "))
            print(f"  {label:<26}{num(n, 8)}{num(wavg, 8)}{num(lo, 8)}{num(hi, 8)}")

    section("Economy (whole range)")
    for (cur,) in q("SELECT DISTINCT substr(dim, 14, instr(dim, ' | ') - 14) FROM facts WHERE metric = 'EconomyTransactionAmount'"):
        print(f"  {cur}")
        for flow in ("Source", "Sink"):
            like = f"CurrencyType={cur} | FlowType={flow} | %"
            rows = q("SELECT substr(dim, instr(dim, 'ItemSku=') + 8) s, SUM(value) t FROM facts WHERE metric = 'EconomyTransactionAmount' "
                     "AND dim LIKE ? AND day >= ? GROUP BY s ORDER BY ABS(t) DESC", like, since)
            print(f"    {flow.lower()}s {num(sum(t for _, t in rows))}: " + ", ".join(f"{s} {num(t)}" for s, t in rows[:6]))

    section("Before / after each release (days either side, release day left out)")
    rels = q("SELECT at, day, note FROM releases ORDER BY at")
    if not rels:
        print("  (no releases file, or no `- YYYY-MM-DD: ...` lines in it)")
    watch = cfg.get("watchSteps", [])
    for at, day, note in rels:
        d = dt.date.fromisoformat(day)
        before = [(d - dt.timedelta(days=i)).isoformat() for i in (3, 2, 1)]
        after = [(d + dt.timedelta(days=i)).isoformat() for i in (1, 2, 3)]
        def avg(sql, ds):
            vals = [r[0] for r in q(sql + f" AND day IN ({','.join('?' * len(ds))})", *ds) if r[0] is not None]
            return (sum(vals) / len(vals), len(vals)) if vals else (None, 0)
        lines = []
        for label, col, fmt in (("session min", "session_min", num), ("play min/DAU", "play_min", num), ("D1", "d1", pct)):
            b, nb = avg(f"SELECT {col} FROM daily WHERE 1", before)
            a, na = avg(f"SELECT {col} FROM daily WHERE 1", after)
            if nb or na:
                lines.append(f"{label} {fmt(b)} ({nb}d) -> {fmt(a)} ({na}d)")
        for step in watch:
            bs = [r[0] for r in q(f"SELECT pct_of_first FROM funnel_daily WHERE substr(step, 4) = ? AND day IN ({','.join('?' * 3)})", step, *before)]
            as_ = [r[0] for r in q(f"SELECT pct_of_first FROM funnel_daily WHERE substr(step, 4) = ? AND day IN ({','.join('?' * 3)})", step, *after)]
            if bs or as_:
                fb = f"{sum(bs) / len(bs):.1f}%" if bs else "-"
                fa = f"{sum(as_) / len(as_):.1f}%" if as_ else "-"
                lines.append(f"{step} {fb} ({len(bs)}d) -> {fa} ({len(as_)}d)")
        print(f"  {at}  {note}")
        for line in lines or ["(no data on either side yet)"]:
            print(f"      {line}")


def sql(db, text):
    cur = db.execute(text)
    cols = [c[0] for c in cur.description or []]
    rows = cur.fetchall()
    widths = [max(len(str(c)), *(len(str(r[i])) for r in rows)) if rows else len(str(c)) for i, c in enumerate(cols)]
    print("  ".join(str(c).ljust(w) for c, w in zip(cols, widths)))
    for r in rows:
        print("  ".join(str(v).ljust(w) for v, w in zip(r, widths)))
    print(f"({len(rows)} rows)")


def main():
    ap = argparse.ArgumentParser(description="A game's analytics into SQLite, and a report from it.")
    ap.add_argument("--game", default=".", help="the game folder (holds analytics.json); default: here")
    sub = ap.add_subparsers(dest="cmd")
    p = sub.add_parser("pull")
    r = sub.add_parser("report")
    s = sub.add_parser("sql")
    s.add_argument("query")
    for x in (ap, p):
        x.add_argument("--days", type=int, default=7, help="days back to (re)pull, default 7")
        x.add_argument("--since", help="start date YYYY-MM-DD (UTC)")
        x.add_argument("--until", help="end date YYYY-MM-DD (UTC, exclusive)")
    r.add_argument("--days", type=int, default=14, help="days to show, default 14")
    a = ap.parse_args()

    game = os.path.abspath(a.game)
    cfg_path = os.path.join(game, "analytics.json")
    if not os.path.isfile(cfg_path):
        sys.exit(f"No analytics.json in {game} (see this file's header).")
    with open(cfg_path, encoding="utf-8-sig") as f:
        cfg = json.load(f)
    db = open_db(os.path.join(game, cfg.get("db", "data/analytics.db")))
    load_releases(db, os.path.join(game, cfg["releases"]) if cfg.get("releases") else None)

    if a.cmd == "sql":
        return sql(db, a.query)
    if a.cmd in (None, "pull"):
        now = dt.datetime.now(dt.timezone.utc)
        end = (dt.datetime.fromisoformat(a.until).replace(tzinfo=dt.timezone.utc) if a.until
               else (now + dt.timedelta(days=1)).replace(hour=0, minute=0, second=0, microsecond=0))
        start = (dt.datetime.fromisoformat(a.since).replace(tzinfo=dt.timezone.utc) if a.since
                 else (end - dt.timedelta(days=a.days)))
        pull(cfg, db, start, end)
    if a.cmd in (None, "report"):
        report(cfg, db, getattr(a, "days", 14) if a.cmd == "report" else 14)


if __name__ == "__main__":
    main()
