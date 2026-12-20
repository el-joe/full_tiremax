#!/usr/bin/env bash
# Lighthouse (same engine as PageSpeed Insights) on the key pages, mobile + desktop.
# usage: tools/lighthouse.sh [base-url]   (default http://localhost:3100 = `next start -p 3100` of a production build)
# Prints one line per page/device: performance accessibility best-practices seo. Reports land in /tmp/tm-lh.
set -euo pipefail
BASE="${1:-http://localhost:3100}"
OUT="${LH_OUT:-/tmp/tm-lh}"; mkdir -p "$OUT"
PAGES="${LH_PAGES:-/ar /ar/store /ar/store/1 /ar/checkout /ar/services /ar/articles /ar/contact /en}"
for p in $PAGES; do
  for d in mobile desktop; do
    f="$OUT/$(echo "$p" | tr '/' '_')-$d.json"
    flags=(); [ "$d" = desktop ] && flags=(--preset=desktop)
    CHROME_PATH=/usr/bin/google-chrome npx --yes lighthouse "$BASE$p" "${flags[@]}" --quiet \
      --chrome-flags="--headless=new --no-sandbox ${LH_FLAGS:-}" --output=json --output-path="$f" >/dev/null 2>&1 || { echo "$p $d FAILED"; continue; }
    node -e 'const r=require(process.argv[1]).categories;console.log(process.argv[2].padEnd(16),process.argv[3].padEnd(8),["performance","accessibility","best-practices","seo"].map(k=>Math.round(r[k].score*100)).join("  "))' "$f" "$p" "$d"
  done
done
