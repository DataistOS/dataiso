```mermaid
%%{init: {
  "theme": "base",
  "flowchart": {
    "curve": "stepAfter",
    "padding": 14,
    "nodeSpacing": 20,
    "rankSpacing": 34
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
    subgraph F1["1. Ecosystem .deb Build Flow (build-all-deb.sh)"]
        direction TB
        F1_A["Read targets.conf, bundles.conf & builders/*.sh"] --> F1_B["Scan REPOS_ROOT & validate VERSION"]
        F1_B --> F1_C["Run builder (flutter / upupa-bundle / humanager-bundle)"]
        F1_C --> F1_D["Write .deb to artifacts/deb/ & status to build-report.txt"]
    end

    subgraph F2["2. Offline Repo & ISO Build Flow (build.sh)"]
        direction TB
        F2_A["Check root (EUID=0) & run build-all-deb.sh as SUDO_USER"] --> F2_B["Run pkg-cache/sync-offline-repo.sh"]
        F2_B --> F2_C["Check mkarchiso (skip gracefully if absent)"]
        F2_C --> F2_D["Clean & create work/ and out/, run mkarchiso -v"]
    end

    subgraph F3["3. OS Boot, Install & Runtime Init Flow"]
        direction TB
        F3_A["Boot via boot-files (grub/syslinux) & efiboot"] --> F3_B["Apply airootfs overlay, pacman-hooks & dataist-setup.service"]
        F3_B --> F3_C["Run /usr/local/bin/init.sh & setup.sh / bridge.sh"]
        F3_C --> F3_D["Start Dormuz services & log to /var/log/dataist-init.log"]
    end

    F1 --> F2 --> F3
```