# meter totals

    python pack_readings.py READINGS.csv OUT.csv

adds up the channel readings of each meter (`meter,watts`, with a header): `OUT.csv` has the header
`meter,total_w,valid` and one line per meter, sorted by meter: the sum of its readings in whole
watts (each reading truncated) and the number of readings that were counted. A channel with an open
circuit reports about 1e12 instead of a reading and is left out. Needs numpy.

`sample/readings.csv` is a short export.
