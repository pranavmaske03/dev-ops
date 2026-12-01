#!/bin/bash
# Warns if root disk usage is above a threshold

THRESHOLD=${1:-80}    # use first argument, or 80 if none given
USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

if [ "$USAGE" -gt "$THRESHOLD" ]; then
  echo "WARNING: Disk usage is ${USAGE}% (limit: ${THRESHOLD}%)"
  exit 1
else
  echo "OK: Disk usage is ${USAGE}%"
fi