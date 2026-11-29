#!/usr/bin/env bash
# The 7.02 gate of a pull request (CI: `npm run check:702`, a job of ci.yaml).
# Downports a scratch copy of src/ in build/702 and lints it with
# .github/abaplint/abap_702.jsonc - src/ itself is never rewritten, so it is
# safe on a laptop too. ci-702 does the same on main and publishes the result
# to the branch 702.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
build="$root/build/702"

rm -rf "$build/src" "$build/.github"
mkdir -p "$build/.github/abaplint"
cp -r "$root/src" "$build/src"
cp "$root/.github/abaplint/abap_702.jsonc" "$build/.github/abaplint/abap_702.jsonc"

# ui-toolkit's main is v750 code; its 7.02 form, the branch 702, follows main
# only. The gate downports the commit .github/deps.json pins itself, with
# ui-toolkit's own 7.02 config, and abap_702.jsonc reads that copy as a local
# dependency (folder /ui-toolkit-702, no url - a folder of its own: the CI
# pins the ui-toolkit of the other configs into .github/abaplint/ui-toolkit)
sha="$(node -e 'const d=require(process.argv[1]);process.stdout.write(d["abap2UI5-addons/ui-toolkit"].sha)' "$root/.github/deps.json")"
utk="$build/.github/abaplint/ui-toolkit-702"
rm -rf "$utk"
git clone --quiet --filter=blob:none --no-checkout https://github.com/abap2UI5-addons/ui-toolkit "$utk"
git -C "$utk" checkout --quiet "$sha"
(
  cd "$utk"
  cp .github/abaplint/abap_702.jsonc abaplint.jsonc
  "$root/node_modules/.bin/abaplint" --fix abaplint.jsonc > /dev/null 2>&1 || true
  find src -type f -name '*.abap' -exec sed -i -e 's/ RAISE EXCEPTION TYPE cx_sy_itab_line_not_found/ ASSERT 1 = 0/g' {} +
)

cd "$build"
# --fix exits non-zero while findings remain; the lint below decides
npx abaplint --fix .github/abaplint/abap_702.jsonc > /dev/null 2>&1 || true
# the same fix-up as npm run syfixes
find src -type f -name '*.abap' -exec sed -i -e 's/ RAISE EXCEPTION TYPE cx_sy_itab_line_not_found/ ASSERT 1 = 0/g' {} +
npx abaplint .github/abaplint/abap_702.jsonc
