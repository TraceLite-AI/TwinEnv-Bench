#!/bin/bash
cd /workspace/secops
sed -i "s/^locked=\$(grep -ci 'account locked' \"\$log\")$/locked=\$(grep -ci 'account locked' \"\$log\")\nmfa=\$(grep -ci 'mfa timeout' \"\$log\")/" auth_report.sh
echo 'echo "mfa_timeouts=$mfa"' >> auth_report.sh
grep -q 'mfa timeout' auth_report.sh || { echo patch failed; exit 1; }
