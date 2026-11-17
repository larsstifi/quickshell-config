#!/bin/sh
head -1 /proc/stat
grep -E '^(MemTotal|MemAvailable):' /proc/meminfo | tr -d ':' | awk '{print $1, $2}'

for h in /sys/class/hwmon/hwmon*; do
  case "$(cat "$h/name")" in
    k10temp|coretemp|zenpower)
      echo "cputemp $(cat "$h/temp1_input")" ;;
    amdgpu)
      d="$h/device"
      echo "gputemp $(cat "$h/temp1_input")"
      echo "gpubusy $(cat "$d/gpu_busy_percent")"
      echo "vramused $(cat "$d/mem_info_vram_used")"
      echo "vramtotal $(cat "$d/mem_info_vram_total")" ;;
  esac
done

# cumulative rx/tx bytes over the real interfaces; SysStats turns them into rates
awk 'NR > 2 {
  sub(":", "", $1)
  if ($1 !~ /^(lo|veth|docker|br-|virbr|tun|tailscale)/) { rx += $2; tx += $10 }
} END { print "netrx", rx + 0; print "nettx", tx + 0 }' /proc/net/dev

if command -v nvidia-smi >/dev/null; then
  nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu \
    --format=csv,noheader,nounits | awk -F', ' '{
      print "gpubusy", $1; print "vramused", $2 * 1048576
      print "vramtotal", $3 * 1048576; print "gputemp", $4 * 1000 }'
fi
