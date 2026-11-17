# Log routing

Every 5 minutes the log shipper's pre-hook runs

    bash /workspace/logship/route_logs.sh /var/log/app/current.log /var/spool/logship/<batch>

and then uploads `debug.log`, `info.log`, `warn.log`, `error.log` and `unparsed.log` from the
batch directory to the matching streams. Lines are `<timestamp> <LEVEL> <component>: <message>`;
the level spelling depends on the component (`INFO`, `info`, `Warning`, ...).

`sample/current.log` is a recent excerpt.
