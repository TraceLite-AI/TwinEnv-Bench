# Order metrics

Every 5 minutes a systemd timer runs

    python3 /workspace/metrics/export_metrics.py /srv/export/orders.csv /var/lib/node_exporter/textfile/shop.prom

and node_exporter's textfile collector serves `shop.prom` to Prometheus (text exposition format:
`metric{label="value"} <number>` per line).

* `orders.csv`: header `order_id,status,country,total_cents`.

`sample/orders.csv` is a small export from the staging shop.
