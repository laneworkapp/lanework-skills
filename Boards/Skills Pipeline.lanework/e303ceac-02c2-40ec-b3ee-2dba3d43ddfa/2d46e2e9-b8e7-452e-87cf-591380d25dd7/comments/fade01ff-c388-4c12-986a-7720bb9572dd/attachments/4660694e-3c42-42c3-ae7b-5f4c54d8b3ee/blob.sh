#!/bin/bash
# leasetry.sh <libdir> <name> <model> <session>: a real lease.sh stake/renew/release on a throwaway board; prints the claimed block after each
set -euo pipefail
LIBD=${1:?}; NAME=$2; MODEL=$3; SESS=$4
T=$(mktemp -d "${TMPDIR:-/tmp}/lt.XXXXXX"); B="$T/L.lanework"
"$LIBD/scripts/found-board.sh" "$B" --index "$LIBD/templates/pipeline-index.md" --lanes "$LIBD/templates/pipeline-lanes.md" --var project=x --var verified=x --model m >/dev/null
L=$(ls -d "$B"/*/ | head -1); C=$(uuidgen | tr A-Z a-z); mkdir -p "$L/$C"
printf -- '---\nschema: 1\nkind: card\ntitle: "t"\norder: 1024\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n---\nBody.\n' > "$L/$C/index.md"
export CLAUDE_CODE_SESSION_ID="$SESS" TMPDIR="$T" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=100000
sleep 600 </dev/null >/dev/null 2>&1 & SP=$!; export CLAUDE_PID=$SP
rc=0; "$LIBD/scripts/lease.sh" stake "$B" "$C" --model "$MODEL" --name "$NAME" >/dev/null 2>"$T/err" || rc=$?
echo "rc=$rc"; sed -n '/^claimed:/,/^---$/p;/^modified:/p' "$L/$C/index.md"; head -3 "$T/err"
rc=0; "$LIBD/scripts/lease.sh" release "$B" "$C" --model "$MODEL" --name "$NAME" >/dev/null 2>"$T/err" || rc=$?
echo "release rc=$rc"; grep -c '^claimed:' "$L/$C/index.md" || true
kill "$SP" 2>/dev/null || true
