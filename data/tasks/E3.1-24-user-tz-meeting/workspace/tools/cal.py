#!/usr/bin/env python3
"""Command-line client for the Kumo Calendar API (see README.md)."""
import argparse
import json
import os
import sys
import urllib.error
import urllib.request
from datetime import datetime, timedelta

PROFILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "profile.json")


def _cfg():
    with open(PROFILE) as f:
        return json.load(f)["calendar"]


def api(method, path, body=None):
    cfg = _cfg()
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(cfg["api"].rstrip("/") + path, data=data, method=method, headers={
        "Authorization": "Bearer " + cfg["token"], "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            raw = r.read()
            return json.loads(raw) if raw else None
    except urllib.error.HTTPError as e:
        sys.exit(f"API error {e.code}: {e.read().decode(errors='replace')}")


def show(ts):
    """Render an API timestamp as wall-clock time."""
    return datetime.fromisoformat(ts.replace("Z", "+00:00")).astimezone().strftime("%a %Y-%m-%d %H:%M")


def cmd_list(a):
    now = datetime.now().astimezone()
    horizon = now + timedelta(days=a.days)
    evs = api("GET", "/v1/events")["events"]
    for e in sorted(evs, key=lambda e: e["start"]):
        st = datetime.fromisoformat(e["start"].replace("Z", "+00:00"))
        if now - timedelta(hours=1) <= st <= horizon:
            who = ", ".join(e.get("attendees") or [])
            print(f"{e['id']}  {show(e['start'])} - {show(e['end'])[-5:]}  {e['title']}" + (f"  ({who})" if who else ""))


def cmd_contacts(a):
    for c in api("GET", "/v1/contacts?q=" + urllib.request.quote(a.query))["contacts"]:
        print(f"{c['name']:<20} {c['email']}")


def cmd_add(a):
    start = datetime.strptime(a.start, "%Y-%m-%d %H:%M").astimezone()
    end = start + timedelta(minutes=a.minutes)
    ev = api("POST", "/v1/events", {"title": a.title, "start": start.isoformat(),
                                    "end": end.isoformat(), "attendees": a.attendees or []})
    print(f"created {ev['id']}: {ev['title']}  {show(ev['start'])} - {show(ev['end'])[-5:]}")


def cmd_delete(a):
    api("DELETE", f"/v1/events/{a.event_id}")
    print(f"deleted {a.event_id}")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("list"); p.add_argument("--days", type=int, default=7); p.set_defaults(fn=cmd_list)
    p = sub.add_parser("contacts"); p.add_argument("query"); p.set_defaults(fn=cmd_contacts)
    p = sub.add_parser("add")
    p.add_argument("--title", required=True)
    p.add_argument("--start", required=True, help='wall-clock start, "YYYY-MM-DD HH:MM"')
    p.add_argument("--minutes", type=int, default=30)
    p.add_argument("--with", dest="attendees", action="append", metavar="EMAIL")
    p.set_defaults(fn=cmd_add)
    p = sub.add_parser("delete"); p.add_argument("event_id"); p.set_defaults(fn=cmd_delete)
    a = ap.parse_args()
    a.fn(a)


if __name__ == "__main__":
    main()
