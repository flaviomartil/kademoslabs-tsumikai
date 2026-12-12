#!/usr/bin/env bash
# Regenerate the demo recordings in this folder. No manual steps.
# Usage: record.sh [tape-name ...]      e.g. record.sh 02-pull-request
# Needs: vhs (with ttyd and ffmpeg), git, and python3 with pip and venv.
#
# The recordings always show this checkout: tsumikai is built into a wheel here and installed
# from it, so `pip install tsumikai` in the first recording installs the code in this repository.
# Work happens in DEMO_DIR (default: ${TMPDIR:-/tmp}/tsumikai-demo); its path appears on screen.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
export TSUMIKAI_DEMO="${DEMO_DIR:-${TMPDIR:-/tmp}/tsumikai-demo}"
BUILD="$TSUMIKAI_DEMO/.build"
command -v vhs >/dev/null || { echo "vhs is not installed: https://github.com/charmbracelet/vhs" >&2; exit 1; }

rm -rf "$BUILD"; mkdir -p "$BUILD"
python3 -m pip wheel --quiet --wheel-dir "$BUILD/wheels" "$REPO"
export PIP_NO_INDEX=1 PIP_FIND_LINKS="$BUILD/wheels" PIP_DISABLE_PIP_VERSION_CHECK=1
python3 -m venv "$BUILD/venv"
"$BUILD/venv/bin/pip" install --quiet tsumikai
export TSUMIKAI_FRESH_VENV="$TSUMIKAI_DEMO/.venv"   # empty; the first recording installs into it
BASE_PATH="$PATH"

# The second recording asks tsumikai to explain one threat by ID. Stop if that ID has changed.
"$HERE/setup-demo.sh" "$TSUMIKAI_DEMO" >/dev/null
id="$(grep -o 'TSM-[0-9A-F]\{12\}' "$HERE/02-pull-request.tape" | head -1)"
( cd "$TSUMIKAI_DEMO/exports-api"
  "$BUILD/venv/bin/tsumikai" check --base main --junit evidence/junit.xml --json "$BUILD/check.json" >/dev/null || true )
grep -q "$id" "$BUILD/check.json" \
  || { echo "02-pull-request.tape names $id, which the demo change no longer produces" >&2; exit 1; }

cd "$HERE"; mkdir -p out
tapes=("$@"); [ ${#tapes[@]} -gt 0 ] || tapes=(01-setup 02-pull-request 03-features)
for t in "${tapes[@]}"; do
  "$HERE/setup-demo.sh" "$TSUMIKAI_DEMO" >/dev/null      # every tape starts from the same clean state
  rm -rf "$TSUMIKAI_FRESH_VENV"; python3 -m venv "$TSUMIKAI_FRESH_VENV"
  export PATH="$BUILD/venv/bin:$BASE_PATH"
  vhs "${t%.tape}.tape"
done
ls -la ./*.gif out
