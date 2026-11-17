# ERP shipment loader feed

Nightly on the integration host:

    bash /workspace/loader/to_loader.sh /srv/export/shipments.csv > /srv/erp/inbound/shipments.dat

then the ERP's SQL*Loader job loads `shipments.dat` with the control file in `erp/shipments.ctl`.

* `shipments.csv`: header `id,ship_date,customer,weight_kg`, dates ISO `YYYY-MM-DD`, customer ids and
  weights never contain commas.
