#!/usr/bin/env bash
# File: build.sh
#
# Orchestrates ecosystem .deb packaging, offline package cache synchronization,
# and ISO image generation for Dataist OS.
#
# Runs build-all-deb.sh (when BUILD_DEB_ECOSYSTEM=1) and sync-offline-repo.sh
# (when SYNC_OFFLINE_REPO=1) before invoking mkarchiso to build the target ISO
# image under work/ and out/.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ECOSYSTEM_SCRIPT="$SCRIPT_DIR/ecosystem-build/build-all-deb.sh"
OFFLINE_REPO_SCRIPT="$SCRIPT_DIR/pkg-cache/sync-offline-repo.sh"

BUILD_DEB_ECOSYSTEM="${BUILD_DEB_ECOSYSTEM:-1}"
SYNC_OFFLINE_REPO="${SYNC_OFFLINE_REPO:-1}"

# ISO generation via mkarchiso requires root privileges.
if [[ $EUID -ne 0 ]]; then
    echo "Error: This script must be run as root."
    exit 1
fi

if [[ "$BUILD_DEB_ECOSYSTEM" == "1" ]]; then
    if [[ -x "$ECOSYSTEM_SCRIPT" ]]; then
        echo "Starting ecosystem .deb build..."
        # Run as the original non-root sudo caller so user Flutter/Pub paths apply.
        if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
            su -l "$SUDO_USER" -c "export PATH=\"$PATH:\$HOME/.pub-cache/bin\"; bash '$ECOSYSTEM_SCRIPT'"
        else
            bash "$ECOSYSTEM_SCRIPT"
        fi
    else
        echo "Warning: $ECOSYSTEM_SCRIPT not found or not executable, skipping .deb build."
    fi
fi

# Synchronize offline Arch packages and inject the local repository into airootfs.
if [[ "$SYNC_OFFLINE_REPO" == "1" ]]; then
    if [[ -x "$OFFLINE_REPO_SCRIPT" ]]; then
        echo "Starting offline package repository sync..."
        bash "$OFFLINE_REPO_SCRIPT"
    else
        echo "Warning: $OFFLINE_REPO_SCRIPT not found or not executable, skipping offline repo sync."
    fi
fi

# Allow running packaging/sync steps on non-Arch/non-mkarchiso hosts without failing.
if ! command -v mkarchiso >/dev/null 2>&1; then
    echo "Warning: 'mkarchiso' is not installed on this host. Skipping ISO build step."
    echo "Ecosystem .deb artifacts (if built) are available in: $SCRIPT_DIR/ecosystem-build/artifacts/deb/"
    echo "Offline repository cache (if synced) is available in: $SCRIPT_DIR/pkg-cache/repo/"
    exit 0
fi

echo "Cleaning up previous build artifacts..."
rm -rf "$SCRIPT_DIR/work/" "$SCRIPT_DIR/out/"

mkdir -p "$SCRIPT_DIR/work/" "$SCRIPT_DIR/out/"

echo "Starting Dataist build process..."
if mkarchiso -v -w "$SCRIPT_DIR/work/" -o "$SCRIPT_DIR/out/" "$SCRIPT_DIR"; then
    echo "---------------------------------------------------"
    echo "Build successful! The ISO is located in the 'out/' directory."
    echo "---------------------------------------------------"
else
    echo "---------------------------------------------------"
    echo "Error: Build failed. Please check the logs above."
    echo "---------------------------------------------------"
    exit 1
fi