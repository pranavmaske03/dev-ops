#!/bin/bash
# Prints a full system health report

# Folder this script lives in (needed so cron can find the other scripts)
DIR="$(cd "$(dirname "$0")" && pwd)"

echo "========== HEALTH REPORT =========="
echo "Host:   $(hostname)"
echo "Date:   $(date '+%Y-%m-%d %H:%M:%S')"
echo "Uptime: $(uptime -p)"
echo
echo "--- Disk ---"
"$DIR/disk_check.sh"
echo
echo "--- Memory ---"
"$DIR/memory_check.sh"
echo
echo "--- Top 5 processes by CPU ---"
ps aux --sort=-%cpu | head -n 6
echo