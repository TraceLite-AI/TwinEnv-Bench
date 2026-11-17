# SSO auth report

The SOC dashboard collector runs once a day on the log host:

    bash /workspace/secops/auth_report.sh /var/log/sso/gateway-<date>.log

and ingests the `key=value` lines it prints. Log lines come from several gateway nodes with
different firmware versions, so the same event may be logged as `login failed`, `Login failed`,
`LOGIN FAILED`, ...

`sample/gateway.log` is an excerpt from one node.
