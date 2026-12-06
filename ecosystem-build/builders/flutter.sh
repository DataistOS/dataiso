#!/usr/bin/env bash
# File: ecosystem-build/builders/flutter.sh
#
# Builds a Flutter Linux release bundle and packages it into an amd64 .deb
# archive for standard Flutter targets in DataistOS.

#######################################
# Build a Flutter Linux release bundle and package it as an amd64 .deb archive.
# Globals:
#   C_RED
#   C_RESET
#   OUT_DEB_DIR
#   WORK_BASE
# Arguments:
#   $1: Repository directory path.
#   $2: Package name.
#   $3: Package version.
#   $4: Executable binary name inside the release bundle.
#   $5: Desktop entry Categories value.
#   $6: Package description.
# Returns:
#   0 on success, 1 on missing tools, build failure, or missing artifacts.
#######################################
build_flutter_deb() {
    local repo_dir="$1"
    local pkg_name="$2"
    local version="$3"
    local bin_name="$4"
    local categories="$5"
    local description="$6"

    local arch="amd64"
    local deb_pkg_name="${pkg_name//_/-}"
    local bundle_dir="$repo_dir/build/linux/x64/release/bundle"
    local pkg_root="$WORK_BASE/pkg_${pkg_name}_${version}_${arch}"
    local out_deb="$OUT_DEB_DIR/${pkg_name}_${version}_${arch}.deb"

    if ! command -v flutter >/dev/null 2>&1; then
        echo "${C_RED}❌ [$pkg_name] 'flutter' command not found in PATH.${C_RESET}" >&2
        return 1
    fi

    if ! command -v dpkg-deb >/dev/null 2>&1; then
        echo "${C_RED}❌ [$pkg_name] 'dpkg-deb' command not found in PATH.${C_RESET}" >&2
        return 1
    fi

    (
        cd "$repo_dir" || exit 1
        run_flutter_pub_get
        flutter build linux --release
    ) || return 1

    if [[ ! -d "$bundle_dir" ]]; then
        echo "${C_RED}❌ [$pkg_name] Bundle directory not found: $bundle_dir${C_RESET}" >&2
        return 1
    fi

    if [[ ! -f "$bundle_dir/$bin_name" ]]; then
        echo "${C_RED}❌ [$pkg_name] Binary not found inside bundle: $bundle_dir/$bin_name${C_RESET}" >&2
        return 1
    fi

    rm -rf "$pkg_root"
    mkdir -p \
        "$pkg_root/DEBIAN" \
        "$pkg_root/opt/$pkg_name" \
        "$pkg_root/usr/local/bin" \
        "$pkg_root/usr/share/applications"

    cp -r "$bundle_dir/"* "$pkg_root/opt/$pkg_name/"

    cat <<EOF > "$pkg_root/DEBIAN/control"
Package: $deb_pkg_name
Version: $version
Section: utils
Priority: optional
Architecture: $arch
Maintainer: DataistOS <support@dataist.ir>
Description: $description
 Built by Dataiso ecosystem build pipeline ($pkg_name).
EOF

    cat <<EOF > "$pkg_root/usr/local/bin/$pkg_name"
#!/usr/bin/env bash
exec /opt/$pkg_name/$bin_name "\$@"
EOF
    chmod +x "$pkg_root/usr/local/bin/$pkg_name"

    cat <<EOF > "$pkg_root/usr/share/applications/$pkg_name.desktop"
[Desktop Entry]
Name=${pkg_name^}
Comment=$description
Exec=/usr/local/bin/$pkg_name
Terminal=false
Type=Application
Categories=$categories
EOF

    dpkg-deb --build "$pkg_root" "$out_deb" >/dev/null
}