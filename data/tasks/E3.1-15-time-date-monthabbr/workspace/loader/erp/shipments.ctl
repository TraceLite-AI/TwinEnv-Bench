LOAD DATA
INFILE 'shipments.dat'
APPEND INTO TABLE erp_shipments
FIELDS TERMINATED BY '|'
( shipment_id,
  ship_date   DATE "DD-MON-YYYY",
  customer_id,
  weight_kg   DECIMAL EXTERNAL
)
