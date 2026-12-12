```mermaid
%%{init: {
  "theme": "base",
  "flowchart": {
    "curve": "stepAfter",
    "padding": 14,
    "nodeSpacing": 20,
    "rankSpacing": 32
  },
  "themeVariables": {
    "fontFamily": "'Vazirmatn', 'Tahoma', 'Arial', sans-serif",
    "fontSize": "13px",
    "primaryColor": "#1e293b",
    "primaryTextColor": "#f8fafc",
    "primaryBorderColor": "#64748b",
    "lineColor": "#94a3b8",
    "clusterBkg": "#0f172a",
    "clusterBorder": "#334155",
    "edgeLabelBackground": "#0f172a"
  }
}}%%
flowchart TB
    ROOT["dataiso/"]

    subgraph COL_LEFT["Top & Packaging Layer"]
        direction TB
        subgraph TOP["Top-Level Files & Docs"]
            direction TB
            T_FILES["build.sh • profiledef.yaml • pacman.conf • packages.x86_64 • Dockerfile • CHANGELOG.md • README.md • VERSION"]
            T_DOCS["docs/architecture/ (01-context.md • 02-structure.md • 03-flows.md • 04-states.md)"]
        end

        subgraph ECO_BUILD["ecosystem-build/"]
            direction TB
            EB_CONF["build-all-deb.sh • targets.conf • bundles.conf"]
            EB_BLD["builders/ (flutter.sh • upupa-bundle.sh • humanager-bundle.sh)"]
            EB_ART["artifacts/ (build-report.txt • deb/*.deb)"]
        end

        TOP --> ECO_BUILD
    end

    subgraph COL_RIGHT["OS Image & Overlay Layer"]
        direction TB
        subgraph PKG_BOOT["Package Cache & Boot Files"]
            direction TB
            PC["pkg-cache/ (sync-offline-repo.sh • repo/ • tmp/)"]
            PH["pacman-hooks/ (50-dataist-system.hook • 60-dataist-theme.hook • 90-dataist-cleanup.hook)"]
            BF["boot-files/ (grub.cfg • syslinux.cfg) & efiboot/"]
        end

        subgraph AIROOT["airootfs/ (Live & Target Root Overlay)"]
            direction TB
            AR_ETC["etc/ (calamares/branding/dataist & modules/* • systemd/system/dataist-setup.service • sddm.conf.d • mkinitcpio.conf • fstab • locale.* • pacman.d)"]
            AR_USR["usr/local/bin/ (init.sh • setup.sh • bridge.sh) & usr/share/ (applications • themes • wayland-sessions • xsessions)"]
            AR_VAR["var/cache/dataist-repo/ & root/"]
        end

        PKG_BOOT --> AIROOT
    end

    ROOT --> COL_LEFT
    ROOT --> COL_RIGHT
```