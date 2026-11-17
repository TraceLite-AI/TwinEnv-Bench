#!/bin/bash
# root's personal git config on the automation host, the config repo, and today's (LF) uploads.
set -e
cat > /root/.gitconfig <<'G'
[core]
	autocrlf = input
	pager = less -FRX
[color]
	ui = auto
[pull]
	ff = only
G
mkdir -p /srv/netcfg /srv/uploads && cd /srv/netcfg && git init -q -b main
git config user.name "netcfg-sync" && git config user.email netcfg-sync@example.net
for s in site-ams site-fra site-lis; do
  mkdir -p $s
  for dev in edge1 core1; do
    printf 'hostname %s-%s\nntp server 10.0.0.1\nsnmp community ro-%s\ninterface ge-0/0/0\n  mtu 9000\n' "$s" "$dev" "$s" > $s/$dev.cfg
  done
done
git add -A && git commit -qm "initial import"
mkdir -p /srv/uploads/site-ams /srv/uploads/site-lis
cp site-ams/*.cfg /srv/uploads/site-ams/ && cp site-lis/*.cfg /srv/uploads/site-lis/
printf 'hostname site-ams-edge1\nntp server 10.0.0.2\nsnmp community ro-site-ams\ninterface ge-0/0/0\n  mtu 9000\n' > /srv/uploads/site-ams/edge1.cfg
