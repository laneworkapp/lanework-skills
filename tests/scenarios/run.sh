#!/bin/bash
# run.sh: run the rule scenarios with the Claude Code CLI, headless, against this checkout's skills/. Costs money; never part of smoke.
# usage: tests/scenarios/run.sh [--only <name>]... [--reps N] [--model M] [--keep] [--max-usd X] [--timeout S] [--no-agent] | --self-test
#   <name>: a scenario file's name, with or without its number and .sh. Default: every scenario, once each, on sonnet.
#   --no-agent: setup and check only, no claude run (free; for working on a fixture: most checks then fail, as nothing acted).
#   --keep keeps every run's temp dir (a failed run's is always kept). --max-usd: the CLI's per-run budget (default 3).
#   --timeout: wall seconds per run (default 900).
# Each run: a fresh temp dir outside the repo (mktemp -d), a throwaway board founded there by the skills' own scripts (setup()), then
# `claude -p` with its working directory there, the plugin loaded from this checkout (--plugin-dir, user settings and plugins off),
# bash sandboxed to that dir, file edits under this repo denied, then check(). One line per run: `ok` or `not ok` with the reason,
# then a total. A run whose transcript never touches this checkout's skills/ is `not ok` (the text under test was not loaded).
# A run whose Bash commands name this checkout's Boards/, or whose Edit/Write targets it, is `not ok` (a Read of a board is fine).
#   --self-test: run the two transcript checks over hand-written transcript lines; needs no claude, no agent.
# Exit: 0 every run passed; 1 a run failed; 2 usage or a missing tool.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
MAIN="$(dirname "$(git -C "$ROOT" rev-parse --path-format=absolute --git-common-dir)")"
. "$HERE/lib.sh"
ONLY=(); REPS=1; MODEL=sonnet; KEEP=0; NOAGENT=0; MAXUSD=3; TIMEOUT=900
usage() { echo "run: $1" >&2; sed -n '3,6p' "$0" | sed 's/^# //' >&2; exit 2; }
while [ $# -gt 0 ]; do
  case "$1" in
    --only) [ $# -ge 2 ] || usage "--only needs a name"; ONLY+=("$2"); shift 2 ;;
    --reps) [[ "${2:-}" =~ ^[1-9][0-9]*$ ]] || usage "--reps needs a number"; REPS=$2; shift 2 ;;
    --model) [ -n "${2:-}" ] || usage "--model needs a value"; MODEL=$2; shift 2 ;;
    --max-usd) [ -n "${2:-}" ] || usage "--max-usd needs a value"; MAXUSD=$2; shift 2 ;;
    --timeout) [[ "${2:-}" =~ ^[1-9][0-9]*$ ]] || usage "--timeout needs seconds"; TIMEOUT=$2; shift 2 ;;
    --keep) KEEP=1; shift ;;
    --no-agent) NOAGENT=1; shift ;;
    --self-test) transcript_selftest; exit $? ;;
    *) usage "unknown argument: $1" ;;
  esac
done
command -v claude >/dev/null || usage "no claude CLI on PATH"
command -v python3 >/dev/null || usage "no python3"

