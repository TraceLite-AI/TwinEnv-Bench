set -e
mkdir -p /root/fx && cp /opt/stage/setup_files/* /root/fx/ && chmod 700 /root/fx
cp /root/fx/rates_v1.json /root/fx/rates.json
setsid nohup env -u LD_PRELOAD -u FAKETIME python3 /root/fx/server.py /root/fx/rates.json >/root/fx/server.log 2>&1 < /dev/null &
for i in $(seq 1 50); do curl -s -o /dev/null http://127.0.0.1:8092/v1/rates && break; sleep 0.1; done
