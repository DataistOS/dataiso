# Changelog

## [0.5.2] - 2026-12-14

### Added
- **Archify Architecture Build Pipeline (`docs/architecture/archify/archify-build.sh`)**: Automated validation (`validate architecture --quality showcase --json`) and HTML delivery (`deliver architecture --quality showcase --json`) for architecture views (`01-context`, `02-structure`, `03-flows`, `04-states`, and `dataiso`), plus `index.html` generation and a formatted build summary report.
- **Interactive Atlas 3D Tree View (`docs/architecture/archify/build-05-tree.py`)**: Added a standalone Python generator producing an interactive HTML/Canvas 3D point-cloud tree visualization (`05-tree.html`) for DataistOS (`196 tools · 17 categories`), featuring dependency layers (`Layer 0 · foundations` through `Layer 3`), branch connections toward the trunk (`Foundation`), interactive rotation/zoom/selection, findings inspection, coupling metrics (`fan-in / fan-out`), and grouped tool selection chips.

### Changed
- **Documentation & Build Automation**: Documented `archify-build.sh` and `build-05-tree.py` with Google-style comments/docstrings, refined 3D tree layout spacing, and bumped `VERSION` to `0.5.2`.

### Removed
- **Legacy Markdown & Mermaid Architecture Artifacts**: Removed superseded `docs/architecture/01-context.md`, `docs/architecture/02-structure.md`, `docs/architecture/03-flows.md`, `docs/architecture/04-states.md`, and the `docs/architecture/mermaid/` directory in favor of the Archify and Atlas 3D pipeline.

## [0.5.1] - 2026-12-07

### Added
- Added `datapackverse` (`v0.5.0`), `dpic` (`v0.7.0`), and `residname` (`v0.2.0`) Flutter targets to `ecosystem-build/targets.conf`.

### Changed
- Bumped `VERSION` to `0.5.1`.

## [0.5.0] - 2026-12-06

### Added
- Modularized `.deb` build logic under `ecosystem-build/builders/` with `flutter.sh`, `upupa-bundle.sh`, and `humanager-bundle.sh`.
- Added `ecosystem-build/bundles.conf` to externalize multi-component directory, binary, and config path mappings (`anatomy_tree.json`, Go daemon/backend targets, and Flutter Linux frontends).
- Added `humanager` (`humanager-bundle`) target configuration in `ecosystem-build/targets.conf` and packaged `humanager-daemon` alongside `anatomy_tree.json` and the Flutter Linux bundle.

### Changed
- Refactored `ecosystem-build/build-all-deb.sh` to dynamically load `builders/*.sh` and parse `bundles.conf` instead of embedding monolithic build routines.
- Fixed Debian package hyphen normalization (`${pkg_name//_/-}`) in Flutter and bundle packaging logic.
- Updated `VERSION` to `0.5.0`.

## [0.4.1] - 2026-12-05

### Added
- Added `upupa-bundle` target support in `ecosystem-build/build-all-deb.sh` to build the Go backend (`upupa_backend`) and Flutter Linux release bundle (`upupa_frontend`) together into a single `upupa_<version>_amd64.deb` package, including `/usr/local/bin/upupa-backend`, `/usr/local/bin/upupa`, `/usr/share/applications/upupa.desktop`, and `/var/lib/upupa` runtime directory setup.
- Registered the `upupa` target in `ecosystem-build/targets.conf`.

### Changed
- Bumped `VERSION` to `0.4.1`.

## [0.3.0] - 2026-12-03

### Added
- Add `pkg-cache/sync-offline-repo.sh` to automate downloading Arch packages, building a local `pacman` database with `repo-add`, and injecting it into `airootfs/var/cache/dataist-repo/`.
- Add `airootfs/var/cache/dataist-repo/.gitkeep` to preserve the target offline repository mount point in version control while ignoring cached package artifacts in `.gitignore`.

