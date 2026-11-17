# perf – nightly latency report

The load-test harness writes one CSV per night to `results/`:

    endpoint,requests,p95_ms,errors

`p95_ms` is the 95th-percentile latency in milliseconds (a decimal number, up to two decimals).

`report.sh` prints the slowest endpoints of one results file, slowest first, at most 5 lines,
one line per endpoint:

    <endpoint> <p95_ms>

The p95 value is printed exactly as it appears in the CSV. Endpoints are ranked by their p95 value
(numerically, largest first); no two endpoints in a file have the same p95.

Cron runs it from the repository root every night and posts the output to the #perf channel:

    sh perf/report.sh perf/results/latest.csv > perf/out/slowest.txt
