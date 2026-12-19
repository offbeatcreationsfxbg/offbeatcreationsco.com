#!/usr/bin/env bash
# Cloudflare Pages production build: publish root storefront and preserve old v2 links.
set -euo pipefail
mkdir -p preview
cp *.html *.js *.css preview/
cp -r assets v2 preview/
test -s preview/index.html
test -s preview/workspace.html
test -s preview/gallery-admin.js
if grep -qiE 'http-equiv=["\x27]?refresh' preview/index.html; then
  echo "ERROR: Homepage contains a meta-refresh redirect" >&2
  exit 1
fi
echo "Root storefront is ready in preview/"
