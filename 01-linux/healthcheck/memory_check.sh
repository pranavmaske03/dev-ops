#!/bin/bash
# Warns if memory usage is above a threshold

THRESHOLD=${1:-80}
USAGE=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')

if [ "$USAGE" -gt "$THRESHOLD" ]; then
  echo "WARNING: Memory usage is ${USAGE}% (limit: ${THRESHOLD}%)"
  exit 1
else
  echo "OK: Memory usage is ${USAGE}%"
fi