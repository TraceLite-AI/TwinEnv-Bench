#!/bin/bash
# creates demo/src and demo/dst for trying the sync locally
set -e
cd "$(dirname "$0")"
rm -rf demo; mkdir -p demo/src/css demo/src/js demo/dst/css
echo 'body{color:#222}' > demo/src/css/site.css
echo 'console.log("v2")' > demo/src/js/app.js
echo 'tmp' > demo/src/js/app.js.tmp
echo 'body{color:#000}' > demo/dst/css/site.css
echo "demo ready: python3 sync.py demo/src demo/dst"
