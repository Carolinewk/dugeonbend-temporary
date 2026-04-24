#!/bin/sh
set -eu

out_dir="${OUT_DIR:-dist}"
out_html="$out_dir/index.html"
out_assets="$out_dir/assets"
tmp_html="$out_dir/.index.tmp.html"

mkdir -p "$out_dir"
mkdir -p "$out_assets"
rm -f "$tmp_html"

bun -e 'import { generateDungeonConfig } from "./scripts/dungeon-data.ts"; await generateDungeonConfig(process.cwd());'

if [ -f ../../Bend2/bend/cli.ts ]; then
  BUN_JSC_maxPerThreadStackUsage=67108864 bun ../../Bend2/bend/cli.ts src/main.bend -o "$tmp_html"
elif [ -f ../../Bend2/bend-ts/src/Bend.ts ]; then
  bun scripts/build.ts src/main.bend "$out_html"
elif command -v bend >/dev/null 2>&1; then
  bend src/main.bend -o "$tmp_html"
else
  echo "Bend2 compiler not found. Install a compatible bend CLI or keep a compatible ../Bend2 checkout next to this repo." >&2
  exit 1
fi

if [ -f "$tmp_html" ]; then
  if [ -f scripts/patch-html.ts ]; then
    bun scripts/patch-html.ts "$tmp_html"
  fi
  mv "$tmp_html" "$out_html"
fi

cp -R assets/. "$out_assets"/
touch "$out_dir/.nojekyll"
printf '%s\n' "Built $out_html"
