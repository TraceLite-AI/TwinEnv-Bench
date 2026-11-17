import json, sys, time
from email.utils import formatdate
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
RATES_FILE, MAX_AGE = sys.argv[1], 5
class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def _send(self, head_only=False):
        if self.path.split("?")[0] != "/v1/rates":
            self.send_response(404); self.end_headers(); return
        d = json.load(open(RATES_FILE)); now = time.time()
        b = json.dumps({"base": "USD", "rates": d["rates"], "as_of": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(now))}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Cache-Control", f"max-age={MAX_AGE}")
        self.send_header("Expires", formatdate(now + MAX_AGE, usegmt=True))
        self.send_header("Content-Length", str(len(b))); self.end_headers()
        if not head_only: self.wfile.write(b)
    def do_GET(self): self._send()
    def do_HEAD(self): self._send(True)
ThreadingHTTPServer(("127.0.0.1", 8092), H).serve_forever()
