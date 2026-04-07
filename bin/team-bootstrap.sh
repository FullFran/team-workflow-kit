#!/usr/bin/env bash
#
# team-bootstrap.sh — provision a GitHub repo with the team's issue/PR
# templates, labels, and conventions file in one shot. Idempotent.
#
# Usage:
#   team-bootstrap.sh [OPTIONS] [<target-repo-path>]
#
# Options:
#   --no-labels   Skip creating GitHub labels via gh
#   --force       Overwrite existing files (default: skip)
#   -h, --help    Show this help
#
# Templates location is auto-detected. To override, set:
#   TEAM_WORKFLOW_TEMPLATES_DIR=/path/to/templates

set -euo pipefail

# ---- arg parsing -------------------------------------------------------------
NO_LABELS=0
FORCE=0
TARGET=""

usage() {
    sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
    exit "${1:-0}"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-labels) NO_LABELS=1; shift ;;
        --force)     FORCE=1; shift ;;
        -h|--help)   usage 0 ;;
        --*)         echo "unknown option: $1" >&2; usage 1 ;;
        *)           TARGET="$1"; shift ;;
    esac
done

TARGET="${TARGET:-$PWD}"
TARGET="$(cd "$TARGET" && pwd)"

if [[ ! -d "$TARGET/.git" ]]; then
    echo "error: $TARGET is not a git repository" >&2
    exit 1
fi

# ---- locate templates --------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

candidates=(
    "${TEAM_WORKFLOW_TEMPLATES_DIR:-}"
    "$SCRIPT_DIR/../opencode/skills/_shared/templates"   # dotfiles layout
    "$SCRIPT_DIR/../templates"                            # standalone repo layout
    "$SCRIPT_DIR/templates"                               # alt layout
)

TEMPLATES_DIR=""
for c in "${candidates[@]}"; do
    [[ -z "$c" ]] && continue
    if [[ -d "$c" && -f "$c/pull-request.md" ]]; then
        TEMPLATES_DIR="$(cd "$c" && pwd)"
        break
    fi
done

if [[ -z "$TEMPLATES_DIR" ]]; then
    echo "error: cannot locate templates directory. Set TEAM_WORKFLOW_TEMPLATES_DIR." >&2
    exit 1
fi

echo "→ target:    $TARGET"
echo "→ templates: $TEMPLATES_DIR"
echo

# ---- helpers -----------------------------------------------------------------
copy_if_absent() {
    local src="$1"
    local dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" && $FORCE -eq 0 ]]; then
        echo "  skip   $dst (exists, use --force to overwrite)"
        return 0
    fi
    cp "$src" "$dst"
    echo "  write  $dst"
}

# ---- 1. issue templates ------------------------------------------------------
echo "1. issue templates"
for f in bug feature enhancement docs tech-debt; do
    copy_if_absent "$TEMPLATES_DIR/issue/${f}.yml" "$TARGET/.github/ISSUE_TEMPLATE/${f}.yml"
done

# Disable blank issues so contributors must pick a template
config_file="$TARGET/.github/ISSUE_TEMPLATE/config.yml"
if [[ ! -e "$config_file" || $FORCE -eq 1 ]]; then
    cat > "$config_file" <<'EOF'
blank_issues_enabled: false
EOF
    echo "  write  $config_file"
else
    echo "  skip   $config_file (exists)"
fi

# ---- 2. PR template ----------------------------------------------------------
echo "2. PR template"
copy_if_absent "$TEMPLATES_DIR/pull-request.md" "$TARGET/.github/PULL_REQUEST_TEMPLATE.md"

# ---- 3. labels.yml -----------------------------------------------------------
echo "3. labels"
copy_if_absent "$TEMPLATES_DIR/labels.yml" "$TARGET/.github/labels.yml"

# ---- 4. team-conventions.md --------------------------------------------------
echo "4. team conventions"
copy_if_absent "$TEMPLATES_DIR/team-conventions.md" "$TARGET/.agents/team-conventions.md"

# ---- 5. apply labels via gh --------------------------------------------------
echo
if [[ $NO_LABELS -eq 1 ]]; then
    echo "5. labels in GitHub: SKIPPED (--no-labels)"
else
    echo "5. creating labels in GitHub via gh"
    if ! command -v gh >/dev/null 2>&1; then
        echo "  warn   gh not installed, skipping label creation" >&2
    elif ! gh auth status >/dev/null 2>&1; then
        echo "  warn   gh not authenticated, skipping label creation" >&2
    else
        # Determine the repo from the target path
        repo="$(cd "$TARGET" && gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || true)"
        if [[ -z "$repo" ]]; then
            echo "  warn   cannot determine GitHub repo for $TARGET, skipping" >&2
        else
            echo "  → repo: $repo"
            # Parse labels.yml minimally (name, description, color triplets)
            python3 - "$TEMPLATES_DIR/labels.yml" "$repo" <<'PY'
import subprocess, sys, re
labels_file, repo = sys.argv[1], sys.argv[2]
with open(labels_file) as fh:
    lines = fh.readlines()

labels = []
current = {}
for line in lines:
    s = line.rstrip()
    m = re.match(r"^- name:\s*\"?(.+?)\"?\s*$", s)
    if m:
        if current:
            labels.append(current)
        current = {"name": m.group(1)}
        continue
    m = re.match(r"^\s+description:\s*\"?(.*?)\"?\s*$", s)
    if m and current:
        current["description"] = m.group(1)
        continue
    m = re.match(r"^\s+color:\s*\"?([0-9a-fA-F]{6})\"?\s*$", s)
    if m and current:
        current["color"] = m.group(1)
if current:
    labels.append(current)

for lbl in labels:
    name = lbl["name"]
    desc = lbl.get("description", "")
    color = lbl.get("color", "ededed")
    cmd = ["gh", "label", "create", name, "--repo", repo,
           "--description", desc, "--color", color, "--force"]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode == 0:
        print(f"  ok     {name}")
    else:
        print(f"  fail   {name}: {res.stderr.strip()}", file=sys.stderr)
PY
        fi
    fi
fi

echo
echo "✓ done. Review the generated files and commit them when ready."
echo
echo "Next steps in $TARGET:"
echo "  1. git add .github .agents"
echo "  2. git commit -m 'chore: bootstrap team workflow templates'"
echo "  3. git push"
