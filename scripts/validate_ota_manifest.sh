#!/usr/bin/env bash
set -euo pipefail

MANIFEST="${1:?manifest plist path required}"
EXPECTED="${2:?expected bundle-version required}"

if ! /usr/libexec/PlistBuddy -c "Print :items:0:assets:0:kind" "$MANIFEST" >/dev/null; then
  echo "manifest missing install asset"
  exit 1
fi

ACTUAL="$(/usr/libexec/PlistBuddy -c "Print :items:0:metadata:bundle-version" "$MANIFEST")"
if [[ "$ACTUAL" != "$EXPECTED" ]]; then
  echo "bundle-version mismatch: expected $EXPECTED got $ACTUAL"
  exit 1
fi

echo "manifest bundle-version verified: $ACTUAL"
