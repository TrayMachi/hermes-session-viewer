#!/usr/bin/env bash
set -euo pipefail

WEBROOT="${WEBROOT:-/home/lightning-farron/projects/github/hermes-session-viewer}"
SESSIONS_FILE="$WEBROOT/sessions.jsonl"

cd "$WEBROOT"

# Export all recent sessions (last 50) into the webroot
# The --source filter is optional; remove it to get everything
hermes sessions export "$SESSIONS_FILE" 2>/dev/null || true

# Optionally compress for faster transfer over slow links
# gzip -kf "$SESSIONS_FILE"

echo "[$(date -Iseconds)] Exported sessions -> $SESSIONS_FILE"
