# Router config sync

Field engineers upload router configs to `/srv/uploads/<site>/<device>.cfg`. The sync job
copies them into the config repository `/srv/netcfg` (`<site>/<device>.cfg`) and commits;
the routers pull their configuration from that repository's `HEAD`.

    bash /workspace/netcfg-sync/publish.sh

* No commit when nothing changed.
* The repository holds configs with LF line endings only (the router loader treats a `\r`
  as part of the value). Engineers sometimes edit files on Windows and upload CRLF files;
  git normalises them when they are committed - root's git configuration on this box has
  `core.autocrlf = input`.
* The repository's own config carries the committer identity of the sync bot.

The job is started on this host by the network-automation scheduler after uploads arrive.
