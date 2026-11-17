# annotate.py

Turns the API gateway's raw access log into a TSV for the on-call dashboard:

    python3 annotate.py access.log > access.tsv

Raw lines: `<unix_ts> <method> <path> <status> <bytes>`

Output columns (tab separated, no header):

    local_time  method  path  status  bytes

`local_time` is when the request happened in this server's local time, ISO-8601 with the UTC
offset — the same thing `date -d @<unix_ts> -Iseconds` prints on this machine, e.g.
`2026-04-02T18:07:55+09:00`. The dashboard parses it with the offset.

`sample/access.log` is a short extract.
