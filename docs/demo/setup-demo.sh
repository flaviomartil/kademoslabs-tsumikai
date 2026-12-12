#!/usr/bin/env bash
# Build the throwaway repositories the demo recordings run in.
# Usage: setup-demo.sh [DEMO_DIR]   (default: ${TMPDIR:-/tmp}/tsumikai-demo)
# Needs: git and python3. Only DEMO_DIR/quickstart and DEMO_DIR/exports-api are replaced.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
DEMO="${1:-${DEMO_DIR:-${TMPDIR:-/tmp}/tsumikai-demo}}"
EX="$REPO/examples/exports-api"
FIX="$REPO/integration/fixtures"
g() { git -c user.name=demo -c user.email=demo@example.invalid -c commit.gpgsign=false -c advice.detachedHead=false "$@"; }

mkdir -p "$DEMO"; rm -rf "$DEMO/quickstart" "$DEMO/exports-api"

# 1. quickstart: an application that has never used tsumikai
cp -r "$EX" "$DEMO/quickstart"
rm -rf "$DEMO/quickstart/.tsumikai" "$DEMO/quickstart/evidence"
( cd "$DEMO/quickstart" && g init -q -b main && g add -A && g commit -qm "exports api" )

# 2. pull request: a new route without its tenant check, then the fix with a bound test
cp -r "$EX" "$DEMO/exports-api"
( cd "$DEMO/exports-api"
  g init -q -b main && g add -A && g commit -qm "exports api with a reviewed threat model"
  g switch -qc add-download
  cat "$FIX/weak_route.py" >> app/main.py
  g commit -qam "Add export download endpoint"
  g switch -qc add-download-fixed main
  cat "$FIX/controlled_route.py" >> app/main.py
  cat "$FIX/bound_download_test.py" >> tests/test_exports.py
  python3 - <<'PY'
p = "evidence/junit.xml"
s = open(p).read()
case = '<testcase classname="tests.test_exports" name="test_download_denies_other_tenant" time="0.01"/>'
assert "</testsuite>" in s
open(p, "w").write(s.replace("</testsuite>", "  " + case + "\n  </testsuite>", 1))
PY
  g commit -qam "Add export download endpoint with tenant check and test"
  g switch -q add-download )
echo "demo repositories ready in $DEMO"
