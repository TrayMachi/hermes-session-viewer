#!/usr/bin/env bash
set -euo pipefail

WEBROOT="${WEBROOT:-/home/lightning-farron/projects/github/hermes-session-viewer}"
PLANS_DIR="$WEBROOT/plans"

mkdir -p "$PLANS_DIR"

# Usage: export-plan.sh <session_id> [source_markdown_file]
# If source file is not provided, looks for .hermes/plans/*.md in the workspace

SESSION_ID="${1:-}"
SOURCE="${2:-}"

if [ -z "$SESSION_ID" ]; then
    echo "Usage: $0 <session_id> [source_markdown_file]"
    exit 1
fi

TARGET="$PLANS_DIR/${SESSION_ID}.md"

if [ -n "$SOURCE" ] && [ -f "$SOURCE" ]; then
    cp "$SOURCE" "$TARGET"
    echo "Copied plan -> $TARGET"
else
    # Try to find the most recent plan file in .hermes/plans/
    LATEST_PLAN=$(find ~/.hermes/plans -maxdepth 1 -name "*.md" -type f -printf '%T@ %p\n' 2>/dev/null | sort -n | tail -1 | cut -d' ' -f2-)
    if [ -n "$LATEST_PLAN" ]; then
        cp "$LATEST_PLAN" "$TARGET"
        echo "Copied latest plan ($LATEST_PLAN) -> $TARGET"
    else
        echo "No plan file found. Write one first with write_file."
        exit 1
    fi
fi

echo "[$(date -Iseconds)] Plan published: https://YOUR_DOMAIN/plan.html?session=$SESSION_ID"