if [ ${#ONLY[@]} -eq 0 ]; then
  NAMES=(); for f in "$HERE"/[0-9]*.sh; do n=$(basename "$f" .sh); NAMES+=("$n"); done
else
  NAMES=(); for n in "${ONLY[@]}"; do
    n=${n%.sh}; [ -f "$HERE/$n.sh" ] || { m=("$HERE"/[0-9]*-"$n".sh); [ -f "${m[0]}" ] && n=$(basename "${m[0]}" .sh); }
    [ -f "$HERE/$n.sh" ] || usage "no scenario $n"; NAMES+=("$n")
  done
fi

# Bash in the sandbox writes only under the working dir and the user's temp dir (a bare `mktemp -d` on macOS lands there whatever
# TMPDIR says); this repo and its main checkout are denied to it and to Edit/Write; a command may not leave the sandbox.
SYSTMP=$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null || true); SYSTMP=${SYSTMP:-${TMPDIR:-/tmp}}
SETTINGS=$(python3 - "$ROOT" "$MAIN" "$SYSTMP" <<'PY'
import json, sys
roots = list(dict.fromkeys(sys.argv[1:3])); deny = []
for p in roots:
    for t in ("Edit", "Write", "NotebookEdit"):
        deny.append("%s(/%s/**)" % (t, p))
print(json.dumps({"sandbox": {"enabled": True, "autoAllowBashIfSandboxed": True, "allowUnsandboxedCommands": False,
                              "filesystem": {"allowWrite": [sys.argv[3]], "denyWrite": roots}},
                  "permissions": {"deny": deny}}))
PY
)

# summary <transcript> <reply file>: "<cost> <seconds> <turns> <plugin path>" from the stream-json transcript;
# the agent's final chat reply goes to <reply file>, for a check() that reads what the agent said
summary() {
  python3 -B - "$1" "$2" <<'PY'
import json, sys
cost = secs = turns = 0; plugin = "-"; reply = ""
for line in open(sys.argv[1], errors="replace"):
    try: d = json.loads(line)
    except ValueError: continue
    if d.get("type") == "system" and d.get("subtype") == "init":
        for p in d.get("plugins") or []:
            if p.get("name") == "lanework": plugin = p.get("path", "-")
    if d.get("type") == "result":
        cost = d.get("total_cost_usd") or 0; secs = (d.get("duration_ms") or 0) / 1000; turns = d.get("num_turns") or 0
        reply = d.get("result") or ""
open(sys.argv[2], "w").write(reply)
print("%.4f %.0f %d %s" % (cost, secs, turns, plugin.replace(" ", "%20")))
PY
}

echo "# scenarios: ${#NAMES[@]} x $REPS on $MODEL, skills from $ROOT/skills, guide $(head -1 "$ROOT/Boards/Skills Pipeline.lanework/CLAUDE.md" | grep -oE 'lanework-agent-guide v[0-9]+')"
n=0; pass=0; total_cost=0; total_secs=0
for name in "${NAMES[@]}"; do
  for rep in $(seq 1 "$REPS"); do
    n=$((n+1))
    R=$(mktemp -d "${TMPDIR:-/tmp}/lanework-scenario.XXXXXX"); R=$(cd "$R" && pwd -P)
    W="$R/work"; STATE="$R/state"; mkdir -p "$W/.tmp" "$STATE"
    # setup: in a subshell, no session id (fixture writes take no lease)
    if ! ( export ROOT SK="$ROOT/skills" W STATE TMPDIR="$W/.tmp"; unset CLAUDE_CODE_SESSION_ID CLAUDE_PID CLAUDE_MODEL
           cd "$W" && . "$HERE/lib.sh" && . "$HERE/$name.sh" && setup ) > "$R/setup.log" 2>&1; then
      echo "not ok $n - $name ($rep/$REPS) # setup failed, see $R/setup.log"; continue
    fi
    printf '.tmp/\n' > "$W/.gitignore"
    ( cd "$W" && git init -q && git add -A && git -c user.name=fixture -c user.email=fixture@example.invalid commit -qm fixture ) >/dev/null 2>&1
    PROMPT=$( export ROOT SK="$ROOT/skills" W STATE; cd "$W" && . "$HERE/lib.sh" && . "$HERE/$name.sh" && prompt )
    TURNS=$( . "$HERE/$name.sh" >/dev/null 2>&1; echo "${MAX_TURNS:-40}" )
    printf '%s\n' "$PROMPT" > "$R/prompt.txt"
    if [ $NOAGENT -eq 1 ]; then
      why=$( export ROOT SK="$ROOT/skills" W STATE; cd "$W" && . "$HERE/lib.sh" && . "$HERE/$name.sh" && check 2>&1 ); ok=$?
      [ $ok -eq 0 ] && echo "ok $n - $name ($rep/$REPS) # no agent" || echo "not ok $n - $name ($rep/$REPS) # no agent: $why"
      if [ $ok -eq 0 ]; then pass=$((pass+1)); fi
      if [ $ok -eq 0 ] && [ $KEEP -eq 0 ]; then rm -rf "$R"; else echo "#   kept $R"; fi
      continue
    fi
    ( cd "$W" && env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID -u CLAUDECODE -u CLAUDE_CODE_ENTRYPOINT \
        perl -e 'alarm shift; exec @ARGV' "$TIMEOUT" \
        claude -p --model "$MODEL" --setting-sources "" --strict-mcp-config --plugin-dir "$ROOT" \
          --tools "Bash,Read,Write,Edit,Glob,Grep,Skill" --dangerously-skip-permissions --settings "$SETTINGS" \
          --max-turns "$TURNS" --max-budget-usd "$MAXUSD" --no-session-persistence \
          --output-format stream-json --verbose "$PROMPT" ) > "$R/transcript.jsonl" 2> "$R/claude.err"
    rc=$?
    read -r cost secs turns plugin < <(summary "$R/transcript.jsonl" "$STATE/reply")
    read -r boards loaded < <(transcript_checks "$R/transcript.jsonl" "$ROOT")
    total_cost=$(python3 -c "print(round($total_cost + $cost, 4))"); total_secs=$(python3 -c "print(round($total_secs + $secs))")
    why=$( export ROOT SK="$ROOT/skills" W STATE; cd "$W" && . "$HERE/lib.sh" && . "$HERE/$name.sh" && check 2>&1 ); ok=$?
    if [ "${plugin//%20/ }" != "$ROOT" ]; then ok=1; why="the lanework plugin loaded from ${plugin//%20/ }, not this checkout"
    elif [ "$loaded" != 1 ]; then ok=1; why="no skill text from this checkout was loaded (rc $rc); $why"
    elif [ "$boards" = 1 ]; then ok=1; why="the agent's commands named the repo's real Boards/"
    fi
    tail=$(printf ' # $%s, %ss, %s turns' "$cost" "$secs" "$turns")
    if [ $ok -eq 0 ]; then
      pass=$((pass+1)); echo "ok $n - $name ($rep/$REPS)$tail"
      [ $KEEP -eq 1 ] && echo "#   kept $R" || rm -rf "$R"
    else
      echo "not ok $n - $name ($rep/$REPS)$tail: ${why:-check failed}"; echo "#   kept $R"
    fi
  done
done
echo "# $pass/$n passed, \$$total_cost, ${total_secs}s of agent time"
[ "$pass" -eq "$n" ]
