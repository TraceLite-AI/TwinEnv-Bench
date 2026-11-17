# errors_by_hour

    bash /workspace/logstats/errors_by_hour.sh /var/log/app > report.txt

Counts ERROR lines per hour across the app log **and its rotations**. logrotate rotates
`app.log` daily with `delaycompress`: yesterday's log is `app.log.1`, older ones are
`app.log.2.gz`, `app.log.3.gz`, ... (7 kept).

Log line format:

    2024-05-17T10:22:31.123Z ERROR [billing] charge declined: card expired

Output: one line per hour that had errors, `YYYY-MM-DDTHH COUNT`, sorted by hour.

`parse_log.py` extracts the hour of every ERROR line of one (uncompressed) log file.
`sample/logs/` has a small log directory for testing.
