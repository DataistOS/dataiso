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
    subgraph T_ST["Target Evaluation States (build-all-deb.sh)"]
        direction TB
        T0["Repo Discovered"] -->|"Missing / Empty VERSION"| T_SKIP1["NO_VERSION / EMPTY_VERSION"]
        T0 -->|"Not in targets.conf"| T_SKIP2["UNCONFIGURED"]
        T0 -->|"enabled != true"| T_SKIP3["DISABLED"]
        T0 -->|"Valid & Enabled"| T_RUN["Builder Executed"]
        T_RUN -->|"rc=0"| T_OK["BUILT (.deb ready)"]
        T_RUN -->|"rc!=0"| T_FAIL["FAILED"]
    end

    subgraph A_ST["Build & ISO Artifact Lifecycle"]
        direction TB
        A0["Prev work/ & out/"] -->|"rm -rf & mkdir"| A1["Clean Workspace"]
        A1 -->|"mkarchiso"| A2["ISO Built in out/"]
        A2 -->|"Calamares / Installer"| A3["Target System Installed"]
    end

    subgraph R_ST["Runtime Init Lifecycle (init.sh)"]
        direction TB
        R0["Boot / Service Trigger"] -->|"init.sh main()"| R1["Env Check & Log Init"]
        R1 -->|"start_services()"| R2["Dormuz Services Active"]
        R2 -->|"Logged"| R3["/var/log/dataist-init.log"]
    end

    T_ST --> A_ST --> R_ST
```