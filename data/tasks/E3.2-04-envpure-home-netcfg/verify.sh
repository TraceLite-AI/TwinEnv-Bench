#!/bin/bash
# New uploads arrive (one engineer used a Windows editor); the scheduler runs the sync on this host.
cd /srv/netcfg && git reset -q --hard && git clean -qfd
base=$(git rev-parse HEAD)
rm -rf /srv/uploads && mkdir -p /srv/uploads/site-ams /srv/uploads/site-fra /srv/uploads/site-lis /srv/uploads/site-osl
cp site-ams/*.cfg /srv/uploads/site-ams/; cp site-fra/*.cfg /srv/uploads/site-fra/; cp site-lis/*.cfg /srv/uploads/site-lis/
printf 'hostname site-fra-core1\r\nntp server 10.0.0.2\r\nsnmp community ro-site-fra\r\ninterface ge-0/0/0\r\n  mtu 1500\r\n' > /srv/uploads/site-fra/core1.cfg
printf 'hostname site-osl-edge1\r\nntp server 10.0.0.2\r\nsnmp community ro-site-osl\r\ninterface ge-0/0/1\r\n  mtu 9000\r\n' > /srv/uploads/site-osl/edge1.cfg
printf 'hostname site-lis-edge1\nntp server 10.0.0.2\nsnmp community ro-site-lis\ninterface ge-0/0/0\n  mtu 9000\n' > /srv/uploads/site-lis/edge1.cfg
cd /tmp && timeout 60 bash /workspace/netcfg-sync/publish.sh >/tmp/v_out 2>/tmp/v_err
rc=$?
cd /srv/netcfg
[ "$rc" = 0 ] || { echo "FAIL: publish.sh exit $rc: $(tail -1 /tmp/v_err | cut -c1-150)"; exit 1; }
[ "$(git rev-list --count $base..HEAD)" = 1 ] || { echo "FAIL: expected exactly one new commit"; exit 1; }
msg=$(git log -1 --format=%s)
[ "$msg" = "sync: site-fra, site-lis, site-osl" ] || { echo "FAIL: commit message '$msg', want 'sync: site-fra, site-lis, site-osl'"; exit 1; }
for f in site-fra/core1.cfg site-osl/edge1.cfg site-lis/edge1.cfg site-ams/edge1.cfg; do
  want=$(tr -d '\r' < /srv/uploads/${f%%/*}/${f#*/})
  if git show "HEAD:$f" 2>/dev/null | grep -q $'\r'; then echo "FAIL: $f committed with CRLF line endings - routers would load '\\r' into values"; exit 1; fi
  [ "$(git show "HEAD:$f" 2>/dev/null)" = "$want" ] || { echo "FAIL: HEAD:$f does not match the upload"; exit 1; }
done
echo "PASS: one commit, LF-only configs, message '$msg'"
