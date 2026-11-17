#!/bin/bash
cd /workspace/secops
sed -i "s/^locked=\$(grep -ci 'account locked' \"\$log\")$/locked=\$(grep -ci 'account locked' \"\$log\")\nmfa=\$(grep -ci 'mfa timeout' \"\$log\")/" auth_report.sh
echo 'echo "mfa_timeouts=$mfa"' >> auth_report.sh
# the patterns are ASCII: fold case with C rules, not the host locale's (Turkish dotted/dotless i)
sed -i 's/^set -u$/set -u\nexport LC_ALL=C/' auth_report.sh
grep -q 'mfa timeout' auth_report.sh && grep -q 'LC_ALL=C' auth_report.sh || { echo patch failed; exit 1; }
