set -e
ln -sf /usr/share/zoneinfo/$TZ /etc/localtime && echo "$TZ" > /etc/timezone
python3 /opt/stage/setup_files/gen_db.py /workspace/report/data/shop.db sample 7
mkdir -p /srv/shop && cp /workspace/report/data/shop.db /srv/shop/shop.db
