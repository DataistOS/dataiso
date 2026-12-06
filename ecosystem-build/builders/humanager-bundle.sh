#!/usr/bin/env bash
# File: ecosystem-build/builders/humanager-bundle.sh
#
# Builds the Go core daemon and Flutter Linux frontend for Humanager into a
# single amd64 .deb archive, bundling anatomy_tree.json using BUNDLE_CFG.

#######################################
# Build Go core daemon and Flutter Linux frontend into a single amd64 .deb archive.
# Globals:
#   BUNDLE_CFG
#   C_RED
#   C_RESET
#   OUT_DEB_DIR
#   WORK_BASE
# Arguments:
#   $1: Repository directory path.
#   $2: Package name.
#   $3: Package version.
#   $4: Frontend wrapper binary name.
#   $5: Desktop entry Categories value.
#   $6: Package description.
# Returns:
#   0 on success, 1 on missing tools, build failure, or missing artifacts.
#######################################
build_humanager_combined_deb() {
    local repo_dir="$1"
    local pkg_name="$2"
    local version="$3"
    local bin_name="$4"
    local categories="$5"
    local description="$6"

    local arch="amd64"
    local deb_pkg_name="${pkg_name//_/-}"
    local core_rel="${BUNDLE_CFG[HUMANAGER_BACKEND_DIR]:-core}"
    local core_pkg="${BUNDLE_CFG[HUMANAGER_BACKEND_PKG]:-./cmd/daemon}"
    local daemon_bin_name="${BUNDLE_CFG[HUMANAGER_BACKEND_BIN]:-${pkg_name}-daemon}"
    local frontend_rel="${BUNDLE_CFG[HUMANAGER_FRONTEND_DIR]:-.}"
    local frontend_bin_default="${BUNDLE_CFG[HUMANAGER_FRONTEND_BIN]:-$bin_name}"
    local config_src_rel="${BUNDLE_CFG[HUMANAGER_CONFIG_SRC]:-core/configs/anatomy_tree.json}"
    local config_dst_rel="${BUNDLE_CFG[HUMANAGER_CONFIG_DST]:-configs/anatomy_tree.json}"

    local core_dir="$repo_dir/$core_rel"
    local frontend_dir="$repo_dir/$frontend_rel"
    local bundle_dir="$frontend_dir/build/linux/x64/release/bundle"
    local daemon_bin_path="$WORK_BASE/${pkg_name}_daemon_bin"
    local pkg_root="$WORK_BASE/pkg_${pkg_name}_${version}_${arch}"
    local out_deb="$OUT_DEB_DIR/${pkg_name}_${version}_${arch}.deb"

    for cmd_req in go flutter dpkg-deb; do
        if ! command -v "$cmd_req" >/dev/null 2>&1; then
            echo "${C_RED}❌ [$pkg_name] '$cmd_req' command not found in PATH.${C_RESET}" >&2
            return 1
        fi
    done

    if [[ ! -d "$core_dir" ]]; then
        echo "${C_RED}❌ [$pkg_name] Core Go directory not found: $core_dir${C_RESET}" >&2
        return 1
    fi

    rm -f "$daemon_bin_path"

    (
        cd "$core_dir" || exit 1
        go build -o "$daemon_bin_path" "$core_pkg"
    ) || return 1

    if [[ ! -f "$daemon_bin_path" ]]; then
        echo "${C_RED}❌ [$pkg_name] Daemon binary was not created: $daemon_bin_path${C_RESET}" >&2
        return 1
    fi

    (
        cd "$frontend_dir" || exit 1
        run_flutter_pub_get
        flutter build linux --release
    ) || return 1

    if [[ ! -d "$bundle_dir" ]]; then
        echo "${C_RED}❌ [$pkg_name] Bundle directory not found: $bundle_dir${C_RESET}" >&2
        return 1
    fi

    local frontend_exec="$bundle_dir/$frontend_bin_default"
    if [[ ! -f "$frontend_exec" ]]; then
        frontend_exec="$(find "$bundle_dir" -maxdepth 1 -type f -executable ! -name '*.so*' | head -n 1 || true)"
    fi

    if [[ -z "$frontend_exec" || ! -f "$frontend_exec" ]]; then
        echo "${C_RED}❌ [$pkg_name] Frontend executable not found inside bundle: $bundle_dir${C_RESET}" >&2
        return 1
    fi
    local frontend_exec_name
    frontend_exec_name="$(basename "$frontend_exec")"

    local config_dst_dir
    config_dst_dir="/var/lib/$pkg_name/$(dirname "$config_dst_rel")"

    rm -rf "$pkg_root"
    mkdir -p \
        "$pkg_root/DEBIAN" \
        "$pkg_root/opt/$pkg_name/bin" \
        "$pkg_root/opt/$pkg_name/frontend" \
        "$pkg_root$config_dst_dir" \
        "$pkg_root/usr/local/bin" \
        "$pkg_root/usr/share/applications"

    install -m 755 "$daemon_bin_path" "$pkg_root/opt/$pkg_name/bin/$daemon_bin_name"
    cp -r "$bundle_dir/"* "$pkg_root/opt/$pkg_name/frontend/"

    if [[ -f "$repo_dir/$config_src_rel" ]]; then
        install -m 644 "$repo_dir/$config_src_rel" "$pkg_root/var/lib/$pkg_name/$config_dst_rel"
    fi

    cat <<EOF > "$pkg_root/DEBIAN/control"
Package: $deb_pkg_name
Version: $version
Section: utils
Priority: optional
Architecture: $arch
Maintainer: DataistOS <support@dataist.ir>
Description: $description
 Combined Go core daemon and Flutter Linux frontend built by Dataiso ecosystem build pipeline ($pkg_name).
EOF

    cat <<EOF > "$pkg_root/usr/local/bin/$daemon_bin_name"
#!/usr/bin/env bash
mkdir -p $config_dst_dir
cd /var/lib/$pkg_name || exit 1
exec /opt/$pkg_name/bin/$daemon_bin_name "\$@"
EOF
    chmod +x "$pkg_root/usr/local/bin/$daemon_bin_name"

    cat <<EOF > "$pkg_root/usr/local/bin/$bin_name"
#!/usr/bin/env bash
exec /opt/$pkg_name/frontend/$frontend_exec_name "\$@"
EOF
    chmod +x "$pkg_root/usr/local/bin/$bin_name"

    cat <<EOF > "$pkg_root/usr/share/applications/$bin_name.desktop"
[Desktop Entry]
Name=${pkg_name^}
Comment=$description
Exec=/usr/local/bin/$bin_name
Terminal=false
Type=Application
Categories=$categories
EOF

    dpkg-deb --build "$pkg_root" "$out_deb" >/dev/null
}