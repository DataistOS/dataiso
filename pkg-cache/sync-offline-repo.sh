#!/usr/bin/env bash
# File: pkg-cache/sync-offline-repo.sh
# Synchronizes Arch Linux packages into a local offline repository and injects
# them into airootfs for offline or reduced-download Dataist OS installations.
# Reads target package names from packages.x86_64, downloads packages and
# dependencies into a staging directory using pacman -Sw, builds/updates a local
# pacman database via repo-add under pkg-cache/repo, and optionally syncs the
# resulting repository into airootfs/var/cache/dataist-repo.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATAISO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

PACKAGES_FILE="${PACKAGES_FILE:-$DATAISO_ROOT/packages.x86_64}"
PACMAN_CONF="${PACMAN_CONF:-$DATAISO_ROOT/pacman.conf}"
CACHE_ROOT="${CACHE_ROOT:-$SCRIPT_DIR}"
REPO_DIR="${REPO_DIR:-$CACHE_ROOT/repo}"
TMP_DIR="${TMP_DIR:-$CACHE_ROOT/tmp}"
AIROOTFS_REPO_DIR="${AIROOTFS_REPO_DIR:-$DATAISO_ROOT/airootfs/var/cache/dataist-repo}"
REPO_DB_NAME="${REPO_DB_NAME:-dataist-local.db.tar.gz}"

SYNC_CACHE="${SYNC_CACHE:-1}"
REBUILD_DB="${REBUILD_DB:-1}"
INJECT_AIROOTFS="${INJECT_AIROOTFS:-1}"
CLEAN_OLD_PKGS="${CLEAN_OLD_PKGS:-0}"
ONLY_PKGS="${ONLY_PKGS:-}"

# Enable ANSI color sequences only when stdout is connected to a terminal.
if [[ -t 1 ]]; then
    C_RESET=$'\033[0m'
    C_BOLD=$'\033[1m'
    C_DIM=$'\033[2m'
    C_RED=$'\033[31m'
    C_GREEN=$'\033[32m'
    C_YELLOW=$'\033[33m'
    C_BLUE=$'\033[34m'
    C_CYAN=$'\033[36m'
else
    C_RESET=""
    C_BOLD=""
    C_DIM=""
    C_RED=""
    C_GREEN=""
    C_YELLOW=""
    C_BLUE=""
    C_CYAN=""
fi

