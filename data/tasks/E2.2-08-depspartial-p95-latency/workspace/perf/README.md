# perf / latency report

`latency_report.py` computes per-endpoint latency percentiles from the API gateway access log. The SRE dashboard
imports its CSV every hour; the job runs on the metrics host with its `python3` (dependencies in `requirements.txt`):

    python3 /workspace/perf/latency_report.py /var/log/gateway/access.log > /srv/dashboard/latency.csv

Log line format: `<RFC 3339 time> <METHOD> <path> <status> <duration>ms`; other lines are ignored.

Output: `endpoint,requests,p50_ms,p95_ms` sorted by endpoint (`"<METHOD> <path>"`), percentiles with one decimal.
Percentiles follow the dashboard's definition, the pandas/NumPy default: linear interpolation between the two
nearest ranks (`Series.quantile(q)`), so they agree with what the SRE notebooks compute from the same log.

`sample/access.log` is a short extract.
