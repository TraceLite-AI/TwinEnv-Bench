# SKU price lookup

Nightly, after the catalog export lands:

    bash /workspace/pricing/build_index.sh /srv/catalog/catalog.csv /srv/catalog/catalog.idx

Then the order service shells out per order:

    python3 /workspace/pricing/lookup.py /srv/catalog/catalog.idx SKU [SKU ...]

`catalog.csv` columns (header line first): `sku,name,price` — names never contain commas.
SKUs are case-sensitive identifiers coming from several suppliers.
`sample/catalog.csv` is an extract for testing.
