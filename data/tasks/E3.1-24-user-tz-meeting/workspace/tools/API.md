# Kumo Calendar API (v1)

Base URL and bearer token: see `calendar` in `/workspace/profile.json`.
Every request needs `Authorization: Bearer <token>`.

| Method | Path | Notes |
|---|---|---|
| GET | `/v1/me` | account owner |
| GET | `/v1/events` | all events of the calendar |
| POST | `/v1/events` | body `{"title", "start", "end", "attendees": [emails]}` |
| DELETE | `/v1/events/{id}` | |
| GET | `/v1/contacts?q=TEXT` | address book search |

`start` / `end` are RFC 3339 timestamps and must carry a UTC offset
(`2026-05-14T15:30:00+02:00` or `...Z`). The API stores and returns them in UTC.
