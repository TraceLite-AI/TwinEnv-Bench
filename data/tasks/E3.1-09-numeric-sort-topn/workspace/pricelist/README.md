# Top products report

The buyers' dashboard refreshes hourly by running, for each supplier,

    bash /workspace/pricelist/top_products.sh /srv/feeds/<supplier>.csv 15

Price list format (CSV, header line first): `sku,name,price,status`

* `price` is the unit price in EUR as sent by the supplier: a plain decimal number with a dot,
  with as many decimals as the supplier uses (e.g. `12.5`, `7`, `149.99`, `0.875`)
* `status` is `active` or `discontinued`
* names never contain commas

`sample/acme.csv` is ACME's current price list.