#######################################
# Strip CR characters and leading/trailing whitespace from a string.
# Arguments:
#   $1: Input string.
# Outputs:
#   Writes the trimmed string to stdout.
#######################################
trim_edges() {
    local s="$1"
    s="${s//$'\r'/}"
    printf '%s' "$s" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

#######################################
# Validate required host tools and configuration paths before running steps.
# Globals:
#   PACKAGES_FILE
#   PACMAN_CONF
#   SYNC_CACHE
#   REBUILD_DB
# Returns:
#   0 on valid prerequisites, 1 otherwise.
#######################################
check_prerequisites() {
    if [[ ! -f "$PACKAGES_FILE" ]]; then
        echo "${C_RED}${C_BOLD}❌ Packages list not found:${C_RESET} $PACKAGES_FILE" >&2
        return 1
    fi

    if [[ ! -f "$PACMAN_CONF" ]]; then
        echo "${C_RED}${C_BOLD}❌ Pacman config not found:${C_RESET} $PACMAN_CONF" >&2
        return 1
    fi

    if [[ "$SYNC_CACHE" == "1" ]] && ! command -v pacman >/dev/null 2>&1; then
        echo "${C_RED}${C_BOLD}❌ 'pacman' is required when SYNC_CACHE=1.${C_RESET}" >&2
        return 1
    fi

    if [[ "$REBUILD_DB" == "1" ]] && ! command -v repo-add >/dev/null 2>&1; then
        echo "${C_RED}${C_BOLD}❌ 'repo-add' is required when REBUILD_DB=1.${C_RESET}" >&2
        return 1
    fi

    return 0
}

#######################################
# Load package names from PACKAGES_FILE (or ONLY_PKGS override).
# Globals:
#   PACKAGES_FILE
#   ONLY_PKGS
# Arguments:
#   None.
# Outputs:
#   Writes normalized package names, one per line, to stdout.
#######################################
collect_target_packages() {
    if [[ -n "$ONLY_PKGS" ]]; then
        local IFS=','
        for item in $ONLY_PKGS; do
            item="$(trim_edges "$item")"
            [[ -n "$item" ]] && printf '%s\n' "$item"
        done
        return 0
    fi

    while IFS= read -r raw_line || [[ -n "${raw_line:-}" ]]; do
        # Strip inline comments and surrounding whitespace.
        local clean_line
        clean_line="$(printf '%s' "${raw_line%%#*}")"
        clean_line="$(trim_edges "$clean_line")"
        [[ -z "$clean_line" ]] && continue
        printf '%s\n' "$clean_line"
    done < "$PACKAGES_FILE" | sort -u
}

#######################################
# Download packages and dependencies into temporary staging directory.
# Globals:
#   PACMAN_CONF
#   TMP_DIR
#   REPO_DIR
# Arguments:
#   $@: List of target package names.
# Returns:
#   0 on success, 1 on failure.
#######################################
download_packages_to_staging() {
    local -a pkgs=("$@")
    local staging_pkg_dir="$TMP_DIR/pkg"
    local staging_db_dir="$TMP_DIR/db"

    if [[ "${#pkgs[@]}" -eq 0 ]]; then
        echo "${C_YELLOW}⚠️  No packages found to download.${C_RESET}"
        return 0
    fi

    mkdir -p "$staging_pkg_dir" "$staging_db_dir"

    # Seed staging cache with existing packages so unchanged versions are reused.
    if compgen -G "$REPO_DIR/*.pkg.tar.*" >/dev/null 2>&1; then
        cp -n "$REPO_DIR"/*.pkg.tar.* "$staging_pkg_dir/" 2>/dev/null || true
    fi

    echo "${C_BLUE}${C_BOLD}⬇️  Syncing package database and downloading ${#pkgs[@]} target(s)...${C_RESET}"

    if ! pacman --config "$PACMAN_CONF" \
        --cachedir "$staging_pkg_dir" \
        --dbpath "$staging_db_dir" \
        -Syw --noconfirm --needed "${pkgs[@]}"; then
        echo "${C_RED}${C_BOLD}❌ Failed to download packages into staging cache.${C_RESET}" >&2
        return 1
    fi

    # Move newly downloaded/updated packages into the persistent local repository.
    if compgen -G "$staging_pkg_dir/*.pkg.tar.*" >/dev/null 2>&1; then
        mv -f "$staging_pkg_dir"/*.pkg.tar.* "$REPO_DIR/"
    fi

    return 0
}

#######################################
# Optionally prune older versions of packages in REPO_DIR using paccache.
# Globals:
#   REPO_DIR
#   CLEAN_OLD_PKGS
# Returns:
#   0 on success or when skipped.
#######################################
prune_old_packages() {
    [[ "$CLEAN_OLD_PKGS" != "1" ]] && return 0

    if command -v paccache >/dev/null 2>&1; then
        echo "${C_CYAN}🧹 Pruning superseded package versions in $REPO_DIR...${C_RESET}"
        paccache -r -k 1 -c "$REPO_DIR" >/dev/null || true
    else
        echo "${C_YELLOW}⚠️  CLEAN_OLD_PKGS=1 set, but 'paccache' is not installed; skipping prune.${C_RESET}"
    fi
    return 0
}

#######################################
# Build or refresh the pacman repository database in REPO_DIR.
# Globals:
#   REPO_DIR
#   REPO_DB_NAME
# Returns:
#   0 on success, 1 on failure.
#######################################
build_local_repo_db() {
    local db_path="$REPO_DIR/$REPO_DB_NAME"
    local -a pkg_files=()

    shopt -s nullglob
    pkg_files=("$REPO_DIR"/*.pkg.tar.zst "$REPO_DIR"/*.pkg.tar.xz "$REPO_DIR"/*.pkg.tar.gz "$REPO_DIR"/*.pkg.tar)
    shopt -u nullglob

    if [[ "${#pkg_files[@]}" -eq 0 ]]; then
        echo "${C_YELLOW}⚠️  No package archives found in $REPO_DIR; skipping repo-add.${C_RESET}"
        return 0
    fi

    echo "${C_BLUE}${C_BOLD}📦 Updating local repository database:${C_RESET} $db_path"

    # Remove stale database symlinks/files before regenerating cleanly.
    rm -f "$REPO_DIR/${REPO_DB_NAME%.tar.*}"*

    if ! repo-add -n -R "$db_path" "${pkg_files[@]}"; then
        echo "${C_RED}${C_BOLD}❌ Failed to build repository database with repo-add.${C_RESET}" >&2
        return 1
    fi

    return 0
}

#######################################
# Inject the local repository into airootfs for offline OS installation.
# Globals:
#   REPO_DIR
#   AIROOTFS_REPO_DIR
# Returns:
#   0 on success, 1 on failure.
#######################################
inject_repo_into_airootfs() {
    echo "${C_BLUE}${C_BOLD}📂 Injecting offline repository into:${C_RESET} $AIROOTFS_REPO_DIR"

    mkdir -p "$AIROOTFS_REPO_DIR"

    if command -v rsync >/dev/null 2>&1; then
        if ! rsync -a --delete --exclude='.gitkeep' "$REPO_DIR/" "$AIROOTFS_REPO_DIR/"; then
            echo "${C_RED}${C_BOLD}❌ Failed to sync repository into $AIROOTFS_REPO_DIR via rsync.${C_RESET}" >&2
            return 1
        fi
    else
        find "$AIROOTFS_REPO_DIR" -mindepth 1 ! -name '.gitkeep' -exec rm -rf {} +
        if compgen -G "$REPO_DIR/*" >/dev/null 2>&1; then
            cp -r "$REPO_DIR"/* "$AIROOTFS_REPO_DIR/"
        fi
    fi

    return 0
}

#######################################
# Orchestrate offline package cache sync, database generation, and injection.
# Globals:
#   REPO_DIR
#   TMP_DIR
#   AIROOTFS_REPO_DIR
#   SYNC_CACHE
#   REBUILD_DB
#   INJECT_AIROOTFS
# Returns:
#   0 on success, 1 on failure.
#######################################
main() {
    echo "${C_CYAN}${C_BOLD}▶ DataistOS Offline Package Repository Sync${C_RESET}"
    echo "${C_DIM}------------------------------------------------------------${C_RESET}"

    check_prerequisites || return 1
    mkdir -p "$REPO_DIR" "$TMP_DIR"

    local -a packages=()
    mapfile -t packages < <(collect_target_packages)

    if [[ "$SYNC_CACHE" == "1" ]]; then
        download_packages_to_staging "${packages[@]}" || return 1
        prune_old_packages
    else
        echo "${C_DIM}⏭️  SYNC_CACHE=0; using existing cached packages in $REPO_DIR${C_RESET}"
    fi

    if [[ "$REBUILD_DB" == "1" ]]; then
        build_local_repo_db || return 1
    else
        echo "${C_DIM}⏭️  REBUILD_DB=0; skipping local database generation.${C_RESET}"
    fi

    if [[ "$INJECT_AIROOTFS" == "1" ]]; then
        inject_repo_into_airootfs || return 1
    else
        echo "${C_DIM}⏭️  INJECT_AIROOTFS=0; skipping airootfs injection.${C_RESET}"
    fi

    echo ""
    echo "${C_GREEN}${C_BOLD}✅ Offline repository workflow completed.${C_RESET}"
    printf "  ${C_BOLD}%-22s${C_RESET} %s\n" "Host repo dir:" "$REPO_DIR"
    printf "  ${C_BOLD}%-22s${C_RESET} %s\n" "airootfs repo dir:" "$AIROOTFS_REPO_DIR"
    return 0
}

main "$@"