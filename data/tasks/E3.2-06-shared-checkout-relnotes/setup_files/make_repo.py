#!/usr/bin/env python3
"""make_repo.py DIR SEED COMMITS  - build a small deterministic repository with tags v1 and v2."""
import os, random, subprocess, sys
d, seed, n = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
r = random.Random(seed)
people = [("Ana Costa", "ana@example.org"), ("Bo Lindqvist", "bo@example.org"), ("Chidi Okafor", "chidi@example.org"), ("Dana Weiss", "dana@example.org"), ("Emre Kaya", "emre@example.org")]
verbs = ["Fix", "Add", "Tune", "Document", "Rework", "Drop"]; things = ["retry loop", "label printer", "tariff table", "address parser", "export job", "queue drain", "login banner", "audit trail"]
def git(*a, **env):
    subprocess.run(["git", "-c", "safe.directory=*", "-C", d, *a], check=True, stdout=subprocess.DEVNULL, env={**os.environ, **env})
os.makedirs(d, exist_ok=True)
subprocess.run(["git", "init", "-q", "-b", "main", d], check=True)
for i in range(n):
    who = people[r.randrange(len(people) if seed > 1 else 2)]
    f = os.path.join(d, "mod%02d.txt" % r.randrange(12))
    open(f, "a").write("change %d\n" % i)
    git("add", "-A")
    when = "2026-10-%02dT%02d:%02d:00+00:00" % (1 + i // 6, 8 + i % 6, r.randrange(60))
    git("-c", "user.name=" + who[0], "-c", "user.email=" + who[1], "commit", "-q", "-m", "%s %s (#%d)" % (r.choice(verbs), r.choice(things), 100 + i),
        GIT_AUTHOR_DATE=when, GIT_COMMITTER_DATE=when)
    if i == n // 3: git("tag", "v1")
git("tag", "v2")
