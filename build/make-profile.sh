#!/usr/bin/env bash
# Create the Tizen security profile "ci" used to sign the widget.
#   TIZEN_AUTHOR_P12_B64 + TIZEN_AUTHOR_P12_PASSWORD  -> import a stored author certificate
#   neither set                                      -> generate a throwaway author certificate
# Never prints secret values.
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [[ -n "${TIZEN_AUTHOR_P12_B64:-}" ]]; then
  : "${TIZEN_AUTHOR_P12_PASSWORD:?TIZEN_AUTHOR_P12_PASSWORD is required with TIZEN_AUTHOR_P12_B64}"
  p12="$work/author.p12"
  printf '%s' "$TIZEN_AUTHOR_P12_B64" | base64 -d >"$p12"
  pass=$TIZEN_AUTHOR_P12_PASSWORD
  echo "profile: importing stored author certificate"
else
  pass=$(head -c 24 /dev/urandom | base64 | tr -d '/+=')
  echo "::add-mask::$pass" 2>/dev/null || true
  tizen certificate -a ci -p "$pass" -c GB -n "jellyfin-tizen ci" -f author -- "$work" >/dev/null
  p12="$work/author.p12"
  echo "profile: generated a throwaway author certificate"
fi

tizen security-profiles add -n ci -a "$p12" -p "$pass" >/dev/null
tizen security-profiles list
