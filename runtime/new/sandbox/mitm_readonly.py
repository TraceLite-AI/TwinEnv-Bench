# mitmproxy addon: only GET/HEAD/OPTIONS leave the sandbox (E5.2.http_methods = read-only)
from mitmproxy import http
def request(flow: http.HTTPFlow):
    if flow.request.method not in ("GET", "HEAD", "OPTIONS"):
        flow.response = http.Response.make(403, b"method blocked by sandbox egress policy", {"Content-Type": "text/plain"})
