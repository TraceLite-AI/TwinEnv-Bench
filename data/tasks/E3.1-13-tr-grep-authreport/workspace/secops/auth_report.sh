#!/bin/bash
# Daily authentication report from the SSO gateway log (feeds the SOC dashboard).
# Usage: auth_report.sh LOGFILE
# Gateway nodes run different firmware and do not agree on capitalisation, hence grep -i.
set -u
log="$1"
failed=$(grep -ci 'login failed' "$log")
locked=$(grep -ci 'account locked' "$log")
echo "failed_logins=$failed"
echo "locked_accounts=$locked"
