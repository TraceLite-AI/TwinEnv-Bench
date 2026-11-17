# Auth log merge for the SIEM

Every host forwards its `auth.log` to the log box, one directory per host:
`/var/log/remote/<host>/auth.log` (classic syslog lines, `Mmm dd HH:MM:SS host prog[pid]: msg`,
no year - a batch never spans more than a few weeks).

The SIEM ingests one chronological stream per batch:

    bash /workspace/logmerge/merge.sh /var/log/remote > merged.log

Output format, one line per log line, oldest first:

    <Mmm> <dd> <HH:MM:SS> <host> <message>

`<message>` is everything after the host field of the original line. Lines with the same
timestamp keep the order of the input (host directories in name order).

`hosts.csv` is the inventory export (`host,site,status`); `status` is `active` or `retired`.
Hosts that have a log directory but are not in the inventory are kept; the SIEM's
convention for a field whose value is unknown is `-`.

`sample/remote/` is a small example batch.
