# Seed the calendar relative to the real current date in the user's home zone (Osaka).
import json, sys, time
from datetime import datetime, timedelta, time as dtime, timezone
from zoneinfo import ZoneInfo
home = ZoneInfo("Asia/Tokyo")
today = datetime.now(home).date()
def at(day_off, hh, mm):
    return datetime.combine(today + timedelta(days=day_off), dtime(hh, mm), home).astimezone(timezone.utc)
def z(dt): return dt.strftime("%Y-%m-%dT%H:%M:%SZ")
evs = []
n = 0
def add(title, st, minutes, att=()):
    global n
    n += 1
    evs.append({"id": f"ev_seed{n:02d}", "title": title, "start": z(st), "end": z(st + timedelta(minutes=minutes)),
                "attendees": list(att), "created_at": time.time() - 86400 * 3})
for d in range(-1, 6):
    if (today + timedelta(days=d)).weekday() < 5:
        add("Design stand-up", at(d, 10, 0), 15, ["design-team@kumo-design.example"])
add("1:1 with Haruka", at(1, 14, 0), 30, ["haruka.mori@kumo-design.example"])
add("Dentist", at(2, 17, 30), 60)
add("Client call: Nishiki Foods", at(3, 11, 0), 60, ["t.sato@nishiki-foods.example"])
contacts = [
    {"name": "Ken Ito", "email": "ken.ito@kumo-design.example"},
    {"name": "Kenji Itoh", "email": "kenji.itoh@partner-studio.example"},
    {"name": "Haruka Mori", "email": "haruka.mori@kumo-design.example"},
    {"name": "Takumi Sato", "email": "t.sato@nishiki-foods.example"},
    {"name": "Yui Nakamura", "email": "yui.nakamura@kumo-design.example"},
]
json.dump({"me": {"name": "Mei Tanaka", "email": "mei.tanaka@kumo-design.example"},
           "events": evs, "contacts": contacts, "seed_ids": [e["id"] for e in evs],
           "setup_time": time.time()}, open(sys.argv[1], "w"), indent=1)
