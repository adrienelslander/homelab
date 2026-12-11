#!/bin/bash
# Mesure thermique : CPU à 100 % sur 8 threads pendant $1 s (défaut 300), relevé toutes les 5 s.
# Usage : ./mesures/bench.sh 300 ./mesures/nom.txt
D=${1:-300}; OUT=${2:-./mesures/mesure-$(date +%F_%H%M).txt}
T0p=$(cat /sys/devices/system/cpu/cpu0/thermal_throttle/package_throttle_count)
T0c=$(cat /sys/devices/system/cpu/cpu0/thermal_throttle/core_throttle_count)
for i in $(seq 8); do timeout $D sh -c 'while :; do :; done' & done
echo "t temp_pkg mhz_avg" > "$OUT"
end=$((SECONDS+D))
while [ $SECONDS -lt $end ]; do
  p=$(sensors 2>/dev/null | awk '/Package id 0/{gsub(/[+°C]/,"",$4);print $4}')
  m=$(awk '/MHz/{s+=$4;n++}END{print int(s/n)}' /proc/cpuinfo)
  echo "$SECONDS $p $m" >> "$OUT"; sleep 5
done
wait
echo "throttle_pkg_delta $(( $(cat /sys/devices/system/cpu/cpu0/thermal_throttle/package_throttle_count) - T0p ))" >> "$OUT"
echo "throttle_core_delta $(( $(cat /sys/devices/system/cpu/cpu0/thermal_throttle/core_throttle_count) - T0c ))" >> "$OUT"
sleep 30; echo "idle_after_30s $(sensors | awk '/Package id 0/{print $4}')" >> "$OUT"
