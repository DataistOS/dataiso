#!/usr/bin/env bash
# File: airootfs/usr/local/bin/init.sh
#
# Initializes Dormuz runtime services and logs startup status for Dataist OS.

set -euo pipefail

readonly LOG_FILE="/var/log/dataist-init.log"

#######################################
# Append a timestamped message to stdout and the initialization log file.
# Arguments:
#   $1: Log message text.
#######################################
log() {
    mkdir -p "$(dirname "$LOG_FILE")"
    printf '[%s] %s\n' "$(date +'%Y-%m-%d %H:%M:%S')" "$1" | tee -a "$LOG_FILE"
}

#######################################
# Start specialized Dormuz services in order.
#######################################
start_services() {
    log "Starting Dormuz services..."
    # Add service startup commands here when Dormuz units are ready, for example:
    # systemctl start dormuz-daemon.service
    log "Dormuz services initialization finished."
}

#######################################
# Verify runtime environment and start Dormuz services.
#######################################
main() {
    log "Dormuz environment check..."
    start_services
}

main "$@"