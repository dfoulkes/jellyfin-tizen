#!/usr/bin/env bash
# Inside the Tizen container: sign and package a copy of /src (already holding www/) into /out/Jellyfin.wgt.
# WIDGET_VERSION (x.y.z) replaces the 0.1.0 in config.xml so a new build is distinguishable on the TV.
set -euo pipefail

: "${WIDGET_VERSION:?WIDGET_VERSION is required}"
[[ "$WIDGET_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "bad WIDGET_VERSION: $WIDGET_VERSION" >&2; exit 1; }

# /src is mounted read-only (and owned by another uid): work on a copy.
cp -a /src /tmp/work
cd /tmp/work
sed -i -E "s|(<widget [^>]*version=\")[^\"]+|\1${WIDGET_VERSION}|" config.xml
xmllint --noout config.xml
grep -o 'widget [^>]*version="[^"]*"' config.xml | grep -o 'version="[^"]*"'

/build/make-profile.sh

tizen build-web -e ".*" -e gulpfile.babel.js -e README.md -e "node_modules/*" -e "package*.json" \
  -e yarn.lock -e build -e docs -e catalog-info.yaml
tizen package -t wgt -s ci -o /out -- .buildResult
ls -l /out
