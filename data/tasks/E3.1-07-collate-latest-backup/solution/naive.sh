#!/bin/bash
cd /workspace/ops
cat >> restore_latest.sh <<'SH'
n=$(sqlite3 "$db" 'SELECT COUNT(*) FROM orders;')
echo "restored $(basename "$latest") ($n orders)"
SH
