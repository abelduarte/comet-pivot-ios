#!/usr/bin/env bash
set -euo pipefail

PROJECT_FILE="${1:-project.yml}"
CURRENT="$(grep -E 'CURRENT_PROJECT_VERSION: "[0-9]+"' "$PROJECT_FILE" | head -1 | sed -E 's/.*"([0-9]+)".*/\1/')"
NEXT="$((CURRENT + 1))"
perl -0pi -e "s/CURRENT_PROJECT_VERSION: \"$CURRENT\"/CURRENT_PROJECT_VERSION: \"$NEXT\"/" "$PROJECT_FILE"
printf '%s\n' "$NEXT"
