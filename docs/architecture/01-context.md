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
    subgraph SIBS["Sibling Ecosystem Repos (REPOS_ROOT)"]
        direction TB
        R_CORE["Core Bundles: upupa • humanager"]
        R_APPS["Flutter & Dart Apps: daftarche • datapack • datapackverse • dpic • estahban_city • my_estahban_city • residname • vazh • karan • argenix"]
        R_DESIGN["Asha Design System & Archiso Base"]
    end

    subgraph DATAISO["dataiso (Dataist Infrastructure Factory)"]
        direction TB
        B_ORCH["build.sh (Root Orchestrator, requires root)"]
        E_DEB["ecosystem-build/ (targets.conf • bundles.conf • builders/*.sh • build-all-deb.sh)"]
        P_CACHE["pkg-cache/ (sync-offline-repo.sh • repo/ • tmp/)"]
        OS_CFG["Archiso & OS Layer (profiledef.yaml • airootfs/ • boot-files/ • efiboot/ • pacman.conf • pacman-hooks/)"]
        DOCS_DIR["docs/architecture/ (01..04.md)"]
    end

    subgraph OUT["Build Outputs & Runtime"]
        direction TB
        DEB_OUT["ecosystem-build/artifacts/deb/*.deb + build-report.txt"]
        ISO_OUT["work/ & out/ (Dataist OS ISO)"]
        LIVE_OS["Installed Dataist OS (Calamares • dataist-setup.service • init.sh / Dormuz)"]
    end

    R_CORE --> E_DEB
    R_APPS --> E_DEB
    R_DESIGN -.-> OS_CFG

    B_ORCH -->|"BUILD_DEB_ECOSYSTEM=1 (as SUDO_USER)"| E_DEB
    B_ORCH -->|"SYNC_OFFLINE_REPO=1"| P_CACHE
    B_ORCH -->|"mkarchiso"| OS_CFG

    E_DEB --> DEB_OUT
    DEB_OUT -.-> P_CACHE
    P_CACHE --> OS_CFG
    OS_CFG --> ISO_OUT
    ISO_OUT --> LIVE_OS
    DOCS_DIR -.-> DATAISO
```