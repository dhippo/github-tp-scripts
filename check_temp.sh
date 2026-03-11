#!/usr/bin/env bash

TEMP=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -nr | head -1)
TEMP_C=$((TEMP/1000))

if (( TEMP_C > 75 )); then
  echo "$(date '+%Y-%m-%d %H:%M:%S') - ALERTE : $TEMP_C C" >> ~/temperature_alerts.log
fi
