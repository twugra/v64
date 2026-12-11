#!/bin/sh
# Pull the latest site build from GitHub and swap it in atomically.
# Run on the web CT:  sh update-v64.sh
set -eu

REPO="twugra/v64"
BASE="https://github.com/$REPO/releases/download/pages-latest"
ROOT="/var/www/v64"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

curl -fsSL -o "$TMP/v64-pages.tar.gz" "$BASE/v64-pages.tar.gz"
curl -fsSL -o "$TMP/v64-pages.tar.gz.sha256" "$BASE/v64-pages.tar.gz.sha256"
( cd "$TMP" && sha256sum -c v64-pages.tar.gz.sha256 )

mkdir -p "$TMP/site"
tar xzf "$TMP/v64-pages.tar.gz" -C "$TMP/site"
[ -f "$TMP/site/index.html" ] || { echo "no index.html in tarball" >&2; exit 1; }

mkdir -p "$ROOT"
REL="$ROOT/releases/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$REL"
cp -a "$TMP/site/." "$REL/"
ln -sfn "$REL" "$ROOT/current.new"
mv -Tf "$ROOT/current.new" "$ROOT/current"

# keep the last 3 releases
ls -1dt "$ROOT"/releases/* | tail -n +4 | xargs -r rm -rf
echo "deployed $REL"
