# Region router for the bulk loader

Before a bulk load, the loader host splits the export by region:

    bash /workspace/kv/route.sh /srv/kv/splits.txt /srv/export/users.csv /srv/kv/staging

and each `region-<n>.csv` is streamed to the node that owns region n. The KV store orders keys
**bytewise** (like HBase/Bigtable); `splits.txt` is written by the store (one split key per line,
ascending). A record sent to the wrong region is rejected by that node.

* `users.csv`: header `user_key,name,plan`; user keys are lower-case ASCII handles.

Samples: `sample/splits.txt`, `sample/users.csv`.
