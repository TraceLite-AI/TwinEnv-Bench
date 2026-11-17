# Tenant egress report

Billing charges tenants for the bytes we serve them. Once a month the billing host runs:

    bash /workspace/egress/report.sh ACCESS.log > egress.tsv

## Input

`ACCESS.log` is the CDN access log for the month, one request per line, space separated:

    <time> <tenant> <method> <path> <status> <bytes_sent> <seconds>

## Output

Tab-separated, no header, one line per tenant that appears in the log:

    tenant <TAB> bytes

* `bytes` is the total `bytes_sent` of the tenant's successful responses (status < 400), as an
  exact integer.
* Lines are sorted by `bytes` (largest first), ties by tenant name.

`sample/access.log` is an excerpt you can test with (the full monthly log is several GB).
