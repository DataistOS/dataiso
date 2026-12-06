#!/usr/bin/env bash
# File: ecosystem-build/builders/upupa-bundle.sh
#
# Builds the Go backend and Flutter Linux desktop frontend for UpUpa into a
# single amd64 .deb archive using path mappings from BUNDLE_CFG.

#######################################
# Build Go backend and Flutter Linux frontend into a single amd64 .deb archive.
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
build_upupa_combined_deb() {
    local repo_dir="$1"
    local pkg_name="$2"
    local version="$3"
    local bin_name="$4"
    local categories="$5"
    local description="$6"

    local arch="amd64"
    local deb_pkg_name="${pkg_name//_/-}"
    local backend_rel="${BUNDLE_CFG[UPUPA_BACKEND_DIR]:-upupa_backend}"
    local backend_pkg="${BUNDLE_CFG[UPUPA_BACKEND_PKG]:-./cmd}"
    local backend_bin_name="${BUNDLE_CFG[UPUPA_BACKEND_BIN]:-${pkg_name}-backend}"
    local frontend_rel="${BUNDLE_CFG[UPUPA_FRONTEND_DIR]:-upupa_frontend}"
    local frontend_bin_default="${BUNDLE_CFG[UPUPA_FRONTEND_BIN]:-upupa_frontend}"
    local data_subdir="${BUNDLE_CFG[UPUPA_DATA_SUBDIR]:-storage}"

    local backend_dir="$repo_dir/$backend_rel"
    local frontend_dir="$repo_dir/$frontend_rel"
    local bundle_dir="$frontend_dir/build/linux/x64/release/bundle"
    local backend_bin_path="$WORK_BASE/${pkg_name}_backend_bin"
    local pkg_root="$WORK_BASE/pkg_${pkg_name}_${version}_${arch}"
    local out_deb="$OUT_DEB_DIR/${pkg_name}_${version}_${arch}.deb"

    for cmd_req in go flutter dpkg-deb; do
        if ! command -v "$cmd_req" >/dev/null 2>&1; then
            echo "${C_RED}❌ [$pkg_name] '$cmd_req' command not found in PATH.${C_RESET}" >&2
            return 1
        fi
    done

    if [[ ! -d "$backend_dir" ]]; then
        echo "${C_RED}❌ [$pkg_name] Backend directory not found: $backend_dir${C_RESET}" >&2
        return 1
    fi

    if [[ ! -d "$frontend_dir" ]]; then
        echo "${C_RED}❌ [$pkg_name] Frontend directory not found: $frontend_dir${C_RESET}" >&2
        return 1
    fi

    rm -f "$backend_bin_path"

    (
        cd "$backend_dir" || exit 1
        CGO_ENABLED=1 go build -o "$backend_bin_path" "$backend_pkg"
    ) || return 1

    if [[ ! -f "$backend_bin_path" ]]; then
        echo "${C_RED}❌ [$pkg_name] Backend binary was not created: $backend_bin_path${C_RESET}" >&2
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

    rm -rf "$pkg_root"
    mkdir -p \
        "$pkg_root/DEBIAN" \
        "$pkg_root/opt/$pkg_name/bin" \
        "$pkg_root/opt/$pkg_name/frontend" \
        "$pkg_root/var/lib/$pkg_name/$data_subdir" \
        "$pkg_root/usr/local/bin" \
        "$pkg_root/usr/share/applications"

    install -m 755 "$backend_bin_path" "$pkg_root/opt/$pkg_name/bin/$backend_bin_name"
    cp -r "$bundle_dir/"* "$pkg_root/opt/$pkg_name/frontend/"

    cat <<EOF > "$pkg_root/DEBIAN/control"
Package: $deb_pkg_name
Version: $version
Section: utils
Priority: optional
Architecture: $arch
Maintainer: DataistOS <support@dataist.ir>
Description: $description
 Combined Go backend and Flutter Linux frontend built by Dataiso ecosystem build pipeline ($pkg_name).
EOF

    cat <<EOF > "$pkg_root/usr/local/bin/$backend_bin_name"
#!/usr/bin/env bash
mkdir -p /var/lib/$pkg_name/$data_subdir
cd /var/lib/$pkg_name || exit 1
exec /opt/$pkg_name/bin/$backend_bin_name "\$@"
EOF
    chmod +x "$pkg_root/usr/local/bin/$backend_bin_name"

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