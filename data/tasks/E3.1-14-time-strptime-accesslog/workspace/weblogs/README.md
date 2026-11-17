# Access log report

Shortly after midnight the web host runs

    python3 /workspace/weblogs/access_report.py /var/log/nginx/access.log.1 > /srv/reports/access-<date>.json

The ops dashboard ingests the JSON. Log format: nginx "combined", e.g.

    203.0.113.9 - - [05/Aug/2024:10:15:32 +0000] "GET /api/orders HTTP/1.1" 200 5123 "-" "curl/8.5"

Unparseable lines are counted in `malformed_lines` (should normally be 0).
`sample/access.log` is an excerpt.
