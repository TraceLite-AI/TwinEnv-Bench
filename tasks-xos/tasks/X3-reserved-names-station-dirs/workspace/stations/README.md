# observations per station

    python split_stations.py OBS.csv OUT_DIR

splits the observation feed (`station,ts,temp_c`, with a header; `station` is the three-letter
station code) into one directory per station: that station's lines, with the header `ts,temp_c`,
in input order. Forecasters open a station's file directly, so no station may be missing.

`sample/obs.csv` is a short feed.
