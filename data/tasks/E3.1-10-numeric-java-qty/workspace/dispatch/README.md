# Dispatch list

The shop server exports order lines every 15 minutes; the warehouse host then runs

    bash /workspace/dispatch/run.sh /srv/shop/order_lines.csv /srv/wms/inbox/dispatch.csv

* `order_lines.csv`: header `order_id,sku,qty`; `qty` is a number with `.` as decimal point
  (pieces for most products, kilograms for weighed goods such as coffee beans or nuts).
* `dispatch.csv` is parsed by the warehouse scanners' import: plain comma-separated values, header
  `order_id,sku,qty`, numbers with `.` as decimal point.

`sample/order_lines.csv` is an export from this morning.
