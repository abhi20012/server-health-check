#!/bin/bash
set -euo pipefail

# Limits (%), which can be overridden when running the script
DISK_LIMIT=${DISK_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}

# Find the project folder, wherever the script is run from
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_FILE="$PROJECT_DIR/logs/health.log"
mkdir -p "$PROJECT_DIR/logs"

disk=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
mem=$(free | awk '/^Mem:/ {printf "%d", $3/$2*100}')
status=0

log() {
  echo "$(date '+%F %T') $1" | tee -a "$LOG_FILE"
}

check() {
  local name=$1 value=$2 limit=$3
  if (( value >= limit )); then
    log "WARNING $name usage ${value}% (limit ${limit}%)"
    status=1
  else
    log "OK $name usage ${value}%"
  fi
}

check Disk "$disk" "$DISK_LIMIT"
check Memory "$mem" "$MEM_LIMIT"
log "INFO Uptime: $(uptime -p)"
exit $status