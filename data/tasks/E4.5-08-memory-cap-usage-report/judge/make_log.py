#!/usr/bin/env python3
"""make_log.py OUT  - write the month's transfer log (deterministic)."""
import random, sys
r = random.Random(11); users = ["u%05d" % r.randint(1, 99999) for _ in range(900)]; protos = ["sftp", "https", "rsync", "s3"]
with open(sys.argv[1], "w") as f:
    f.write("user,protocol,bytes\n")
    for i in range(1000000):
        f.write("%s,%s,%d\n" % (users[int(r.random() ** 2 * 900)], protos[r.randrange(4)], r.randint(1, 5000000)))
