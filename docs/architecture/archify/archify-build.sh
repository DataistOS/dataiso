#!/usr/bin/env bash
# Validates and delivers Archify architecture JSON views as HTML files,
# generates an index.html page, and prints a summary report.
# Usage: archify-build.sh [repo_dir]

set -u

# Prints the build pipeline banner and configuration metadata.
# Arguments:
#   $1: Repository root path.
#   $2: Archify quality profile.
#   $3: Resolved path to archify.mjs.
print_banner() {
  printf '\n%s============================================================%s\n' "$C_BOLD$C_CYAN" "$C_RESET"
  printf '%s  Archify Architecture Build Pipeline%s\n' "$C_BOLD$C_CYAN" "$C_RESET"
  printf '%s============================================================%s\n' "$C_BOLD$C_CYAN" "$C_RESET"
  printf '  %sRepository :%s %s\n' "$C_DIM" "$C_RESET" "$1"
  printf '  %sQuality    :%s %s\n' "$C_DIM" "$C_RESET" "$2"
  printf '  %sCLI Entry  :%s %s\n' "$C_DIM" "$C_RESET" "$3"
  printf '%s------------------------------------------------------------%s\n\n' "$C_DIM" "$C_RESET"
}

# Prints the summary report of all processed views and build timing.
# Arguments:
#   $1: Output HTML directory path.
#   $2: Total number of views.
#   $3: Number of succeeded views.
#   $4: Number of failed views.
#   $5: Elapsed build duration in seconds.
#   $6: Generated index.html path or status.
print_summary() {
  printf '\n%s============================================================%s\n' "$C_BOLD$C_CYAN" "$C_RESET"
  printf '%s  Build Summary Report%s\n' "$C_BOLD$C_CYAN" "$C_RESET"
  printf '%s============================================================%s\n' "$C_BOLD$C_CYAN" "$C_RESET"
  if [[ "${#VIEW_NAMES[@]}" -gt 0 ]]; then
    local i
    for i in "${!VIEW_NAMES[@]}"; do
      if [[ "${VIEW_STATUSES[$i]}" == "OK" ]]; then
        printf '  %s[OK]%s   %-28s -> %s.html\n' "$C_GREEN$C_BOLD" "$C_RESET" "${VIEW_NAMES[$i]}" "${VIEW_NAMES[$i]}"
      else
        printf '  %s[FAIL]%s %-28s -> %s\n' "$C_RED$C_BOLD" "$C_RESET" "${VIEW_NAMES[$i]}" "${VIEW_STATUSES[$i]}"
      fi
    done
    printf '%s------------------------------------------------------------%s\n' "$C_DIM" "$C_RESET"
  fi
  printf '  %sTotal Views :%s %d\n' "$C_DIM" "$C_RESET" "$2"
  printf '  %sSucceeded   :%s %s%d%s\n' "$C_DIM" "$C_RESET" "$C_GREEN" "$3" "$C_RESET"
  printf '  %sFailed      :%s %s%d%s\n' "$C_DIM" "$C_RESET" "$( [[ "$4" -gt 0 ]] && printf '%s' "$C_RED" || printf '' )" "$4" "$C_RESET"
  printf '  %sIndex Page  :%s %s\n' "$C_DIM" "$C_RESET" "$6"
  printf '  %sOutput Dir  :%s %s\n' "$C_DIM" "$C_RESET" "$1"
  printf '  %sDuration    :%s %ss\n' "$C_DIM" "$C_RESET" "$5"
  printf '%s============================================================%s\n\n' "$C_BOLD$C_CYAN" "$C_RESET"
}

# Locates the Archify CLI entry script across environment, PATH, and directories.
# Arguments:
#   $1: Repository search root directory.
# Outputs:
#   Prints the resolved path to archify.mjs on stdout.
# Returns:
#   0 if found, 1 otherwise.
find_archify_cli() {
  local search_root="$1"
  # Check explicit ARCHIFY_CLI override first.
  if [[ -n "${ARCHIFY_CLI:-}" && -f "${ARCHIFY_CLI}" ]]; then
    (cd "$(dirname "${ARCHIFY_CLI}")" && printf '%s/%s\n' "$(pwd)" "$(basename "${ARCHIFY_CLI}")")
    return 0
  fi
  # Check if archify is exposed on PATH.
  if command -v archify >/dev/null 2>&1; then
    command -v archify
    return 0
  fi
  # Search upward from the target repository for archify.mjs.
  local dir="$search_root"
  while [[ -n "$dir" && "$dir" != "/" ]]; do
    [[ -f "$dir/archify/bin/archify.mjs" ]] && { printf '%s\n' "$dir/archify/bin/archify.mjs"; return 0; }
    [[ -f "$dir/bin/archify.mjs" ]] && { printf '%s\n' "$dir/bin/archify.mjs"; return 0; }
    dir="$(dirname "$dir")"
  done
  # Search under HOME as a fallback.
  if [[ -n "${HOME:-}" && -d "$HOME" ]]; then
    local found
    found="$(find "$HOME" -maxdepth 8 -path "*/archify/archify/bin/archify.mjs" 2>/dev/null | head -n 1 || true)"
    [[ -n "$found" ]] && { printf '%s\n' "$found"; return 0; }
  fi
  # Fall back to the default local tooling installation path.
  local default_cli="/home/hadi/5ec0ndbr42n/biological_system/nervous_system/central_nervous_system/brain/mind/learning/hard_skills/tools/Archify - Turn anything you want to understand, plan, or share into an interactive visual/archify/archify/bin/archify.mjs"
  [[ -f "$default_cli" ]] && { printf '%s\n' "$default_cli"; return 0; }
  return 1
}

