#!/usr/bin/env bash
# File: airootfs/usr/local/bin/setup.sh
#
# Performs initial Dataist OS system setup, verifies the offline package
# repository at /var/cache/dataist-repo, enables core services, and prepares
# default user directories.

set -euo pipefail

readonly LOG_FILE="/var/log/dataist-setup.log"
readonly OFFLINE_REPO_DIR="/var/cache/dataist-repo"
readonly TARGET_USER="dataist"

#######################################
# Append a timestamped message to stdout and the setup log file.
# Arguments:
#   $1: Log message text.
#######################################
log() {
    mkdir -p "$(dirname "$LOG_FILE")"
    printf '[%s] %s\n' "$(date +'%Y-%m-%d %H:%M:%S')" "$1" | tee -a "$LOG_FILE"
}

#######################################
# Check whether the bundled offline pacman repository is available.
# Globals:
#   OFFLINE_REPO_DIR
#######################################
check_offline_repo() {
    if [[ -d "$OFFLINE_REPO_DIR" ]]; then
        log "Offline repository detected at $OFFLINE_REPO_DIR."
    else
        log "Warning: Offline repository not found at $OFFLINE_REPO_DIR; package operations may require network access."
    fi
}

#######################################
# Enable required system services for networking and graphical login.
#######################################
enable_services() {
    log "Enabling NetworkManager and SDDM..."
    systemctl enable NetworkManager.service
    systemctl enable sddm.service
}

#######################################
# Create default directories for the Dataist user and fix ownership.
# Globals:
#   TARGET_USER
#######################################
setup_user_directories() {
    log "Creating default user directories..."
    mkdir -p "/home/${TARGET_USER}/Documents" "/home/${TARGET_USER}/Pictures"

    if id "$TARGET_USER" >/dev/null 2>&1; then
        chown -R "${TARGET_USER}:${TARGET_USER}" "/home/${TARGET_USER}"
    fi
}

#######################################
# Run the initial Dataist system configuration sequence.
#######################################
main() {
    log "Starting Dataist system setup..."
    check_offline_repo
    enable_services
    setup_user_directories
    log "System configuration completed successfully."
}

main "$@"