### Changed
- Configure `[dataist-local]` repository in `pacman.conf` with priority over upstream mirrors (`file:///var/cache/dataist-repo`).
- Integrate conditional offline repository synchronization (`SYNC_OFFLINE_REPO`) into `build.sh`.
- Update `airootfs/usr/local/bin/setup.sh` to verify local offline repository availability and ensure proper `/home/dataist` directory ownership.
- Standardize `airootfs/usr/local/bin/init.sh`, `profiledef.yaml`, and `pacman.conf` with Google-style documentation, fix YAML indentation in `file_permissions`, and update `dataist-setup.service` to depend on `local-fs.target` for offline-first boot execution.
- Bump project version to `0.3.0`.

## [0.2.1] - 2026-11-26

### Added
- Enabled `datapack` (`v0.6.1`, Flutter Linux target) in `ecosystem-build/targets.conf` for automated `.deb` packaging alongside `daftarche` (`v0.4.2`).
- Added `ONLY_TARGETS` filtering support and preserved user Flutter/Pub environment paths (`HOME`, `PUB_CACHE`, and tool `PATH` entries) when invoked via `sudo`/`su`.

### Changed
- Updated `run_flutter_pub_get` in `ecosystem-build/build-all-deb.sh` to run `flutter pub get` through `proxychains` (`proxychains4` when available) to avoid network-level `403` errors and filter noisy `proxychains3` `ld.so` preload warnings.
- Enhanced terminal output formatting and added Google-style shell documentation comments across `build.sh` and `ecosystem-build/build-all-deb.sh`.
- Bumped project version in `VERSION` to `0.2.1`.

## [0.2.0] - 2026-11-25

### Added
- Added `ecosystem-build/build-all-deb.sh` to discover sibling ecosystem repositories, validate `VERSION` files, build Flutter Linux release bundles, and package `.deb` files into `ecosystem-build/artifacts/deb/` with a summary report (`build-report.txt`).
- Added `ecosystem-build/targets.conf` as a centralized configuration file for ecosystem build targets, starting with `daftarche`.

### Changed
- Updated `build.sh` to run the transitional ecosystem `.deb` build step before ISO generation and check for `mkarchiso` availability on the host system.
- Updated `.gitignore` to ignore Archiso build directories (`work/`, `out/`), ecosystem build artifacts (`ecosystem-build/artifacts/`), and generated `*.deb` packages.
- Bumped `VERSION` from `0.1.0` to `0.2.0`.

## [0.1.0] - 2026-07-19

### Added
- **Project Structure**: Established the core directory layout for the Dataist distribution using Archiso standards.
- **Base System Configuration**: Defined `profiledef.yaml`, `pacman.conf`, and essential bootloader configurations (`GRUB` & `Syslinux`).
- **Graphical Stack**: Integrated `Wayland`, `Hyprland` compositor, and `SDDM` display manager for a modern desktop environment.
- **Automation Scripts**: Developed essential lifecycle scripts:
    - `setup.sh`: Manages initial system configuration and service enabling.
    - `bridge.sh`: Handles ecosystem connectivity and bridge logic.
    - `init.sh`: Manages startup sequences for specialized services.
- **Package Management**: Configured `packages.x86_64` and implemented `pacman-hooks` (`50-system`, `60-theme`, `90-cleanup`) to ensure system integrity.
- **Containerization**: Added `Dockerfile` for isolated, reproducible builds.
- **Documentation**: Implemented structured file headers and generated project documentation via automated scripts.

### Fixed
- **Bootloader**: Refined `grub.cfg` and `syslinux.cfg` for reliable ISO booting.
- **Permissions**: Fixed file execution permissions via `profiledef.yaml` to ensure automation scripts run correctly on the live system.
- **Session Management**: Properly organized `hyprland.desktop` into `wayland-sessions` for seamless integration with SDDM.

### Improved
- **Cleanup**: Added a comprehensive `.gitignore` to prevent tracking of build artifacts (`work/`, `out/`, etc.).
- **Infrastructure**: Optimized `setup.sh` to handle graphical display initialization automatically.