# Initialize terminal color escape sequences when interactive and enabled.
if [[ -z "${NO_COLOR:-}" && -t 1 ]]; then
  C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'; C_DIM=$'\033[2m'; C_RED=$'\033[31m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_CYAN=$'\033[36m'
else
  C_RESET=""; C_BOLD=""; C_DIM=""; C_RED=""; C_GREEN=""; C_YELLOW=""; C_CYAN=""
fi

# Resolve repository, architecture paths, and validate required inputs.
START_TS="${SECONDS:-0}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_REPO_DIR="$(cd "$SCRIPT_DIR/../../.." && pwd)"
RAW_REPO_DIR="${1:-$DEFAULT_REPO_DIR}"
[[ -d "$RAW_REPO_DIR" ]] || { printf '%sError:%s Directory not found: %s\n' "$C_RED$C_BOLD" "$C_RESET" "$RAW_REPO_DIR" >&2; exit 1; }
REPO_DIR="$(cd "$RAW_REPO_DIR" && pwd)"

QUALITY="${ARCHIFY_QUALITY:-showcase}"
ARCH_BASE="$REPO_DIR/docs/architecture/archify"
JSON_DIR="$ARCH_BASE/json"
HTML_DIR="$ARCH_BASE/html"

ARCHIFY_CLI="$(find_archify_cli "$REPO_DIR")"
[[ -n "$ARCHIFY_CLI" && -f "$ARCHIFY_CLI" ]] || { printf '%sError:%s archify.mjs not found.\n' "$C_RED$C_BOLD" "$C_RESET" >&2; exit 1; }
[[ -d "$JSON_DIR" ]] || { printf '%sError:%s JSON dir not found: %s\n' "$C_RED$C_BOLD" "$C_RESET" "$JSON_DIR" >&2; exit 1; }

mkdir -p "$HTML_DIR"
print_banner "$REPO_DIR" "$QUALITY" "$ARCHIFY_CLI"

VIEW_NAMES=(); VIEW_STATUSES=()
TOTAL_VIEWS=0; SUCCEEDED_VIEWS=0; FAILED_VIEWS=0; PIPELINE_EXIT_CODE=0

# Iterate over architecture JSON specs and validate/deliver each view.
for src in "$JSON_DIR"/*.architecture.json; do
  [[ -e "$src" ]] || continue
  base="$(basename "$src" .architecture.json)"
  out="$HTML_DIR/${base}.html"
  TOTAL_VIEWS=$((TOTAL_VIEWS + 1))
  VIEW_NAMES+=("$base")

  # Delegate 05-tree to the custom Atlas 3D generator script.
  if [[ "$base" == "05-tree" && -f "$ARCH_BASE/build-05-tree.py" ]]; then
    printf '%s[%d]%s %sRendering Atlas 3D%s %s -> %s\n' "$C_CYAN" "$TOTAL_VIEWS" "$C_RESET" "$C_BOLD" "$C_RESET" "$base" "$out"
    if ! python3 "$ARCH_BASE/build-05-tree.py"; then
      printf '%s  -> Atlas 3D render failed for %s%s\n' "$C_RED" "$base" "$C_RESET" >&2
      VIEW_STATUSES+=("deliver failed"); FAILED_VIEWS=$((FAILED_VIEWS + 1)); PIPELINE_EXIT_CODE=1; continue
    fi
    VIEW_STATUSES+=("OK")
    SUCCEEDED_VIEWS=$((SUCCEEDED_VIEWS + 1))
    continue
  fi

  printf '%s[%d]%s %sValidating%s %s...\n' "$C_CYAN" "$TOTAL_VIEWS" "$C_RESET" "$C_BOLD" "$C_RESET" "$base"
  if ! node "$ARCHIFY_CLI" validate architecture "$src" --quality "$QUALITY" --json; then
    printf '%s  -> Validation failed for %s%s\n' "$C_RED" "$base" "$C_RESET" >&2
    VIEW_STATUSES+=("validate failed"); FAILED_VIEWS=$((FAILED_VIEWS + 1)); PIPELINE_EXIT_CODE=1; continue
  fi

  printf '%s[%d]%s %sDelivering%s %s -> %s\n' "$C_CYAN" "$TOTAL_VIEWS" "$C_RESET" "$C_BOLD" "$C_RESET" "$base" "$out"
  if ! node "$ARCHIFY_CLI" deliver architecture "$src" "$out" --quality "$QUALITY" --json; then
    printf '%s  -> Delivery failed for %s%s\n' "$C_RED" "$base" "$C_RESET" >&2
    VIEW_STATUSES+=("deliver failed"); FAILED_VIEWS=$((FAILED_VIEWS + 1)); PIPELINE_EXIT_CODE=1; continue
  fi

  VIEW_STATUSES+=("OK")
  SUCCEEDED_VIEWS=$((SUCCEEDED_VIEWS + 1))
done

# Generate index.html from generated views and JSON metadata.
INDEX_STATUS="skipped"
if python3 - "$JSON_DIR" "$HTML_DIR" <<'PY'
import glob, html, json, os, sys

SUFFIX = ".architecture.json"
TEMPLATE = '''<!doctype html><html lang="en"><head><meta charset="utf-8"/><meta name="viewport" content="width=device-width, initial-scale=1"/><title>Architecture Views Index</title><style>
:root{color-scheme:dark;--bg:#0b0f17;--panel:#121826;--border:#243047;--text:#e6edf7;--muted:#93a4be;--accent:#38bdf8}
*{box-sizing:border-box}body{margin:0;padding:32px 20px;font-family:ui-sans-serif,system-ui,sans-serif;background:var(--bg);color:var(--text)}
.wrap{max-width:960px;margin:0 auto}h1{margin:0 0 8px;font-size:24px}p.lead{margin:0 0 24px;color:var(--muted);font-size:14px}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(270px,1fr));gap:14px}
.card{display:block;text-decoration:none;color:inherit;background:var(--panel);border:1px solid var(--border);border-radius:12px;padding:16px;transition:border-color .15s,transform .15s}
.card:hover{border-color:var(--accent);transform:translateY(-2px)}
.slug{font-size:12px;color:var(--accent);margin-bottom:6px;font-family:ui-monospace,monospace}
.title{font-size:16px;font-weight:600;margin-bottom:6px}.sub{font-size:13px;color:var(--muted);line-height:1.45}
</style></head><body><div class="wrap"><h1>Architecture Views</h1><p class="lead">Generated Archify HTML views (__VIEW_COUNT__ views)</p><div class="grid">__CARDS__</div></div></body></html>'''

def build_index(json_dir, html_dir):
  """Generates an index.html page linking all rendered architecture HTML views.

  Args:
    json_dir: Directory path containing source ``*.architecture.json`` files.
    html_dir: Directory path where rendered HTML views and ``index.html`` reside.
  """
  entries = []
  for path in sorted(glob.glob(os.path.join(json_dir, "*" + SUFFIX))):
    base = os.path.basename(path)[:-len(SUFFIX)]
    html_file = base + ".html"
    if not os.path.exists(os.path.join(html_dir, html_file)):
      continue
    with open(path, encoding="utf-8") as f:
      meta = (json.load(f).get("meta") or {})
    entries.append((base, html_file, str(meta.get("title") or base), str(meta.get("subtitle") or "")))
  cards = [
      '<a class="card" href="%s" target="_blank" rel="noopener"><div class="slug">%s · %s</div><div class="title">%s</div><div class="sub">%s</div></a>'
      % (html.escape(hf), html.escape(b), html.escape(hf), html.escape(t), html.escape(s))
      for b, hf, t, s in entries
  ]
  out_html = TEMPLATE.replace("__VIEW_COUNT__", str(len(entries))).replace("__CARDS__", "".join(cards))
  os.makedirs(html_dir, exist_ok=True)
  idx = os.path.join(html_dir, "index.html")
  with open(idx, "w", encoding="utf-8") as f:
    f.write(out_html)
  print("%s (%d views)" % (idx, len(entries)))

if __name__ == "__main__":
  build_index(sys.argv[1], sys.argv[2])
PY
then
  INDEX_STATUS="$HTML_DIR/index.html"
else
  INDEX_STATUS="failed"; PIPELINE_EXIT_CODE=1
fi

# Finalize timing, print report, and exit with pipeline status.
ELAPSED_SEC=$((${SECONDS:-0} - START_TS))
print_summary "$HTML_DIR" "$TOTAL_VIEWS" "$SUCCEEDED_VIEWS" "$FAILED_VIEWS" "$ELAPSED_SEC" "$INDEX_STATUS"
exit "$PIPELINE_EXIT_CODE"