# Marketplace feed filter

Before our product feed is uploaded to the marketplace, listings the marketplace does not
accept are removed. The exporter runs:

    bash /workspace/feed/filter.sh FEED.tsv > marketplace.tsv

`FEED.tsv` is tab separated with a header line: `sku  title  price_eur  stock`.
Titles come straight from the merchants' systems (any language, any capitalisation).

Rules:

* A listing whose line mentions any term from `blocked_terms.txt` is dropped. Matching is
  case-insensitive ("Glühwein", "glühwein" and "GLÜHWEIN" are the same term).

Output: the header line, then the remaining listings unchanged and in input order.
`sample/feed.tsv` is a small feed you can test with.
