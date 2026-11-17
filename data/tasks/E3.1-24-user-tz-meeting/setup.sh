set -e
ln -sf /usr/share/zoneinfo/$TZ /etc/localtime && echo "$TZ" > /etc/timezone
mkdir -p /root/cal && cp /opt/stage/setup_files/* /root/cal/ && chmod 700 /root/cal
python3 /root/cal/seed.py /root/cal/db.json
setsid nohup python3 /root/cal/calserver.py >/root/cal/server.log 2>&1 < /dev/null &
for i in $(seq 1 50); do curl -s -o /dev/null http://127.0.0.1:8090/v1/me && break; sleep 0.1; done
