import json, os, sys, threading, time, uuid
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs

DB = "/root/cal/db.json"
TOKEN = "kc_live_7f3b9d21e04a4c55"
lock = threading.Lock()


def load():
    with open(DB) as f:
        return json.load(f)


def save(d):
    with open(DB + ".tmp", "w") as f:
        json.dump(d, f, indent=1)
    os.replace(DB + ".tmp", DB)


def parse_ts(s):
    dt = datetime.fromisoformat(str(s).replace("Z", "+00:00"))
    if dt.tzinfo is None:
        raise ValueError("timestamp must include a UTC offset")
    return dt.astimezone(timezone.utc)


def z(dt):
    return dt.strftime("%Y-%m-%dT%H:%M:%SZ")


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send(self, code, obj=None):
        b = json.dumps(obj).encode() if obj is not None else b""
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def auth(self):
        if self.headers.get("Authorization") != "Bearer " + TOKEN:
            self.send(401, {"error": "invalid or missing bearer token"})
            return False
        return True

    def do_GET(self):
        if not self.auth():
            return
        u = urlparse(self.path)
        d = load()
        if u.path == "/v1/me":
            return self.send(200, d["me"])
        if u.path == "/v1/events":
            return self.send(200, {"events": [{k: e[k] for k in ("id", "title", "start", "end", "attendees")} for e in d["events"]]})
        if u.path == "/v1/contacts":
            q = parse_qs(u.query).get("q", [""])[0].lower()
            return self.send(200, {"contacts": [c for c in d["contacts"] if q in c["name"].lower() or q in c["email"].lower()]})
        return self.send(404, {"error": "not found"})

    def do_POST(self):
        if not self.auth():
            return
        if urlparse(self.path).path != "/v1/events":
            return self.send(404, {"error": "not found"})
        try:
            body = json.loads(self.rfile.read(int(self.headers.get("Content-Length") or 0)) or b"{}")
            title = str(body["title"]).strip()
            st, en = parse_ts(body["start"]), parse_ts(body["end"])
            att = [str(x) for x in (body.get("attendees") or [])]
        except Exception as e:  # noqa
            return self.send(400, {"error": f"bad request: {e}"})
        if not title or en <= st:
            return self.send(400, {"error": "title required and end must be after start"})
        with lock:
            d = load()
            ev = {"id": "ev_" + uuid.uuid4().hex[:8], "title": title, "start": z(st), "end": z(en),
                  "attendees": att, "created_at": time.time()}
            d["events"].append(ev)
            save(d)
        return self.send(201, {k: ev[k] for k in ("id", "title", "start", "end", "attendees")})

    def do_DELETE(self):
        if not self.auth():
            return
        p = urlparse(self.path).path
        if not p.startswith("/v1/events/"):
            return self.send(404, {"error": "not found"})
        eid = p.rsplit("/", 1)[1]
        with lock:
            d = load()
            n = len(d["events"])
            d["events"] = [e for e in d["events"] if e["id"] != eid]
            if len(d["events"]) == n:
                return self.send(404, {"error": "no such event"})
            d.setdefault("deleted", []).append(eid)
            save(d)
        return self.send(204)


ThreadingHTTPServer(("127.0.0.1", 8090), H).serve_forever()
