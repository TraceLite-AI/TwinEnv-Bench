# the station's server is configured to the shop's zone (same in both cells)
ln -sf /usr/share/zoneinfo/Europe/Berlin /etc/localtime
echo Europe/Berlin > /etc/timezone
mkdir -p /srv/till/inbox /srv/till/out
cp /workspace/tillreport/sample/*.csv /srv/till/inbox/
