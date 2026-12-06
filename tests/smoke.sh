#!/bin/bash
# smoke.sh: run every skill script against throwaway boards; validate with a board's schema.
# usage: tests/smoke.sh [--list | --only <section>[,<section>...]] [<scratch dir>]   (default: a fresh mktemp dir, removed on success)
#   --list prints the section names, one per line. --only runs those sections, in file order, after the prelude; its last line
#   names them. A section is a function sec_<name>, one row in SECTIONS at the end, run in a subshell of its own; a board it
#   reads from another section comes from a `needs fixture_<name>` line at its head. No argument: every section, last line `smoke: <n> passed`.
#   One run at a time: a run waits for the run lock (/tmp/lanework-smoke.lock, SMOKE_LOCK overrides) after its pid line, naming the
#   holder's pid and sections. tests/scope.sh <base> names the sections a branch's changes need, as --only takes them.
# The validator is borrowed from the Skills Pipeline board's app-installed .schema/.
set -euo pipefail
# the session running smoke is no session of the cases: the card-writing scripts check a lease only under a session id, set per case
unset CLAUDE_CODE_SESSION_ID CLAUDE_PID
unset SMOKE_CANARY   # the runner's scope check (below): a caller's export would fail the first section
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; SK="$ROOT/skills"
VAL="$ROOT/Boards/Skills Pipeline.lanework/.schema"
# start_run: the scratch dir, the pid line and the timer pid log; the runner at the end calls it once the arguments are checked
start_run() {
  T="${SCRATCH:-$(mktemp -d "${TMPDIR:-/tmp}/lanework-smoke.XXXXXX")}"
  echo "smoke: pid $$, scratch $T" >&2   # first line, on stderr (release.sh hides stdout): stop a run with kill <pid>, never by pattern
  mkdir -p "$T"; TR=$(cd "$T" && pwd -P)
  export LEASE_TEST_PIDLOG="$TR/timers.pids"; : > "$LEASE_TEST_PIDLOG"
  OKF="$T/ok.count"; echo 0 > "$OKF"; STANDINS="$T/standins.pids"; : > "$STANDINS"
}
# ok <text>: the next case number, kept in a file: each section runs in a subshell of its own, so a shell counter would restart in each
ok() { local n; n=$(( $(cat "$OKF") + 1 )); echo "$n" > "$OKF"; echo "ok $n - $1"; }
validate() {
  local out; out=$(python3 "$VAL/bin/lanework-validate.py" --schema "$VAL" "$1")
  grep -q '^failures    0 ' <<<"$out" && ! grep -q DEPRECATED <<<"$out" || { echo "$out"; return 1; }
  grep -o 'documents   [0-9]*' <<<"$out"
}

# lease timers, by pid: every timer lease.sh starts in this run appends its pid to this run's log (LEASE_TEST_PIDLOG), whatever
# its TMPDIR. A timer is never found or killed by a pattern, which would reach another run's timers from the same checkout.
# timer_alive <pid> [<text>]: a live lease timer of this run (its command line names a board under this run's scratch dir),
# whose command line also holds the text; a reused pid or a zombie is never taken for one
timer_alive() { local c; [ -n "$1" ] || return 1; c=$(ps -ww -p "$1" -o command= 2>/dev/null) || return 1
  [[ "$c" == *"lease.sh _timer $TR/"* && "$c" == *"${2:-}"* ]]; }
# timers_logged: how many pids the log holds, the mark a case takes before it starts and passes to timers_left after
timers_logged() { if [ -s "$LEASE_TEST_PIDLOG" ]; then wc -l < "$LEASE_TEST_PIDLOG" | tr -d ' '; else echo 0; fi; }
# timers_left [<mark>] [<text>]: the logged pids past the mark (default 0, the whole log) that are live timers holding the text
timers_left() { local p n=0; [ -s "$LEASE_TEST_PIDLOG" ] || return 0
  while read -r p; do n=$((n + 1)); if [ "$n" -gt "${1:-0}" ] && timer_alive "$p" "${2:-}"; then echo "$p"; fi; done < "$LEASE_TEST_PIDLOG"; }
# timers_show <pid...>: each pid and its command line, for a wait that cannot finish
timers_show() { local p; for p in "$@"; do echo "  $p: $(ps -ww -p "$p" -o command= 2>/dev/null || echo '(gone)')"; done; }
# stand-ins: a stand-in CLAUDE_PID is a `sleep $STANDIN_SECS` this run started, its pid appended to $STANDINS. Its section ends it on exit;
# the runner ends any still left after each section and when the run exits, so none outlives a section, a failed run or a killed one.
# An hour: longer than a whole run, so a stand-in never expires under a section still using it
STANDIN_SECS=3600
# stop_standin <pid>: end a stand-in only while the pid is still that sleep
stop_standin() { local c; [ -n "${1:-}" ] || return 0; c=$(ps -ww -p "$1" -o command= 2>/dev/null) || return 0
  if [ "$c" = "sleep $STANDIN_SECS" ]; then kill "$1" 2>/dev/null || true; fi; }
# standins_stop: end every logged stand-in still alive
standins_stop() { local p; [ -s "${STANDINS:-}" ] || return 0; while read -r p; do stop_standin "$p"; done < "$STANDINS"; }
# mkguide <board> <n>: stamp the board's guide line at version n, as the app writes it (the gates read it: lib.sh guide_version)
mkguide() { mkdir -p "$1"; printf '<!-- lanework-agent-guide v%s - app guide -->\n\n**This board'"'"'s human answers to `@kim` right now**\n' "$2" > "$1/CLAUDE.md"; }

# flowed <file>: the frontmatter's config and labels, each on one unquoted flow line (a "#" string quoted), whatever
# layout the compact form gave them, so a check can grep a catalog row or a template's entry as written there
flowed() { python3 - "$1" <<'PY'
import sys, yaml
d = yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1])
def f(v):
    if isinstance(v, dict): return "{" + ", ".join("%s: %s" % (k, f(x)) for k, x in v.items()) + "}"
    if isinstance(v, list): return "[" + ", ".join(f(x) for x in v) + "]"
    if isinstance(v, bool): return "true" if v else "false"
    return '"%s"' % v if str(v).startswith("#") else str(v)
for k in ("config", "labels"):
    if k in d: print("%s: %s" % (k, f(d[k])))
PY
}
# same_doc <a> <b>: the same frontmatter values (id and stamps aside) and the same body, whatever the layout
same_doc() { python3 - "$1" "$2" <<'PY'
import sys, yaml
def read(p):
    _, fm, body = open(p).read().split("---\n", 2)
    d = yaml.safe_load(fm)
    for k in ("id", "created", "modified"): d.pop(k, None)
    return d, body
a, b = read(sys.argv[1]), read(sys.argv[2])
sys.exit(0 if a == b else 1)
PY
}

# shared helpers and constants, read by several sections (each moved here from the section that first used it)
PS="$SK/plan/scripts"; HEAL="$SK/lanework/scripts/heal-board.py"
STAMP='{at: 2026-10-01T00:00:00Z, by: {name: claude, kind: agent, model: test}}'
WBLOCK='waiting:\n  for: [rzen, bobsmith, carol, dave]\n  since: 2026-10-10T00:00:00Z\n  comment: 11111111-1111-4111-8111-111111111111'   # past 120 characters: a block (awk -v reads the \n)
RECAP='- Recap: Explain this in plain terms first'
# fm_parses <file>: the frontmatter parses as YAML (a mapping)
fm_parses() { python3 -c 'import sys, yaml; d = yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1]); sys.exit(not isinstance(d, dict))' "$1" 2>/dev/null; }
# waitfor <condition> [seconds, default 20]: poll every 0.1 s until it holds, bounded by wall time (a count of polls stretches under load)
waitfor() { local wf_end=$((SECONDS + ${2:-20})); while :; do if eval "$1"; then return 0; fi; [ $SECONDS -lt $wf_end ] || return 1; sleep 0.1; done; }
lane_of() { grep -l "^title: \"$2\"$" "$1"/*/index.md; }
sum() { find "$1" -type f -print0 | sort -z | xargs -0 shasum | shasum; }
layout_board() {
  local B="$1" L="$1/aaaa0000-0000-4000-8000-0000000000a1"; mkdir -p "$L"
  printf -- '---\nschema: 1\nkind: board\ntitle: "Layout"\nid: aaaa0000-0000-4000-8000-0000000000a0\nconfig:   # the owner'"'"'s note\n  show-card-body: 3\ncreated:  %s\nmodified: %s\n---\nBody.\n' "$STAMP" "$STAMP" > "$B/index.md"
  printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nLane.\n' "$STAMP" "$STAMP" > "$L/index.md"
  lcard() { mkdir -p "$L/$1"; { printf -- '---\nschema: 1\nkind: card\ntitle: "%s"\norder: 1024\n' "$2"; cat; printf -- '---\nBody.\n'; } > "$L/$1/index.md"; }
  lcard c0000000-0000-4000-8000-0000000000a1 "Verbose labels" <<EOF
labels:
  - text: "Low"
    kind:
      type: "text"
      text: "Text"
      icon: {glyph: "tag"}
created:  $STAMP
modified: $STAMP
EOF
  lcard c0000000-0000-4000-8000-0000000000a2 "Stamp over lines" <<EOF
created:
  at: 2026-10-01T00:00:00Z
  by: {name: claude, kind: agent, model: "on", session: "Yes"}
modified: $STAMP
EOF
  lcard c0000000-0000-4000-8000-0000000000a3 "Comment inside" <<EOF
labels:
  # kept as written
  - {text: "a", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}
created:  $STAMP
modified: $STAMP
EOF
  lcard c0000000-0000-4000-8000-0000000000a4 "Block scalar" <<EOF
notes: |
  one
  two
created:  $STAMP
modified: $STAMP
EOF
  lcard c0000000-0000-4000-8000-0000000000a5 "Already compact" <<EOF
labels: [{text: "a", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}]   # trailing note
created:  $STAMP
modified: $STAMP
EOF
  lcard c0000000-0000-4000-8000-0000000000a6 "Plain time in a collection" <<EOF
waiting:
  for: rzen
  since: 2026-10-01T00:00:00Z
  comment: "c0000000-0000-4000-8000-0000000000ff"
created:  $STAMP
modified: $STAMP
EOF
}
# owner_comment <card dir> <text>: an owner (kind human) comment five seconds ahead, so it is newer than the card's ask
owner_comment() { local d="$1/comments/$(uuidgen | tr A-Z a-z)" at; at=$(date -u -v+5S +%FT%TZ); mkdir -p "$d"
  printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: {name: owner, kind: human}}\nmodified: {at: %s, by: {name: owner, kind: human}}\n---\n%s\n' "$at" "$at" "$2" > "$d/index.md"; }
refused() { local n="$1"; shift; local rc=0; env -u CLAUDE_MODEL "$@" >/dev/null 2>"$T/err.txt" || rc=$?
  [ "$rc" -eq 2 ] && grep -q "usage" "$T/err.txt" || { echo "$n: want exit 2 with usage, got $rc"; cat "$T/err.txt"; exit 1; }; }
# bfirst <script...>: the last path segment of the script's first output line. The output is read whole first: a reader that
# closes after one line (head -1) can break the script's later writes, rc 141 under pipefail
bfirst() { local o; o=$("$@") || return; o=${o%%$'\n'*}; printf '%s\n' "${o##*/}"; }
gv() { ( . "$SK/lanework/scripts/lib.sh"; guide_version "$1" ) || true; }
pid() { basename "$(dirname "$1")"; }
lane_file() { grep -l "^title: \"$2\"\$" "$1"/*/index.md | head -1; }
lane_body() { tail -1 "$(lane_file "$1" "$2")"; }
# setdef <board> <lane title> <yaml value|->: set (or, with -, remove) the lane's card-defaults line
setdef() { SK="$SK" python3 -B - "$(lane_of "$1" "$2")" "$3" <<'PY'
import importlib.util, os, sys, yaml
spec = importlib.util.spec_from_file_location("hb", os.environ["SK"] + "/lanework/scripts/heal-board.py"); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
p, v = sys.argv[1:]; A = open(p).read().split("\n"); end = A.index("---", 1); L = []; skip = False
for l in A[1:end]:
    if l.startswith("card-defaults:"): skip = True; continue
    if skip and l[:1] == " ": continue
    skip = False; L.append(l)
if v[:1] == "=": L.append("card-defaults: " + v[1:])   # verbatim, as an owner types it
elif v != "-": L += hb.emit_key("card-defaults", yaml.safe_load(v))
open(p, "w").write("\n".join(["---"] + L + A[end:]))
PY
}
labels_of() { local f; f="$(ls "$1"/*/"$2"/index.md)"; fm_parses "$f" || { echo "$f does not parse"; return 1; }; flowed "$f" | grep '^labels:'; }
nothing_to_heal() { validate "$1" >/dev/null && [ "$(python3 "$SK/lanework/scripts/heal-board.py" "$1" | tail -1)" = "0 repairs in 0 files" ]; }
TXT='kind: {type: text, text: Text, icon: {glyph: tag}}'
# moved <card> <dest lane dir>: the card's body and every frontmatter line but order, modified and waiting are unchanged from <saved copy>
moved() { diff <(grep -v -E '^(order|modified|waiting):' "$3") <(grep -v -E '^(order|modified|waiting):' "$2/$1/index.md") >/dev/null; }
# byte-order mark cases (lanework/scripts/lib.sh BOM_AWK, bom_free): bomify <file> puts a UTF-8 byte-order mark in front of the file.
# Every mark case runs under both BOM_LOCALES: BSD awk's == reads through a mark under UTF-8 but not under C; a regex or Python in neither
bomify() { { printf '\357\273\277'; cat "$1"; } > "$1.tmp" && mv "$1.tmp" "$1"; }
BOM_LOCALES='C en_US.UTF-8'
# bom_pipeline <board>: a fresh pipeline board (no .schema: the writers skip the validator) and its card "Marked" in Ideas, BC its folder
bom_pipeline() {
  "$SK/lanework/scripts/found-board.sh" "$1" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" \
    --var project=Acme --var verified=x --model smoke >/dev/null; mkguide "$1" 130
  printf 'Body.\n' > "$T/bom-body.md"; BC=$("$SK/work/scripts/file-card.sh" "$1" Ideas Marked --body "$T/bom-body.md" --model smoke 2>/dev/null); }
# bom_refused <what> <rc> <stderr file> <text> <tree> <sum before>: a non-zero exit, stderr naming the mark, the heal as the remedy and
# <text> (the file's card id or name) with no traceback, and the tree byte-identical
bom_refused() { { [ "$2" != 0 ] && grep -q 'byte-order mark' "$3" && grep -q 'heal the board' "$3" && grep -qF -- "$4" "$3" && ! grep -q Traceback "$3" && [ "$(sum "$5")" = "$6" ]; } \
  || { echo "$1: want a refusal naming the byte-order mark, $4 and heal the board, nothing written (rc $2):"; cat "$3"; exit 1; }; }

# restamp keys: the seven restamp programs find `order` and `modified` by the readers' key rule (lib.sh fm_key).
# rk_spell <index.md> <spaced|quoted|single|block|plainblock>: the card's order and modified lines replaced by an old pair in that
# spelling, just before the closing fence. No quoted key has a blank before its colon: the board validator refuses that shape
rk_spell() { local at='2026-01-01T00:00:00Z' by='{name: old, kind: agent, model: old}' nl=$'\n' m add
  m="{at: $at, by: $by}"
  case "$2" in
    spaced) add="order : 7${nl}modified : $m" ;;
    quoted) add="\"order\": 7${nl}\"modified\": $m" ;;
    single) add="'order': 7${nl}'modified': $m" ;;
    block) add="order : 7${nl}modified :${nl}  at: $at${nl}  by: $by" ;;
    plainblock) add="order: 7${nl}modified:${nl}  at: $at${nl}  by: $by" ;;
  esac
  RK_ADD="$add" perl -0pi -e 's/\A(---\n.*?\n)(---\n)/my ($h, $t) = ($1, $2); $h =~ s{^(?:order|modified):.*\n}{}mg; "$h$ENV{RK_ADD}\n$t"/se' "$1"; }
# sp_key <file> <key> <spaced|quoted> <flow|block>: the key's line spelled as the validator passes it and the app reads it (`key :` or "key":),
# a flow line opened out into block lines when asked; a key already in block form is renamed only
sp_key() { SPK="$2" SPS="$3" SPF="$4" perl -0pi -e 's~^\Q$ENV{SPK}\E:[ \t]*\{(.*)\}[ \t]*$~my $in = $1; my ($d, $cur, @p) = (0, ""); foreach my $c (split //, $in) { if ($c eq "{" || $c eq "[") { $d++ } elsif ($c eq "}" || $c eq "]") { $d-- } if ($c eq "," && $d == 0) { push @p, $cur; $cur = "" } else { $cur .= $c } } push @p, $cur; s/^\s+// for @p; my $k = ($ENV{SPS} eq "quoted") ? "\"" . $ENV{SPK} . "\":" : $ENV{SPK} . " :"; ($ENV{SPF} eq "block") ? join("\n", $k, map { "  " . $_ } @p) : $k . " {" . $in . "}"~me; s~^\Q$ENV{SPK}\E:[ \t]*$~(($ENV{SPS} eq "quoted") ? "\"" . $ENV{SPK} . "\":" : $ENV{SPK} . " :")~me' "$1"; }
RK_FORMS='spaced quoted single block plainblock'
# rk_keys <index.md> <key>: the frontmatter lines of that key, in any spelling
rk_keys() { RK_K="$2" perl -ne 'last if $. > 1 && /^---/; print if /^(["\x27]?)$ENV{RK_K}\1[ \t]*:/' "$1"; }
# rk_ok <index.md> <order|modified>...: each key is written once, canonical and new, and the frontmatter parses
rk_ok() { local f="$1" k re l; shift
  for k in "$@"; do
    case "$k" in
      order) re='^order: [0-9]+(\.[0-9]+)?$' ;;
      modified) re='^modified: \{at: [0-9TZ:-]+, by: \{name: claude, kind: agent, model: smoke[^}]*\}\}$' ;;
    esac
    l=$(rk_keys "$f" "$k")
    { [ "$(grep -c . <<<"$l")" = 1 ] && grep -qE "$re" <<<"$l" && [ "$l" != "order: 7" ]; } || { awk 'NR > 1 && /^---/ { exit } { print }' "$f"; return 1; }
  done
  fm_parses "$f" || { echo "does not parse:"; awk 'NR > 1 && /^---/ { exit } { print }' "$f"; return 1; }; }

# fixtures. A section that reads a board (or a body file) another section builds says so at its head: `needs fixture_<name>`. Each
# section runs in a subshell of its own, so nothing it assigns reaches the next: a fixture sets the board's variables in the needing
# section, and builds the board under $T, at the path its own section uses, only when it is not on disk yet. In a full run the owning
# section has run first, so the fixture reuses the board it left (its end state, as the cases saw it before the sections were scoped);
# run alone (--only), the board is new and holds only what the fixture puts in it, which is what the needing sections read.
needs() { "$@"; }
# fixture_pipeline: P, the Acme pipeline board (founding)
fixture_pipeline() {
  P="$T/Acme Pipeline.lanework"; if [ -d "$P" ]; then return 0; fi
  "$SK/lanework/scripts/found-board.sh" "$P" --index "$SK/lanework/templates/pipeline-index.md" \
    --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified='`make check`' --model smoke >/dev/null; mkguide "$P" 130
}
# fixture_template_boards: the design-loop and datapoint boards founded from their templates (founding)
fixture_template_boards() { local k b
  for k in design-loop datapoint; do b="$T/$k.lanework"; [ ! -d "$b" ] || continue
    sed 's/<SF Symbol>/square.grid.2x2/; s/^<.*>$/Test board./; s/^- <.*>$/- Test rule./' "$SK/lanework/templates/index.md" > "$T/fx-idx.md"
    "$SK/lanework/scripts/found-board.sh" "$b" --index "$T/fx-idx.md" --lanes "$SK/lanework/templates/$k-lanes.md" --model smoke >/dev/null; mkguide "$b" 130
  done
}
# fixture_heal_block: H3, a board with one lane (Ideas), which matches no known lane set. heal_board's H3 also holds a block-scalar card
# and copies the Damaged board's index; lane_actors reads only its lanes, so the fixture writes a plain board index and no card
fixture_heal_block() { local l
  H3="$T/Block.lanework"; if [ -d "$H3" ]; then return 0; fi
  l="$H3/aaaa0000-0000-4000-8000-000000000001"; mkdir -p "$l"
  printf -- '---\nschema: 1\nkind: board\ntitle: "Block"\nid: aaaa0000-0000-4000-8000-000000000000\ncreated:  %s\nmodified: %s\n---\nBoard body.\n' "$STAMP" "$STAMP" > "$H3/index.md"
  printf -- '---\nschema: 1\nkind: lane\ntitle: "Ideas"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nLane body.\n' "$STAMP" "$STAMP" > "$l/index.md"
}
# fixture_discovery: D, the Sync: v2 discovery board (discovery), with C1 asked, C2 out of Asked and C4 asked. On a board already there,
# C1, C2 and C4 are its cards titled Pricing, Engine: placement and Open one (one each, as discovery files them, cite-as Q<n>)
fixture_discovery() {
  D="$T/Sync: v2 Discovery.lanework"
  if [ -d "$D" ]; then C1=$(fx_card "$D" Pricing); C2=$(fx_card "$D" 'Engine: placement'); C4=$(fx_card "$D" 'Open one'); return 0; fi
  "$SK/discovery/scripts/found-discovery-board.sh" "$D" --model smoke >/dev/null; mkguide "$D" 130
  printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/fx-q.md"; printf '**2026-09-27**: A, as recommended.\n' > "$T/fx-r.md"
  C1=$(bfirst "$SK/discovery/scripts/file-question.sh" "$D" "Pricing" --round 1 --body "$T/fx-q.md" --model smoke)
  C2=$(bfirst "$SK/discovery/scripts/file-question.sh" "$D" "Engine: placement" --round 1 --body "$T/fx-q.md" --model smoke)
  owner_comment "$(dirname "$(ls "$D"/*/"$C2"/index.md)")" 'A.'
  "$SK/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/fx-r.md" --model smoke >/dev/null
  C4=$(bfirst "$SK/discovery/scripts/file-question.sh" "$D" "Open one" --round 2 --body "$T/fx-q.md" --model smoke)
  printf 'Sync is free.\n' > "$T/fx-adr.md"   # one record, so a section reading the board's records (compact_form) has one to read
  "$SK/discovery/scripts/file-record.sh" "$D" "$C1" --record ADR --title "Free sync" --body "$T/fx-adr.md" --model smoke >/dev/null
}
# fx_card <board> <title>: the uuid of the one card titled <title>; none or several stop the run
fx_card() { local f; f=$(grep -l -F -x "title: \"$2\"" "$1"/*/*/index.md /dev/null || true)
  [ -n "$f" ] && [ "$(grep -c . <<<"$f")" = 1 ] || { echo "fixture: want one card titled $2 on $1, found: ${f:-none}" >&2; exit 1; }
  basename "$(dirname "$f")"; }
# fixture_plan: PL, the Sync: v2 plan board (plan), with the guide line plan stamps on it and two tickets, the second filed with
# --depends on the first (one depends-on relation), so a section reading the board's tickets (compact_form) has them to read
fixture_plan() { local t1
  PL="$T/Sync: v2 Plan.lanework"; if [ -d "$PL" ]; then return 0; fi
  "$PS/found-plan-board.sh" "$PL" --model smoke >/dev/null; mkguide "$PL" 130; mkguide "$PL" 130
  printf 'Where does the engine run?\n' > "$T/fx-t.md"
  t1=$(bfirst "$PS/file-ticket.sh" "$PL" "Engine: placement" --type grilling --body "$T/fx-t.md" --model smoke)
  "$PS/file-ticket.sh" "$PL" "After the engine" --type task --body "$T/fx-t.md" --depends "lanework://$(sed -n 's/^id: //p' "$PL/index.md")/$t1" --model smoke >/dev/null
}
# fixture_plan_session: PE, the plan scripts as session S-plan (plan builds it first; braces and cite-as use PE too), with a
# TMPDIR and a stand-in of the needing section's own: the stand-in ends with that section (its exit trap, or the runner's sweep)
fixture_plan_session() {
  if [ -n "${PSP:-}" ]; then return 0; fi
# claim-ticket.sh stakes through lanework/scripts/lease.sh, so the plan scripts run as a session: PE, as session S-plan under a
# stand-in CLAUDE_PID (a sleep ended by its pid on exit and before the lease cases' last check), a TMPDIR of their own, the test knobs
PT=$(mktemp -d "$T/plan-tmp.XXXXXX"); sleep "$STANDIN_SECS" </dev/null >/dev/null 2>&1 & PSP=$!; disown "$PSP"; echo "$PSP" >> "$STANDINS"; trap 'kill "$PSP" 2>/dev/null || true' EXIT
PE() { CLAUDE_CODE_SESSION_ID=S-plan CLAUDE_PID="$PSP" TMPDIR="$PT" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_NOTICE_WAIT=1.5 LEASE_TEST_POLL=0.2 \
  LEASE_TEST_RENEW_EVERY=1000 "$@"; }
}
# fixture_sentinel: the lints' sentinel card, built in each needing section (lint-stamps, lint-symlinks), so SENT_TS is ten minutes ahead
# of that section's start
fixture_sentinel() {
  if [ -n "${SENT_TS:-}" ]; then return 0; fi
# sentinel card for the lints: sent_card <lane dir> <card folder> [comment folder suffix] writes a card every lint finds something in, so a silent run
# on a board that holds it proves the lint read the cards: a modified.at 10 minutes ahead (lint-stamps), an agent ask with no waiting, keyed so it is a question on a board with no guide stamp too (lint-waiting-clears
# NO-QUOTE), a START with a session (lint-leases: one leased card). sent_check <script> <board as given> <lane dir as given> <card folder> [suffix]: the
# lint's run on <board> (rc UR, stdout UO, stderr UE, from unr_run) must be exactly that card's findings, nothing else.
SENT_TS=$(date -u -v+600S +%FT%TZ); SENT_ASK=f0000000-0000-4000-8000-00000000000a; SENT_START=f0000000-0000-4000-8000-00000000000b
sent_card() { local d="$1/$2" x="${3:-}"; mkdir -p "$d/comments/$SENT_ASK$x" "$d/comments/$SENT_START$x"
  printf -- '---\nschema: 1\nkind: card\ntitle: "Sentinel"\norder: 1024\ncreated: {at: 2026-11-01T00:00:00Z, by: {name: kim, kind: human}}\nmodified: {at: %s, by: {name: kim, kind: human}}\n---\nBody.\n' "$SENT_TS" > "$d/index.md"
  printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:00Z, by: {name: claude, kind: agent, model: smoke}}\nask:\n  for: anyone\n  options:\n    - {label: A, text: "x"}\n    - {label: B, text: "y"}\n---\nWhich route?\n' > "$d/comments/$SENT_ASK$x/index.md"
  printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:05Z, by: {name: claude, kind: agent, model: smoke, session: "S-sent"}}\n---\nSTART: sentinel\n' > "$d/comments/$SENT_START$x/index.md"; }
esc() ( . "$SK/lanework/scripts/lib.sh"; show_name "$1" )   # the escaped form a lint prints for a name (lanework/scripts/lib.sh show_name)
sent_check() { local want x="${5:-}"
  case "$(basename "$1")" in
    lint-stamps.sh) want="$(esc "$3/$4/index.md"): modified.at $SENT_TS is Ns ahead"; [ "$UR" = 1 ] && [ "$(sed -E 's/is [0-9]+s ahead/is Ns ahead/' <<<"$UO")" = "$want" ] ;;
    lint-waiting-clears.sh) want="NO-QUOTE $(esc "$4") $(esc "${SENT_ASK}${x}")"$'\n'"QUOTED 0, NO-QUOTE 1"; [ "$UR" = 1 ] && [ "$UO" = "$want" ] ;;
    lint-leases.sh) want="leased cards: 1, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 0"; [ "$UR" = 0 ] && [ -z "$UO" ] && [ "$UE" = "$want" ] ;;
  esac || unr_fail "$(basename "$1") on $2: want exactly the sentinel card's finding (${want:-})"; }
}
# fixture_defaults_plan: DP, the Defaults Plan board (filing-defaults)
fixture_defaults_plan() {
  DP="$T/Defaults Plan.lanework"; if [ -d "$DP" ]; then return 0; fi
  "$SK/plan/scripts/found-plan-board.sh" "$DP" --labels priority --model smoke >/dev/null; mkguide "$DP" 130; mkguide "$DP" 130
}
# fixture_compact_boards: the other boards the compact-form case reads: the layout seed (heal-board), PL2 (plan), and the
# label-kinds discovery board and seven-kind board (label-kinds)
fixture_compact_boards() {
  [ -e "$T/layout-seed" ] || layout_board "$T/layout-seed"
  [ -e "$T/PL2.lanework" ] || "$PS/found-plan-board.sh" "$T/PL2.lanework" --labels priority --labels priority,size --model smoke >/dev/null
  [ -e "$T/label-kinds/D Discovery.lanework" ] || { mkdir -p "$T/label-kinds"; "$SK/discovery/scripts/found-discovery-board.sh" "$T/label-kinds/D Discovery.lanework" --model smoke >/dev/null; mkguide "$T/label-kinds/D Discovery.lanework" 130; }
  [ -e "$T/label-kinds/All.lanework" ] || { mkdir -p "$T/label-kinds"; "$SK/lanework/scripts/found-board.sh" "$T/label-kinds/All.lanework" --index "$SK/lanework/templates/pipeline-index.md" \
    --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified=x --labels priority,component,type,size,platform,round,release,epic --model smoke >/dev/null; mkguide "$T/label-kinds/All.lanework" 130; }
}
# fixture_bodies <file...>: the named body files under $T, each written as the section that first writes it does, unless there
fixture_bodies() { local f
  for f in "$@"; do [ ! -e "$T/$f" ] || continue
    case "$f" in
      q5.md) printf 'Is it escaped?\n\n## Options\n\n- A: yes\n- B: no\n\n## Recommended\n\nA. Simple.\n' ;;
      adr.md) printf 'Sync is free for every user, because a paid tier would split the support load.\n\n## Considered options\n\n- Paid tier: rejected.\n' ;;
      r1.md) printf '**2026-09-27**: A, as recommended.\n' ;;
      t.md) printf 'Where does the engine run?\n' ;;
      res1.md) printf '**2026-10-10**: In the app, as recommended. "Yes."\n' ;;
      pc.md) printf 'Checked the clock rule.\n\n**Evidence**: none yet.\n' ;;
      fm.md) printf -- '---\nkind: comment\n---\nx\n' ;;
      ask1.md) printf 'Ship the thing today?\n\nWhy now: it is ready.\nIf no answer: blocked.\nContext: the comment above.\n' ;;
      *) echo "fixture_bodies: no body named $f" >&2; exit 1 ;;
    esac > "$T/$f"
  done
}

sec_static() {
for s in "$SK"/*/scripts/*.sh "$ROOT"/scripts/*.sh; do case "$(head -1 "$s")" in *zsh*) zsh -n "$s" ;; *) bash -n "$s" ;; esac; done
for s in "$SK"/*/scripts/*.py; do [ -e "$s" ] || continue; python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read(), sys.argv[1])' "$s"; done
ok "syntax check on every script, by its shebang"

# names: the racing names and the retired dispatch are gone; no skill folder or plugin.json entry may carry them
for n in pitlane pitwall dispatch; do
  [ ! -e "$SK/$n" ] || { echo "skill folder skills/$n still exists (renamed to work and watch, or retired)"; exit 1; }
  if grep -q "\"./skills/$n\"" "$ROOT/.claude-plugin/plugin.json"; then echo "plugin.json still lists skills/$n"; exit 1; fi
done
! grep -q dispatch "$ROOT/.claude-plugin/plugin.json" || { echo "plugin.json still names dispatch"; exit 1; }
ok "no skill folder or plugin.json entry is named pitlane, pitwall or dispatch"

# early-closing readers: no script under test pipes into head or grep -q/-m here. The reader closes after its first match and a
# later write of the script dies of a broken pipe, rc 141 under pipefail. Capture the output whole (bfirst). The pattern matches a sample
EC='(scripts/[a-z-]+|\$PS/[a-z-]+)\.sh"[^|]*\| *\{? *(head|grep -[a-zA-Z]*[qm]|sed (-n )?.?[0-9]*q|awk +("[^"]*exit[^"]*"|'"'"'[^'"'"']*exit[^'"'"']*'"'"')|read -r|while +(IFS=[^ ]+ +)?read)'
ec1='X=$("$PS/file-ticket'; ec1+='.sh" "$B" t | head -1)'; ec2='"$SK/x/scripts/a-b'; ec2+='.sh" 2>&1 | grep -qF y'   # split: no self-match
ec3='"$SK/x/scripts/a-b'; ec3+='.sh" | sed 1q'; ec4='"$SK/x/scripts/a-b'; ec4+='.sh" | awk "NR==1{print; exit}"'; ec5='"$SK/x/scripts/a-b'; ec5+='.sh" | { read -r l; }'
ec6='"$SK/x/scripts/a-b'; ec6+='.sh" | while read -r l; do :; done'   # a reader directly after the pipe
ecn='"$SK/x/scripts/a-b'; ecn+='.sh" | awk "{print}" || { echo bad; exit 1; }'; ec7='"$SK/x/scripts/a-b'; ec7+=".sh\" | awk 'NR==1{exit}'"   # an exit after the awk program, past ||: no hit
[ "$(printf '%s\n' "$ec1" "$ec2" "$ec3" "$ec4" "$ec5" "$ec6" "$ec7" | grep -cE "$EC")" = 7 ] && ! grep -qE "$EC" <<<"$ecn" || { echo "the early-reader pattern misses its samples or hits a later exit"; exit 1; }
hits=$(grep -nE "$EC" "$ROOT/tests/smoke.sh" || true); [ -z "$hits" ] || { echo "a script's output piped into an early-closing reader:"; echo "$hits"; exit 1; }
ok "no script under test pipes its output into head or grep -q/-m in smoke"

# kills and waits by pattern: nothing under tests/ finds a process by its command line (the -f, --full or --list-full flag of pkill
# and pgrep, after any other words, a space or tab before it, quote, $ or ) right after) or kills all by name, which reaches every run's
# processes from the same checkout. By pid only (timers_left); pkill -P, a pid's children, stays allowed. The pattern matches a sample of
# each form, and none of the allowed ones (a comma after -f is prose, as in the case name below)
KILLPAT='(pk[i]ll|pg[r]ep)([[:space:]]+[^[:space:]|;&]+)*[[:space:]]+(-[a-zA-Z]*f[a-zA-Z]*|--full|--list-full)([^a-zA-Z,]|$)|kil[l]all'
kp1='pk'; kp1+='ill -f "$LS _timer"'; kp2='[ -z "$(pg'; kp2+='rep -f "$LS _timer $PBR " || true)" ]'; kp3='pg'; kp3+='rep -fl "$LS _timer"'
kp4='pk'; kp4+='ill -9 -f x'; kp5='kil'; kp5+='lall sleep'; kpn='pk'; kpn+='ill -P "$WP" 2>/dev/null || true'   # split: no self-match
kp6='pk'; kp6+='ill --full x'; kp7='pg'; kp7+='rep --full x'; kp8='pg'; kp8+='rep --list-full x'; kp9='pk'; kp9+='ill -P 1 -f x'
kpa='pk'; kpa+='ill -f"x"'; kpb='pg'; kpb+='rep -f$var'; kpc='X=$(pg'; kpc+='rep -f)'; kpd='pk'; kpd+=$'ill\t-f x'; kpe='pk'; kpe+='ill -f=x'
kpn2='pg'; kpn2+='rep -x foo | grep -f pat'; kpn3='pk'; kpn3+='ill -9 sleep'
[ "$(printf '%s\n' "$kp1" "$kp2" "$kp3" "$kp4" "$kp5" "$kp6" "$kp7" "$kp8" "$kp9" "$kpa" "$kpb" "$kpc" "$kpd" "$kpe" | grep -cE "$KILLPAT")" = 14 ] && [ "$(printf '%s\n' "$kpn" "$kpn2" "$kpn3" | grep -cE "$KILLPAT" || true)" = 0 ] || { echo "the kill-pattern guard misses its samples or hits pkill -P"; exit 1; }
hits=$(grep -rnE "$KILLPAT" "$ROOT/tests" || true); [ -z "$hits" ] || { echo "a process found or killed by pattern under tests/:"; echo "$hits"; exit 1; }
ok "nothing under tests/ kills or waits on a process by pattern (pkill or pgrep with -f, or by name); pkill -P is allowed"

# folder convention: Boards/ first, then Lanework/, then legacy Pitlane/; the legacy name lives only in finding.md
hits=$(grep -rn Pitlane "$SK" || true)
[ -z "$hits" ] || [ -z "$(grep -v '^[^:]*/lanework/references/finding\.md:[0-9]*:.*legacy' <<<"$hits")" ] \
  || { echo "Pitlane named outside finding.md's legacy entry:"; echo "$hits"; exit 1; }
F="$SK/lanework/references/finding.md"
l=$(grep -n 'Lanework/' "$F" | head -1 | cut -d: -f1); b=$(grep -n 'Boards/' "$F" | head -1 | cut -d: -f1)
[ -n "$l" ] && [ -n "$b" ] && [ "$b" -lt "$l" ] || { echo "finding.md must name Boards/ before Lanework/"; exit 1; }
[ "$(grep -o 'for f in [A-Za-z ]*;' "$F" | head -1)" = "for f in Boards Lanework Pitlane;" ] || { echo "finding.md's find loop must run Boards Lanework Pitlane in that order"; exit 1; }
grep -q "first folder that exists, else \`Boards/\`" "$F" || { echo "finding.md must send a new board to Boards/ when no folder exists"; exit 1; }
ok "legacy folder name only in finding.md, which lists Boards/ first, in the table and the find loop, and sends a new board there"

# the runner: --list names every section once, in SECTIONS order; an unknown --only name is a usage error, exit 2, before anything
# runs (no pid line, no scratch dir). Neither call runs a section, so this never recurses into a run
SL=$("$ROOT/tests/smoke.sh" --list) || { echo "smoke --list failed"; exit 1; }
[ "$SL" = "$(printf '%s\n' $SECTIONS)" ] && [ -z "$(sort <<<"$SL" | uniq -d)" ] && [ "$(grep -c . <<<"$SL")" -ge 20 ] || { echo "smoke --list: want each of SECTIONS once, in order:"; echo "$SL"; exit 1; }
rc=0; SO=$("$ROOT/tests/smoke.sh" --only static,no_such_section "$T/only-scratch" 2>&1) || rc=$?
[ "$rc" = 2 ] && [ ! -e "$T/only-scratch" ] && grep -q 'unknown section: no_such_section' <<<"$SO" && ! grep -q '^smoke: pid' <<<"$SO" \
  || { echo "smoke --only with an unknown name: want exit 2 naming it, before the pid line or a scratch dir (rc $rc): $SO"; exit 1; }
ok "smoke runner: --list names every section once, in order; --only with an unknown section name exits 2 before anything runs"

# the scope map (tests/scope.sh): clean against the sections and the scripts; a row with one section dropped, or a script's row gone,
# fails naming it. Then, in a scratch repo of the tracked files (of the boards, only the validator's .schema), one commit per case
"$ROOT/tests/scope.sh" --check || { echo "tests/scope.sh --check: the map has gaps, named above"; exit 1; }
SC="$T/scope"; mkdir -p "$SC"
sed -E 's#^(skills/work/scripts/move-card\.sh[[:space:]].*) start_card#\1#' "$ROOT/tests/scope.sh" > "$SC/drop.sh"
grep -vE '^skills/lanework/scripts/found-board\.sh[[:space:]]' "$ROOT/tests/scope.sh" > "$SC/norow.sh"
sed -E 's#^(skills/plan/templates/lanes\.md[[:space:]].*) plan #\1 #' "$ROOT/tests/scope.sh" > "$SC/named.sh"   # a template a script names
sed -E 's#^(skills/heal/scripts/heal-descriptors\.py[[:space:]]+)braces #\1#' "$ROOT/tests/scope.sh" > "$SC/braces.sh"   # a literal path word in braces
! cmp -s "$SC/drop.sh" "$ROOT/tests/scope.sh" && ! cmp -s "$SC/norow.sh" "$ROOT/tests/scope.sh" && ! cmp -s "$SC/named.sh" "$ROOT/tests/scope.sh" && ! cmp -s "$SC/braces.sh" "$ROOT/tests/scope.sh" || { echo "scope map control: a row to drop is gone"; exit 1; }
for c in "drop:skills/work/scripts/move-card.sh: row lacks start_card" "norow:skills/lanework/scripts/found-board.sh: a script no row matches" \
  "named:skills/plan/templates/lanes.md: row lacks plan, a section of skills/plan/scripts/found-plan-board.sh, which names it" \
  "braces:skills/heal/scripts/heal-descriptors.py: row lacks braces, which runs or reads it"; do
  rc=0; out=$("$ROOT/tests/scope.sh" --check "$SC/${c%%:*}.sh" 2>&1) || rc=$?
  [ "$rc" = 1 ] && grep -qF "scope: ${c#*:}" <<<"$out" || { echo "scope --check on a map with a gap (${c%%:*}): want exit 1 naming '${c#*:}' (rc $rc): $out"; exit 1; }
done
ok "scope map: clean; a section dropped from a script's row or from a template's a script names, or a script's row removed, fails naming it"
SR="$SC/repo"; python3 -B - "$ROOT" "$SR" <<'EOF'
import os, shutil, subprocess, sys
src, dst = sys.argv[1:]
for f in subprocess.check_output(["git", "-C", src, "ls-files", "-z", "--cached", "--others", "--exclude-standard"]).decode().split("\0"):
    if f and os.path.isfile(os.path.join(src, f)) and (not f.startswith("Boards/") or f.startswith("Boards/Skills Pipeline.lanework/.schema/")):
        os.makedirs(os.path.dirname(os.path.join(dst, f)), exist_ok=True); shutil.copy2(os.path.join(src, f), os.path.join(dst, f))
EOF
sg() { git -C "$SR" -c commit.gpgsign=false -c user.name=smoke -c user.email=smoke@example.invalid "$@"; }
sg init -q; sg add -A; sg commit -qm base; sg branch -q base
row=$(sed -n -E 's#^skills/work/scripts/move-card\.sh[[:space:]]+##p' "$SR/tests/scope.sh")
mcw=""; for s in $SECTIONS; do case " static $row " in *" $s "*) mcw="$mcw,$s" ;; esac; done; mcw=${mcw#,}
for c in "section|static,versions" "helper|full" "script|$mcw" "doc|static" "newscript|full"; do k=${c%%|*}; sg checkout -q -b "$k" base
  case $k in
    section) sed -i '' '/^sec_versions() {$/a\
: scoped
' "$SR/tests/smoke.sh" ;;
    helper) sed -i '' 's/^ok() { local n;/ok() { local n; :;/' "$SR/tests/smoke.sh" ;;
    script) echo '# x' >> "$SR/skills/work/scripts/move-card.sh" ;;
    doc) echo x >> "$SR/docs/install.md" ;;
    newscript) printf '#!/bin/bash\nexit 2\n' > "$SR/skills/work/scripts/zz-new.sh" ;;
  esac
  sg add -A; sg commit -qm "$k"
  got=$("$SR/tests/scope.sh" base "$k" 2>"$SC/$k.err") || { echo "scope.sh base $k failed:"; cat "$SC/$k.err"; exit 1; }
  [ "$got" = "${c#*|}" ] || { echo "scope.sh, a change to a $k: want ${c#*|}, got $got"; cat "$SC/$k.err"; exit 1; }
  sg checkout -q base
done
ok "scope.sh: a hunk inside one section names it, a helper line goes full, a script takes its row, a doc static alone, a script with no row full"
}

sec_founding() {
# lanework: pipeline founding + reading
P="$T/Acme Pipeline.lanework"
"$SK/lanework/scripts/found-board.sh" "$P" --index "$SK/lanework/templates/pipeline-index.md" \
  --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified='`make check`' --model smoke >/dev/null; mkguide "$P" 130   # the app's first open installs the guide
[ "$("$SK/lanework/scripts/read-board.sh" "$P" | grep -c '^== ')" -eq 8 ]; ok "pipeline founded, 8 lanes read"
grep -q 'Verified means\*\* `make check`, run on the current head' "$P/index.md"; ok "pipeline vars rendered"
IC=$'Ideas\t{glyph: lightbulb, color: smokey-tangerine}\nIssues\t{glyph: exclamationmark.triangle, color: carnation}\nTasks\t{glyph: checklist, color: rich-lime}\nShaping\t{glyph: pencil.and.ruler, color: rich-indigo}\nProposed\t{glyph: hand.raised, color: rich-grapefruit}\nApproved\t{glyph: checkmark.seal, color: fern}\nActive\t{glyph: hammer, color: carnation}\nDone\t{glyph: checkmark.circle, color: "#FFFFFFD8"}'
while IFS=$'\t' read -r ln want; do
  [ "$(grep '^icon:' "$(lane_of "$P" "$ln")")" = "icon: $want" ] || { echo "pipeline lane $ln: want icon: $want, got $(grep '^icon:' "$(lane_of "$P" "$ln")")"; exit 1; }
done <<<"$IC"
[ "$(grep -l '^icon: ' "$P"/*/index.md | grep -c .)" -eq 8 ]; ok "pipeline lanes carry the eight owner icons and tints, each line whole (Done's quoted hex intact)"
validate "$P" >/dev/null; ok "pipeline board validates"
L=$(grep -l '^title: "Ideas"$' "$P"/*/index.md); if grep -q '^collapsed:' "$L"; then exit 1; fi
tail -1 "$L" | grep -q '^The inbox and triage queue'
ok "empty collapsed cell keeps the lane body in place"
for k in design-loop:6 datapoint:5; do
  B="$T/${k%:*}.lanework"; sed 's/<SF Symbol>/square.grid.2x2/; s/^<.*>$/Test board./; s/^- <.*>$/- Test rule./' "$SK/lanework/templates/index.md" > "$T/idx.md"
  "$SK/lanework/scripts/found-board.sh" "$B" --index "$T/idx.md" --lanes "$SK/lanework/templates/${k%:*}-lanes.md" --model smoke >/dev/null; mkguide "$B" 130
  [ "$("$SK/lanework/scripts/read-board.sh" "$B" | grep -c '^== ')" -eq "${k#*:}" ]; validate "$B" >/dev/null
done; ok "design-loop (6 lanes) and datapoint (5) founded from templates, validate"
L=$(grep -l '^title: "Dead ends"$' "$T/design-loop.lanework"/*/index.md); grep -q '^collapsed: true$' "$L"; tail -1 "$L" | grep -q '^Directions th'
grep -qx 'icon: {glyph: xmark.circle}' "$L" && [ "$(grep -l '^icon: ' "$T"/design-loop.lanework/*/index.md | grep -c .)" -eq 6 ]
if grep -q "^icon:" "$T"/datapoint.lanework/*/index.md; then exit 1; fi
ok "collapsed: yes lane starts collapsed with its body; design-loop lanes carry icons, datapoint lanes none"
X="$T/broken.lanework"; cp -R "$P" "$X"; f=$(ls "$X"/*/index.md | head -1); sed -i '' 's/^title: .*/title: a: b/' "$f"
if validate "$X" >/dev/null 2>&1; then echo "validator passed a broken board"; exit 1; fi; ok "validator control: a bare-colon title fails"
if "$SK/lanework/scripts/found-board.sh" "$P" --index "$SK/lanework/templates/pipeline-index.md" \
  --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --model smoke 2>/dev/null; then exit 1; fi
ok "refuses a non-empty board folder"
for fl in index lanes; do
  RC=0; "$SK/lanework/scripts/found-board.sh" "$T/Unreadable $fl.lanework" --index "$SK/lanework/templates/$([ $fl = index ] && echo no-such-index.md || echo pipeline-index.md)" \
    --lanes "$SK/lanework/templates/$([ $fl = lanes ] && echo no-such-lanes.md || echo pipeline-lanes.md)" --var project=x --var verified=x --model smoke >/dev/null 2>&1 || RC=$?
  [ "$RC" = 2 ] && [ ! -e "$T/Unreadable $fl.lanework" ] || { echo "found-board, unreadable --$fl: want exit 2 and no folder, got $RC"; exit 1; }
done; ok "found-board.sh: an unreadable --index or --lanes exits 2, nothing written"
# a lane that fails mid-loop: a uuidgen stand-in on PATH hands the second lane the name index.md/x, whose parent is the board's own index.md (a file), so its mkdir fails.
# The run exits 1 with the lanes made so far undone: a folder this run created is gone, one that was there empty is left empty
mkdir -p "$T/fl-bin"; printf '#!/bin/bash\nn=$(cat "%s/n" 2>/dev/null || echo 0); n=$((n+1)); echo $n > "%s/n"\nif [ "$n" = 3 ]; then echo index.md/x; else /usr/bin/uuidgen; fi\n' "$T/fl-bin" "$T/fl-bin" > "$T/fl-bin/uuidgen"; chmod +x "$T/fl-bin/uuidgen"
for pre in new empty; do
  FLB="$T/LaneFail $pre.lanework"; [ $pre = new ] || mkdir "$FLB"; rm -f "$T/fl-bin/n"; RC=0
  PATH="$T/fl-bin:$PATH" "$SK/lanework/scripts/found-board.sh" "$FLB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --model smoke >/dev/null 2>"$T/fl.err" || RC=$?
  [ "$RC" = 1 ] && grep -q 'cannot create a lane folder' "$T/fl.err" && { [ $pre = new ] && [ ! -e "$FLB" ] || { [ $pre = empty ] && [ -z "$(ls -A "$FLB")" ]; }; } || { echo "found-board.sh lane failure ($pre): rc $RC, left: $(ls -A "$FLB" 2>&1)"; cat "$T/fl.err"; exit 1; }
done; ok "found-board.sh: a lane that fails after the first exits 1 and undoes what the run wrote (a new folder removed, a folder that was empty left empty)"

# an unknown flag: exit 2, the unknown-argument line and the usage line on stderr, in every script that takes flags after its positionals
for s in plan/scripts/file-ticket plan/scripts/claim-ticket plan/scripts/resolve-ticket discovery/scripts/file-record discovery/scripts/file-question discovery/scripts/settle-question merge/scripts/merge-board; do
  RC=0; "$SK/${s%%/*}/scripts/${s##*/}.sh" b u --bogus >"$T/uf.out" 2>"$T/uf.err" || RC=$?
  [ "$RC" = 2 ] && grep -q 'unknown argument' "$T/uf.err" && grep -q '^usage: ' "$T/uf.err" || { echo "${s##*/} --bogus: want exit 2, the unknown argument and a usage: line on stderr; got rc $RC"; cat "$T/uf.err"; exit 1; }
done
ok "seven scripts print the usage line after an unknown flag, exit 2"
# a leading UTF-8 byte-order mark: fm_value and lane_by_title read a marked card and lane as they read the unmarked files, in the C locale
# (awk compares bytes) and in a UTF-8 locale (awk ignores the mark)
BB="$T/Bom Pipeline.lanework"; cp -R "$P" "$BB"; BL=$(dirname "$(lane_of "$BB" Ideas)"); BU=e6000000-0000-4000-8000-000000000001
mkdir -p "$BL/$BU"; printf -- '---\nschema: 1\nkind: card\ntitle: "Marked"\norder: 7\n---\nBody.\n' > "$BL/$BU/index.md"
bomlib() { bash -c 'source "$1"; shift; "$@"' _ "$SK/lanework/scripts/lib.sh" "$@"; }   # bomlib <fn> <args>: one lib.sh function in a fresh shell
WANT=$(for k in title order; do bomlib fm_value "$BL/$BU/index.md" $k; done | paste -sd, -)
WANTL=$(bomlib lane_by_title "$BB" Ideas)
[ "$WANT" = '"Marked",7' ] && [ -n "$WANTL" ] || { echo "unmarked baseline: want \"Marked\",7 and a lane, got [$WANT] [$WANTL]"; exit 1; }
for f in "$BL/$BU/index.md" "$WANTL/index.md"; do bomlib frontmatter_of "$f" > "$f.fm"; done   # the unmarked frontmatter, kept for cmp
for f in "$BL/$BU/index.md" "$WANTL/index.md"; do { printf '\357\273\277'; cat "$f"; } > "$f.tmp" && mv "$f.tmp" "$f"; done
head -c 3 "$WANTL/index.md" | cmp -s - <(printf '\357\273\277') || { echo "no mark written to the lane"; exit 1; }
for loc in C en_US.UTF-8; do
  GOT=$(for k in title order; do LC_ALL=$loc bomlib fm_value "$BL/$BU/index.md" $k; done | paste -sd, -)
  GOTL=$(LC_ALL=$loc bomlib lane_by_title "$BB" Ideas) || GOTL="(status $?)"
  [ "$GOT" = "$WANT" ] && [ "$GOTL" = "$WANTL" ] || { echo "marked files under $loc: card [$GOT] want [$WANT], lane [$GOTL] want [$WANTL]"; exit 1; }
  for f in "$BL/$BU/index.md" "$WANTL/index.md"; do
    LC_ALL=$loc bomlib frontmatter_of "$f" | cmp -s - "$f.fm" || { echo "frontmatter_of under $loc: the marked ${f##*/} differs from the unmarked one"; exit 1; }
  done
done
ok "lib.sh: fm_value, lane_by_title and frontmatter_of read a card and a lane with a leading byte-order mark as the unmarked files (frontmatter_of byte for byte), under LC_ALL=C and a UTF-8 locale"
# a title read the way YAML reads it (lib.sh scalar_text): four lanes, and a card in each, titled single-quoted, with escapes, and plain with a
# quote at its end, are named by file-card.sh, move-card.sh and lane_by_title (both locales) and printed by read-board.sh by their real titles
SB="$T/Scalar Pipeline.lanework"; cp -R "$P" "$SB"; echo "Body." > "$T/sc-body.md"
SQT=("'It''s single'" '"Caf\u00e9"' '"Odd \"lane\" \\ x"' 'Plain "end"')
SRT=("It's single" $'Caf\xc3\xa9' 'Odd "lane" \ x' 'Plain "end"')
for i in 0 1 2 3; do
  SL="$SB/e7000000-0000-4000-8000-00000000000$i"; mkdir -p "$SL/e7c0000$i-0000-4000-8000-000000000001"
  printf -- '---\nschema: 1\nkind: lane\ntitle: %s\norder: 900%s\ncreated:  %s\nmodified: %s\n---\nLane.\n' "${SQT[$i]}" "$i" "$STAMP" "$STAMP" > "$SL/index.md"
  printf -- '---\nschema: 1\nkind: card\ntitle: %s\norder: 1024\ncreated:  %s\nmodified: %s\n---\nBody.\n' "${SQT[$i]}" "$STAMP" "$STAMP" > "$SL/e7c0000$i-0000-4000-8000-000000000001/index.md"
done
validate "$SB" > "$T/sc.val" || { echo "the scalar board fails validation:"; cat "$T/sc.val"; exit 1; }
for loc in C en_US.UTF-8; do
  GOTL=$(LC_ALL=$loc bomlib lane_by_title "$SB" Ideas) || GOTL="(status $?)"
  [ "$GOTL" = "$(dirname "$(lane_of "$SB" Ideas)")" ] || { echo "lane_by_title Ideas under $loc: got [$GOTL]"; exit 1; }
  for i in 0 1 2 3; do
    GOTL=$(LC_ALL=$loc bomlib lane_by_title "$SB" "${SRT[$i]}") || GOTL="(status $?)"
    [ "$GOTL" = "$SB/e7000000-0000-4000-8000-00000000000$i" ] || { echo "lane_by_title [${SRT[$i]}] under $loc: got [$GOTL]"; exit 1; }
  done
done
for i in 0 1 2 3; do
  RC=0; GOT=$("$SK/work/scripts/file-card.sh" "$SB" "${SRT[$i]}" "Filed $i" --body "$T/sc-body.md" --model smoke 2>"$T/sc.err") || RC=$?
  [ "$RC" = 0 ] && [ "$(dirname "$GOT")" = "$SB/e7000000-0000-4000-8000-00000000000$i" ] || { echo "file-card.sh into [${SRT[$i]}]: rc $RC, got [$GOT]"; cat "$T/sc.err"; exit 1; }
  j=$(( (i + 1) % 4 )); RC=0
  "$SK/work/scripts/move-card.sh" "$SB" "e7c0000$i-0000-4000-8000-000000000001" "${SRT[$j]}" --model smoke >/dev/null 2>"$T/sc.err" || RC=$?
  [ "$RC" = 0 ] && [ -d "$SB/e7000000-0000-4000-8000-00000000000$j/e7c0000$i-0000-4000-8000-000000000001" ] || { echo "move-card.sh into [${SRT[$j]}]: rc $RC"; cat "$T/sc.err"; exit 1; }
done
validate "$SB" > "$T/sc.val" || { echo "the scalar board fails validation:"; cat "$T/sc.val"; exit 1; }
# a \x or \U escape, which heal-board.py's parser refuses: read-board.sh's line-read fallback decodes it too
mkdir -p "$SB/e7000000-0000-4000-8000-000000000000/e7c00009-0000-4000-8000-000000000001"
printf -- '---\nschema: 1\nkind: card\ntitle: "A\\x42C \\U00000044"\norder: 2048\ncreated:  %s\nmodified: %s\n---\nBody.\n' "$STAMP" "$STAMP" > "$SB/e7000000-0000-4000-8000-000000000000/e7c00009-0000-4000-8000-000000000001/index.md"
RB=$("$SK/lanework/scripts/read-board.sh" "$SB")
for i in 0 1 2 3; do
  grep -qxF "== ${SRT[$i]} (order 900$i)" <<<"$RB" && grep -qF " ${SRT[$i]}  [e7c0000$i]" <<<"$RB" || { echo "read-board.sh: lane or card [${SRT[$i]}] not printed by its real title:"; echo "$RB"; exit 1; }
done
grep -qF " ABC D  [e7c00009]" <<<"$RB" || { echo "read-board.sh fallback: want ABC D:"; echo "$RB"; exit 1; }
ok "lib.sh scalar_text: lanes and cards titled 'It''s single', \"Caf\\u00e9\", \"Odd \\\"lane\\\" \\\\ x\" and Plain \"end\" are found by their real titles (file-card.sh, move-card.sh, lane_by_title under LC_ALL=C and a UTF-8 locale) and printed decoded by read-board.sh, its fallback too"
# scalar_text on its own: each form, a trailing comment, an unknown escape left as written, a decoded break or tab as one space
while IFS=$'\t' read -r raw want; do
  GOT=$(bomlib scalar_text "$raw")
  [ "$GOT" = "$want" ] || { echo "scalar_text [$raw]: want [$want], got [$GOT]"; exit 1; }
done <<'EOF'
"plain double"	plain double
plain value  # a note	plain value
"q" # a note	q
'a''b' # a note	a'b
"\u00e9\x41\/\"\\"	éA/"\
"a\tb\nc\r\nd"	a b c d
"keep \q as written"	keep \q as written
"\U0001F600"	😀
"\uD83D\uDE00"	😀
EOF
ok "lib.sh scalar_text: double, single and plain forms, a trailing # comment, \\x \\u \\U escapes and a surrogate pair, an unknown escape left as written, a decoded break or tab one space"
# a title holding one backslash prints it once, through frontier.sh and as card_ref link text (escaped once)
FB="$T/Scalar Plan.lanework"; FL="$FB/e7100000-0000-4000-8000-000000000001"; FC="$FL/e7100000-0000-4000-8000-000000000002"; mkdir -p "$FC"
printf -- '---\nschema: 1\nkind: board\ntitle: "Scalar Plan"\nid: e7100000-0000-4000-8000-000000000000\n---\n' > "$FB/index.md"; mkguide "$FB" 130
printf -- '---\nschema: 1\nkind: lane\ntitle: "Frontier"\norder: 1024\n---\n' > "$FL/index.md"
printf -- '---\nschema: 1\nkind: card\ntitle: "back \\\\ slash"\norder: 1024\n---\nBody.\n' > "$FC/index.md"
FO=$("$PS/frontier.sh" "$FB" 2>/dev/null); GOT=$(bomlib card_ref "$FC/index.md")
grep -q '^back \\ slash  \[e7100000\]' <<<"$FO" && [ "$GOT" = 'back \\ slash' ] || { echo "a backslash title: frontier.sh [$FO], card_ref [$GOT]"; exit 1; }
ok "frontier.sh prints a title's one backslash once; card_ref escapes it once as link text"
}

sec_heal_board() {
# lanework: heal-board, one card per kind of damage, on a board with no .schema/
H="$T/Damaged.lanework"; HL="$H/aaaa0000-0000-4000-8000-000000000001"
mkdir -p "$HL"
cat > "$H/index.md" <<EOF
---
schema: 1
kind: board
title: "Damaged"
id: aaaa0000-0000-4000-8000-000000000000
config:
  show-card-body: 3
  labels:
    - kind: status
      text: Status
      glyph: circle
      single: true
      values: [{text: Open, rank: 1, color: fern}, {value: Closed, rank: 2}]
    - {type: default, text: Label, icon: {glyph: tag}}
    - {type: priority, text: Priority, icon: {glyph: flag}, single: true, values: [{text: Urgent, rank: 0, color: "#C8283C"}, {text: High, rank: 1, color: "#E07A1F", icon: {glyph: exclamationmark}}, {text: Medium, rank: 2}, {text: Low, rank: 3}]}
created:  $STAMP
modified: $STAMP
---
Board body.
EOF
printf -- '---\nschema: 1\nkind: lane\ntitle: "Ideas"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nLane body.\n' "$STAMP" "$STAMP" > "$HL/index.md"
hcard() { mkdir -p "$HL/$1"; { printf -- '---\nschema: 1\nkind: card\n'; cat; printf -- '---\nBody of %s.\n' "$1"; } > "$HL/$1/index.md"; }
hcard c0000000-0000-4000-8000-000000000001 <<EOF
title: "Stale stamp"
labels: [{text: open, rank: 5, color: red, kind: {type: status, text: Status}}]
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-000000000002 <<EOF
title: "Two of a single kind"
labels: [{text: Closed, rank: 2, kind: {type: status, text: Status, icon: {glyph: circle}}}, {text: Open, rank: 1, color: fern, kind: {type: status, text: Status, icon: {glyph: circle}}}]
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-00000000000e <<EOF
title: "Single kind, the reader's pick"
labels: [{text: Mud, kind: {type: status, text: Status, icon: {glyph: circle}}}, {text: Zed, rank: 2, kind: {type: status, text: Status, icon: {glyph: circle}}}, {text: Zed, rank: 1, kind: {type: status, text: Status, icon: {glyph: circle}}}, {text: Yak, rank: 2, kind: {type: status, text: Status, icon: {glyph: circle}}}]
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-00000000000f <<EOF
title: "Single kind, a quoted rank beats a number"
labels: [{text: Aaa, rank: 3, kind: {type: status, text: Status, icon: {glyph: circle}}}, {text: Bbb, rank: "1", kind: {type: status, text: Status, icon: {glyph: circle}}}]
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-000000000000 <<EOF
title: "Single kind, a quoted rank beats no rank"
labels: [{text: Mud, kind: {type: status, text: Status, icon: {glyph: circle}}}, {text: Nib, rank: "2", kind: {type: status, text: Status, icon: {glyph: circle}}}]
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-000000000003 <<EOF
title: "Bare scalar labels"
labels: bug
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-000000000004 <<EOF
title: "String kind"
labels: [{text: closed, kind: status}]
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-000000000005 <<EOF
title: "Root keys"
priority: High
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-00000000000b <<EOF
title: "Root key as a mapping"
priority: {text: High, rank: 1}
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-000000000006 <<EOF
title: "Root key under an entry"
labels: [{text: Low, rank: 3, kind: {type: priority, text: Priority, icon: {glyph: flag}}}]
priority: {text: Urgent, rank: 0}
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-000000000007 <<EOF
title: "Free labels"
labels: [{text: bug}, {text: ux, kind: {type: default, text: Label}}, {text: star, glyph: star, kind: {type: text}}]
created:  $STAMP
modified: $STAMP
modified-by: someone
EOF
hcard c0000000-0000-4000-8000-000000000008 <<EOF
title: Fix: the thing
icon: star
iconColor: fern
created:  {at: 2026-10-01T00:00:00Z, by: claude}
modified: 2026-10-01T00:00:00Z
modified-by: claude
EOF
mkdir -p "$HL/c0000000-0000-4000-8000-000000000008/comments/d0000000-0000-4000-8000-000000000001"
printf -- '---\nschema: 1\nkind: comment\ncreated:  %s\nmodified: %s\n---\nA clean comment.\n' "$STAMP" "$STAMP" \
  > "$HL/c0000000-0000-4000-8000-000000000008/comments/d0000000-0000-4000-8000-000000000001/index.md"
hcard c0000000-0000-4000-8000-00000000000a <<EOF
title: "A long title
  over two lines"
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-00000000000c <<EOF
title: Plain title
# a yaml comment the owner left
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-00000000000d <<EOF
title: Fix #12 bug
created:  $STAMP
modified: $STAMP
EOF
hcard c0000000-0000-4000-8000-000000000009 <<EOF
title: "Clean, with a foreign entry"
labels:
  - {text: Weird, rank: 9, kind: {type: alien, text: Alien}}
  - {text: bug, kind: {type: text, text: Text, icon: {glyph: tag}}}
project: x
created:  $STAMP
modified: $STAMP
EOF
cp -R "$H" "$T/heal-seed"
if validate "$H" >/dev/null 2>&1; then echo "seeded damage passed the validator"; exit 1; fi
S0=$(sum "$H"); O=$("$HEAL" "$H")
for k in stale-label single-kind bare-labels string-kind root-key root-key-dropped text-kind bare-glyph bare-stamp title-quote definition bare-icon retired-key; do   # added-definition: the Solo case below
  grep -q " $k " <<<"$O" || { echo "dry run did not list $k:"; echo "$O"; exit 1; }
done
[ "$S0" = "$(sum "$H")" ]; ok "heal dry run lists every kind of damage and writes nothing"
HBAD=$(grep -v -E '^skip |^[0-9]+ repairs in ' <<<"$O" | grep -v -E '^([^ ]+/)?index\.md: H[0-9]{2} [a-z-]+ ' || true)
[ -z "$HBAD" ] && [ "$(grep -c -E ': H[0-9]{2} ' <<<"$O")" -ge 13 ] || { echo "heal lines without the rule id (<file>: Hnn <code> <what>):"; echo "${HBAD:-$O}"; exit 1; }
ok "every heal repair line carries its rule id: <file>: Hnn <code> <what>"
"$HEAL" "$H" --apply --name fixer --model test >/dev/null; validate "$H" >/dev/null
hfail() { echo "heal check failed: $1"; exit 1; }
c() { sed -n '2,/^---$/p' "$HL/c0000000-0000-4000-8000-00000000000$1/index.md"; }
c 1 | grep -qF 'labels: [{text: "Open", rank: 1, color: "fern", kind: {type: "status", text: "Status", icon: {glyph: "circle"}}}]' || hfail stale-label
c f | grep -q '^labels: \[{text: "Bbb"' && ! c f | grep -q Aaa && grep -q 'Kept `Bbb`; dropped `Aaa`' "$HL"/c*0f/comments/*/index.md || hfail single-kind-quoted-rank
c 0 | grep -q '^labels: \[{text: "Nib"' && ! c 0 | grep -q Mud && grep -q 'Kept `Nib`; dropped `Mud`' "$HL"/c*00/comments/*/index.md || hfail single-kind-quoted-vs-unranked
c 2 | grep -q '^labels: \[{text: "Open"' && ! c 2 | grep -q Closed && grep -q 'Kept `Open`; dropped `Closed`' "$HL"/c*02/comments/*/index.md || hfail single-kind
c e | grep -q '^labels: \[{text: "Zed", rank: 2' && ! c e | grep -q 'Mud\|Yak\|rank: 1' && grep -q 'Kept `Zed`; dropped `Mud`, `Zed`, `Yak`' "$HL"/c*0e/comments/*/index.md || hfail single-kind-reader-pick
c 3 | grep -qF 'labels: [{text: "bug", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}]' || hfail bare-labels
c 4 | grep -qF '{text: "Closed", rank: 2, kind: {type: "status"' || hfail string-kind
for p in 'text: "High"' 'rank: 1' 'color: "#E07A1F"' 'glyph: "exclamationmark"' 'type: "priority"'; do
  c 5 | grep -qF "$p" || hfail "root-key ($p)"; done
flowed "$HL/c0000000-0000-4000-8000-00000000000b/index.md" | grep -qF 'labels: [{text: High, rank: 1, color: "#E07A1F", icon: {glyph: exclamationmark}, kind: {type: priority' && grep -q 'c0000000-0000-4000-8000-00000000000b/index.md: H11 root-key ' <<<"$O" || hfail root-key-mapping
! c 5 | grep -q '^priority:' && ! c b | grep -q '^priority:' && ! c 6 | grep -q '^priority:' && c 6 | grep -q 'text: "Low"' && ! c 6 | grep -q Urgent \
  && grep -q 'because `labels` already carries a `priority` entry, `Low`' "$HL"/c*06/comments/*/index.md || hfail root-key-dropped
c 7 | grep -qF '{text: "ux", kind: {type: "text"' && c 7 | grep -qF '{text: "star", icon: {glyph: "star"}, kind:' && ! c 7 | grep -q default || hfail text-kind/bare-glyph
c 8 | grep -qxF 'title: "Fix: the thing"' && c 8 | grep -qF 'created:  {at: 2026-10-01T00:00:00Z, by: {name: claude}}' || hfail title-quote/bare-stamp
c 8 | grep -qxF 'modified: {at: 2026-10-01T00:00:00Z, by: {name: claude}}' || hfail retired-key-fold
c 8 | grep -qxF 'icon: {glyph: "star", color: "fern"}' && ! c 8 | grep -q 'iconColor\|modified-by' || hfail bare-icon/retired-key
! c 7 | grep -q modified-by && grep -q 'modified-by: someone' "$HL"/c*07/comments/*/index.md || hfail retired-key-record
for n in 1 2 3 4 5 6 7 a; do c $n | grep -qxF "modified: $STAMP" || hfail "no restamp on card $n"; done
c c | grep -qxF 'title: Plain title' && c c | grep -qxF '# a yaml comment the owner left' || hfail comment-line   # H01: a readable plain title stays as written
for n in 1 5; do f="${HL##*/}/c0000000-0000-4000-8000-00000000000$n/index.md"
  [ "$(awk 'n>=2{print} /^---$/{n++}' "$H/$f")" = "$(awk 'n>=2{print} /^---$/{n++}' "$T/heal-seed/$f")" ] || hfail "body of card $n"; done
cmp -s "$HL"/c*0a/index.md "$T/heal-seed/${HL##*/}"/c*0a/index.md && ! grep -q 'c0000000-0000-4000-8000-00000000000[ac]/index.md: H01 ' <<<"$O" || hfail title-left   # H01: a quoted title over two lines reads as one line of text
sed -n '/^config:/,/^created:/p' "$H/index.md" | grep -q 'type: "priority"' && ! grep -q 'component' "$H/index.md" && ! grep -q 'default\|glyph: circle$\|value:' "$H/index.md" || hfail definition
ok "heal --apply repairs each one and the board validates with no DEPRECATED line"
grep -q "^modified: $STAMP$" "$HL"/c*08/comments/d*/index.md && grep -q 'type: alien' "$HL"/c*09/index.md && grep -q '^project: x$' "$HL"/c*09/index.md && grep -q "^modified: $STAMP$" "$HL"/c*09/index.md \
  && grep -q "^modified: $STAMP$" "$HL/index.md" && grep -q "^modified: $STAMP$" "$H/index.md" \
  && cmp -s "$HL"/c*0d/index.md "$T/heal-seed/${HL##*/}"/c*0d/index.md && grep -q '^skip .*c0000000-0000-4000-8000-00000000000d.* #' <<<"$O" || hfail untouched
ok "heal leaves a clean card, a foreign entry, an unknown key, a \` #\` title and every stamp as written"
S1=$(sum "$H"); O=$("$HEAL" "$H" --apply --name fixer --model test); [ "$S1" = "$(sum "$H")" ] && grep -q '^0 repairs' <<<"$O" || { echo "$O"; exit 1; }
ok "a second heal --apply changes nothing"
HG="$T/Global.lanework"; cp -R "$T/heal-seed" "$HG"; printf -- '---\nschema: 1\nkind: config\nconfig:\n  default-labels: []\n---\n' > "$T/machine-config.md"; SG=$(sum "$HG")
RC=0; "$HEAL" "$HG" --apply --name fixer --model test --global "$T/machine-config.md" 2>/dev/null || RC=$?
[ "$RC" = 64 ] && [ "$SG" = "$(sum "$HG")" ] || { echo "--global: exit $RC, board changed or not"; exit 1; }
ok "heal-board no longer takes --global: exit 64, the damaged board untouched"
# a block scalar holding an indented `---` (outside the validator's dialect, so a board of its own)
H3="$T/Block.lanework"; HL3="$H3/aaaa0000-0000-4000-8000-000000000001"; mkdir -p "$HL3"
cp "$H/index.md" "$H3/index.md"; cp "$HL/index.md" "$HL3/index.md"; HLs="$HL"; HL="$HL3"
hcard c0000000-0000-4000-8000-00000000000b <<EOF
title: Block scalar, damage below it
notes: |
  line one
  ---
  more
labels: bug
created:  $STAMP
modified: $STAMP
EOF
HL="$HLs"; cp "$HL3"/c*0b/index.md "$T/block-seed.md"
"$HEAL" "$H3" --apply --name fixer --model test >/dev/null; F3=$(ls "$HL3"/c*0b/index.md)
grep -qxF 'title: Block scalar, damage below it' "$F3" && grep -qF 'labels: [{text: "bug"' "$F3" && [ "$(grep -c '^modified:' "$F3")" = 1 ] \
  && [ "$(sed -n '/^notes: |$/,/^  more$/p' "$F3")" = "$(printf 'notes: |\n  line one\n  ---\n  more')" ] \
  && [ "$(awk 'n>=2{print} /^---$/{n++}' "$F3")" = "$(awk 'n>=2{print} /^---$/{n++}' "$T/block-seed.md")" ] || hfail block-scalar
ok "an indented --- inside a block scalar does not end the frontmatter; the labels below it heal"
H2="$T/Damaged copy.lanework"; cp -R "$T/heal-seed" "$H2"; cp -R "$VAL" "$H2/.schema"
rm -f "$H2/.schema/bin/lanework-heal.py"   # this case tests the skill's heal against the board's validator; the board-heal case is next
"$HEAL" "$H2" --apply --name fixer --model test >/dev/null
V=$(python3 "$H2/.schema/bin/lanework-validate.py" "$H2"); grep -q '^failures    0 ' <<<"$V" && ! grep -q DEPRECATED <<<"$V" || { echo "$V"; exit 1; }
ok "a board with its own .schema/ heals the same, against its own validator"

# heal-board compact-collection (the board heal's H17): one card per layout case
HY="$T/Layout.lanework"; layout_board "$HY"; cp -R "$HY" "$T/layout-seed"; HYL="$HY/aaaa0000-0000-4000-8000-0000000000a1"
O=$("$HEAL" "$HY")
for w in 'index.md: H17 compact-collection config written in the compact form, 2 lines to 1' \
  'c0000000-0000-4000-8000-0000000000a1/index.md: H17 compact-collection labels written in the compact form, 6 lines to 1' \
  'c0000000-0000-4000-8000-0000000000a2/index.md: H17 compact-collection created written in the compact form, 3 lines to 1' \
  'c0000000-0000-4000-8000-0000000000a6/index.md: H17 compact-collection waiting written in the compact form, 4 lines to 1' \
  '^4 repairs in 4 files'; do grep -q -- "$w" <<<"$O" || { echo "compact-collection dry run lacks: $w"; echo "$O"; exit 1; }; done
"$HEAL" "$HY" --apply --name fixer --model test >/dev/null
grep -qxF "config: {show-card-body: 3}   # the owner's note" "$HY/index.md" \
  && grep -qxF 'labels: [{text: "Low", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}]' "$HYL"/c*a1/index.md \
  && grep -qxF 'created:  {at: 2026-10-01T00:00:00Z, by: {name: claude, kind: agent, model: "on", session: "Yes"}}' "$HYL"/c*a2/index.md \
  && grep -qxF 'waiting: {for: "rzen", since: 2026-10-01T00:00:00Z, comment: "c0000000-0000-4000-8000-0000000000ff"}' "$HYL"/c*a6/index.md \
  || { cat "$HY/index.md" "$HYL"/c*a[126]/index.md; echo "compact-collection: wrong rewrite"; exit 1; }
for c in a3 a4 a5; do cmp -s "$HYL"/c*$c/index.md "$T/layout-seed/${HYL##*/}"/c*$c/index.md || { echo "compact-collection touched card $c"; exit 1; }; done
grep -q '^0 repairs' <<<"$("$HEAL" "$HY")" || { echo "compact-collection: not idempotent"; exit 1; }
for f in "$HY/index.md" "$HYL"/c*a[12356]/index.md; do v=$(python3 "$VAL/bin/lanework-validate.py" --schema "$VAL" "$f") && ! grep -q 'FAIL\|DEPRECATED' <<<"$v" || { echo "compact-collection: $f fails validation: $v"; exit 1; }; done   # a4: a block scalar, outside the validator's dialect
ok "heal: a list or mapping in another layout is rewritten compact, key-line comment kept; a comment inside, a block scalar, a compact key left alone"
HZ="$T/Layout board-heal.lanework"; cp -R "$T/layout-seed" "$HZ"; python3 "$VAL/bin/lanework-heal.py" "$HZ" --apply --name fixer --model test >/dev/null
diff <(cd "$HY" && find . -type f | sort | xargs sed -E 's/^(created|modified): +/\1: /') \
  <(cd "$HZ" && find . -type f | sort | xargs sed -E 's/^(created|modified): +/\1: /') >/dev/null \
  || { echo "skill heal and the board's lanework-heal.py disagree on compact-collection"; exit 1; }
ok "heal's compact-collection matches the board's own heal (H17) byte for byte, stamp spacing aside"

# the app's own fixtures for H18 to H20 (tests/fixtures/heal, copied from the app repo): per case, the dry run lists exactly
# expect.json's repairs and skips and writes nothing, --apply on a copy of before.lanework lands on after.lanework byte for byte
# (the plugin signature aside), and a second --apply changes nothing
HFX="$ROOT/tests/fixtures/heal"; HFN=0
heal_files() { (cd "$1" && find . -type f -not -name .plugin.lanework-signature -print0 | sort -z | xargs -0 shasum); }
for hc in "$HFX"/H*/*/; do hc="${hc%/}"; hn="${hc#"$HFX"/}"; HFN=$((HFN + 1)); HB="$T/heal-fixture-$HFN/board.lanework"
  mkdir -p "${HB%/*}"; cp -R "$hc/before.lanework" "$HB"; D0=$(heal_files "$HB")
  O=$("$HEAL" "$HB" --ignore-board-copy 2>&1) || hfail "$hn: the dry run exited non-zero: $O"
  GOT=$(python3 -B - "$O" <<'PY'
import json, re, sys
rep, sk = [], []
for line in sys.argv[1].splitlines():
    m = re.match(r"skip (.+?): ", line)
    if m: sk.append(m.group(1)); continue
    m = re.match(r"(.+?): (H\d\d) ", line)
    if m: rep.append("%s: %s" % (m.group(1), m.group(2)))
print(json.dumps({"repairs": sorted(rep), "skips": sorted(sk)}, sort_keys=True))
PY
)
  WANT=$(python3 -B -c 'import json,sys; e=json.load(open(sys.argv[1])); print(json.dumps({"repairs": sorted(e["repairs"]), "skips": sorted(e["skips"])}, sort_keys=True))' "$hc/expect.json")
  [ "$GOT" = "$WANT" ] && [ "$D0" = "$(heal_files "$HB")" ] || hfail "$hn: the dry run lists $GOT, expect.json $WANT (or it wrote): $O"
  "$HEAL" "$HB" --apply --name fixer --model test --ignore-board-copy >/dev/null 2>&1 || hfail "$hn: --apply exited non-zero"
  [ "$(heal_files "$HB")" = "$(heal_files "$hc/after.lanework")" ] || { diff -r "$HB" "$hc/after.lanework"; hfail "$hn: --apply differs from after.lanework"; }
  A2=$("$HEAL" "$HB" --apply --name fixer --model test --ignore-board-copy 2>&1 | tail -1)
  [ "$A2" = "0 repairs in 0 files" ] && [ "$(heal_files "$HB")" = "$(heal_files "$hc/after.lanework")" ] || hfail "$hn: a second --apply changed something: $A2"
  echo "  heal fixture $hn: ok"
done
[ "$HFN" = 18 ] || hfail "the app heal fixtures: $HFN cases under tests/fixtures/heal, want 18"
ok "heal: the app's 18 fixture cases for H18 to H20 each list exactly their expect.json, heal to after.lanework, and heal again to nothing"
FIT=$(python3 -B - "$HEAL" "$HFX/stack-weight-fit.json" <<'PY'
import importlib.util, json, sys; sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("hb", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
f = json.load(open(sys.argv[2]))
assert (list(hb.STACK_RANGE), list(hb.STACK_TOLERANCE), hb.STACK_EXACT_LIMIT) == (f["range"], f["tolerance"], f["exactLimit"]), "the stack constants differ from the fixture's"
bad = [c for c in f["cases"] if hb.stack_fit(c["targets"]) != c["weights"]]
for c in bad:
    print("fit %s: got %s, want %s" % (c["targets"], hb.stack_fit(c["targets"]), c["weights"]))
print("%d of %d" % (len(f["cases"]) - len(bad), len(f["cases"])))
PY
) || hfail "the stack weight fit: $FIT"
[ "$(tail -1 <<<"$FIT")" = "92 of 92" ] || hfail "the stack weight fit: $FIT"
ok "heal: stack_fit answers all 92 of the app's stack weight fit cases"

# heal-board.py is a hand port of the board's own heal at HEAL_VERSION (repo CLAUDE.md names it). The side-by-side cases heal one
# throwaway board with each and compare the dry run, the files and the records; they run only when the board's healer
# (SMOKE_BOARD_HEALER, else the Skills Pipeline board's) states that same version on its line 2. Older, missing or unreadable:
# skipped with a note. Later: the drift note, and skipped. Each case also checks heal-board.py's own result directly, run or not.
HV=$(sed -n 's/^HEAL_VERSION = \([0-9][0-9]*\)$/\1/p' "$HEAL")
[ -n "$HV" ] && grep -q "\`lanework-heal v$HV\`" "$ROOT/CLAUDE.md" || hfail "heal-board.py's HEAL_VERSION (${HV:-none}) is not the lanework-heal stamp in CLAUDE.md"
BHEAL="${SMOKE_BOARD_HEALER:-$ROOT/Boards/Skills Pipeline.lanework/.schema/bin/lanework-heal.py}"
BHV=$(sed -n '2{s/[[:space:]]*$//;s/^# lanework-heal v\([0-9][0-9]*\)$/\1/p;}' "$BHEAL" 2>/dev/null || true); PAIR=""
if [ -z "$BHV" ]; then echo "note: the board's healer is missing or states no heal version: the side-by-side heal cases are skipped"
elif [ "$BHV" -lt "$HV" ]; then echo "note: the board's healer is at heal v$BHV, older than heal-board.py's v$HV: the side-by-side heal cases are skipped"
elif [ "$BHV" -gt "$HV" ]; then echo "note: the board's healer is at heal v$BHV, ahead of heal-board.py's v$HV: port its rules by hand (read heal-board.py against the board's HEAL.md), then bump HEAL_VERSION and the stamp in CLAUDE.md; the side-by-side heal cases are skipped"
else PAIR=1; fi
# heal_records <board>: each comment's card and body, the script's name in the Run by line taken out
heal_records() { (cd "$1" && find . -path '*/comments/*/index.md' | sort | while read -r f; do echo "${f%/comments/*}"; awk 'n>=2{print} /^---$/{n++}' "$f" | sed 's/^Run by `[a-z-]*\.py`/Run by X/'; done); }
# heal_tree <board>: every file outside comments/, stamp spacing aside
heal_tree() { (cd "$1" && find . -type f -not -path '*/comments/*' -not -name .plugin.lanework-signature | sort | while read -r f; do echo "== $f"; sed -E 's/^(created|modified): +/\1: /' "$f"; done); }
# heal_pair <name> <seed function>: seeds $T/<name>-seed, heals a copy with heal-board.py (HPS: the board, HPO: its dry run); with PAIR, a
# second copy with the board's healer, and the dry runs, the trees and the records must match
heal_pair() { local s="$T/$1-seed" b="$T/$1-board" BO
  "$2" "$s"; HPS="$T/$1-skill"; cp -R "$s" "$HPS"; HPO=$("$HEAL" "$HPS" --ignore-board-copy); "$HEAL" "$HPS" --apply --name fixer --model test --ignore-board-copy >/dev/null
  [ -n "$PAIR" ] || return 0
  cp -R "$s" "$b"; BO=$(python3 "$BHEAL" "$b"); python3 "$BHEAL" "$b" --apply --name fixer --model test >/dev/null
  [ "$HPO" = "$BO" ] || { echo "$1: the dry runs differ (heal-board.py, then the board's):"; diff <(echo "$HPO") <(echo "$BO"); exit 1; }
  diff <(heal_tree "$HPS") <(heal_tree "$b") || { echo "$1: the healed files differ"; exit 1; }
  diff <(heal_records "$HPS") <(heal_records "$b") || { echo "$1: the records differ"; exit 1; }; }
hst='{at: 2026-10-01T00:00:00Z, by: {name: claude, kind: agent, model: test}}'
# hboard <dir> <board id suffix> <config line or ''> [<extra board lines>]: a board with one lane, aaaa...<suffix>1 (HPL)
hboard() { HPL="$1/aaaa0000-0000-4000-8000-0000000000${2}1"; mkdir -p "$HPL"
  printf -- '---\nschema: 1\nkind: board\ntitle: "Parity"\nid: aaaa0000-0000-4000-8000-0000000000%s0\n%s%s\ncreated:  %s\nmodified: %s\n---\nBody.\n' "$2" "${4:-}" "$3" "$hst" "$hst" > "$1/index.md"; }
# hpcard <card suffix>, frontmatter lines on stdin: a card in HPL
hpcard() { mkdir -p "$HPL/c0000000-0000-4000-8000-0000000000$1"; { printf -- '---\nschema: 1\nkind: card\n'; cat; printf 'created:  %s\nmodified: %s\n---\nBody.\n' "$hst" "$hst"; } > "$HPL/c0000000-0000-4000-8000-0000000000$1/index.md"; }
# seed_icons: iconColor beside an icon mapping on the board, a lane and a card; an iconColor with no colour reading; a null title; a
# single-quoted and a plain title; a bare glyph beside another icon, on a definition and on a label; a label's own rank and a kind subkey
seed_icons() { hboard "$1" c 'config: {labels: [{kind: status, text: Status, glyph: circle, icon: {glyph: tag}, single: true, values: [{text: Open, rank: 1}]}]}' $'icon: {glyph: star, color: blue}\niconColor: red\n'
  printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\nicon: {glyph: star, color: blue}\niconColor: red\ncreated:  %s\nmodified: %s\n---\nLane.\n' "$hst" "$hst" > "$HPL/index.md"
  printf 'title: "Icon colour"\nicon: {glyph: star, color: blue}\niconColor: red\n' | hpcard c1
  printf 'title: "Rank and kind subkey"\nlabels: [{text: "bug", rank: 7, color: "#112233", kind: {type: "text", note: "k"}, icon: {glyph: bug, tint: x}}]\n' | hpcard c2
  printf 'title: ~\n' | hpcard c3
  printf "title: 'Single quoted'\nicon: {glyph: star}\niconColor: 12\n" | hpcard c4
  printf 'title: Plain readable\nlabels: [{text: moon, glyph: star, icon: {glyph: moon}, kind: {type: text}}]\n' | hpcard c5; }
# seed_roster: the retired config.priorities roster, an empty collapse-empty, root priority keys (one with a subkey no label carries),
# and a definition value whose rank has no reading
seed_roster() { hboard "$1" d $'config:\n  priorities: [{name: Hot, value: 1, color: red}, Cold]\n  collapse-empty:\n  labels: [{type: size, text: Size, values: [{text: S, rank: big}, {text: M, rank: 2}]}]'
  printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nLane.\n' "$hst" "$hst" > "$HPL/index.md"
  printf 'title: "Root priority"\npriority: Hot\n' | hpcard d1
  printf 'title: "Root priority mapping"\npriority: {text: Cold, rank: 2, note: z}\n' | hpcard d2
  printf 'title: "Unreadable rank"\nlabels: [{text: S, rank: 9, kind: {type: size, text: Size}}, {text: M, rank: 5, kind: {type: size, text: Size}}]\n' | hpcard d3; }
# seed_odd_roster: a roster the conversion can't carry whole, and a collapse-empty with a value
seed_odd_roster() { hboard "$1" e 'config: {priorities: [{name: Hot, value: x}, {name: Warm, glyph: sun}], collapse-empty: true}'
  printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nLane.\n' "$hst" "$hst" > "$HPL/index.md"; }
seed_damaged() { cp -R "$T/heal-seed" "$1"; }
hpc() { sed -n '2,/^---$/p' "$HPS"/*/c0000000-0000-4000-8000-0000000000$1/index.md; }
hprec() { cat "$HPS"/*/c0000000-0000-4000-8000-0000000000$1/comments/*/index.md 2>/dev/null; }
hpn() { ls "$HPS"/*/c0000000-0000-4000-8000-0000000000$1/comments 2>/dev/null | grep -c . || true; }

heal_pair icons seed_icons; HPI="$HPS"; HPIO="$HPO"
HPLN=${HPL##*/}; grep -qx 'iconColor: red' "$HPS/index.md" && cmp -s "$HPS/$HPLN/index.md" "$T/icons-seed/$HPLN/index.md" && grep -q '^skip index.md: iconColor would be dropped' <<<"$HPO" \
  && grep -q "^skip $HPLN/index.md: iconColor would be dropped" <<<"$HPO" \
  && hpc c1 | grep -qxF 'icon: {glyph: "star", color: "blue"}' && ! hpc c1 | grep -q iconColor && hprec c1 | grep -qF '`iconColor: red`' \
  && hprec c4 | grep -qF '`iconColor: 12`' && hprec c4 | grep -q 'no reading as a colour' || hfail "H03 iconColor: left on the board and lane, recorded on a card"
grep -q '^skip index.md: config.labels `status` has a bare glyph its icon would replace' <<<"$HPO" && grep -q 'glyph: "\{0,1\}circle' "$HPS/index.md" \
  && hpc c5 | grep -qF 'icon: {glyph: "moon"}' && hprec c5 | grep -qF '{text: moon, glyph: star, icon: {glyph: moon}' || hfail "H05/H10 a bare glyph beside another icon: left on the board, recorded on a card"
hpc c3 | grep -qx 'title: ~' && grep -q '^skip .*c0000000-0000-4000-8000-0000000000c3/index.md: title reads as null' <<<"$HPO" && hpc c4 | grep -qxF "title: 'Single quoted'" \
  && hpc c5 | grep -qx 'title: Plain readable' && ! grep -q ' H01 ' <<<"$HPO" || hfail "H01: a null, single-quoted or readable plain title is no repair"
hpc c2 | grep -qF 'kind: {type: "text", text: "Text", icon: {glyph: "tag"}, note: "k"}' && hpc c2 | grep -qF 'icon: {glyph: "bug", tint: "x"}' \
  && hprec c2 | grep -qxF 'labels: [{text: "bug", rank: 7, color: "#112233", kind: {type: "text", note: "k"}, icon: {glyph: bug, tint: x}}]' \
  && hprec c2 | grep -q 'took its stamps from this board.s `text` definition' && hprec c2 | grep -q '^created:  {at: .*name: fixer' || hfail "H13: a re-stamp that drops rank 7 is recorded first, and the kind and icon subkeys ride through"
ok "heal: iconColor on the board and a lane is left (skip), on a card recorded; a shadowed bare glyph likewise; a null, single-quoted or plain title is left; a re-stamp quotes the card's labels line and keeps unknown subkeys${PAIR:+ (the same call as the board heal v$BHV)}"

heal_pair roster seed_roster
! grep -q 'priorities\|collapse-empty\|Urgent' "$HPS/index.md" && grep -qF 'values: [{text: "Hot", rank: 1, color: "red"}, {text: "Cold", rank: 2}]' "$HPS/index.md" \
  && grep -q '^index.md: H15 config-priorities ' <<<"$HPO" && grep -q '^index.md: H16 config-collapse-empty ' <<<"$HPO" && ! grep -q ' H06 ' <<<"$HPO" \
  && hpc d1 | grep -qF 'labels: [{text: "Hot", rank: 1, color: "red", kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}]' && [ "$(hpn d1)" = 0 ] \
  && hpc d2 | grep -qF '{text: "Cold", rank: 2, kind: {type: "priority"' && hprec d2 | grep -qxF 'priority: {text: Cold, rank: 2, note: z}' \
  && hpc d3 | grep -qF '{text: "S", rank: 9, kind: {type: "size", text: "Size"}}' && ! grep -q 'H13 stale-label "S"' <<<"$HPO" || hfail "H15/H16/H11: roster, collapse-empty, root keys, an unreadable rank"
ok "heal: config.priorities becomes the priority definition and the cards keep its rank and colour; an empty collapse-empty goes; a root key's other subkeys are recorded; a value with an unreadable rank stays foreign${PAIR:+ (the same call as the board heal v$BHV)}"

heal_pair odd-roster seed_odd_roster
cmp -s "$HPS/index.md" "$T/odd-roster-seed/index.md" && grep -q '^skip index.md: config.priorities would lose what it says' <<<"$HPO" \
  && grep -q '^skip index.md: config.collapse-empty has a value' <<<"$HPO" && grep -q '^0 repairs in 0 files' <<<"$HPO" || hfail "H15/H16 skips"
ok "heal: a roster it can't carry whole and a collapse-empty with a value are left as written, as skip lines${PAIR:+ (the same call as the board heal v$BHV)}"

heal_pair damaged seed_damaged
[ -z "$PAIR" ] || ok "heal: the damage board above heals as the board's heal v$BHV heals it: the same lines, files and records"

# a rerun after an apply interrupted between its records and its files posts no second record
for w in skill ${PAIR:+board}; do RR="$T/rerun-$w"; cp -R "$T/icons-seed" "$RR"
  if [ "$w" = skill ]; then hh() { "$HEAL" "$@" --ignore-board-copy; }; else hh() { python3 "$BHEAL" "$@"; }; fi
  hh "$RR" --apply --name fixer --model test >/dev/null
  for f in "$T/icons-seed"/*/c*/index.md; do cp "$f" "$RR/${f#"$T/icons-seed/"}"; done   # the files back as before the apply: the records stay
  hh "$RR" --apply --name fixer --model test >/dev/null
  for n in c1 c2 c4 c5; do [ "$(ls "$RR"/*/c0000000-0000-4000-8000-0000000000$n/comments | grep -c .)" = 1 ] || hfail "rerun ($w): card $n holds a second record"; done
  [ "$w" = board ] || diff <(heal_tree "$RR") <(heal_tree "$HPI") >/dev/null || hfail "rerun: the files differ from one clean apply"
done
ok "heal: a rerun after an interrupted apply finishes the files and posts no second record${PAIR:+ (as the board heal v$BHV does)}"

# which copy: the later heal version wins. Stub board healers one version older, the same, one later, and stating none
WC="$T/which-copy"; cp -R "$T/icons-seed" "$WC"; mkdir -p "$WC/.schema/bin"
for v in $((HV - 1)) none "$HV" $((HV + 1)); do
  if [ "$v" = none ]; then printf '#!/usr/bin/env python3\n# a board heal\n' > "$WC/.schema/bin/lanework-heal.py"; else printf '#!/usr/bin/env python3\n# lanework-heal v%s\n' "$v" > "$WC/.schema/bin/lanework-heal.py"; fi
  rc=0; O=$("$HEAL" "$WC" 2>"$T/wc.err") || rc=$?
  if [ "$v" = none ] || [ "$v" -lt "$HV" ]; then
    want="heal-board: this board's own heal states $([ "$v" = none ] && echo 'no version' || echo "version $v"), older than this copy's $HV: healing with this copy"
    [ "$rc" = 0 ] && [ "$(cat "$T/wc.err")" = "$want" ] && grep -q ' H03 bare-icon ' <<<"$O" || hfail "which copy, board heal $v: rc $rc, $(cat "$T/wc.err")"
  else
    [ "$rc" = 2 ] && grep -q "^heal-board: this board ships its own heal at version $v: python3 \".*/which-copy/.schema/bin/lanework-heal.py\" (it wins" "$T/wc.err" && [ -z "$O" ] || hfail "which copy, board heal v$v: rc $rc, $(cat "$T/wc.err")"
  fi
done
rc=0; O=$("$HEAL" "$WC" --ignore-board-copy 2>"$T/wc.err") || rc=$?; [ "$rc" = 0 ] && [ ! -s "$T/wc.err" ] && grep -q ' H03 bare-icon ' <<<"$O" || hfail "which copy, --ignore-board-copy"
# line 2 with a CR and trailing blanks reads as its version, as the sed readers above and release.sh read it
printf '#!/usr/bin/env python3\r\n# lanework-heal v%s \r\n' "$HV" > "$WC/.schema/bin/lanework-heal.py"
[ "$(sed -n '2{s/[[:space:]]*$//;s/^# lanework-heal v\([0-9][0-9]*\)$/\1/p;}' "$WC/.schema/bin/lanework-heal.py")" = "$HV" ] || hfail "which copy: the smoke reader misses a CRLF line 2"
rc=0; O=$("$HEAL" "$WC" 2>"$T/wc.err") || rc=$?
[ "$rc" = 2 ] && grep -q "^heal-board: this board ships its own heal at version $HV: " "$T/wc.err" && [ -z "$O" ] || hfail "which copy, a CRLF v$HV line 2: rc $rc, $(cat "$T/wc.err")"
# a copy that can't be read, or a directory at its path (never opened): its own line, no claim about its version
wrun() { rc=0; O=$("$HEAL" "$WC" 2>"$T/wc.err") || rc=$?; }
wunread() { [ "$rc" = 0 ] && [ "$(grep -c . "$T/wc.err")" = 1 ] && grep -qx "heal-board: could not read the version of this board's own heal, \".*/which-copy/.schema/bin/lanework-heal.py\": healing with this copy" "$T/wc.err" \
    && grep -q ' H03 bare-icon ' <<<"$O" || hfail "which copy, $1: rc $rc, $(cat "$T/wc.err")"; }
if [ "$(id -u)" = 0 ]; then echo "note: running as root, which reads a mode-000 file: the unreadable-copy case is skipped"
else printf '#!/usr/bin/env python3\n# lanework-heal v%s\n' $((HV + 3)) > "$WC/.schema/bin/lanework-heal.py"; chmod 000 "$WC/.schema/bin/lanework-heal.py"
  wrun; chmod 644 "$WC/.schema/bin/lanework-heal.py"; wunread "a mode-000 copy"; fi   # the mode restored before any check can stop the run
rm -f "$WC/.schema/bin/lanework-heal.py"; mkdir "$WC/.schema/bin/lanework-heal.py"; wrun; wunread "a directory at the path"; rmdir "$WC/.schema/bin/lanework-heal.py"
ok "which copy: a board heal one version older or stating none heals with heal-board.py (one stderr line); the same or a later version, a CRLF line 2 included, is refused, exit 2, named; a copy that can't be read or a directory at its path heals with heal-board.py, saying it could not read the version; --ignore-board-copy runs regardless"
AN="$T/anyone-heal"; cp -R "$T/icons-seed" "$AN"; S0=$(sum "$AN")
for n in anyone Anyone ANYONE " anyone " board healer shortcuts tracker; do rc=0; "$HEAL" "$AN" --apply --name "$n" --model test >/dev/null 2>"$T/an.err" || rc=$?
  [ "$rc" = 64 ] && grep -q 'is reserved for the app; sign as yourself' "$T/an.err" && [ "$S0" = "$(sum "$AN")" ] || hfail "--name '$n': rc $rc, $(cat "$T/an.err")"; done
ok "heal-board.py --apply --name anyone, Anyone, ANYONE, ' anyone ', board, healer, shortcuts or tracker exits 64 and writes nothing"

# heal v10, one record: a record that differs only in the script name on its last line is the same record. The app's H04 fixture
# other-name-dropped-with-a-record: a card whose modified-by drops with a record
seed_h04() { local l="$1/a0000000-0000-4000-8000-000000000001" fs='{at: 2026-10-01T00:00:00Z, by: {name: claude, kind: agent, model: fixture}}'
  mkdir -p "$l/c0000000-0000-4000-8000-000000000001"
  printf -- '---\nschema: 1\nkind: board\ntitle: "Fixture"\nid: f0000000-0000-4000-8000-000000000000\ncreated:  %s\nmodified: %s\n---\nThe board.\n' "$fs" "$fs" > "$1/index.md"
  printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nThe lane.\n' "$fs" "$fs" > "$l/index.md"
  printf -- '---\nschema: 1\nkind: card\ntitle: "Card"\norder: 1024\ncreated:  %s\nmodified: %s\nmodified-by: someone\n---\nThe card.\n' "$fs" "$fs" > "$l/c0000000-0000-4000-8000-000000000001/index.md"; }
seed_h04 "$T/h04-seed"; H4L=a0000000-0000-4000-8000-000000000001; H4C="$H4L/c0000000-0000-4000-8000-000000000001"
hskill() { "$HEAL" "$@" --ignore-board-copy; }; hbrd() { python3 "$BHEAL" "$@"; }
recs() { find "$1" -path '*/comments/*/index.md' | grep -c . || true; }
# h4twice <case> <first> <second> [<python on t>]: heal a copy with the first, put the card back as before the apply (its record stays),
# edit the record with the python (t: its text), finish with the second; H4B is the board
h4twice() { H4B="$T/h04-$1"; cp -R "$T/h04-seed" "$H4B"; "$2" "$H4B" --apply --name fixture --model fixture >/dev/null
  cp "$T/h04-seed/$H4C/index.md" "$H4B/$H4C/index.md"
  [ -z "${4:-}" ] || python3 - "$(find "$H4B" -path '*/comments/*/index.md')" "$4" <<'PY'
import sys
p = sys.argv[1]; t = open(p, encoding="utf-8").read(); exec(sys.argv[2]); open(p, "w", encoding="utf-8").write(t)
PY
  "$3" "$H4B" --apply --name fixture --model fixture >/dev/null; }
OTHER='t = t.replace("Run by `heal-board.py`", "Run by `lanework-heal.py`")'
h4twice other hskill hskill "$OTHER"
[ "$(recs "$H4B")" = 1 ] && ! grep -rq 'Run by `heal-board.py`' "$H4B" && ! grep -q '^modified-by' "$H4B/$H4C/index.md" || hfail "a heal begun under the other copy's name: $(recs "$H4B") records"
h4twice facts hskill hskill "$OTHER"'; t = t.replace("**\n\n", "**\n\nAn earlier fact.\n\n", 1)'
[ "$(recs "$H4B")" = 2 ] || hfail "a record of other facts under the other copy's name stood in for this one: $(recs "$H4B") records"
h4twice tail hskill hskill "$OTHER"'; t = t.replace("Nothing else changed", "Something else changed", 1)'
[ "$(recs "$H4B")" = 2 ] || hfail "a record with another last line stood in for this one: $(recs "$H4B") records"
if [ -n "$PAIR" ]; then
  h4twice skill-board hskill hbrd; [ "$(recs "$H4B")" = 1 ] && ! grep -rq 'Run by `lanework-heal.py`' "$H4B" || hfail "begun by heal-board.py, finished by the board's: $(recs "$H4B") records"
  h4twice board-skill hbrd hskill; [ "$(recs "$H4B")" = 1 ] && ! grep -rq 'Run by `heal-board.py`' "$H4B" || hfail "begun by the board's, finished by heal-board.py: $(recs "$H4B") records"
fi
ok "heal: a heal begun under another copy's name and finished by heal-board.py posts one record; other facts, or another last line, under that name post a second${PAIR:+; begun by either of heal-board.py and the board heal v$BHV and finished by the other, one record}"

# heal v10, never through a link. Every target outside the board carries damage a heal would repair, so a heal that followed a link
# would change its bytes. lbuild <dir>: <dir>/board.lanework (the H04 board) and <dir>/outside, linked as each comment says
LN=a0000000-0000-4000-8000-000000000001; LC=c0000000-0000-4000-8000-000000000001
ldamaged() { mkdir -p "$1"; printf -- '---\nschema: 1\nkind: %s\ntitle: "Out"\ncreated:  2026-10-01T00:00:00Z\nmodified: 2026-10-02T00:00:00Z\n---\nOutside.\n' "$2" > "$1/index.md"; }
lbuild() { local B="$1/board.lanework" O="$1/outside"; mkdir -p "$O"; cp -R "$T/h04-seed" "$B"
  ldamaged "$O/lane" lane; cp -R "$B/$LN/$LC" "$O/lane/c1111111-0000-4000-8000-000000000001"
  cp -R "$B/$LN/$LC" "$O/card"; ldamaged "$O/comment" comment; ldamaged "$O/attachment" attachment
  ldamaged "$O/comments/c3333333-0000-4000-8000-000000000001" comment; ldamaged "$O/file" card; cp "$B/$LN/$LC/index.md" "$O/file/index.md"
  ldamaged "$O/relations/f1111111-0000-4000-8000-000000000001" relation; ldamaged "$O/lane-attachments/e2222222-0000-4000-8000-000000000001" attachment
  ln -s "$O/lane" "$B/a1111111-0000-4000-8000-000000000001"                                # a lane
  ln -s "$O/nowhere" "$B/a2222222-0000-4000-8000-000000000001"                             # a dangling lane link
  ln -s "$O/lane" "$B/not-an-id"                                                           # not named like an id: ignored silently
  ln -s "$O/card" "$B/$LN/c2222222-0000-4000-8000-000000000001"                            # a card
  cp -R "$B/$LN/$LC" "$B/$LN/c5555555-0000-4000-8000-000000000001"
  mkdir -p "$B/$LN/$LC/comments" "$B/$LN/$LC/attachments"
  ln -s "$O/comment" "$B/$LN/$LC/comments/d1111111-0000-4000-8000-000000000001"           # a comment
  ln -s "$O/attachment" "$B/$LN/$LC/attachments/e1111111-0000-4000-8000-000000000001"     # an attachment
  ln -s "$O/relations" "$B/$LN/$LC/relations"                                              # a relations folder
  ln -s "$O/lane-attachments" "$B/$LN/attachments"                                         # a lane's attachments folder
  ln -s "$B/$LN/$LC" "$B/$LN/c4444444-0000-4000-8000-000000000001"                         # inside the board
  ln -s "$O/comments" "$B/$LN/c5555555-0000-4000-8000-000000000001/comments"               # a comments folder
  mkdir -p "$B/$LN/c6666666-0000-4000-8000-000000000001"
  ln -s "$O/file/index.md" "$B/$LN/c6666666-0000-4000-8000-000000000001/index.md"          # an index.md
  ln -s "$B" "$1/via-link.lanework"; }
LWANT=$(printf '%s\n' a1111111-0000-4000-8000-000000000001 a2222222-0000-4000-8000-000000000001 "$LN/attachments" "$LN/c2222222-0000-4000-8000-000000000001" \
  "$LN/$LC/comments/d1111111-0000-4000-8000-000000000001" "$LN/$LC/attachments/e1111111-0000-4000-8000-000000000001" "$LN/$LC/relations" \
  "$LN/c4444444-0000-4000-8000-000000000001" "$LN/c5555555-0000-4000-8000-000000000001/comments" \
  "$LN/c5555555-0000-4000-8000-000000000001/index.md" "$LN/c6666666-0000-4000-8000-000000000001/index.md" | sort)
lskips() { sed -n 's/^skip \([^:]*\): .*/\1/p' <<<"$1" | sort; }
# lwhy <output>: every skip says why as the app does: the link reason, or the dropped value the linked comments folder can't record
lwhy() { [ -z "$(grep '^skip ' <<<"$1" | grep -v -e ': a symbolic link, never followed: left as written$' \
    -e "^skip $LN/c5555555-0000-4000-8000-000000000001/index.md: a repair would drop a value, and the card's comments folder is a link no record is written through: left as written\$" || true)" ]; }
LK="$T/links"; lbuild "$LK"; LB="$LK/board.lanework"; LO="$LK/outside"; DO=$(sum "$LO"); DB=$(sum "$LB")
rc=0; LOUT=$(hskill "$LK/via-link.lanework" 2>&1) || rc=$?
[ "$rc" = 0 ] && [ "$(lskips "$LOUT")" = "$LWANT" ] && lwhy "$LOUT" && grep -q "^$LN/$LC/index.md: H04 " <<<"$LOUT" && [ "$(grep -c ': H[0-9][0-9] ' <<<"$LOUT")" = 1 ] \
  && grep -q '^1 repairs in 1 files' <<<"$LOUT" && [ "$DO" = "$(sum "$LO")" ] && [ "$DB" = "$(sum "$LB")" ] || hfail "the dry run through a board link (rc $rc): $LOUT"
ok "heal dry run through a link to the board: exit 0, its own card's one repair, each linked lane, card, comment, attachment, relations, comments and index.md (a dangling link and one inside the board included) a skip with the app's reason, nothing written in or out"
rc=0; LAPP=$(hskill "$LB" --apply --name fixture --model fixture 2>&1) || rc=$?
[ "$rc" = 0 ] && [ "$(lskips "$LAPP")" = "$LWANT" ] && [ "$DO" = "$(sum "$LO")" ] \
  && [ "$(find "$LB/$LN/$LC/comments" -depth 1 -type d | grep -c .)" = 1 ] && ! grep -q '^modified-by' "$LB/$LN/$LC/index.md" \
  && grep -q '^modified-by: someone$' "$LB/$LN/c5555555-0000-4000-8000-000000000001/index.md" || hfail "--apply over linked folders (rc $rc): $LAPP"
LAG=$(hskill "$LB" --apply --name fixture --model fixture 2>&1)
[ "$(tail -1 <<<"$LAG")" = "0 repairs in 0 files" ] && [ "$(lskips "$LAG")" = "$LWANT" ] && [ "$DO" = "$(sum "$LO")" ] || hfail "a second --apply over linked folders: $LAG"
if [ -n "$PAIR" ]; then LP="$T/links-board"; lbuild "$LP"
  [ "$(hbrd "$LP/via-link.lanework" 2>&1)" = "$LOUT" ] || { diff <(echo "$LOUT") <(hbrd "$LP/via-link.lanework" 2>&1); hfail "links: the dry runs differ (heal-board.py, then the board's)"; }
  [ "$(hbrd "$LP/board.lanework" --apply --name fixture --model fixture 2>&1)" = "$LAPP" ] || hfail "links: the --apply lines differ"
  diff <(heal_tree "$LB") <(heal_tree "$LP/board.lanework") && diff <(heal_records "$LB") <(heal_records "$LP/board.lanework") || hfail "links: the healed boards differ"
fi
ok "heal --apply over linked folders: the same skips, one record, nothing outside changed, the card behind a linked comments folder keeps its modified-by; a second --apply finds 0 repairs and names the same skips${PAIR:+ (lines, files and records as the board heal v$BHV)}"
# a linked board-root index.md: skipped (its damage stays, outside unchanged) while its config labels are still read: the root priority
# key moves into labels with the definition's rank and colour
LI="$T/link-index"; mkdir -p "$LI/out"; cp -R "$T/h04-seed" "$LI/board.lanework"
printf -- '---\nschema: 1\nkind: board\ntitle: "Fixture"\nconfig: {labels: [{type: priority, text: Priority, icon: {glyph: flag}, single: true, values: [{text: High, rank: 7, color: "#123456"}]}]}\ncreated:  2026-10-01T00:00:00Z\nmodified: 2026-10-02T00:00:00Z\n---\nThe board.\n' > "$LI/out/index.md"
ln -sf "$LI/out/index.md" "$LI/board.lanework/index.md"; sed -i '' 's/^modified-by: someone$/priority: High/' "$LI/board.lanework/$H4C/index.md"
DI=$(sum "$LI/out"); rc=0; LIO=$(hskill "$LI/board.lanework" --apply --name fixture --model fixture 2>&1) || rc=$?
[ "$rc" = 0 ] && grep -qx 'skip index.md: a symbolic link, never followed: left as written' <<<"$LIO" && ! grep -q '^index.md: ' <<<"$LIO" && [ "$DI" = "$(sum "$LI/out")" ] \
  && grep -qF '{text: "High", rank: 7, color: "#123456", kind: {type: "priority"' "$LI/board.lanework/$H4C/index.md" || hfail "a linked board index.md (rc $rc): $LIO"
ok "heal: a linked board index.md is a skip, never written, while its config labels are still read (a root priority key takes the definition's rank and colour)"
# a linked lane is left out of H20's stack fit: the H20 lines match the board without it, and differ from the board holding it as a folder
LS="$T/link-stack"; mkdir -p "$LS/out"
lstack() { printf -- '---\nschema: 1\nkind: lane\ntitle: "%s"\norder: %s\nstack: {weight: %s}\ncreated:  %s\nmodified: %s\n---\nLane.\n' "$2" "$3" "$4" "$hst" "$hst" > "$1/index.md"; }
mkdir -p "$LS/b/a0000000-0000-4000-8000-0000000000f1" "$LS/b/a0000000-0000-4000-8000-0000000000f3" "$LS/out/mid"; cp "$T/h04-seed/index.md" "$LS/b/index.md"
lstack "$LS/b/a0000000-0000-4000-8000-0000000000f1" Top 1024 20; lstack "$LS/b/a0000000-0000-4000-8000-0000000000f3" Bottom 3072 20; lstack "$LS/out/mid" Middle 2048 6
h20() { hskill "$LS/b" | grep ': H20 ' || true; }
S20=$(h20); ln -s "$LS/out/mid" "$LS/b/a0000000-0000-4000-8000-0000000000f2"; L20=$(h20); LSO=$(hskill "$LS/b")
rm "$LS/b/a0000000-0000-4000-8000-0000000000f2"; cp -R "$LS/out/mid" "$LS/b/a0000000-0000-4000-8000-0000000000f2"; F20=$(h20)
[ -n "$S20" ] && [ "$L20" = "$S20" ] && [ "$F20" != "$S20" ] && grep -qx 'skip a0000000-0000-4000-8000-0000000000f2: a symbolic link, never followed: left as written' <<<"$LSO" \
  || hfail "a linked lane in the stack fit: alone $S20 / linked $L20 / a folder $F20"
ok "heal: a linked lane is a skip and stays out of H20's stack fit"
# heal-board.py and a UTF-8 byte-order mark, the board heal's H21 bom-strip: the mark is removed and the file heals on, under every rule, as
# an unmarked one. Every case runs under both BOM_LOCALES. mark_has <file>: its first three bytes are the mark
mark_has() { [ "$(head -c 3 "$1" | od -An -tx1 | tr -d ' \n')" = efbbbf ]; }
H21='H21 bom-strip leading byte-order mark removed'
# a marked card with a bare stamp (H02): both repairs listed, the card written without the mark, a second dry run finds nothing
BH="$T/bom-heal.lanework"; bom_pipeline "$BH"; BHF="$BC/index.md"; BHR="${BHF#"$BH/"}"
sed -i '' -E 's/^modified: \{.*$/modified: 2026-10-01T00:00:00Z/' "$BHF"
out=$(python3 "$HEAL" "$BH"); grep -q "^$BHR: H02" <<<"$out" && ! grep -q ' H21 ' <<<"$out" || hfail "H21: the unmarked bare stamp: $out"
bomify "$BHF"
for L in $BOM_LOCALES; do
  B="$T/bom-heal-$L.lanework"; cp -R "$BH" "$B"; s0=$(sum "$B"); out=$(LC_ALL=$L python3 "$HEAL" "$B")
  [ "$(grep -c . <<<"$out")" = 3 ] && grep -qx "$BHR: $H21" <<<"$out" && grep -q "^$BHR: H02 bare-stamp " <<<"$out" \
    && grep -qx '2 repairs in 1 files (dry run: --apply to write)' <<<"$out" && [ "$(sum "$B")" = "$s0" ] || hfail "H21 beside H02, the dry run ($L): $out"
  LC_ALL=$L python3 "$HEAL" "$B" --apply --model smoke >/dev/null
  ! mark_has "$B/$BHR" && grep -qx 'modified: {at: 2026-10-01T00:00:00Z}' "$B/$BHR" && validate "$B" >/dev/null || hfail "H21 beside H02, --apply ($L): $(cat "$B/$BHR")"
  out=$(LC_ALL=$L python3 "$HEAL" "$B"); [ "$out" = "0 repairs in 0 files" ] || hfail "H21 beside H02, a second dry run ($L): $out"
done
ok "heal-board.py removes a card's byte-order mark (H21) and repairs its bare stamp (H02): written without the mark, a second pass finds nothing (C and UTF-8)"
# bom_stack <name> <board> <marked lane title> <H20 lines>: the marked board lists H21 on that lane and the H20 lines of the unmarked board,
# skips nothing, --apply lands every lane file byte for byte where the unmarked board's does, and a second pass finds nothing
bom_stack() { local plain f r P="$2" U="$T/$1-unmarked.lanework" B L out
  plain=$(python3 "$HEAL" "$P" | grep ': H20 '); [ "$(grep -c . <<<"$plain")" = "$4" ] || hfail "$1, unmarked: want $4 H20 repairs: $plain"
  cp -R "$P" "$U"; python3 "$HEAL" "$U" --apply --model smoke >/dev/null
  f=$(lane_of "$P" "$3"); r="${f#"$P/"}"; bomify "$f"
  for L in $BOM_LOCALES; do
    B="$T/$1-$L.lanework"; cp -R "$P" "$B"; out=$(LC_ALL=$L python3 "$HEAL" "$B")
    [ "$(grep ': H20 ' <<<"$out")" = "$plain" ] && grep -qx "$r: $H21" <<<"$out" && [ "$(grep -c . <<<"$out")" = $(($4 + 2)) ] && ! grep -q '^skip ' <<<"$out" \
      || hfail "$1 ($L): want H21 on the marked lane and the unmarked board's $4 H20 lines: $out"
    LC_ALL=$L python3 "$HEAL" "$B" --apply --model smoke >/dev/null
    for f in "$U"/*/index.md; do cmp -s "$f" "$B/${f#"$U/"}" || hfail "$1 --apply ($L): $(diff "$f" "$B/${f#"$U/"}")"; done
    out=$(LC_ALL=$L python3 "$HEAL" "$B"); [ "$out" = "0 repairs in 0 files" ] || hfail "$1, a second pass ($L): $out"
  done; }
bom_weight() { local f; f=$(lane_of "$1" "$2"); awk -v w="$3" '{ print } /^order:/ && !d { print "stack: {weight: " w "}"; d = 1 }' "$f" > "$f.new" && mv "$f.new" "$f"; }
BHS="$T/bom-stack.lanework"; bom_pipeline "$BHS"; bom_weight "$BHS" Shaping 20; bom_weight "$BHS" Proposed 20
bom_stack bom-beside "$BHS" Done 2
ok "heal-board.py: a marked lane beside a stack over 12 lists H21, the stack its H20 repairs, and every lane lands as on the unmarked board (C and UTF-8)"
BHT="$T/bom-stack2.lanework"; bom_pipeline "$BHT"; bom_weight "$BHT" Shaping 20; bom_weight "$BHT" Proposed 20; bom_weight "$BHT" Approved 3
bom_stack bom-inside "$BHT" Proposed 3
ok "heal-board.py: a marked lane inside a stack over 12 is fitted with its siblings and written without the mark; a second pass finds nothing (C and UTF-8)"

# H21 side by side with the board's heal. mlane: the lane's index.md in HPL; mdoc <dir> <kind>: a marked document in a new folder
mlane() { printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nLane.\n' "$hst" "$hst" > "$HPL/index.md"; }
mdoc() { mkdir -p "$1"; printf -- '---\nschema: 1\nkind: %s\ncreated:  %s\nmodified: %s\n---\nText.\n' "$2" "$hst" "$hst" > "$1/index.md"; bomify "$1/index.md"; }
mcard() { echo "$HPL/c0000000-0000-4000-8000-0000000000$1/index.md"; }
# bare stamps, a retired key dropped with a record, and a CRLF file, as an editor that writes the mark saves it
seed_mark_stamps() { hboard "$1" 1 'config: {show-card-body: 3}'; mlane; local f
  printf 'title: "Bare stamps"\n' | hpcard a1; sed -i '' -E 's/^(created|modified): .*/\1: 2026-10-01T00:00:00Z/' "$(mcard a1)"
  printf 'title: "Retired key"\nmodified-by: someone\n' | hpcard a2
  printf 'title: "CRLF"\n' | hpcard a3; f=$(mcard a3); sed -i '' -E 's/^created: .*/created: 2026-10-01T00:00:00Z/' "$f"; awk '{ printf "%s\r\n", $0 }' "$f" > "$f.new" && mv "$f.new" "$f"
  for f in a1 a2 a3; do bomify "$(mcard $f)"; done; }
seed_mark_root() { hboard "$1" 2 $'config:\n  labels:\n    - {type: size, text: Size, values: [{text: S, rank: 1}]}'; mlane
  printf 'title: "Root priority"\npriority: High\n' | hpcard b1; bomify "$(mcard b1)"; }
seed_mark_board() { hboard "$1" 3 'config: {labels: [{type: size, text: Size, icon: {glyph: ruler}, values: [{text: S, rank: 1}]}]}'; mlane
  printf 'title: "Stale stamp"\nlabels: [{text: S, rank: 9, kind: {type: size, text: Size}}]\n' | hpcard c1; bomify "$1/index.md"; }
seed_mark_stack() { hboard "$1" 4 'config: {show-card-body: 3}'; mkdir -p "$1/aaaa0000-0000-4000-8000-000000000042" "$1/aaaa0000-0000-4000-8000-000000000043"
  lstack "$HPL" Top 1024 20; lstack "$1/aaaa0000-0000-4000-8000-000000000042" Middle 2048 20; lstack "$1/aaaa0000-0000-4000-8000-000000000043" Bottom 3072 3
  bomify "$1/aaaa0000-0000-4000-8000-000000000042/index.md"; }
# a marked comment, card, comment and lane attachment, and relation; each attachment's blob starts with the mark bytes too
seed_mark_docs() { hboard "$1" 5 'config: {show-card-body: 3}'; mlane; printf 'title: "Threads"\n' | hpcard d1; local c a; c=$(dirname "$(mcard d1)")
  mdoc "$c/comments/f5000000-0000-4000-8000-000000000001" comment
  mdoc "$c/relations/b5000000-0000-4000-8000-000000000001" relation
  for a in "$c/attachments/e5000000-0000-4000-8000-000000000001" "$c/comments/f5000000-0000-4000-8000-000000000001/attachments/e5000000-0000-4000-8000-000000000002" \
      "$HPL/attachments/e5000000-0000-4000-8000-000000000003"; do mdoc "$a" attachment; printf 'bytes\n' > "$a/blob.txt"; bomify "$a/blob.txt"; done; }
# mark_pair <name> <seed> <L> <repair lines>: heal_pair under <L>; the port's dry run is that many H21 lines with no skip, every file named
# on one is written without the mark, and a second pass finds nothing. MS: the seed
mark_pair() { local n="$1-$3" out r
  export LC_ALL="$3"; heal_pair "$n" "$2"; MS="$T/$n-seed"
  [ "$(grep -c ": $H21\$" <<<"$HPO")" = "$4" ] && ! grep -q '^skip ' <<<"$HPO" || hfail "$n: want $4 H21 lines and no skip: $HPO"
  while read -r r; do mark_has "$MS/$r" && ! mark_has "$HPS/$r" || hfail "$n: $r is not written without its mark"; done < <(sed -n "s/: $H21\$//p" <<<"$HPO")
  out=$("$HEAL" "$HPS" --ignore-board-copy); [ "$out" = "0 repairs in 0 files" ] || hfail "$n, a second pass: $out"; }
for L in $BOM_LOCALES; do (
  mark_pair mark-stamps seed_mark_stamps "$L" 3
  [ "$(grep -c ': H02 bare-stamp ' <<<"$HPO")" = 3 ] && grep -q "c0000000-0000-4000-8000-0000000000a2/index.md: H04 retired-key " <<<"$HPO" && [ "$(hpn a2)" = 1 ] \
    && [ "$(grep -c $'\r$' "$HPS"/*/c*a3/index.md)" = "$(grep -c '' "$HPS"/*/c*a3/index.md)" ] || hfail "mark-stamps ($L): $HPO"
) done
ok "heal H21: marked cards heal on (bare stamps, a retired key with its record, CRLF endings kept), written without the mark (C and UTF-8)${PAIR:+ (the same call as the board heal v$BHV)}"
for L in $BOM_LOCALES; do (
  mark_pair mark-root seed_mark_root "$L" 1
  grep -q '^index.md: H06 added-definition ' <<<"$HPO" && grep -q 'c0000000-0000-4000-8000-0000000000b1/index.md: H11 root-key ' <<<"$HPO" \
    && grep -q 'type: "priority"' <<<"$(hpc b1)" || hfail "mark-root ($L): $HPO"
  mark_pair mark-board seed_mark_board "$L" 1
  grep -qx "index.md: $H21" <<<"$HPO" && grep -q 'c0000000-0000-4000-8000-0000000000c1/index.md: H13 stale-label ' <<<"$HPO" || hfail "mark-board ($L): $HPO"
  mark_pair mark-stack seed_mark_stack "$L" 1
  grep -qx "aaaa0000-0000-4000-8000-000000000042/index.md: $H21" <<<"$HPO" && [ "$(grep -c ': H20 stack-weights ' <<<"$HPO")" = 3 ] || hfail "mark-stack ($L): $HPO"
) done
ok "heal H21: a marked card with a root priority key, a marked board index.md whose definitions re-stamp a card, and a marked lane in a stack over 12 (C and UTF-8)${PAIR:+ (the same call as the board heal v$BHV)}"
for L in $BOM_LOCALES; do (
  mark_pair mark-docs seed_mark_docs "$L" 5
  grep -qx '5 repairs in 5 files' <<<"${HPO% (dry run*}" || hfail "mark-docs ($L): $HPO"
  n=0; while read -r f; do r="${f#"$MS/"}"; cmp -s "$f" "$HPS/$r" || hfail "mark-docs ($L): the blob $r changed"
    [ -z "$PAIR" ] || cmp -s "$f" "$T/mark-docs-$L-board/$r" || hfail "mark-docs ($L): the board heal changed the blob $r"; n=$((n + 1)); done < <(find "$MS" -name blob.txt)
  [ "$n" = 3 ] || hfail "mark-docs: $n blobs"
  # heal_tree leaves out comments/: the comment and its attachment are compared here
  [ -z "$PAIR" ] || diff -r "$HPS" "$T/mark-docs-$L-board" -x .plugin.lanework-signature || hfail "mark-docs ($L): the healed boards differ"
) done
ok "heal H21: a marked comment, relation, and card, comment and lane attachment index.md lose the mark; an attachment's file keeps its bytes (C and UTF-8)${PAIR:+ (as the board heal v$BHV)}"
# a marked file the heal can't read gets no H21 line and is never written: a card whose frontmatter does not parse (its H21 is taken back
# with its other lines), and a lane and a card that are not UTF-8, the position counted after the mark. Not heal_pair: its sed can't read them
seed_mark_bad() { hboard "$1" 6 'config: {show-card-body: 3}'; local l="$1/aaaa0000-0000-4000-8000-000000000062" f; mkdir -p "$l"
  printf -- '---\nschema: 1\nkind: lane\ntitle: "Not UTF-8 \377"\norder: 2048\n---\nLane.\n' > "$l/index.md"; mlane
  printf 'title: "Unclosed list"\nlabels: [{text: a\n' | hpcard e1
  printf 'title: "Not UTF-8 \377"\n' | hpcard e2
  for f in "$l/index.md" "$(mcard e1)" "$(mcard e2)"; do bomify "$f"; done; }
seed_mark_bad "$T/mark-bad-seed"
for L in $BOM_LOCALES; do (
  export LC_ALL="$L"; B="$T/mark-bad-$L"; cp -R "$T/mark-bad-seed" "$B"; s0=$(sum "$B"); out=$("$HEAL" "$B" --ignore-board-copy)
  at=$(python3 -c 'import sys; print(open(sys.argv[1], "rb").read().index(b"\xff") - 3)' "$B/aaaa0000-0000-4000-8000-000000000062/index.md")
  grep -q "^skip aaaa0000-0000-4000-8000-000000000062/index.md: unreadable: .* in position $at: " <<<"$out" \
    && grep -q "c0000000-0000-4000-8000-0000000000e1/index.md: frontmatter does not parse (" <<<"$out" && grep -q "c0000000-0000-4000-8000-0000000000e2/index.md: unreadable: " <<<"$out" \
    && ! grep -q ' H21 ' <<<"$out" && grep -qx '0 repairs in 0 files' <<<"$out" || hfail "mark-bad ($L), position $at: $out"
  "$HEAL" "$B" --apply --name fixer --model test --ignore-board-copy >/dev/null; [ "$(sum "$B")" = "$s0" ] || hfail "mark-bad ($L): --apply wrote"
  if [ -n "$PAIR" ]; then P="$T/mark-bad-$L-board"; cp -R "$T/mark-bad-seed" "$P"; s1=$(sum "$P")
    [ "$(python3 "$BHEAL" "$P")" = "$out" ] || { diff <(echo "$out") <(python3 "$BHEAL" "$P"); hfail "mark-bad ($L): the dry runs differ"; }
    python3 "$BHEAL" "$P" --apply --name fixer --model test >/dev/null; [ "$(sum "$P")" = "$s1" ] || hfail "mark-bad ($L): the board heal wrote"
  fi
) done
ok "heal H21: a marked file that does not parse or is not UTF-8 gets no H21 line and is never written (C and UTF-8)${PAIR:+ (the same call as the board heal v$BHV)}"
S0=$(sum "$AN"); rc=0; "$HEAL" "$AN" --apply >/dev/null 2>"$T/an.err" || rc=$?
[ "$rc" = 64 ] && [ "$(tail -1 "$T/an.err")" = "heal-board: --apply needs --model (the record names who healed)" ] && [ "$S0" = "$(sum "$AN")" ] || hfail "--apply with no --model: rc $rc, $(cat "$T/an.err")"
ok "heal-board.py --apply with no --model exits 64, writes nothing and says the record names who healed"
}

sec_discovery() {
# discovery: found, file, settle, park
D="$T/Sync: v2 Discovery.lanework"
"$SK/discovery/scripts/found-discovery-board.sh" "$D" --model smoke >/dev/null; mkguide "$D" 130
grep -q '^title: "Sync: v2 Discovery"$' "$D/index.md" && grep -q '^Discovery on Sync: v2:' <(sed -n '/^# /,$p' "$D/index.md" | sed -n 3p)
[ "$(grep -l '^icon: ' "$D"/*/index.md | grep -c .)" -eq 6 ] && grep -qx 'icon: {glyph: questionmark.bubble, color: smokey-tangerine}' "$(grep -l '^title: "Asked"$' "$D"/*/index.md)"
ok "discovery founded; colon title quoted; topic rendered; lanes carry icons"
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/q1.md"
printf 'Where does it run?\n\n## Options\n\n- A: app\n- B: service\n\n## Recommended\n\nA. No server.\n' > "$T/q2.md"
O1=$("$SK/discovery/scripts/file-question.sh" "$D" "Pricing" --round 1 --body "$T/q1.md" --model smoke 2>&1)
O2=$("$SK/discovery/scripts/file-question.sh" "$D" "Engine: placement" --round 1 --body "$T/q2.md" --depends "[Q1](lanework://x/y)" --model smoke 2>&1)
grep -q 'lint-ask warning\|warning: no lint-ask.sh' <<<"$O1$O2" && { echo "$O1$O2"; exit 1; }
C1=$(head -1 <<<"$O1" | sed 's#.*/##'); A1=$(sed -n 's/^ask comment //p' <<<"$O1"); C2=$(head -1 <<<"$O2" | sed 's#.*/##'); A2=$(sed -n 's/^ask comment //p' <<<"$O2")
grep -q '^title: "Engine: placement"$' "$D"/*/"$C2"/index.md && grep -qx 'cite-as: Q2' "$D"/*/"$C2"/index.md && grep -qx 'cite Q2' <<<"$O2"; ok "Q1, Q2 filed, cited, asks lint clean"
printf '**2026-09-27**: A, as recommended.\n' > "$T/r1.md"; printf '**Owner ruled off the board.**\n\n> A.\n\n**Given**: chat, 2026-09-27\n' > "$T/rec.md"
# refusal: a record with no quote or no Given line writes nothing, exit 2
printf '**Owner answered in chat.** "A."\n' > "$T/rec-old.md"; CF1b="$(ls "$D"/*/"$C1"/index.md)"; SUMB=$(cksum < "$CF1b"); NCB=$(ls "$(dirname "$CF1b")/comments" | wc -l)
set +e; "$SK/discovery/scripts/settle-question.sh" "$D" "$C1" --ruling "$T/r1.md" --record "$T/rec-old.md" --model smoke >/dev/null 2>&1; RC=$?; set -e
CF1b="$(ls "$D"/*/"$C1"/index.md)"; [ "$RC" = 2 ] && [ "$(cksum < "$CF1b")" = "$SUMB" ] && [ "$(ls "$(dirname "$CF1b")/comments" | wc -l)" = "$NCB" ] || { echo "settle-question accepted an unquoted record (rc $RC) or wrote something"; exit 1; }
ok "settle-question refuses a record with no quote or Given line, writes nothing"
# several people, past 120 characters: the compact form writes waiting as a block (lanework/scripts/lib.sh compact_fm, the heal's H17)
CF1="$(ls "$D"/*/"$C1"/index.md)"; perl -0pi -e 's/^waiting: \{for: [^,]*, since: ([^,]*), comment: ([^}]*)\}\n/waiting:\n  for: [owner, bobsmith, carol, dave]\n  since: $1\n  comment: $2\n/m' "$CF1"; grep -q '^  for: \[owner, bobsmith, carol, dave\]$' "$CF1"
"$SK/discovery/scripts/settle-question.sh" "$D" "$C1" --ruling "$T/r1.md" --record "$T/rec.md" --reply "$A1" --model smoke >/dev/null
CF1="$(ls "$D"/*/"$C1"/index.md)"; { ! grep -q -E '^(waiting:|  (for|since|comment):)' "$CF1" && fm_parses "$CF1" && grep -q "in-reply-to: $A1" "$D"/*/"$C1"/comments/*/index.md; } \
  || { echo "settle-question left waiting, or its block lines, or a frontmatter that does not parse:"; head -12 "$CF1"; exit 1; }
LW=$("$SK/work/scripts/lint-waiting-clears.sh" "$D" 2>&1 || true); grep -q "^QUOTED $C1 $A1\$" <<<"$LW" || { echo "chat record not QUOTED: $LW"; exit 1; }
ok "settled with chat record in reply to the ask, read QUOTED by the waiting-clear lint, a block-form list waiting dropped whole"
# waiting set, no --record, no owner comment after the ask: settle and park both refused, exit 1, nothing written, the message names --record
CF2="$(ls "$D"/*/"$C2"/index.md)"; S2B=$(sum "$D")
for to in settled parked; do
  RC=0; "$SK/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --to "$to" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
  [ "$RC" = 1 ] && grep -q -- '--record' "$T/err.txt" && [ "$(sum "$D")" = "$S2B" ] || { echo "settle --to $to with waiting and no record: rc $RC, or no --record in the message, or the board changed"; cat "$T/err.txt"; exit 1; }
done
ok "settle-question refuses to clear waiting with no record and no owner answer (settled and parked): exit 1, message names --record, nothing written"
# the NO-QUOTE line the lint prints is read by settle-question.sh at field 3: a record that answers another ask is refused naming this card's ask
S2B=$(sum "$D"); RC=0; "$SK/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --record "$T/rec.md" --reply "$A1" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
[ "$RC" = 1 ] && grep -q "newest ask is $A2" "$T/err.txt" && [ "$(sum "$D")" = "$S2B" ] || { echo "settle-question on a record for another ask: want rc 1 naming ask $A2, nothing written (rc $RC)"; cat "$T/err.txt"; exit 1; }
ok "settle-question.sh reads the ask id as field 3 of the lint's NO-QUOTE line (a record answering another ask is refused naming the right ask)"
# --record with a --reply that is not the newest ask: the lint would read NO-QUOTE, so refused, nothing written
RC=0; "$SK/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --to parked --record "$T/rec.md" --reply "$A1" --model smoke >/dev/null 2>&1 || RC=$?
[ "$RC" = 1 ] && [ "$(sum "$D")" = "$S2B" ] || { echo "settle with a record in reply to another ask: rc $RC, or the board changed"; exit 1; }
ok "settle-question refuses a record in reply to an ask other than the card's newest: exit 1, nothing written"
# a waiting-clear lint that exits 2 (it could not read the board) is a failure whatever its text says: refused, nothing written
SKSTUB="$T/skstub"; cp -R "$SK" "$SKSTUB"; printf '#!/bin/bash\necho "QUOTED x y"; echo "QUOTED 1, NO-QUOTE 0"; exit 2\n' > "$SKSTUB/work/scripts/lint-waiting-clears.sh"
RC=0; "$SKSTUB/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --to parked --record "$T/rec.md" --reply "$A2" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
[ "$RC" = 1 ] && grep -q 'lint-waiting-clears.sh failed' "$T/err.txt" && [ "$(sum "$D")" = "$S2B" ] || { echo "settle with a lint exiting 2: want exit 1 and nothing written, got rc $RC"; cat "$T/err.txt"; exit 1; }
ok "settle-question treats a waiting-clear lint exit of 2 as failed even when its output reads QUOTED: exit 1, nothing written"
# refusal text names the newest ask and the real causes: a bare > quote and the right --reply
printf '**Owner ruled off the board.**\n\n>\n\n**Given**: chat, 2026-09-27\n' > "$T/rec-bare.md"
RC=0; "$SK/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --to parked --record "$T/rec-bare.md" --reply "$A2" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
[ "$RC" = 1 ] && grep -q "$A2" "$T/err.txt" && grep -q 'fence' "$T/err.txt" && [ "$(sum "$D")" = "$S2B" ] || { echo "bare > record: want exit 1, the newest ask id and 'fence', nothing written; got rc $RC"; cat "$T/err.txt"; exit 1; }
RC=0; "$SK/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --to parked --record "$T/rec.md" --reply "$A1" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
[ "$RC" = 1 ] && grep -q "$A2" "$T/err.txt" && ! grep -q "$A1" "$T/err.txt" || { echo "stale --reply: the message must name the newest ask $A2, not $A1"; cat "$T/err.txt"; exit 1; }
ok "settle-question refusal names the newest ask's id and the fence cause, not the passed --reply"
# the ask key: with `waiting` gone, the newest ask is a comment with the key; a key-less `@` one is none
hf_settle() { local g="$1" B="$T/HF$1$2 Discovery.lanework" cid ask f o rc=0   # a question whose waiting was cleared, settled with a record
  "$SK/discovery/scripts/found-discovery-board.sh" "$B" --model smoke >/dev/null; mkguide "$B" 130; mkguide "$B" "$g"
  o=$("$SK/discovery/scripts/file-question.sh" "$B" "Pricing" --round 1 --body "$T/q1.md" --model smoke 2>&1); cid=$(head -1 <<<"$o" | sed 's#.*/##'); ask=$(sed -n 's/^ask comment //p' <<<"$o")
  f=$(ls "$B"/*/"$cid"/comments/"$ask"/index.md)
  case "$2" in
    keyless) perl -0pi -e 's/\nask:\n(  .*\n)*/\n/; s/\n---\n(?!.*\n---\n)/\n---\n\@anyone /s' "$f" ;;   # the key dropped, the body led by a handle
    key) grep -q '^ask:' "$f" || { echo "hf_settle: file-question on v$g wrote no key"; exit 1; } ;;
  esac
  perl -0pi -e 's/^waiting: [^\n]*\n//m' "$B"/*/"$cid"/index.md
  "$SK/discovery/scripts/settle-question.sh" "$B" "$cid" --ruling "$T/r1.md" --record "$T/rec.md" --model smoke >/dev/null 2>"$T/err.txt" || rc=$?
  HFRC=$rc; HFASK=$ask; HFREC=$(cat "$B"/*/"$cid"/comments/*/index.md 2>/dev/null | grep -c "^in-reply-to: $ask\$" || true); }
hf_settle 130 key; [ "$HFRC" = 0 ] && [ "$HFREC" = 1 ] || { echo "settle-question on v130: want the record in reply to the keyed ask (rc $HFRC, replies $HFREC)"; cat "$T/err.txt"; exit 1; }
hf_settle 130 keyless; [ "$HFRC" = 0 ] && [ "$HFREC" = 0 ] || { echo "settle-question on v130: a key-less @ comment is no ask (rc $HFRC, replies $HFREC)"; cat "$T/err.txt"; exit 1; }
ok "settle-question finds the newest ask by its key on a v130 board; a key-less @ comment is no ask"
# a newer key-less `@` comment after a keyed ask, waiting cleared: the floor and the staged lint read the same guide file (CLAUDE.md with no stamp, AGENTS.md at 130)
hf_settle2() { local mode="$1" B="$T/HF2$1 Discovery.lanework" cid ask f o rc=0 nd at
  "$SK/discovery/scripts/found-discovery-board.sh" "$B" --model smoke >/dev/null; mkguide "$B" 130; mkguide "$B" 130
  if [ "$mode" = split ]; then mv "$B/CLAUDE.md" "$B/AGENTS.md"; printf 'No stamp here.\n' > "$B/CLAUDE.md"; fi
  o=$("$SK/discovery/scripts/file-question.sh" "$B" "Pricing" --round 1 --body "$T/q1.md" --model smoke 2>&1); cid=$(head -1 <<<"$o" | sed 's#.*/##'); ask=$(sed -n 's/^ask comment //p' <<<"$o")
  perl -0pi -e 's/^waiting: [^\n]*\n//m' "$B"/*/"$cid"/index.md
  nd="$(dirname "$(ls "$B"/*/"$cid"/index.md)")/comments/$(uuidgen | tr A-Z a-z)"; mkdir -p "$nd"; at=$(date -u -v+1M +%FT%TZ)
  printf -- '---\nschema: 1\nkind: comment\ncreated: {at: %s, by: {name: claude, kind: agent, model: x}}\n---\n@anyone Which price?\n\n- A: free\n- B: paid\n- Recap: Explain this in plain terms first\n' "$at" > "$nd/index.md"
  rd="$(dirname "$nd")/$(uuidgen | tr A-Z a-z)"; mkdir -p "$rd"; printf -- '---\nschema: 1\nkind: comment\ncreated: {at: %s}\n---\nRecap: Explain this in plain terms first\n' "$(date -u -v+2M +%FT%TZ)" > "$rd/index.md"   # the click that lets the lint run
  "$SK/discovery/scripts/settle-question.sh" "$B" "$cid" --ruling "$T/r1.md" --record "$T/rec.md" --model smoke >/dev/null 2>"$T/err.txt" || rc=$?
  HFRC=$rc; HFREC=$(cat "$B"/*/"$cid"/comments/*/index.md 2>/dev/null | grep -c "^in-reply-to: $ask\$" || true); }
hf_settle2 plain; [ "$HFRC" = 0 ] && [ "$HFREC" = 1 ] || { echo "settle-question, CLAUDE.md at 130: want the record in reply to the keyed ask (rc $HFRC, replies $HFREC)"; cat "$T/err.txt"; exit 1; }
hf_settle2 split; [ "$HFRC" = 0 ] && [ "$HFREC" = 1 ] || { echo "settle-question, CLAUDE.md without a stamp and AGENTS.md at 130: want the record in reply to the keyed ask (rc $HFRC, replies $HFREC)"; cat "$T/err.txt"; exit 1; }
ok "settle-question reads the floor and the staged lint from the same guide file: at 130 (CLAUDE.md, or AGENTS.md behind an unstamped CLAUDE.md) a newer key-less @ comment is no ask, and the record answers the keyed one"
# both guide files unreadable (stamp 130): no readable version number, refused at the floor (lib.sh guide_floor), nothing written
if [ "$(id -u)" = 0 ]; then echo "# skip: guide files at mode 000 (running as root reads them)"
else B="$T/HFU Discovery.lanework"; rc=0; "$SK/discovery/scripts/found-discovery-board.sh" "$B" --model smoke >/dev/null; mkguide "$B" 130; mkguide "$B" 130; cp "$B/CLAUDE.md" "$B/AGENTS.md"
  o=$("$SK/discovery/scripts/file-question.sh" "$B" "Pricing" --round 1 --body "$T/q1.md" --model smoke 2>&1); cid=$(head -1 <<<"$o" | sed 's#.*/##')
  chmod 000 "$B/CLAUDE.md" "$B/AGENTS.md"; S0=$(find "$B" -type f -not -name CLAUDE.md -not -name AGENTS.md -print0 | sort -z | xargs -0 shasum | shasum)
  "$SK/discovery/scripts/settle-question.sh" "$B" "$cid" --ruling "$T/r1.md" --record "$T/rec.md" --model smoke >/dev/null 2>"$T/err.txt" || rc=$?
  chmod 644 "$B/CLAUDE.md" "$B/AGENTS.md"
  [ "$rc" = 1 ] && grep -q 'no readable version number' "$T/err.txt" && [ "$S0" = "$(find "$B" -type f -not -name CLAUDE.md -not -name AGENTS.md -print0 | sort -z | xargs -0 shasum | shasum)" ] \
    || { echo "settle-question, both guide files unreadable: want exit 1 at the floor, nothing written (rc $rc)"; cat "$T/err.txt"; exit 1; }
  ok "settle-question with both guide files unreadable: refused at the floor (no readable version number), nothing written"
fi
# keyed candidates with no UTC stamp beside a live ask: the settle succeeds with nothing on stderr
B="$T/HF3 Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$B" --model smoke >/dev/null; mkguide "$B" 130; mkguide "$B" 130
o=$("$SK/discovery/scripts/file-question.sh" "$B" "Pricing" --round 1 --body "$T/q1.md" --model smoke 2>&1); cid=$(head -1 <<<"$o" | sed 's#.*/##'); ask=$(sed -n 's/^ask comment //p' <<<"$o")
for st in '{by: {name: claude, kind: agent, model: x}}' '{at: 2026-12-01T10:00:00+01:00, by: {name: claude, kind: agent, model: x}}'; do
  nd="$(dirname "$(ls "$B"/*/"$cid"/index.md)")/comments/$(uuidgen | tr A-Z a-z)"; mkdir -p "$nd"
  printf -- '---\nschema: 1\nkind: comment\ncreated: %s\nask:\n  for: anyone\n---\nWhich price?\n' "$st" > "$nd/index.md"
done
RC=0; "$SK/discovery/scripts/settle-question.sh" "$B" "$cid" --ruling "$T/r1.md" --record "$T/rec.md" --reply "$ask" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
[ "$RC" = 0 ] && [ ! -s "$T/err.txt" ] || { echo "settle-question with unstamped keyed candidates: want rc 0 and no stderr (rc $RC)"; cat "$T/err.txt"; exit 1; }
ok "settle-question on a v130 board settles with keyed comments that have an offset stamp or no created.at beside the ask: exit 0, nothing on stderr"
# only each comment's index.md is staged for the lint (the stub refuses with NO-QUOTE, so nothing is written)
SKL="$T/sklist"; rm -rf "$SKL"; cp -R "$SK" "$SKL"; LS="$SKL/work/scripts/lint-waiting-clears.sh"
printf '#!/bin/bash\nfind "$1" > "%s/listing.txt"\necho "NO-QUOTE x y"; exit 1\n' "$T" > "$LS"; chmod +x "$LS"
ATT="$(dirname "$CF2")/comments/$A2/attachments/aaaaaaaa-0000-4000-8000-000000000000"; mkdir -p "$ATT"; echo blob > "$ATT/blob.txt"
S2B=$(sum "$D")
RC=0; "$SKL/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --to parked --record "$T/rec.md" --reply "$A2" --model smoke >/dev/null 2>&1 || RC=$?
[ "$RC" = 1 ] && grep -q "comments/$A2/index.md" "$T/listing.txt" && ! grep -q attachments "$T/listing.txt" || { echo "staged lint input: want each comment's index.md and no attachments (rc $RC)"; cat "$T/listing.txt"; exit 1; }
rm -rf "$(dirname "$ATT")"; S2B=$(sum "$D")
ok "settle-question stages only each comment's index.md for the waiting-clear lint, no attachments"
# a present lint that is not executable is not called missing, and an absent one is
chmod -x "$LS"
RC=0; "$SKL/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --to parked --record "$T/rec.md" --reply "$A2" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
[ "$RC" = 1 ] && grep -q 'not executable' "$T/err.txt" && ! grep -q 'missing' "$T/err.txt" && [ "$(sum "$D")" = "$S2B" ] || { echo "non-executable lint: want exit 1, 'not executable', not 'missing'; got rc $RC"; cat "$T/err.txt"; exit 1; }
rm -f "$LS"
RC=0; "$SKL/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r1.md" --to parked --record "$T/rec.md" --reply "$A2" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
[ "$RC" = 1 ] && grep -q 'missing' "$T/err.txt" && [ "$(sum "$D")" = "$S2B" ] || { echo "absent lint: want exit 1 and 'missing'; got rc $RC"; cat "$T/err.txt"; exit 1; }
ok "settle-question says 'not executable' for a present lint without the x bit and 'missing' for an absent one, nothing written"
grep 'owner answer' "$SK/discovery/references/rounds.md" | grep -q 'Recap' || { echo "rounds.md lost the Recap rule beside 'owner answer'"; exit 1; }
ok "rounds.md says a Recap: click is not an owner answer"
# a Recap: click is not an owner answer: refused with no --record, an answer before or after it still counts (own board, own questions)
R="$T/Recap Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$R" --model smoke >/dev/null; mkguide "$R" 130
rq() { local o; o=$("$SK/discovery/scripts/file-question.sh" "$R" "$1" --round 1 --body "$T/q1.md" --model smoke 2>&1) || return; o=${o%%$'\n'*}; printf '%s\n' "${o##*/}"; }
rcard() { ls -d "$R"/*/"$1"; }
RA=$(rq "Click only"); RB=$(rq "Click then answer"); RC_=$(rq "Click then record"); RD=$(rq "Recapitulate")
owner_comment "$(rcard "$RA")" "Recap: Explain this in plain terms first"
owner_comment "$(rcard "$RB")" "Recap: Explain this in plain terms first"; owner_comment "$(rcard "$RB")" "A."
owner_comment "$(rcard "$RC_")" "Recap: Explain this in plain terms first"
owner_comment "$(rcard "$RD")" "Recapitulate: A."
SR=$(sum "$R")
RC=0; "$SK/discovery/scripts/settle-question.sh" "$R" "$RA" --ruling "$T/r1.md" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
[ "$RC" = 1 ] && grep -q -- '--record' "$T/err.txt" && [ "$(sum "$R")" = "$SR" ] || { echo "settle on a Recap: click alone: want exit 1, --record in the message, nothing written; got rc $RC"; cat "$T/err.txt"; exit 1; }
ok "settle-question refuses a waiting card whose only owner comment is a Recap: click: exit 1, message names --record, nothing written"
"$SK/discovery/scripts/settle-question.sh" "$R" "$RB" --ruling "$T/r1.md" --model smoke >/dev/null
ok "settle-question settles when a real owner answer follows the Recap: click"
"$SK/discovery/scripts/settle-question.sh" "$R" "$RC_" --ruling "$T/r1.md" --record "$T/rec.md" --model smoke >/dev/null
ok "settle-question settles a card with only a Recap: click when --record quotes the owner"
"$SK/discovery/scripts/settle-question.sh" "$R" "$RD" --ruling "$T/r1.md" --model smoke >/dev/null
ok "settle-question counts Recapitulate: A. (not the Recap: prefix) as an answer"
# Recap: click edges: a BOM before the frontmatter or the body line, a 200 KB click, waiting cleared after a click, an agent comment starting Recap:
rclick() { local d="$1/comments/$(uuidgen | tr A-Z a-z)" at; at=$(date -u -v+5S +%FT%TZ); mkdir -p "$d"   # rclick <card dir> <before frontmatter> <before body line> <body>: an owner comment
  printf -- '%s---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: {name: owner, kind: human}}\nmodified: {at: %s, by: {name: owner, kind: human}}\n---\n%s%s\n' "$2" "$at" "$at" "$3" "$4" > "$d/index.md"; }
# agent_recap <card dir> <body>: an agent comment in reply to the card's ask whose body starts Recap: and holds a quote and a Given line
agent_recap() { local d="$1/comments/$(uuidgen | tr A-Z a-z)" at ask; at=$(date -u -v+5S +%FT%TZ); mkdir -p "$d"; ask=$(sed -n 's/^waiting:.*comment: "\{0,1\}\([0-9a-f-]*\).*/\1/p' "$1/index.md" | head -1)
  printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: {name: claude, kind: agent, model: smoke}}\nmodified: {at: %s, by: {name: claude, kind: agent, model: smoke}}\nin-reply-to: %s\n---\n%s\n\n> Go with A.\n\n**Given**: chat, 2026-11-22\n' "$at" "$at" "$ask" "$2" > "$d/index.md"; }
BOM=$(printf '\xef\xbb\xbf'); CLK="Recap: Explain this in plain terms first"
RE=$(rq "Click BOM frontmatter"); RF=$(rq "Click BOM body"); RG=$(rq "Click 200KB"); RH=$(rq "Click waiting cleared"); RJ=$(rq "BOM answer")
rclick "$(rcard "$RE")" "$BOM" "" "$CLK"
rclick "$(rcard "$RF")" "" "$BOM" "$CLK"
{ rclick "$(rcard "$RG")" "" "" "$CLK"; f=$(ls "$(rcard "$RG")"/comments/*/index.md | tail -1); head -c 200000 /dev/zero | tr "\0" x | { echo; cat; } >> "$f"; echo >> "$f"; }
rclick "$(rcard "$RH")" "" "" "$CLK"
perl -0pi -e 's/^waiting: [^\n]*\n//m' "$(rcard "$RH")/index.md"; ! grep -q '^waiting:' "$(rcard "$RH")/index.md"
rclick "$(rcard "$RJ")" "$BOM" "" "A real answer behind a BOM"
SR=$(sum "$R")
refuses_click() { RC=0; "$SK/discovery/scripts/settle-question.sh" "$R" "$1" --ruling "$T/r1.md" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
  [ "$RC" = 1 ] && grep -q -- '--record' "$T/err.txt" && [ "$(sum "$R")" = "$SR" ] || { echo "settle on a lone Recap: click ($2): want exit 1, --record in the message, nothing written; got rc $RC"; cat "$T/err.txt"; exit 1; }; }
refuses_click "$RE" "BOM before the frontmatter"; ok "settle-question refuses a lone Recap: click saved with a BOM before the frontmatter: exit 1, message names --record, nothing written"
refuses_click "$RF" "BOM before the body line"; ok "settle-question refuses a lone Recap: click saved with a BOM before the body line: exit 1, message names --record, nothing written"
refuses_click "$RG" "200 KB comment"; ok "settle-question refuses a lone Recap: click in a 200 KB comment: exit 1, message names --record, nothing written"
refuses_click "$RH" "waiting cleared"; ok "settle-question refuses a lone Recap: click once waiting is cleared: exit 1, message names --record, nothing written"
# waiting cleared after a click, --record with no --reply: settles, the record in reply to the ask
RM=$(rq "Click cleared record"); rclick "$(rcard "$RM")" "" "" "$CLK"; RMASK=$(sed -n 's/^waiting:.*comment: "\{0,1\}\([0-9a-f-]*\).*/\1/p' "$(rcard "$RM")/index.md" | head -1)
perl -0pi -e 's/^waiting: [^\n]*\n//m' "$(rcard "$RM")/index.md"; [ -n "$RMASK" ] && ! grep -q '^waiting:' "$(rcard "$RM")/index.md"
"$SK/discovery/scripts/settle-question.sh" "$R" "$RM" --ruling "$T/r1.md" --record "$T/rec.md" --model smoke >/dev/null || { echo "settle with waiting cleared after a click and --record, no --reply: refused"; exit 1; }
grep -q "^in-reply-to: $RMASK" "$R"/*/"$RM"/comments/*/index.md && [ "$(grep -m1 '^title:' "$(dirname "$(dirname "$(ls "$R"/*/"$RM"/index.md)")")/index.md")" = 'title: "Settled"' ] || { echo "record not in reply to the ask $RMASK, or the card is not in Settled"; exit 1; }
ok "settle-question settles a click card whose waiting was cleared on --record alone: the record in reply to the ask, card in Settled"
# waiting cleared, a real owner answer after the ask still settles (a BOM before an answer does not make it a click)
"$SK/discovery/scripts/settle-question.sh" "$R" "$RJ" --ruling "$T/r1.md" --model smoke >/dev/null
ok "settle-question settles on a real owner answer that starts with a BOM"
owner_comment "$(rcard "$RH")" "A."; "$SK/discovery/scripts/settle-question.sh" "$R" "$RH" --ruling "$T/r1.md" --model smoke >/dev/null
ok "settle-question settles a card whose waiting was cleared once a real owner answer follows the click"
# who wrote it decides (created.by): an agent comment starting Recap: that holds a quote and a Given line is the card's record, not a click
RK=$(rq "Agent Recap record"); RL=$(rq "Agent Recap and owner answer")
agent_recap "$(rcard "$RK")" "Recap: the owner chose A"
agent_recap "$(rcard "$RL")" "Recap: the owner chose A"; owner_comment "$(rcard "$RL")" "A."
"$SK/discovery/scripts/settle-question.sh" "$R" "$RK" --ruling "$T/r1.md" --model smoke >/dev/null
ok "settle-question settles on an agent-authored Recap: comment that quotes the owner (QUOTED), not read as a click"
"$SK/discovery/scripts/settle-question.sh" "$R" "$RL" --ruling "$T/r1.md" --model smoke >/dev/null
ok "settle-question settles a card with an agent Recap: comment beside a real owner answer"
# an Add Context click (a human comment, the fixed body, in reply to an agent record that carries no ask key) is no owner answer, as a Recap: click is none
# ctx_click <card dir> [<body>]: an agent record in reply to the card's ask, then a human comment in reply to that record
ctx_click() { local c="$1" body="${2:-Context: Add the context this record leaves out}" a1 a2 ask rid cid; a1=$(date -u -v+5S +%FT%TZ); a2=$(date -u -v+6S +%FT%TZ)
  ask=$(sed -n 's/^waiting:.*comment: "\{0,1\}\([0-9a-f-]*\).*/\1/p' "$c/index.md" | head -1); [ -n "$ask" ] || ask=$(basename "$(ls -d "$c"/comments/*/ | head -1)")
  rid=$(uuidgen | tr A-Z a-z); cid=$(uuidgen | tr A-Z a-z); mkdir -p "$c/comments/$rid" "$c/comments/$cid"
  printf -- '---\nschema: 1\nkind: comment\nin-reply-to: %s\ncreated:  {at: %s, by: {name: claude, kind: agent, model: smoke}}\nmodified: {at: %s, by: {name: claude, kind: agent, model: smoke}}\n---\nA record the owner may want more of.\n' "$ask" "$a1" "$a1" > "$c/comments/$rid/index.md"
  printf -- '---\nschema: 1\nkind: comment\nin-reply-to: %s\ncreated:  {at: %s, by: {name: owner, kind: human}}\nmodified: {at: %s, by: {name: owner, kind: human}}\n---\n%s\n' "$rid" "$a2" "$a2" "$body" > "$c/comments/$cid/index.md"; }
RX1=$(rq "Context click, waiting set"); RX2=$(rq "Context click, waiting cleared"); RX3=$(rq "Context click, then a record"); RX4=$(rq "Context body, extra word")
for x in $RX1 $RX2 $RX3 $RX4; do ctx_click "$(rcard "$x")"; done
ctx_click "$(rcard "$RX4")" "Context: Add the context this record leaves out, please"
for x in $RX2 $RX3; do perl -0pi -e 's/^waiting: [^\n]*\n//m' "$(rcard "$x")/index.md"; ! grep -q '^waiting:' "$(rcard "$x")/index.md"; done
SR=$(sum "$R")
for x in "$RX1:waiting set" "$RX2:waiting cleared"; do
  RC=0; "$SK/discovery/scripts/settle-question.sh" "$R" "${x%%:*}" --ruling "$T/r1.md" --model smoke >/dev/null 2>"$T/err.txt" || RC=$?
  [ "$RC" = 1 ] && grep -q -- '--record' "$T/err.txt" && [ "$(sum "$R")" = "$SR" ] || { echo "settle on a lone Add Context click (${x#*:}): want exit 1, --record in the message, nothing written; got rc $RC"; cat "$T/err.txt"; exit 1; }
done
ok "settle-question refuses a card whose only later human comment is an Add Context click, waiting set or cleared: exit 1, message names --record, nothing written"
"$SK/discovery/scripts/settle-question.sh" "$R" "$RX3" --ruling "$T/r1.md" --record "$T/rec.md" --model smoke >/dev/null || { echo "settle with an Add Context click and --record: refused"; exit 1; }
ok "settle-question settles a card with an Add Context click when --record quotes the owner"
# the same body with one extra word is an ordinary owner comment: it answers the ask, so the card settles
"$SK/discovery/scripts/settle-question.sh" "$R" "$RX4" --ruling "$T/r1.md" --model smoke >/dev/null || { echo "settle with an owner comment that only resembles the click: refused"; exit 1; }
ok "settle-question counts a comment with the click body plus one more word as an owner answer"
# --record with no --reply, CRLF line ends: in reply to waiting.comment, written LF, read QUOTED
printf '**Owner ruled off the board.**\r\n\r\n> Later.\r\n\r\n**Given**: chat, 2026-09-27\r\n' > "$T/rec-crlf.md"; printf '**2026-09-27**: Parked. "Later."\r\n' > "$T/r-crlf.md"
"$SK/discovery/scripts/settle-question.sh" "$D" "$C2" --ruling "$T/r-crlf.md" --to parked --record "$T/rec-crlf.md" --model smoke >/dev/null
CF2="$(ls "$D"/*/"$C2"/index.md)"; RF2=$(grep -l '^> Later.' "$D"/*/"$C2"/comments/*/index.md)
{ [ "$(grep -l '^title: "Parked"$' "$(dirname "$(dirname "$CF2")")/index.md")" ] && grep -qx "in-reply-to: $A2" "$RF2" && ! grep -q $'\r' "$RF2" && ! grep -q $'\r' "$CF2"; } \
  || { echo "record with no --reply not in reply to waiting.comment, or CRLF left in the record or ruling:"; cat -v "$RF2"; exit 1; }
LW=$("$SK/work/scripts/lint-waiting-clears.sh" "$D" 2>&1 || true); grep -q "^QUOTED $C2 $A2\$" <<<"$LW" || { echo "record with no --reply not QUOTED: $LW"; exit 1; }
ok "parked with a CRLF record and no --reply: in reply to waiting.comment, record and ruling written LF, read QUOTED by the waiting-clear lint"
validate "$D" >/dev/null; ok "discovery board validates"

# discovery: Decisions lane founded in order, record + status kinds declared, file-record.sh files ADR and PDR cards
lane_order() { sed -n 's/^order: //p' "$(grep -l "^title: \"$1\"\$" "$D"/*/index.md | head -1)"; }
[ "$(lane_order Settled)" = 4096 ] && [ "$(lane_order Decisions)" = 4608 ] && [ "$(lane_order Parked)" = 5120 ] || { echo "Decisions lane missing or out of order"; exit 1; }
ok "Decisions lane founded at 4608, between Settled and Parked"
DF=$(flowed "$D/index.md"); { grep -q '{type: round, text: Round, single: true}' <<<"$DF" &&
  grep -q '{type: record, text: Record, single: true, values: \[{text: ADR, rank: 1}, {text: PDR, rank: 2}\]}' <<<"$DF" &&
  grep -q '{type: status, text: Status, single: true, values: \[{text: accepted, rank: 1}, {text: deprecated, rank: 2}, {text: superseded, rank: 3}\]}' <<<"$DF"; } || { echo "record/status label kinds missing from config.labels"; exit 1; }
ok "board config declares the round, record and status label kinds"
printf 'Is sync metered [beta]?\n\n## Options\n\n- A: no\n- B: yes\n\n## Recommended\n\nA. Simple.\n' > "$T/q3.md"
O3=$("$SK/discovery/scripts/file-question.sh" "$D" "Metering" --round 2 --body "$T/q3.md" --model smoke 2>&1)
C3=$(head -1 <<<"$O3" | sed 's#.*/##')
printf 'Sync is free for every user, because a paid tier would split the support load.\n\n## Considered options\n\n- Paid tier: rejected.\n' > "$T/adr.md"
printf 'Sync ships in the base app.\n' > "$T/pdr.md"
R1=$("$SK/discovery/scripts/file-record.sh" "$D" "$C3" --record ADR --title 'Sync engine: C:\sync "v2"
second line' --body "$T/adr.md" --model smoke)
R2=$("$SK/discovery/scripts/file-record.sh" "$D" "$C3" --record PDR --title "Sync is free" --body "$T/pdr.md" --model smoke)
BID=$(sed -n 's/^id: //p' "$D/index.md")
K1=$(head -1 <<<"$R1" | sed 's#.*/##'); K2=$(head -1 <<<"$R2" | sed 's#.*/##')
[ "$(head -1 <<<"$R1")" = "lanework://$BID/$K1" ] || { echo "no link printed: $R1"; exit 1; }
DEC=$(dirname "$(ls -d "$D"/*/"$K1")")
n1="$DEC/$K1/index.md"; n2="$DEC/$K2/index.md"
{ [ "$(grep -m1 '^title:' "$DEC/index.md")" = 'title: "Decisions"' ] &&
  [ "$(grep -m1 '^title:' "$n1")" = 'title: "Sync engine: C:\\sync \"v2\" second line"' ] && grep -qx 'cite-as: ADR1' "$n1" &&
  [ "$(grep -m1 '^title:' "$n2")" = 'title: "Sync is free"' ] && grep -qx 'cite-as: PDR1' "$n2"; } || { echo "cards not filed into Decisions with citations and escaped, one-line titles"; exit 1; }
{ grep -qx 'labels: \[{text: ADR, rank: 1, kind: {type: record, text: Record}}, {text: accepted, rank: 1, kind: {type: status, text: Status}}\]' <(flowed "$n1") &&
  grep -qx 'labels: \[{text: PDR, rank: 2, kind: {type: record, text: Record}}, {text: accepted, rank: 1, kind: {type: status, text: Status}}\]' <(flowed "$n2"); } || { echo "record/status labels not flattened"; exit 1; }
[ "$(awk '/^---$/ { n++; next } n == 2 && NF { print; exit }' "$n1")" = "Question: [Q3](lanework://$BID/$C3)" ] || { echo "line 1 does not link the question"; exit 1; }
grep -qx 'Sync is free for every user, because a paid tier would split the support load.' "$n1" && grep -qx -- '- Paid tier: rejected.' "$n1" || { echo "--body did not land in the card"; exit 1; }
[ "$(sed -n 's/^order: //p' "$n2")" -gt "$(sed -n 's/^order: //p' "$n1")" ] || { echo "second card not at the bottom"; exit 1; }
! grep -q '^waiting:' "$n1" || { echo "record card carries waiting"; exit 1; }
ok "file-record.sh filed one ADR and one PDR card in Decisions: cited, title escaped, labels flattened, line 1 links the question, body lands, bottom order"
printf '**2026-09-27**: A.\nADR: [ADR: Sync engine](%s)\nPDR: [PDR: Sync is free](%s)\n' "$(head -1 <<<"$R1")" "$(head -1 <<<"$R2")" > "$T/r3.md"
owner_comment "$(dirname "$(ls "$D"/*/"$C3"/index.md)")" 'A.'
"$SK/discovery/scripts/settle-question.sh" "$D" "$C3" --ruling "$T/r3.md" --model smoke >/dev/null || { echo "settle-question refused a clear the owner answered on the board"; exit 1; }
SETTLED=$(grep -l '^title: "Settled"$' "$D"/*/index.md | sed 's#/index.md$##')
[ -f "$SETTLED/$C3/index.md" ] && ! grep -q '^waiting:' "$SETTLED/$C3/index.md" &&
  grep -q "^ADR: \[ADR: Sync engine\]($(head -1 <<<"$R1"))\$" "$D"/*/"$C3"/index.md || { echo "settled ruling does not carry the record link"; exit 1; }
ok "record filed before settling; settled with no --record after an owner comment on the board, waiting dropped; the ruling links both cards"
validate "$D" >/dev/null; ok "discovery board validates with the record cards"
for bad in "$C3" .. "$K1" 0000; do
  if "$SK/discovery/scripts/file-record.sh" "$D" "$bad" --record ADR --title x --body "$T/adr.md" --model smoke 2>/dev/null; then echo "accepted question id: $bad"; exit 1; fi
done
O4=$("$SK/discovery/scripts/file-question.sh" "$D" "Open one" --round 2 --body "$T/q3.md" --model smoke 2>&1); C4=$(head -1 <<<"$O4" | sed 's#.*/##')
if "$SK/discovery/scripts/file-record.sh" "$D" "$C4" --record NOPE --title x --body "$T/adr.md" --model smoke 2>/dev/null; then echo "accepted a bad record kind"; exit 1; fi
[ "$(ls -d "$DEC"/*/ | wc -l)" -eq 2 ] || { echo "a refused call wrote a card"; exit 1; }
ok "file-record.sh refuses a settled question, a path, a record card, a short id, and a record kind that is not ADR or PDR"

# discovery: a question title with a backslash, a quote and a newline round-trips and validates
printf 'Is it escaped?\n\n## Options\n\n- A: yes\n- B: no\n\n## Recommended\n\nA. Simple.\n' > "$T/q5.md"
O5=$("$SK/discovery/scripts/file-question.sh" "$D" 'C:\path "x"
tail' --round 2 --body "$T/q5.md" --model smoke 2>&1); C5=$(head -1 <<<"$O5" | sed 's#.*/##')
grep -qxF 'title: "C:\\path \"x\" tail"' "$D"/*/"$C5"/index.md || { echo "question title not escaped:"; grep -m1 '^title:' "$D"/*/"$C5"/index.md; exit 1; }
validate "$D" >/dev/null; ok "file-question.sh: a title with a backslash, a quote and a newline round-trips and the board validates"
# --body from a pipe or /dev/stdin, under and over 64 KB: file-record.sh (reads it once: a pin) and file-question.sh land it byte for byte
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/pipe-small.md"
{ cat "$T/pipe-small.md"; printf '\n## Notes\n\n'; awk 'BEGIN { for (i = 1; i <= 1000; i++) printf "row %04d %090d\n", i, i }'; } > "$T/pipe-big.md"
[ "$(wc -c < "$T/pipe-big.md")" -gt 65536 ] || { echo "the big body is not over 64 KB"; exit 1; }
PQB="$T/PipeQ Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$PQB" --model smoke >/dev/null; mkguide "$PQB" 130
PQT="$T/pipe-q-tmp"; mkdir -p "$PQT" "$T/pipe-dir"
# pq <body path>: file one question, PQC its card folder, PQA its ask file
pq() { local o rc=0; o=$(TMPDIR="$PQT" "$SK/discovery/scripts/file-question.sh" "$PQB" "Pipe" --round 1 --body "$1" --model smoke 2>"$T/pipe-err") || rc=$?
  [ "$rc" = 0 ] || { echo "file-question --body $1: rc $rc"; cat "$T/pipe-err"; exit 1; }
  PQC=$(head -1 <<<"$o" | sed 's#.*/##'); PQC=$(dirname "$(ls "$PQB"/*/"$PQC"/index.md)"); PQA="$PQC/comments/$(sed -n 's/^ask comment //p' <<<"$o")/index.md"; }
unstamped() { grep -v '^created:\|^modified:' "$1"; }
pq "$T/pipe-small.md"; unstamped "$PQA" > "$T/pipe-ask-small"; PQ1=${PQC##*/}
pq "$T/pipe-big.md"; unstamped "$PQA" > "$T/pipe-ask-big"
for n in small big; do for how in pipe stdin; do
  src="$T/pipe-$n.md"; rc=0
  if [ $how = pipe ]; then got=$(TMPDIR="$PQT" "$SK/discovery/scripts/file-record.sh" "$PQB" "$PQ1" --record ADR --title "Pipe" --body <(cat "$src") --model smoke) || rc=$?
  else got=$(TMPDIR="$PQT" "$SK/discovery/scripts/file-record.sh" "$PQB" "$PQ1" --record ADR --title "Pipe" --body /dev/stdin --model smoke < "$src") || rc=$?; fi
  got=$(head -1 <<<"$got"); got=$(ls "$PQB"/*/"${got##*/}"/index.md)
  [ "$rc" = 0 ] && sed '1,/^---$/d' "$got" | sed '1,2d' | cmp -s - "$src" || { echo "file-record --body from $how ($n): rc $rc, the record text differs"; exit 1; }
done; done
ok "file-record.sh: --body from a pipe and from /dev/stdin, under and over 64 KB, lands byte for byte"
for n in small big; do for how in pipe stdin; do
  src="$T/pipe-$n.md"
  if [ $how = pipe ]; then pq <(cat "$src"); else pq /dev/stdin < "$src"; fi
  sed '1,/^---$/d' "$PQC/index.md" | cmp -s - "$src" || { echo "file-question --body from $how ($n): card body $(sed '1,/^---$/d' "$PQC/index.md" | wc -c | tr -d ' ') bytes, source $(wc -c < "$src" | tr -d ' ')"; exit 1; }
  unstamped "$PQA" | cmp -s - "$T/pipe-ask-$n" || { echo "file-question --body from $how ($n): the ask differs from the one a file gives"; unstamped "$PQA" | diff "$T/pipe-ask-$n" - | head -20; exit 1; }
done; done
S0=$(sum "$PQB"); rc=0
TMPDIR="$PQT" "$SK/discovery/scripts/file-question.sh" "$PQB" "Pipe" --round 1 --body "$T/pipe-dir" --model smoke >"$T/pipe-out" 2>"$T/pipe-err" || rc=$?
[ "$rc" = 2 ] && [ ! -s "$T/pipe-out" ] && [ "$(cat "$T/pipe-err")" = "file-question.sh: --body must name a readable file: $T/pipe-dir" ] && [ "$S0" = "$(sum "$PQB")" ] \
  || { echo "file-question, a directory as --body: want exit 2, the one unreadable line, nothing written (rc $rc)"; cat "$T/pipe-err"; exit 1; }
[ -z "$(ls -A "$PQT")" ] || { echo "file-question or file-record left a stage folder:"; ls -A "$PQT"; exit 1; }
validate "$PQB" >/dev/null
ok "file-question.sh: --body from a pipe and from /dev/stdin, under and over 64 KB, lands byte for byte and asks what a file asks; a directory exits 2 with the unreadable line; no stage folder left"
# a question with no waiting settles with no record, as before
O6=$("$SK/discovery/scripts/file-question.sh" "$D" "No waiting" --round 1 --body "$T/q1.md" --model smoke 2>&1); C6=$(head -1 <<<"$O6" | sed 's#.*/##')
CF6="$(ls "$D"/*/"$C6"/index.md)"; perl -ni -e 'print unless /^waiting:/' "$CF6"; ! grep -q '^waiting:' "$CF6" || { echo "the no-waiting card still has a waiting line"; exit 1; }
"$SK/discovery/scripts/settle-question.sh" "$D" "$C6" --ruling "$T/r1.md" --model smoke >/dev/null || { echo "settle-question refused a question with no waiting"; exit 1; }
[ "$(grep -m1 '^title:' "$(dirname "$(dirname "$(ls "$D"/*/"$C6"/index.md)")")/index.md")" = 'title: "Settled"' ] || { echo "question with no waiting not in Settled"; exit 1; }
ok "a question with no waiting settles with no record"

# discovery: file-record.sh --supersedes states a supersedes relation on the new card, never touches the old one
FR="$SK/discovery/scripts/file-record.sh"
SQ() { local o; o=$("$SK/discovery/scripts/file-question.sh" "$D" "$1" --round 2 --body "$T/q3.md" --model smoke 2>&1) || return; o=${o%%$'\n'*}; printf '%s\n' "${o##*/}"; }
SQ1=$(SQ "Supersede one"); SQ2=$(SQ "Supersede two"); SQ3=$(SQ "Supersede three"); SQ4=$(SQ "Supersede bad")
OLD1="$K1"; OLD2="$K2"
sum_old=$(cksum < "$DEC/$OLD1/index.md")
n_before=$(ls -d "$DEC"/*/ | wc -l)
for bad in "$SQ4" "${OLD1%%-*}" "00000000-0000-4000-8000-000000000000" "$DEC/$OLD1" "$(tr a-f A-F <<<"$OLD1")"; do
  if "$FR" "$D" "$SQ1" --record ADR --title x --body "$T/adr.md" --supersedes "$OLD1" --supersedes "$bad" --model smoke 2>/dev/null; then echo "accepted bad --supersedes: $bad"; exit 1; fi
  [ "$(ls -d "$DEC"/*/ | wc -l)" -eq "$n_before" ] || { echo "refused --supersedes $bad wrote a card"; exit 1; }
done
SR1=$("$FR" "$D" "$SQ1" --record ADR --title "Sync is paid again" --body "$T/adr.md" --supersedes "$OLD1" --model smoke)
[ "$(wc -l <<<"$SR1" | tr -d ' ')" = 2 ] && grep -qE '^cite ADR[0-9]+$' <<<"$(sed -n 2p <<<"$SR1")" || { echo "stdout is not the link then the citation: $SR1"; exit 1; }
SK1=$(head -1 <<<"$SR1" | sed 's#.*/##')
rels=("$DEC/$SK1"/relations/*/index.md)
[ "${#rels[@]}" -eq 1 ] && [ -f "${rels[0]}" ] || { echo "expected exactly one relation"; exit 1; }
{ grep -qx 'schema: 1' "${rels[0]}" && grep -qx 'kind: relation' "${rels[0]}" && grep -qx 'rel: supersedes' "${rels[0]}" &&
  grep -qx "to: lanework://$BID/$OLD1" "${rels[0]}" && grep -Eq "^created: \{at: [^,]+, by: \{.+\}\}\$" "${rels[0]}"; } || { echo "relation shape wrong:"; cat "${rels[0]}"; exit 1; }
[[ "$(basename "$(dirname "${rels[0]}")")" =~ ^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$ ]] || { echo "relation dir is not a lowercase uuid"; exit 1; }
[ "$(cksum < "$DEC/$OLD1/index.md")" = "$sum_old" ] && [ ! -e "$DEC/$OLD1/relations" ] || { echo "old card was touched"; exit 1; }
validate "$D" >/dev/null
SR2=$("$FR" "$D" "$SQ2" --record ADR --title "Sync is paid, twice" --body "$T/adr.md" --supersedes "$OLD1" --supersedes "$OLD2" --model smoke)
SK2=$(head -1 <<<"$SR2" | sed 's#.*/##')
[ "$(ls -d "$DEC/$SK2"/relations/*/ | wc -l)" -eq 2 ] && [ "$(cat "$DEC/$SK2"/relations/*/index.md | grep -c '^rel: supersedes$')" -eq 2 ] || { echo "two --supersedes did not give two relations"; exit 1; }
validate "$D" >/dev/null
ok "file-record.sh --supersedes writes one supersedes relation per target on the new card, refuses question/short/unknown/malformed targets with nothing written, leaves the old card untouched"

# a model is required: each of the four scripts, no --model and no CLAUDE_MODEL, exits 2 and writes nothing
S2=$(sum "$D"); NB="$T/NoModel.lanework"; printf 'r\n' > "$T/rl.md"
refused file-question "$SK/discovery/scripts/file-question.sh" "$D" "Nomodel" --round 2 --body "$T/q5.md"
refused settle-question "$SK/discovery/scripts/settle-question.sh" "$D" "$C4" --ruling "$T/r1.md"
refused file-record "$SK/discovery/scripts/file-record.sh" "$D" "$C4" --record ADR --title x --body "$T/adr.md"
refused found-board "$SK/lanework/scripts/found-board.sh" "$NB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x
refused found-discovery-board "$SK/discovery/scripts/found-discovery-board.sh" "$NB"
[ "$S2" = "$(sum "$D")" ] && [ ! -e "$NB" ] || { echo "a refused call wrote something"; exit 1; }
ok "file-question, settle-question, file-record, found-board and found-discovery-board exit 2 with usage and write nothing when no model is given"

# the model comes from --model, else CLAUDE_MODEL, and --model wins
FB="$SK/lanework/scripts/found-board.sh"; FA=(--index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x)
CLAUDE_MODEL=envmodel "$FB" "$T/EnvModel.lanework" "${FA[@]}" >/dev/null
CLAUDE_MODEL=envmodel "$FB" "$T/FlagModel.lanework" "${FA[@]}" --model flagmodel >/dev/null
grep -q 'model: envmodel' "$T/EnvModel.lanework/index.md" && grep -q 'model: flagmodel' "$T/FlagModel.lanework/index.md" && ! grep -q 'model: envmodel' "$T/FlagModel.lanework/index.md" \
  || { echo "model not taken from CLAUDE_MODEL, or --model did not win"; exit 1; }
ok "found-board.sh stamps CLAUDE_MODEL when no --model is given, and --model wins over it"

# a hostile board title and lane title go through title_str and the board validates
printf '| order | title | collapsed | icon | body |\n|---|---|---|---|---|\n| 1024 | L\\x "q" | | | Body. |\n' > "$T/hostile-lanes.md"
"$FB" "$T/Hostile.lanework" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$T/hostile-lanes.md" --var project=x --var verified=x --model smoke \
  --title 'a\b "c"
d' >/dev/null
grep -qxF 'title: "a\\b \"c\" d"' "$T/Hostile.lanework/index.md" && grep -qxF 'title: "L\\x \"q\""' "$T/Hostile.lanework"/*/index.md \
  || { echo "hostile titles not escaped:"; grep -h '^title:' "$T/Hostile.lanework/index.md" "$T/Hostile.lanework"/*/index.md; exit 1; }
validate "$T/Hostile.lanework" >/dev/null; ok "found-board.sh: a board and lane title with a backslash, a quote and a newline are escaped and the board validates"
# a line break in a board title (LF, CR, CRLF) leaves the body heading on one line, words joined by one space
for brk in $'\n' $'\r' $'\r\n'; do
  rm -rf "$T/Brk.lanework" "$T/Brk Discovery.lanework"
  "$FB" "$T/Brk.lanework" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --model smoke --title "one${brk}two" >/dev/null
  "$SK/discovery/scripts/found-discovery-board.sh" "$T/Brk Discovery.lanework" "uno${brk}dos" --model smoke >/dev/null; mkguide "$T/Brk Discovery.lanework" 130
  for pair in "Brk.lanework:one two" "Brk Discovery.lanework:uno dos"; do
    f="$T/${pair%%:*}/index.md"
    [ "$(grep -c '^# ' "$f")" -eq 1 ] && grep -qxF "# ${pair#*:}" "$f" && grep -qxF "title: \"${pair#*:}\"" "$f" \
      || { echo "title with a line break (${#brk} byte) in ${pair%%:*}:"; sed -n '/^---$/,$p' "$f" | head -14; exit 1; }
  done
  grep -q '^Discovery on uno dos: its problem' "$T/Brk Discovery.lanework/index.md" || { echo "discovery topic line split by a line break"; exit 1; }
  validate "$T/Brk.lanework" >/dev/null; validate "$T/Brk Discovery.lanework" >/dev/null
done
ok "found-board.sh and found-discovery-board.sh: a board title with LF, CR or CRLF founds a single '# title' heading and a matching frontmatter title, words joined by one space, and validates"
# a hostile title cannot start a body section; a title blank once flattened is refused
rm -rf "$T/Evil Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$T/Evil Discovery.lanework" $'Evil\n## X Discovery' --model smoke >/dev/null; mkguide "$T/Evil Discovery.lanework" 130
! grep -q '^## X' "$T/Evil Discovery.lanework/index.md" && grep -q '^Discovery on Evil ## X: its problem' "$T/Evil Discovery.lanework/index.md" \
  && grep -qxF '# Evil ## X Discovery' "$T/Evil Discovery.lanework/index.md" && validate "$T/Evil Discovery.lanework" >/dev/null \
  || { echo "hostile title leaked a body heading:"; sed -n '/^---$/,$p' "$T/Evil Discovery.lanework/index.md" | head -14; exit 1; }
rm -rf "$T/Evil.lanework" "$T/Blank.lanework"; "$FB" "$T/Evil.lanework" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --model smoke --title $'Evil\n## X' >/dev/null
! grep -q '^## X' "$T/Evil.lanework/index.md" && grep -qxF '# Evil ## X' "$T/Evil.lanework/index.md" || { echo "pipeline title leaked a section"; exit 1; }
for blank in $'\n' $' \r\n ' '   '; do
  rm -rf "$T/Blank.lanework"; rc=0
  "$FB" "$T/Blank.lanework" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --model smoke --title "$blank" >/dev/null 2>&1 || rc=$?
  [ "$rc" -eq 2 ] && [ ! -e "$T/Blank.lanework" ] || { echo "blank title: rc=$rc"; exit 1; }
done
ok "a title with a line break and a '## ' cannot open a body section (heading and the discovery topic line stay on one line); a title blank once flattened exits 2 and writes nothing"
# settle-question.sh and a UTF-8 byte-order mark, in both locales. A marked question card: refused by name, nothing written (the owner-answer
# gate is never skipped). A marked ask comment on an unmarked card, no owner answer: the gate reads it through the mark, NO-QUOTE, nothing written
BD="$T/bom-settle Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$BD" --model smoke >/dev/null; mkguide "$BD" 130
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/bom-q.md"; printf '**2026-09-27**: A, as recommended.\n' > "$T/bom-r.md"
BQ1=$(bfirst "$SK/discovery/scripts/file-question.sh" "$BD" "Marked card" --round 1 --body "$T/bom-q.md" --model smoke)
BQ2=$(bfirst "$SK/discovery/scripts/file-question.sh" "$BD" "Marked ask" --round 1 --body "$T/bom-q.md" --model smoke)
bomify "$(ls "$BD"/*/"$BQ1"/index.md)"
BQ2D=$(dirname "$(ls "$BD"/*/"$BQ2"/index.md)"); BQ2A=$(sed -n 's/^.*comment: *"\{0,1\}\([0-9a-f-]\{36\}\).*$/\1/p' "$BQ2D/index.md" | head -1)
[ -f "$BQ2D/comments/$BQ2A/index.md" ] || { echo "settle mark case: no ask comment $BQ2A on the card"; exit 1; }
BDP="$(mktemp -d "$T/bom-settle-plain.XXXXXX")/D Discovery.lanework"; cp -R "$BD" "$BDP"
rc=0; "$SK/discovery/scripts/settle-question.sh" "$BDP" "$BQ2" --ruling "$T/bom-r.md" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
[ "$rc" = 1 ] && grep -q 'no owner answer' "$T/bom-err" || { echo "settle-question.sh with no owner answer (unmarked): want exit 1, no owner answer (rc $rc)"; cat "$T/bom-err"; exit 1; }
bomify "$BQ2D/comments/$BQ2A/index.md"
for L in $BOM_LOCALES; do
  s0=$(sum "$BD")
  rc=0; LC_ALL=$L "$SK/discovery/scripts/settle-question.sh" "$BD" "$BQ1" --ruling "$T/bom-r.md" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "settle-question.sh on a marked card ($L)" "$rc" "$T/bom-err" "$BQ1" "$BD" "$s0"
  rc=0; LC_ALL=$L "$SK/discovery/scripts/settle-question.sh" "$BD" "$BQ2" --ruling "$T/bom-r.md" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  { [ "$rc" = 1 ] && grep -q 'no owner answer' "$T/bom-err" && [ "$(sum "$BD")" = "$s0" ]; } \
    || { echo "settle-question.sh with a marked ask and no owner answer ($L): want exit 1, no owner answer, nothing written (rc $rc)"; cat "$T/bom-err"; exit 1; }
done
ok "settle-question.sh refuses a card that starts with a byte-order mark by name, and reads a marked ask through the mark (no owner answer: nothing written), C and UTF-8"
# settle-question.sh on a board at the gate: the keyed ask comment file-question.sh wrote, given a UTF-8 byte-order mark, is read through
# it by the owner-answer gate, in both locales: no owner answer, NO-QUOTE, nothing written
BDK="$T/bom-settle-key Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$BDK" --model smoke >/dev/null; mkguide "$BDK" 130; mkguide "$BDK" 130
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/bom-qk.md"; printf '**2026-09-27**: A, as recommended.\n' > "$T/bom-rk.md"
BQK=$(bfirst "$SK/discovery/scripts/file-question.sh" "$BDK" "Keyed" --round 1 --body "$T/bom-qk.md" --model smoke)
BQKD=$(dirname "$(ls "$BDK"/*/"$BQK"/index.md)"); BQKA=$(sed -n 's/^.*comment: *"\{0,1\}\([0-9a-f-]\{36\}\).*$/\1/p' "$BQKD/index.md" | head -1)
grep -q '^ask:' "$BQKD/comments/$BQKA/index.md" || { echo "settle keyed mark case: the ask carries no key"; exit 1; }
bomify "$BQKD/comments/$BQKA/index.md"
for L in $BOM_LOCALES; do
  s0=$(sum "$BDK"); rc=0; LC_ALL=$L "$SK/discovery/scripts/settle-question.sh" "$BDK" "$BQK" --ruling "$T/bom-rk.md" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  { [ "$rc" = 1 ] && grep -q 'no owner answer' "$T/bom-err" && [ "$(sum "$BDK")" = "$s0" ]; } \
    || { echo "settle-question.sh with a marked keyed ask ($L): want exit 1, no owner answer, nothing written (rc $rc)"; cat "$T/bom-err"; exit 1; }
done
ok "settle-question.sh reads a keyed ask comment through a byte-order mark at the gate: no owner answer, nothing written (C and UTF-8)"
# settle-question.sh refuses a CR in the card it would rewrite, at both of its card checks
CRD="$T/crlf-discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$CRD" --model smoke >/dev/null; mkguide "$CRD" 130; mkguide "$CRD" 130
CRQ=$(bfirst "$SK/discovery/scripts/file-question.sh" "$CRD" "Pricing" --round 1 --body "$T/q1.md" --model smoke 2>/dev/null)
CRA=$(basename "$(dirname "$(ls -d "$CRD"/*/"$CRQ")")")
crlf() { perl -pi -e 's/\n/\r\n/' "$@"; }
crs() { "${2:-$SK}/discovery/scripts/settle-question.sh" "$1" "$CRQ" --ruling "$T/r1.md" --record "$T/rec.md" --model smoke >/dev/null 2>"$T/cr-err"; }
for lanes in lf crlf; do
  V="$T/crlf-settle-$lanes.lanework"; cp -R "$CRD" "$V"; crlf "$V/$CRA/$CRQ/index.md"
  [ $lanes = lf ] || crlf "$V/index.md" "$V"/*/index.md
  s0=$(sum "$V"); rc=0; crs "$V" || rc=$?
  { [ "$rc" = 1 ] && grep -q 'carriage return' "$T/cr-err" && grep -qF "$CRQ" "$T/cr-err" && [ "$(sum "$V")" = "$s0" ]; } \
    || { echo "settle-question.sh on a CRLF card (lanes $lanes): want exit 1 naming it, every file byte-identical (rc $rc)"; cat "$T/cr-err"; exit 1; }
done
ok "settle-question.sh on a CRLF card, with LF and with CRLF lanes: exit 1 naming the file, every file byte-identical"
# the card turns CRLF while the run is under way (a stand-in for the lint rewrites it): the check just before the write refuses it
SKCR="$T/skills-crlf-lint"; cp -R "$SK" "$SKCR"; V="$T/crlf-settle-late.lanework"; cp -R "$CRD" "$V"
printf '#!/bin/bash\nperl -pi -e '"'"'s/\\n/\\r\\n/'"'"' "%s"\n' "$V/$CRA/$CRQ/index.md" > "$SKCR/work/scripts/lint-waiting-clears.sh"
cp "$V/$CRA/$CRQ/index.md" "$T/cr-late"; crlf "$T/cr-late"; rc=0; crs "$V" "$SKCR" || rc=$?
{ [ "$rc" = 1 ] && grep -q 'carriage return' "$T/cr-err" && cmp -s "$V/$CRA/$CRQ/index.md" "$T/cr-late"; } \
  || { echo "settle-question.sh, a card turned CRLF mid-run: want exit 1 and the card unmoved, as it was left (rc $rc)"; cat "$T/cr-err"; exit 1; }
ok "settle-question.sh checks the card for a CR again just before the write: a card turned CRLF mid-run is neither written nor moved"
V="$T/crlf-settle-lanes.lanework"; cp -R "$CRD" "$V"; crlf "$V/index.md" "$V"/*/index.md; s0=$(cat "$V/index.md" "$V"/*/index.md | shasum); rc=0; crs "$V" || rc=$?
CRF=$(ls "$V"/*/"$CRQ"/index.md)
{ [ "$rc" = 0 ] && grep -q '^## Ruling' "$CRF" && ! grep -q $'\r' "$CRF" && [ "$(cat "$V/index.md" "$V"/*/index.md | shasum)" = "$s0" ]; } \
  || { echo "settle-question.sh, an LF card on CRLF lanes: want it settled with no CR, lanes untouched (rc $rc)"; cat "$T/cr-err"; exit 1; }
ok "settle-question.sh with an LF card on a CRLF board index and CRLF lanes settles it, writes no CR and leaves the CRLF files byte-identical"
# settle-question.sh on spelled order and modified keys
RKD="$T/Restamp Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$RKD" --model smoke >/dev/null; mkguide "$RKD" 130
printf 'Restamp me?\n\n## Options\n\n- A: yes\n- B: no\n\n## Recommended\n\nA. Simple.\n' > "$T/rk-q.md"; printf 'A.\n' > "$T/rk-ruling.md"
RKF=""
for form in $RK_FORMS; do
  c=$(bfirst "$SK/discovery/scripts/file-question.sh" "$RKD" "Settle $form" --round 1 --body "$T/rk-q.md" --model smoke 2>/dev/null)
  f=$(ls "$RKD"/*/"$c"/index.md); owner_comment "$(dirname "$f")" 'A.'; rk_spell "$f" "$form"
  rc=0; "$SK/discovery/scripts/settle-question.sh" "$RKD" "$c" --ruling "$T/rk-ruling.md" --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
  { [ "$rc" = 0 ] && o=$(rk_ok "$(ls "$RKD"/*/"$c"/index.md)" order modified); } || RKF="${RKF}settle-question.sh, $form (rc $rc): ${o:-$(cat "$T/rk-err")}"$'\n'
  o=""
done
{ vo=$(validate "$RKD"); } || RKF="${RKF}the board after settle: $vo"$'\n'
[ -z "$RKF" ] || { echo "restamps of spelled order and modified keys:"; printf '%s' "$RKF"; exit 1; }
ok "settle-question.sh replaces a spaced, quoted or block order and modified: each written once, canonical, the board validates"
# settle-question.sh over a card whose waiting key is spelled `waiting :` or "waiting": (flow or block): read as the app reads it
SPB="$T/SettleSpell.lanework"; rm -rf "$SPB"; "$SK/discovery/scripts/found-discovery-board.sh" "$SPB" --model smoke >/dev/null; mkguide "$SPB" 130
SPF2=""
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block'; do
  read -r sps spf <<<"$v"; o=$("$SK/discovery/scripts/file-question.sh" "$SPB" "Spelled $v" --round 1 --body "$T/q1.md" --model smoke 2>&1)
  c=$(head -1 <<<"$o" | sed 's#.*/##'); a=$(sed -n 's/^ask comment //p' <<<"$o"); f=$(ls "$SPB"/*/"$c"/index.md)
  sp_key "$f" waiting "$sps" "$spf"; s0=$(sum "$SPB"); rc=0
  "$SK/discovery/scripts/settle-question.sh" "$SPB" "$c" --ruling "$T/r1.md" --model smoke >/dev/null 2>"$T/sp-err" || rc=$?
  { [ "$rc" = 1 ] && grep -q -- '--record' "$T/sp-err" && [ "$(sum "$SPB")" = "$s0" ]; } || { SPF2="${SPF2}$v: no record, no owner answer: want exit 1 naming --record, nothing written (rc $rc)"$'\n'; continue; }
  rc=0; "$SK/discovery/scripts/settle-question.sh" "$SPB" "$c" --ruling "$T/r1.md" --record "$T/rec.md" --reply "$a" --model smoke >/dev/null 2>"$T/sp-err" || rc=$?
  f=$(ls "$SPB"/*/"$c"/index.md)
  { [ "$rc" = 0 ] && [ -z "$(rk_keys "$f" waiting)" ] && fm_parses "$f" && ! grep -qE '^[ ]+(for|since|comment):' "$f"; } \
    || SPF2="${SPF2}$v: settled with a record: want exit 0 and no waiting in any spelling (rc $rc): $(rk_keys "$f" waiting | tr '\n' '|') $(cat "$T/sp-err")"$'\n'
done
validate "$SPB" >/dev/null || SPF2="${SPF2}the board does not validate"$'\n'
[ -z "$SPF2" ] || { echo "settle-question.sh over spelled waiting keys:"; printf '%s' "$SPF2"; exit 1; }
ok "settle-question.sh reads a waiting key spelled with a space or quoted (flow or block): a no-owner-answer card is refused, a settled card holds no waiting in any spelling"
}

sec_plan() {
# plan: found, file, claim, resolve, unblock, out of scope, frontier, records from Working
needs fixture_discovery
needs fixture_bodies q5.md adr.md r1.md
PL="$T/Sync: v2 Plan.lanework"
needs fixture_plan_session
"$PS/found-plan-board.sh" "$PL" --model smoke >/dev/null; mkguide "$PL" 130
grep -q '^title: "Sync: v2 Plan"$' "$PL/index.md" && grep -q '^A plan for Sync: v2:' "$PL/index.md" && ! grep -q '{{' "$PL/index.md" || { echo "plan board title or topic not rendered"; exit 1; }
[ "$(grep -l '^icon: ' "$PL"/*/index.md | grep -c .)" -eq 7 ] && grep -qx 'collapsed: true' "$(grep -l '^title: "Out of scope"$' "$PL"/*/index.md)" || { echo "plan lanes missing icons or Out of scope not collapsed"; exit 1; }
[ "$(python3 -c 'import sys,yaml; print(",".join(e["type"] for e in yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1])["config"]["labels"]))' "$PL/index.md")" = ticket,record,status ] || { echo "plan board config.labels is not ticket,record,status"; exit 1; }
validate "$PL" >/dev/null; ok "plan board founded: colon title quoted, topic rendered, 7 lanes with icons, ticket/record/status kinds, validates"
rm -rf "$T/PL2.lanework"; "$PS/found-plan-board.sh" "$T/PL2.lanework" --labels priority --labels priority,size --model smoke >/dev/null; mkguide "$T/PL2.lanework" 130
[ "$(python3 -c 'import sys,yaml; print(",".join(e["type"] for e in yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1])["config"]["labels"]))' "$T/PL2.lanework/index.md")" = ticket,priority,size,record,status ] || { echo "plan --labels not spliced after ticket"; exit 1; }
validate "$T/PL2.lanework" >/dev/null
for bad in ticket '""' nonsense; do rm -rf "$T/PL3.lanework"; rc=0; eval "\"\$PS/found-plan-board.sh\" \"\$T/PL3.lanework\" --labels $bad --model smoke" >/dev/null 2>&1 || rc=$?
  [ "$rc" -eq 2 ] && [ ! -e "$T/PL3.lanework" ] || { echo "plan --labels $bad: rc=$rc"; exit 1; }; done
ok "found-plan-board.sh --labels adds catalog kinds after ticket; a kind outside the catalog or an empty list exits 2 and writes nothing"
mkguide "$PL" 130
PBID=$(sed -n 's/^id: //p' "$PL/index.md"); plane() { sed -n 's/^title: "\(.*\)"$/\1/p' "$(dirname "$(ls -d "$PL"/*/"$1")")/index.md"; }
printf 'Where does the engine run?\n' > "$T/t.md"
TO1=$("$PS/file-ticket.sh" "$PL" "Engine: placement" --type grilling --body "$T/t.md" --model smoke); TL1=$(head -1 <<<"$TO1"); T1=${TL1##*/}
TO2=$("$PS/file-ticket.sh" "$PL" "Rate limits" --type research --body "$T/t.md" --model smoke); TL2=$(head -1 <<<"$TO2"); T2=${TL2##*/}
TO3=$("$PS/file-ticket.sh" "$PL" 'Both [x] "q"' --type task --body "$T/t.md" --depends "$TL1" --depends "$TL2" --model smoke); T3=$(head -1 <<<"$TO3" | sed 's#.*/##')
TO4=$("$PS/file-ticket.sh" "$PL" "After one" --type prototype --body "$T/t.md" --depends "$TL1" --why "**Waits on the engine.**" --model smoke); T4=$(head -1 <<<"$TO4" | sed 's#.*/##')
{ [ "$(plane "$T1")" = Frontier ] && [ "$(plane "$T2")" = Frontier ] && [ "$(plane "$T3")" = Blocked ] && [ "$(plane "$T4")" = Blocked ] &&
  grep -q '^T3 -> Blocked$' <<<"$TO3" && grep -q '^short id ' <<<"$TO1" && [ "$TL1" = "lanework://$PBID/$T1" ]; } || { echo "tickets not landed Frontier/Blocked by dependency: $TO1 $TO3"; exit 1; }
TF3="$(ls "$PL"/*/"$T3"/index.md)"
{ grep -qxF 'title: "Both [x] \"q\""' "$TF3" && grep -qx 'cite-as: T3' "$TF3" && grep -qx 'labels: \[{text: Task, rank: 4, icon: {glyph: checklist}, kind: {type: ticket, text: Ticket}}\]' "$TF3" &&
  [ "$(cat "$(dirname "$TF3")"/relations/*/index.md | grep -c '^rel: depends-on$')" -eq 2 ] && grep -qxF "to: $TL1" "$(dirname "$TF3")"/relations/*/index.md &&
  grep -qxF "to: $TL2" "$(dirname "$TF3")"/relations/*/index.md && ! grep -q 'Depends on' "$TF3" && [ ! -e "$(dirname "$(ls "$PL"/*/"$T1"/index.md)")/relations" ] &&
  grep -qx '\*\*Charted.\*\*' "$(ls "$PL"/*/"$T1"/comments/*/index.md)" && grep -qx '\*\*Waits on the engine.\*\*' "$(ls "$PL"/*/"$T4"/comments/*/index.md)"; } || { echo "ticket card shape wrong:"; cat "$TF3"; exit 1; }
validate "$PL" >/dev/null; [ "$(python3 "$SK/lanework/scripts/heal-board.py" "$PL" | tail -1)" = "0 repairs in 0 files" ] || { echo "heal-board finds repairs on fresh tickets"; exit 1; }
ok "file-ticket.sh mints T1..T4, flattened Ticket label, one depends-on relation per dependency (none on the target, no body list), Frontier when free and Blocked while a dependency is open; validates, heal finds nothing"
S3=$(sum "$PL")
for dep in "lanework://other/$T1" "[T1]($TL1)" "lanework://$PBID/00000000-0000-4000-8000-000000000000"; do
  if "$PS/file-ticket.sh" "$PL" "Bad" --type grilling --body "$T/t.md" --depends "$dep" --model smoke 2>/dev/null; then echo "accepted bad dependency $dep"; exit 1; fi
done
if "$PS/file-ticket.sh" "$PL" "Bad" --type nope --body "$T/t.md" --model smoke 2>/dev/null; then echo "accepted a bad type"; exit 1; fi
[ "$S3" = "$(sum "$PL")" ] || { echo "a refused file-ticket wrote something"; exit 1; }
ok "file-ticket.sh refuses another board's link, a non-link, a missing card and a bad type, writing nothing"
# --body from a pipe or /dev/stdin, under and over 64 KB: file-ticket.sh reads it once (a pin)
printf 'one\ntwo\n' > "$T/pipe-small.md"
{ printf 'one\ntwo\n'; awk 'BEGIN { for (i = 1; i <= 1000; i++) printf "row %04d %090d\n", i, i }'; } > "$T/pipe-big.md"
[ "$(wc -c < "$T/pipe-big.md")" -gt 65536 ] || { echo "the big body is not over 64 KB"; exit 1; }
PTB="$T/PipeT Plan.lanework"; "$PS/found-plan-board.sh" "$PTB" --model smoke >/dev/null; mkguide "$PTB" 130
for n in small big; do for how in pipe stdin; do
  src="$T/pipe-$n.md"; rc=0
  if [ $how = pipe ]; then got=$("$PS/file-ticket.sh" "$PTB" "Pipe" --type task --body <(cat "$src") --model smoke) || rc=$?
  else got=$("$PS/file-ticket.sh" "$PTB" "Pipe" --type task --body /dev/stdin --model smoke < "$src") || rc=$?; fi
  got=$(head -1 <<<"$got"); got=$(ls "$PTB"/*/"${got##*/}"/index.md)
  [ "$rc" = 0 ] && sed '1,/^---$/d' "$got" | cmp -s - "$src" || { echo "file-ticket --body from $how ($n): rc $rc, the ticket body differs"; exit 1; }
done; done
ok "file-ticket.sh: --body from a pipe and from /dev/stdin, under and over 64 KB, lands byte for byte"
if PE "$PS/claim-ticket.sh" "$PL" "$T3" --model smoke 2>"$T/err.txt"; then echo "claimed a Blocked ticket"; exit 1; fi
grep -q 'is in Blocked, not Frontier' "$T/err.txt" || { cat "$T/err.txt"; exit 1; }
PE "$PS/claim-ticket.sh" "$PL" "$T1" --model smoke --session s1 >/dev/null
[ "$(plane "$T1")" = Working ] && grep -qx '\*\*Claimed\*\* by claude, session s1.' "$PL"/*/"$T1"/comments/*/index.md || { echo "claim did not move to Working with a Claimed comment"; exit 1; }
grep -q 'modified: {at: .*, by: {name: claude, kind: agent, model: smoke, session: "s1"}}' "$(ls "$PL"/*/"$T1"/index.md)" || { echo "claim did not restamp modified"; exit 1; }
if PE "$PS/claim-ticket.sh" "$PL" "$T1" --model smoke 2>"$T/err.txt"; then echo "claimed a Working ticket twice"; exit 1; fi
grep -q 'is in Working, not Frontier' "$T/err.txt" || { cat "$T/err.txt"; exit 1; }
if PE "$PS/resolve-ticket.sh" "$PL" "$T2" --resolution "$T/t.md" --model smoke 2>/dev/null; then echo "resolved an unclaimed ticket"; exit 1; fi
ok "claim-ticket.sh moves Frontier to Working with a Claimed comment and a restamp; refuses a Blocked or already-claimed ticket; resolve refuses an unclaimed one"
# the run's first timer is in its pid log: a lease.sh without LEASE_TEST_PIDLOG fails here, before any wait could pass on an empty log
PTP=$(sed -n 's/^pid=//p' "$(ls "$PT"/lanework-lease/*/*/"$T1" || true)" || true)   # no memory file: the message below, not a silent set -e exit
[ -n "$PTP" ] && grep -qx "$PTP" "$LEASE_TEST_PIDLOG" && timer_alive "$PTP" " $T1 S-plan " \
  || { echo "the claim's timer ($PTP) is not a live timer in the pid log $LEASE_TEST_PIDLOG (lease.sh without LEASE_TEST_PIDLOG?):"; cat "$LEASE_TEST_PIDLOG"; timers_show $PTP; exit 1; }
ok "lease timers by pid: the plan claim's timer pid is in the run's pid log, and its command line names the card"
# a Working ticket wearing waiting keeps it on resolve (claimed goes); a Blocked ticket wearing its own keeps it when unblocked; one of two deps resolved keeps T3 Blocked, unblocks T4
TF1="$(ls "$PL"/*/"$T1"/index.md)"; awk -v w="$WBLOCK" '{print} /^order:/ {print w}' "$TF1" > "$T/w.md"; mv "$T/w.md" "$TF1"; grep -q '^  for: \[rzen, bobsmith' "$TF1"
TF4="$(ls "$PL"/*/"$T4"/index.md)"; awk -v w="$WBLOCK" '{print} /^order:/ {print w}' "$TF4" > "$T/w.md"; mv "$T/w.md" "$TF4"
WK1=$(sed -n '/^waiting:/,/^  comment:/p' "$TF1"); WK4=$(sed -n '/^waiting:/,/^  comment:/p' "$TF4"); [ -n "$WK1" ] && [ -n "$WK4" ] || { echo "waiting fixtures not written"; exit 1; }
printf '**2026-10-10**: In the app, as recommended. "Yes."\n' > "$T/res1.md"
RO1=$(PE "$PS/resolve-ticket.sh" "$PL" "$T1" --resolution "$T/res1.md" --model smoke)
TF1="$(ls "$PL"/*/"$T1"/index.md)"
{ [ "$(plane "$T1")" = Resolved ] && [ "$(sed -n '/^waiting:/,/^  comment:/p' "$TF1")" = "$WK1" ] && ! grep -q '^claimed:' "$TF1" && fm_parses "$TF1" && grep -qx '## Resolution' "$TF1" && grep -qF '"Yes."' "$TF1" &&
  [ "$(plane "$T4")" = Frontier ] && [ "$(sed -n '/^waiting:/,/^  comment:/p' "$(ls "$PL"/*/"$T4"/index.md)")" = "$WK4" ] && [ "$(plane "$T3")" = Blocked ] && grep -qx 'unblocked T4' <<<"$RO1" && ! grep -q 'unblocked T3' <<<"$RO1" && [ "$(tail -1 <<<"$RO1")" = "$TL1" ]; } || { echo "resolve/unblock wrong: $RO1"; exit 1; }
PE "$PS/claim-ticket.sh" "$PL" "$T2" --model smoke >/dev/null
RO2=$(PE "$PS/resolve-ticket.sh" "$PL" "$T2" --resolution "$T/res1.md" --model smoke)
[ "$(plane "$T3")" = Frontier ] && grep -qx 'unblocked T3' <<<"$RO2" || { echo "T3 not unblocked once both deps resolved: $RO2"; exit 1; }
[ "$(sed -n 's/^order: //p' "$(ls "$PL"/*/"$T3"/index.md)")" -gt "$(sed -n 's/^order: //p' "$(ls "$PL"/*/"$T4"/index.md)")" ] || { echo "unblocked ticket not at the bottom of Frontier"; exit 1; }
validate "$PL" >/dev/null; ok "resolve-ticket.sh appends the resolution, keeps a block-form list waiting whole (on the resolved ticket and on an unblocked one), drops claimed, moves to Resolved; unblocks exactly the tickets whose deps are all Resolved (two deps: only after both), to the bottom of Frontier"
# out of scope: from Frontier; a new ticket depending on it is refused; Resolved can't go out of scope
printf '**2026-10-10**: Out of scope: past the destination.\n' > "$T/oos.md"
PE "$PS/resolve-ticket.sh" "$PL" "$T4" --resolution "$T/oos.md" --to out-of-scope --model smoke >/dev/null
[ "$(plane "$T4")" = "Out of scope" ] || { echo "out-of-scope did not move the ticket"; exit 1; }
if "$PS/file-ticket.sh" "$PL" "Needs four" --type grilling --body "$T/t.md" --depends "lanework://$PBID/$T4" --model smoke 2>"$T/err.txt"; then echo "accepted an out-of-scope dependency"; exit 1; fi
grep -q 'is Out of scope: rule this ticket out too, or drop the dependency' "$T/err.txt" || { cat "$T/err.txt"; exit 1; }
if PE "$PS/resolve-ticket.sh" "$PL" "$T1" --resolution "$T/oos.md" --to out-of-scope --model smoke 2>/dev/null; then echo "moved a Resolved ticket out of scope"; exit 1; fi
ok "resolve-ticket.sh --to out-of-scope moves a Frontier ticket; file-ticket.sh refuses a dependency on it; a Resolved ticket can't go out of scope"
# frontier.sh: lists in order, blocked deps shown; drift warned on stderr, exit 0
TO5=$("$PS/file-ticket.sh" "$PL" "Five" --type grilling --body "$T/t.md" --depends "lanework://$PBID/$T3" --model smoke); T5=$(head -1 <<<"$TO5" | sed 's#.*/##')
FO=$("$PS/frontier.sh" "$PL" 2>"$T/drift.txt")
{ [ "$(grep -c '^== ' <<<"$FO")" -eq 3 ] && grep -q "^T3: Both \[x\] \"q\"  \[${T3:0:8}\](lanework://$PBID/$T3)\$" <<<"$FO" && grep -qx '    waits on T3 (Frontier)' <<<"$FO" && [ ! -s "$T/drift.txt" ]; } || { echo "frontier.sh output wrong:"; echo "$FO"; cat "$T/drift.txt"; exit 1; }
TF5="$(ls "$PL"/*/"$T5"/index.md)"; mkdir -p "$(dirname "$TF5")/relations/a4a4a4a4-0000-4000-8000-000000000004"   # a relation added by hand, as the owner would in the app
printf -- '---\nschema: 1\nkind: relation\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: kim, kind: human}}\nrel: depends-on\nto: lanework://%s/%s\n---\n' "$PBID" "$T4" > "$(dirname "$TF5")/relations/a4a4a4a4-0000-4000-8000-000000000004/index.md"
BL=$(dirname "$(dirname "$TF5")"); FR=$(dirname "$(dirname "$(ls "$PL"/*/"$T3"/index.md)")")
mv "$FR/$T3" "$BL/$T3"   # hand-made drift: T3 Blocked with every dep Resolved; T5 depends on an out-of-scope card
"$PS/frontier.sh" "$PL" >/dev/null 2>"$T/drift.txt" || { echo "frontier.sh exited non-zero"; exit 1; }
grep -q 'drift: T3 is Blocked but every dependency is Resolved' "$T/drift.txt" && grep -q 'drift: T5 depends on T4, which is Out of scope' "$T/drift.txt" || { echo "drift not warned:"; cat "$T/drift.txt"; exit 1; }
mv "$BL/$T3" "$FR/$T3"
ok "frontier.sh prints Frontier, Blocked with open deps, Working; warns on a Blocked ticket with every dep Resolved and a dep on an Out of scope card; exits 0"
# records from Working: file-record.sh --from Working; default (Asked) refuses on a plan board
PE "$PS/claim-ticket.sh" "$PL" "$T3" --model smoke >/dev/null
printf 'Engine in the app.\n' > "$T/adrp.md"
PR=$(PE "$SK/discovery/scripts/file-record.sh" "$PL" "$T3" --record ADR --title "Engine in the app" --body "$T/adrp.md" --from Working --model smoke)
PK=$(head -1 <<<"$PR"); PK=${PK##*/}; PKF="$(ls "$PL"/*/"$PK"/index.md)"
[ "$(plane "$PK")" = Decisions ] && [ "$(awk '/^---$/ { n++; next } n == 2 && NF { print; exit }' "$PKF")" = "Question: [T3](lanework://$PBID/$T3)" ] || { echo "plan record not filed from Working:"; cat "$PKF"; exit 1; }
if PE "$SK/discovery/scripts/file-record.sh" "$PL" "$T3" --record ADR --title x --body "$T/adrp.md" --model smoke 2>"$T/err.txt"; then echo "default --from accepted a plan board"; exit 1; fi
grep -q 'no Asked lane' "$T/err.txt" || { cat "$T/err.txt"; exit 1; }
if PE "$SK/discovery/scripts/file-record.sh" "$PL" "$T5" --record ADR --title x --body "$T/adrp.md" --from Working --model smoke 2>"$T/err.txt"; then echo "--from Working accepted a Blocked ticket"; exit 1; fi
grep -q 'is not a card in Working' "$T/err.txt" || { cat "$T/err.txt"; exit 1; }
if "$SK/discovery/scripts/file-record.sh" "$D" "$C2" --record ADR --title x --body "$T/adrp.md" --model smoke 2>"$T/err.txt"; then echo "default --from accepted a non-Asked question"; exit 1; fi
grep -q 'is not a card in Asked' "$T/err.txt" || { cat "$T/err.txt"; exit 1; }
TF3="$(ls "$PL"/*/"$T3"/index.md)"; cp "$TF3" "$T/t3.md"; awk -v w="$WBLOCK" '{print} /^order:/ {print w}' "$T/t3.md" > "$TF3"
grep -q "^T3: .*(lanework://$PBID/$T3)  (waiting)\$" <<<"$("$PS/frontier.sh" "$PL" 2>/dev/null)" || { echo "frontier.sh lost the (waiting) mark on a block-form waiting"; "$PS/frontier.sh" "$PL"; exit 1; }
cp "$T/t3.md" "$TF3"
PE "$SK/lanework/scripts/lease.sh" release "$PL" "$T3" --model smoke   # T3 stays in Working: release what its claim staked
[ -z "$("$SK/lanework/scripts/lease.sh" list "$PL")" ] || { echo "a plan case left a lease on its board"; "$SK/lanework/scripts/lease.sh" list "$PL"; exit 1; }
validate "$PL" >/dev/null; ok "file-record.sh --from Working files a plan record linking its ticket; the default still demands Asked, and --from refuses a card outside that lane; frontier.sh marks a block-form waiting"
# a model is required: every plan script that writes exits 2 and writes nothing
S4=$(sum "$PL")
refused file-ticket "$PS/file-ticket.sh" "$PL" "Nomodel" --type grilling --body "$T/t.md"
refused claim-ticket "$PS/claim-ticket.sh" "$PL" "$T5"
refused resolve-ticket "$PS/resolve-ticket.sh" "$PL" "$T3" --resolution "$T/res1.md"
refused found-plan-board "$PS/found-plan-board.sh" "$T/NoModel Plan.lanework"
[ "$S4" = "$(sum "$PL")" ] && [ ! -e "$T/NoModel Plan.lanework" ] || { echo "a refused plan call wrote something"; exit 1; }
ok "file-ticket, claim-ticket, resolve-ticket and found-plan-board exit 2 with usage and write nothing when no model is given"
# plan dependencies are depends-on relations (guide § Relations): written by file-ticket.sh, read by frontier.sh and resolve-ticket.sh (plan/scripts/deps.sh)
DXB="$T/Rel Plan.lanework"; "$PS/found-plan-board.sh" "$DXB" --model smoke >/dev/null; mkguide "$DXB" 130; mkguide "$DXB" 130; DXID=$(sed -n 's/^id: //p' "$DXB/index.md")
dxf() { local o; o=$("$PS/file-ticket.sh" "$DXB" "$@" --body "$T/t.md" --model smoke) || return; o=${o%%$'\n'*}; printf '%s\n' "${o##*/}"; }
dxd() { ls -d "$DXB"/*/"$1"; }
dxlane() { sed -n 's/^title: "\(.*\)"$/\1/p' "$(dirname "$(dxd "$1")")/index.md"; }
dxrel() {  # dxrel <card> <relations/ subpath> <rel as written> <to as written>: a relation written by hand, as the owner would in the app
  mkdir -p "$(dxd "$1")/relations/$2"
  printf -- '---\nschema: 1\nkind: relation\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: kim, kind: human}}\nrel: %s\nto: %s\n---\n' "$3" "$4" > "$(dxd "$1")/relations/$2/index.md"; }
DX1=$(dxf "Rel one" --type grilling); DX2=$(dxf "Rel two" --type research)
DX3=$(dxf "Rel both" --type task --depends "lanework://$DXID/$DX1" --depends "lanework://$DXID/$DX2")
DXBY=$(. "$SK/lanework/scripts/lib.sh"; by_of claude smoke)
DXR=("$(dxd "$DX3")"/relations/*/index.md); [ "${#DXR[@]}" -eq 2 ] || { echo "two --depends did not give two relations: ${DXR[*]}"; exit 1; }
DXTO=""
for f in "${DXR[@]}"; do
  [[ "$(basename "$(dirname "$f")")" =~ ^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$ ]] || { echo "relation dir is not a lowercase uuid: $f"; exit 1; }
  to=$(sed -n 's/^to: //p' "$f"); DXTO="$DXTO$to "
  [ "$(sed -E 's/^created: \{at: [0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z, /created: {at: AT, /' "$f")" = "$(printf -- '---\nschema: 1\nkind: relation\ncreated: {at: AT, by: %s}\nrel: depends-on\nto: %s\n---' "$DXBY" "$to")" ] \
    || { echo "relation is not exactly the guide's shape:"; cat "$f"; exit 1; }
done
[ "$(tr ' ' '\n' <<<"$DXTO" | grep . | sort)" = "$(printf 'lanework://%s/%s\n' "$DXID" "$DX1" "$DXID" "$DX2" | sort)" ] || { echo "relations name the wrong targets: $DXTO"; exit 1; }
{ [ ! -e "$(dxd "$DX1")/relations" ] && [ ! -e "$(dxd "$DX2")/relations" ] && [ "$(dxlane "$DX3")" = Blocked ] && ! grep -q 'Depends on' "$(dxd "$DX3")/index.md"; } \
  || { echo "a target got relations, the ticket is not Blocked, or a body list was written"; exit 1; }
validate "$DXB" >/dev/null; [ "$(python3 "$SK/lanework/scripts/heal-board.py" "$DXB" | tail -1)" = "0 repairs in 0 files" ] || { echo "heal-board finds repairs on depends-on relations"; exit 1; }
ok "file-ticket.sh --depends twice on a board at the targeted guide line: two relations on the dependent ticket only, exactly schema, kind, a one-line created from by_of, rel: depends-on, the full to; no body list; Blocked; validates, heal finds nothing"
# the bad-dependency refusals on that board: nothing written, relations/ included
DXS=$(sum "$DXB")
for dep in "lanework://other/$DX1" "[T1](lanework://$DXID/$DX1)" "lanework://$DXID/00000000-0000-4000-8000-000000000000" "lanework://${DXID:0:8}/$DX1"; do
  if "$PS/file-ticket.sh" "$DXB" "Bad" --type grilling --body "$T/t.md" --depends "lanework://$DXID/$DX1" --depends "$dep" --model smoke 2>/dev/null; then echo "accepted bad dependency $dep"; exit 1; fi
done
[ "$DXS" = "$(sum "$DXB")" ] || { echo "a refused --depends wrote something"; exit 1; }
ok "file-ticket.sh refuses another board's link, a non-link, a missing card and a short link after a good --depends, and writes nothing, relations included"
# owner-written shapes, trash and other rels, drift, and an old body list; then resolving unblocks from relations only
DX4=$(dxf "Rel after one" --type task --depends "lanework://$DXID/$DX1")
DXBL=$(dirname "$(dxd "$DX3")"); DXFR=$(dirname "$(dxd "$DX1")")
DX5=$(dxf "Owner shapes" --type task); mv "$(dxd "$DX5")" "$DXBL/"
dxrel "$DX5" d5000000-0000-4000-8000-000000000001 '"Depends_On"' "'lanework://${DXID:0:8}/${DX2:0:8}'"
dxrel "$DX5" d5000000-0000-4000-8000-000000000002 'depends on' "\"lanework://$DXID/$DX1\""
DX6=$(dxf "Only trash" --type task); mv "$(dxd "$DX6")" "$DXBL/"
dxrel "$DX6" .trash/d6000000-0000-4000-8000-000000000001 depends-on "lanework://$DXID/$DX1"
dxrel "$DX6" d6000000-0000-4000-8000-000000000002 traces-to "lanework://$DXID/$DX1"
DX7=$(dxf "Drifting" --type task); mv "$(dxd "$DX7")" "$DXBL/"
DX8=$(dxf "Ruled out" --type task); PE "$PS/resolve-ticket.sh" "$DXB" "$DX8" --resolution "$T/oos.md" --to out-of-scope --model smoke >/dev/null
for n in 1 2; do mkdir -p "$DXFR/abcdabcd-0000-4000-8000-00000000000$n"; printf -- '---\nschema: 1\nkind: card\ntitle: "Twin %s"\norder: 9000\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: kim, kind: human}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: kim, kind: human}}\n---\nx\n' "$n" > "$DXFR/abcdabcd-0000-4000-8000-00000000000$n/index.md"; done
dxrel "$DX7" d7000000-0000-4000-8000-000000000001 depends-on "lanework://$DXID/00000000-0000-4000-8000-000000000000"
dxrel "$DX7" d7000000-0000-4000-8000-000000000002 depends-on "lanework://ffffffff-0000-4000-8000-000000000000/$DX1"
dxrel "$DX7" d7000000-0000-4000-8000-000000000003 depends-on "lanework://$DXID/$DX8"
dxrel "$DX7" d7000000-0000-4000-8000-000000000004 depends-on "lanework://$DXID/abcdabcd"
DX9=$(dxf "Old list" --type task); mv "$(dxd "$DX9")" "$DXBL/"; printf -- '\n## Depends on\n\n- [T1](lanework://%s/%s)\n' "$DXID" "$DX1" >> "$(dxd "$DX9")/index.md"
DXO=$("$PS/frontier.sh" "$DXB" 2>"$T/dx-drift.txt") || { echo "frontier.sh exited non-zero on drift"; exit 1; }
DXT3=$(awk '/^T3: /{f=1; next} f && /^    waits on /{print; next} {f=0}' <<<"$DXO")   # in ticket-number order (T5's folders name T2 first)
DXT5=$(awk '/^T5: /{f=1; next} f && /^    waits on /{print; next} {f=0}' <<<"$DXO")
{ [ "$DXT3" = "$(printf '    waits on T1 (Frontier)\n    waits on T2 (Frontier)')" ] && [ "$DXT5" = "$DXT3" ] && grep -q '^T4: ' <<<"$DXO" && grep -qx '    waits on T1 (Frontier)' <<<"$DXO"; } \
  || { echo "frontier.sh does not read waits on from relations (owner shapes included):"; echo "$DXO"; exit 1; }
{ grep -qxF 'frontier.sh: drift: T6 is Blocked but names no dependency: move it to Frontier' "$T/dx-drift.txt" &&
  grep -qxF "frontier.sh: drift: T7 depends on a missing card lanework://$DXID/00000000-0000-4000-8000-000000000000" "$T/dx-drift.txt" &&
  grep -qF "frontier.sh: drift: T7 depends on lanework://ffffffff-0000-4000-8000-000000000000/$DX1, another board's card" "$T/dx-drift.txt" &&
  grep -qF 'frontier.sh: drift: T7 depends on T8, which is Out of scope' "$T/dx-drift.txt" &&
  grep -qF "frontier.sh: drift: T7 depends on lanework://$DXID/abcdabcd, a short link matching several cards" "$T/dx-drift.txt" &&
  grep -qxF 'frontier.sh: drift: T9 is Blocked but names no dependency: move it to Frontier; its ## Depends on list is not read: re-enter those as depends-on relations (guide § Relations)' "$T/dx-drift.txt" &&
  ! grep -q -e 'T3 ' -e 'T4 ' -e 'T5 ' "$T/dx-drift.txt"; } || { echo "frontier.sh drift on relations wrong:"; cat "$T/dx-drift.txt"; exit 1; }
ok "frontier.sh reads waits on from depends-on relations: quoted rel and to, a short link and rel Depends_On or depends on all read; a trashed or traces-to relation does not count; a missing card, another board's card, an Out of scope card and an ambiguous short link are drift; an old body list is not read and gets the hint; exit 0"
PE "$PS/claim-ticket.sh" "$DXB" "$DX1" --model smoke >/dev/null; DXO1=$(PE "$PS/resolve-ticket.sh" "$DXB" "$DX1" --resolution "$T/res1.md" --model smoke)
{ [ "$(grep '^unblocked' <<<"$DXO1")" = "unblocked T4" ] && [ "$(dxlane "$DX4")" = Frontier ] && [ "$(dxlane "$DX3")" = Blocked ] && [ "$(dxlane "$DX5")" = Blocked ] &&
  [ "$(dxlane "$DX9")" = Blocked ] && [ "$(dxlane "$DX6")" = Blocked ]; } || { echo "resolving T1 unblocked the wrong tickets: $DXO1"; exit 1; }
PE "$PS/claim-ticket.sh" "$DXB" "$DX2" --model smoke >/dev/null; DXO2=$(PE "$PS/resolve-ticket.sh" "$DXB" "$DX2" --resolution "$T/res1.md" --model smoke)
{ [ "$(grep '^unblocked' <<<"$DXO2" | sort)" = "$(printf 'unblocked T3\nunblocked T5')" ] && [ "$(dxlane "$DX3")" = Frontier ] && [ "$(dxlane "$DX5")" = Frontier ] &&
  [ "$(dxlane "$DX9")" = Blocked ] && [ "$(dxlane "$DX7")" = Blocked ]; } || { echo "resolving T2 unblocked the wrong tickets: $DXO2"; exit 1; }
[ -z "$("$SK/lanework/scripts/lease.sh" list "$DXB")" ] || { echo "the relation cases left a lease"; exit 1; }
validate "$DXB" >/dev/null; ok "resolve-ticket.sh unblocks from relations: a one-dependency ticket when it resolves, two-dependency ones (owner shapes too) only after both; an old body list or no live dependency never unblocks"
# one relation writer: relation_file writes exactly the bytes file-record.sh wrote inline before it
( . "$SK/lanework/scripts/lib.sh"; mkdir -p "$T/dx-rf"
  id=$(relation_file "$T/dx-rf" supersedes "lanework://b0/c0" 2026-01-01T00:00:00Z "$(by_of claude smoke)")
  printf -- '---\nschema: 1\nkind: relation\ncreated: {at: %s, by: %s}\nrel: supersedes\nto: lanework://%s/%s\n---\n' 2026-01-01T00:00:00Z "$(by_of claude smoke)" b0 c0 > "$T/dx-rf.want"
  cmp -s "$T/dx-rf/relations/$id/index.md" "$T/dx-rf.want" && [ "$(ls "$T/dx-rf/relations")" = "$id" ] || { echo "relation_file output differs from the inline writer"; exit 1; } )
ok "relation_file prints the uuid and writes byte for byte what file-record.sh wrote inline"

# usage errors exit 2 (option C): a bad flag, a flag with no value, or a missing positional exits 2 and writes nothing. Before, each of
# these exited 1 (file-question, file-record, file-ticket: every bad-argument path; the other six: a ${N:?} path)
usage2() { local n="$1"; shift; local rc=0; "$@" >/dev/null 2>"$T/err.txt" || rc=$?
  [ "$rc" -eq 2 ] || { echo "$n: exit $rc, want 2: $*"; cat "$T/err.txt"; exit 1; }
  [ -s "$T/err.txt" ] || { echo "$n: exit 2 with no message on stderr"; exit 1; }; }
S5=$(sum "$D"); S6=$(sum "$PL")
usage2 file-question-flag "$SK/discovery/scripts/file-question.sh" "$D" "Bad flag" --round 2 --body "$T/q5.md" --model smoke --bogus
usage2 file-question-value "$SK/discovery/scripts/file-question.sh" "$D" "No value" --body "$T/q5.md" --model smoke --round
usage2 file-question-round "$SK/discovery/scripts/file-question.sh" "$D" "No round" --body "$T/q5.md" --model smoke
usage2 file-question-bare "$SK/discovery/scripts/file-question.sh" "$D"
usage2 file-record-flag "$SK/discovery/scripts/file-record.sh" "$D" "$C4" --record ADR --title x --body "$T/adr.md" --model smoke --bogus
usage2 file-record-kind "$SK/discovery/scripts/file-record.sh" "$D" "$C4" --record XDR --title x --body "$T/adr.md" --model smoke
usage2 file-record-bare "$SK/discovery/scripts/file-record.sh" "$D"
usage2 settle-question-flag "$SK/discovery/scripts/settle-question.sh" "$D" "$C4" --ruling "$T/r1.md" --model smoke --bogus
usage2 settle-question-value "$SK/discovery/scripts/settle-question.sh" "$D" "$C4" --model smoke --ruling
usage2 settle-question-bare "$SK/discovery/scripts/settle-question.sh" "$D"
usage2 file-ticket-flag "$PS/file-ticket.sh" "$PL" "Bad flag" --type grilling --body "$T/t.md" --model smoke --bogus
usage2 file-ticket-type "$PS/file-ticket.sh" "$PL" "Bad type" --type nonsense --body "$T/t.md" --model smoke
usage2 file-ticket-value "$PS/file-ticket.sh" "$PL" "No value" --type grilling --body "$T/t.md" --model smoke --why
usage2 file-ticket-bare "$PS/file-ticket.sh" "$PL"
usage2 claim-ticket-flag "$PS/claim-ticket.sh" "$PL" "$T5" --model smoke --bogus
usage2 claim-ticket-value "$PS/claim-ticket.sh" "$PL" "$T5" --model smoke --session
usage2 claim-ticket-bare "$PS/claim-ticket.sh" "$PL"
usage2 resolve-ticket-flag "$PS/resolve-ticket.sh" "$PL" "$T3" --resolution "$T/res1.md" --model smoke --bogus
usage2 resolve-ticket-value "$PS/resolve-ticket.sh" "$PL" "$T3" --model smoke --resolution
usage2 resolve-ticket-bare "$PS/resolve-ticket.sh" "$PL"
usage2 found-discovery-board-bare "$SK/discovery/scripts/found-discovery-board.sh"
usage2 found-discovery-board-labels "$SK/discovery/scripts/found-discovery-board.sh" "$T/XU Discovery.lanework" --model smoke --labels
usage2 found-plan-board-bare "$PS/found-plan-board.sh"
usage2 found-plan-board-labels "$PS/found-plan-board.sh" "$T/XU Plan.lanework" --model smoke --labels
usage2 frontier-bare "$PS/frontier.sh"
usage2 frontier-extra "$PS/frontier.sh" "$PL" --bogus
usage2 frontier-leading-flag "$PS/frontier.sh" --bogus
FRC=0; "$PS/frontier.sh" "$T/not-a-board" >/dev/null 2>&1 || FRC=$?
[ "$FRC" -eq 1 ] || { echo "frontier.sh: not a board exits $FRC, want 1"; exit 1; }
[ "$S5" = "$(sum "$D")" ] && [ "$S6" = "$(sum "$PL")" ] && [ ! -e "$T/XU Discovery.lanework" ] && [ ! -e "$T/XU Plan.lanework" ] || { echo "a usage-error call wrote something"; exit 1; }
ok "file-question, file-record, settle-question, file-ticket, claim-ticket, resolve-ticket, found-discovery-board, found-plan-board and frontier exit 2 on a bad flag, a flag with no value or a missing positional, and write nothing; frontier's not-a-board stays 1"
# the plan writers and a UTF-8 byte-order mark, in both locales, nothing written on any refusal. claim-ticket.sh refuses a marked Frontier
# ticket. resolve-ticket.sh refuses a marked claimed ticket (this session's live lease), and a marked Blocked ticket it would unblock, before
# anything moves; unmarked, the same resolve lands and unblocks
BP="$T/bom-plan.lanework"; "$PS/found-plan-board.sh" "$BP" --model smoke >/dev/null; mkguide "$BP" 130; mkguide "$BP" 130; printf 'Do it.\n' > "$T/bom-t.md"; printf '**2026-10-10**: Done.\n' > "$T/bom-res.md"
BT1=$(bfirst "$PS/file-ticket.sh" "$BP" "First" --type task --body "$T/bom-t.md" --model smoke)
BT2=$(bfirst "$PS/file-ticket.sh" "$BP" "Second" --type task --body "$T/bom-t.md" --depends "lanework://$(sed -n 's/^id: //p' "$BP/index.md")/$BT1" --model smoke)
BPT=$(mktemp -d "$T/bom-plan-tmp.XXXXXX"); BT1F=$(ls "$BP"/*/"$BT1"/index.md); BT2F=$(ls "$BP"/*/"$BT2"/index.md)
[ "$(dirname "$(dirname "$BT2F")")/index.md" = "$(lane_of "$BP" Blocked)" ] || { echo "plan mark case: the second ticket is not in Blocked"; exit 1; }
bomify "$BT1F"
for L in $BOM_LOCALES; do
  s0=$(sum "$BP")
  rc=0; LC_ALL=$L CLAUDE_CODE_SESSION_ID=S-bom CLAUDE_PID=999999 TMPDIR="$BPT" "$PS/claim-ticket.sh" "$BP" "$BT1" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "claim-ticket.sh on a marked ticket ($L)" "$rc" "$T/bom-err" "$BT1" "$BP" "$s0"
done
WK=$(dirname "$(lane_of "$BP" Working)"); mv "$(dirname "$BT1F")" "$WK/$BT1"; BT1F="$WK/$BT1/index.md"
tail -c +4 "$BT1F" | awk -v u="$(date -u -v+1200S +%FT%TZ)" '{ print } /^modified:/ && !d { print "claimed:"; print "  by: {name: claude, kind: agent, model: smoke, session: \"S-bom\"}"; print "  until: " u; d = 1 }' > "$BT1F.new" && mv "$BT1F.new" "$BT1F"
BRS() { LC_ALL=$1 CLAUDE_CODE_SESSION_ID=S-bom TMPDIR="$BPT" "$PS/resolve-ticket.sh" "$2" "$BT1" --resolution "$T/bom-res.md" --model smoke; }
BPP="$(mktemp -d "$T/bom-plan-plain.XXXXXX")/P.lanework"; cp -R "$BP" "$BPP"; bomify "$BT1F"
for L in $BOM_LOCALES; do
  s0=$(sum "$BP"); rc=0; BRS $L "$BP" >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "resolve-ticket.sh on a marked claimed ticket ($L)" "$rc" "$T/bom-err" "$BT1" "$BP" "$s0"
done
tail -c +4 "$BT1F" > "$BT1F.new" && mv "$BT1F.new" "$BT1F"; bomify "$BT2F"
for L in $BOM_LOCALES; do
  s0=$(sum "$BP"); rc=0; BRS $L "$BP" >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "resolve-ticket.sh unblocking a marked ticket ($L)" "$rc" "$T/bom-err" "$BT2" "$BP" "$s0"
done
out=$(BRS C "$BPP" 2>/dev/null) && grep -q '^unblocked ' <<<"$out" && ! grep -q '^claimed:' "$(ls "$BPP"/*/"$BT1"/index.md)" \
  || { echo "resolve-ticket.sh unmarked: want it resolved and the second ticket unblocked: $out"; exit 1; }
ok "claim-ticket.sh and resolve-ticket.sh refuse a ticket that starts with a byte-order mark (the one resolved, or one it would unblock) by name, nothing written (C and UTF-8); unmarked, the resolve lands"
# resolve-ticket.sh refuses a CR in any index.md it would rewrite (the ticket, a Blocked ticket it would unblock), before the first write
CRP="$T/crlf-plan.lanework"; "$PS/found-plan-board.sh" "$CRP" --model smoke >/dev/null; mkguide "$CRP" 130; mkguide "$CRP" 130; printf 'Do it.\n' > "$T/cr-t.md"; printf '**2026-10-10**: Done.\n' > "$T/cr-res.md"
CP1=$(bfirst "$PS/file-ticket.sh" "$CRP" "First" --type task --body "$T/cr-t.md" --model smoke)
CP2=$(bfirst "$PS/file-ticket.sh" "$CRP" "Second" --type task --body "$T/cr-t.md" --depends "lanework://$(sed -n 's/^id: //p' "$CRP/index.md")/$CP1" --model smoke)
mv "$(ls -d "$CRP"/*/"$CP1")" "$(dirname "$(lane_of "$CRP" Working)")/"
CPW=$(basename "$(dirname "$(lane_of "$CRP" Working)")"); CPB=$(basename "$(dirname "$(lane_of "$CRP" Blocked)")")
crlf() { perl -pi -e 's/\n/\r\n/' "$@"; }
for who in "$CP1" "$CP2"; do for lanes in lf crlf; do
  V="$T/crlf-plan-${who:0:8}-$lanes.lanework"; cp -R "$CRP" "$V"; crlf "$V"/*/"$who"/index.md
  [ $lanes = lf ] || crlf "$V/index.md" "$V"/*/index.md
  s0=$(sum "$V"); cp "$V/$CPW/$CP1/index.md" "$T/cr-ticket.before"; rc=0; "$PS/resolve-ticket.sh" "$V" "$CP1" --resolution "$T/cr-res.md" --model smoke >/dev/null 2>"$T/cr-err" || rc=$?
  { [ "$rc" = 1 ] && grep -q 'carriage return' "$T/cr-err" && grep -qF "$who" "$T/cr-err" && [ "$(sum "$V")" = "$s0" ] && cmp -s "$V/$CPW/$CP1/index.md" "$T/cr-ticket.before" && [ -f "$V/$CPB/$CP2/index.md" ]; } \
    || { echo "resolve-ticket.sh, CR in ${who:0:8} (lanes $lanes): want exit 1 naming it, every file byte-identical (rc $rc)"; cat "$T/cr-err"; exit 1; }
done; done
ok "resolve-ticket.sh on a CRLF ticket, and on an LF ticket with a CRLF Blocked ticket it would unblock, with LF and with CRLF lanes: exit 1 naming the file, every file byte-identical, both tickets where they were"
V="$T/crlf-plan-lanes.lanework"; cp -R "$CRP" "$V"; crlf "$V/index.md" "$V"/*/index.md; s0=$(cat "$V/index.md" "$V"/*/index.md | shasum)
rc=0; out=$("$PS/resolve-ticket.sh" "$V" "$CP1" --resolution "$T/cr-res.md" --model smoke 2>"$T/cr-err") || rc=$?
{ [ "$rc" = 0 ] && grep -q '^unblocked ' <<<"$out" && [ -z "$(grep -l $'\r' "$V"/*/*/index.md || true)" ] && [ "$(cat "$V/index.md" "$V"/*/index.md | shasum)" = "$s0" ]; } \
  || { echo "resolve-ticket.sh, LF tickets on CRLF lanes: want it resolved and unblocked, no CR in a ticket, lanes untouched (rc $rc): $out"; cat "$T/cr-err"; exit 1; }
ok "resolve-ticket.sh with LF tickets on a CRLF board index and CRLF lanes resolves and unblocks, writes no CR into a ticket and leaves the CRLF files byte-identical"
# claim-ticket.sh and resolve-ticket.sh on spelled order and modified keys, and a --resolution file with CRs
RKB="$T/Restamp Plan.lanework"; "$PS/found-plan-board.sh" "$RKB" --model smoke >/dev/null; mkguide "$RKB" 130; mkguide "$RKB" 130
printf 'Restamp me.\n' > "$T/rk-t.md"; printf 'Done.\n' > "$T/rk-res.md"
rkt() { local n="$1"; shift; bfirst "$PS/file-ticket.sh" "$RKB" "$n" --type task --body "$T/rk-t.md" --model smoke "$@"; }
rkf() { ls "$RKB"/*/"$1"/index.md; }
rkclaim() { PE "$PS/claim-ticket.sh" "$RKB" "$1" --model smoke >/dev/null 2>"$T/rk-err"; }
rkresolve() { PE "$PS/resolve-ticket.sh" "$RKB" "$1" --resolution "${2:-$T/rk-res.md}" --model smoke >/dev/null 2>"$T/rk-err"; }
rkrelease() { PE "$SK/lanework/scripts/lease.sh" release "$RKB" "$1" --model smoke >/dev/null 2>&1 || true; }
c=$(rkt "CRLF claim"); perl -pi -e 's/\n/\r\n/' "$(rkf "$c")"; s0=$(sum "$RKB"); rc=0; rkclaim "$c" || rc=$?
{ [ "$rc" = 1 ] && [ "$(sum "$RKB")" = "$s0" ]; } || { echo "claim-ticket.sh on a CRLF card: want exit 1, the board byte-identical (rc $rc)"; cat "$T/rk-err"; exit 1; }
rm -rf "$(dirname "$(rkf "$c")")"
ok "claim-ticket.sh on a CRLF card: refused, every file byte-identical"
RKF=""
for form in $RK_FORMS; do
  c=$(rkt "Claim $form"); rk_spell "$(rkf "$c")" "$form"
  rc=0; rkclaim "$c" || rc=$?
  { [ "$rc" = 0 ] && o=$(rk_ok "$(rkf "$c")" order modified); } || RKF="${RKF}claim-ticket.sh, $form (rc $rc): ${o:-$(cat "$T/rk-err")}"$'\n'
  rkrelease "$c"; o=""
  c=$(rkt "Resolve $form"); rkclaim "$c"; rk_spell "$(rkf "$c")" "$form"
  rc=0; rkresolve "$c" || rc=$?
  { [ "$rc" = 0 ] && o=$(rk_ok "$(rkf "$c")" order modified); } || RKF="${RKF}resolve-ticket.sh, $form (rc $rc): ${o:-$(cat "$T/rk-err")}"$'\n'
  rkrelease "$c"; o=""
  c=$(rkt "Blocker $form"); b=$(rkt "Blocked $form" --depends "lanework://$(sed -n 's/^id: //p' "$RKB/index.md")/$c"); rkclaim "$c"; rk_spell "$(rkf "$b")" "$form"
  rc=0; rkresolve "$c" || rc=$?
  { [ "$rc" = 0 ] && o=$(rk_ok "$(rkf "$b")" order modified); } || RKF="${RKF}resolve-ticket.sh unblocking, $form (rc $rc): ${o:-$(cat "$T/rk-err")}"$'\n'
  rkrelease "$c"; o=""
done
{ vo=$(validate "$RKB"); } || RKF="${RKF}the board after claim and resolve: $vo"$'\n'
c=$(rkt "CRLF resolution"); rkclaim "$c"; printf 'One.\r\nTwo\rhalves.\r\n' > "$T/rk-crlf.md"; rc=0; rkresolve "$c" "$T/rk-crlf.md" || rc=$?
{ [ "$rc" = 0 ] && ! grep -q $'\r' "$(rkf "$c")" && grep -qx 'Twohalves.' "$(rkf "$c")" && grep -qx 'One.' "$(rkf "$c")"; } \
  || RKF="${RKF}resolve-ticket.sh, a CRLF --resolution (rc $rc): $(grep -c $'\r' "$(rkf "$c")" || true) line(s) with a CR in the ticket"$'\n'
[ -z "$RKF" ] || { echo "restamps of spelled order and modified keys:"; printf '%s' "$RKF"; exit 1; }
ok "claim-ticket.sh and resolve-ticket.sh (the unblocked ticket too) replace a spaced, quoted or block order and modified: each written once, canonical, the board validates"
c=$(rkt "Byte resolution"); rkclaim "$c"; printf 'caf\351 stays\r\n' > "$T/rk-byte.md"
rc=0; PE env LC_ALL=en_US.UTF-8 "$PS/resolve-ticket.sh" "$RKB" "$c" --resolution "$T/rk-byte.md" --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
{ [ "$rc" = 0 ] && LC_ALL=C grep -qx $'caf\351 stays' "$(rkf "$c")"; } || { echo "resolve-ticket.sh, a --resolution with a byte that is not UTF-8 (rc $rc)"; cat "$T/rk-err"; exit 1; }
ok "resolve-ticket.sh writes a --resolution with no CR, a byte that is not UTF-8 kept, under en_US.UTF-8"
# frontier.sh and resolve-ticket.sh over waiting and claimed keys spelled `key :` or "key": (flow or block)
SPQ="$T/Spelled Plan.lanework"; rm -rf "$SPQ"; "$PS/found-plan-board.sh" "$SPQ" --model smoke >/dev/null; mkguide "$SPQ" 130
printf 'Spell me.\n' > "$T/sq-t.md"; printf 'Done.\n' > "$T/sq-res.md"; SQF=""
sqt() { local n="$1"; shift; bfirst "$PS/file-ticket.sh" "$SPQ" "$n" --type task --body "$T/sq-t.md" --model smoke "$@"; }
sqf() { ls "$SPQ"/*/"$1"/index.md; }
sqwait() { local f; f=$(sqf "$1"); perl -0pi -e 's/\n---\n/\nwaiting: {for: anyone, since: 2026-01-01T00:00:00Z, comment: 11111111-1111-4111-8111-111111111111}\n---\n/' "$f"; }
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block'; do
  read -r sps spf <<<"$v"; c=$(sqt "Waits $v"); sqwait "$c"; sp_key "$(sqf "$c")" waiting "$sps" "$spf"
done
validate "$SPQ" >/dev/null || SQF="${SQF}the board with spelled waiting keys does not validate"$'\n'
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block'; do
  "$PS/frontier.sh" "$SPQ" 2>/dev/null | grep -F "Waits $v" | grep -q '(waiting)$' || SQF="${SQF}frontier.sh: a waiting key spelled $v is not marked (waiting)"$'\n'
done
for sps in spaced quoted; do
  c=$(sqt "Empty $sps"); f=$(sqf "$c"); perl -0pi -e 's/\n---\n/\nwaiting:\n---\n/' "$f"; sp_key "$f" waiting "$sps" block
  "$PS/frontier.sh" "$SPQ" 2>/dev/null | grep -F "Empty $sps" | grep -q . || SQF="${SQF}frontier.sh: the card with an empty $sps waiting is not listed"$'\n'
  ! "$PS/frontier.sh" "$SPQ" 2>/dev/null | grep -F "Empty $sps" | grep -q '(waiting)$' || SQF="${SQF}frontier.sh: an empty $sps waiting is marked (waiting)"$'\n'
  rm -rf "$(dirname "$f")"
done
sqclaim() { PE "$PS/claim-ticket.sh" "$SPQ" "$1" --model smoke >/dev/null 2>"$T/sq-err"; }
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block'; do
  read -r sps spf <<<"$v"
  c=$(sqt "Own $v"); sqclaim "$c" || { echo "claim-ticket.sh failed:"; cat "$T/sq-err"; exit 1; }; f=$(sqf "$c"); sp_key "$f" claimed "$sps" "$spf"
  rc=0; PE "$PS/resolve-ticket.sh" "$SPQ" "$c" --resolution "$T/sq-res.md" --model smoke >/dev/null 2>"$T/sq-err" || rc=$?; f=$(sqf "$c")
  { [ "$rc" = 0 ] && [ -z "$(rk_keys "$f" claimed)" ] && fm_parses "$f"; } || SQF="${SQF}resolve-ticket.sh, own lease spelled $v: want exit 0 and no claimed left (rc $rc): $(rk_keys "$f" claimed | tr '\n' '|') $(cat "$T/sq-err")"$'\n'
  c=$(sqt "Other $v"); f=$(sqf "$c"); mv "$(dirname "$f")" "$(dirname "$(lane_of "$SPQ" Working)")/"; f=$(sqf "$c")   # never staked here: another session's claim, written by hand
  SPU=$(date -u -v+20M +%FT%TZ) perl -0pi -e 's/\n---\n/\nclaimed: {by: {name: claude, kind: agent, model: smoke, session: "S-other"}, until: $ENV{SPU}}\n---\n/' "$f"
  sp_key "$f" claimed "$sps" "$spf"; s0=$(sum "$SPQ")
  rc=0; PE "$PS/resolve-ticket.sh" "$SPQ" "$c" --resolution "$T/sq-res.md" --model smoke >/dev/null 2>"$T/sq-err" || rc=$?
  { [ "$rc" = 1 ] && grep -q '(S-other) (live): not this session' "$T/sq-err" && [ "$(sum "$SPQ")" = "$s0" ]; } || SQF="${SQF}resolve-ticket.sh, another session's live lease spelled $v: want exit 1 naming S-other, nothing written (rc $rc): $(cat "$T/sq-err")"$'\n'
done
validate "$SPQ" >/dev/null || SQF="${SQF}the board after the resolves does not validate"$'\n'
[ -z "$SQF" ] || { echo "spelled waiting and claimed keys:"; printf '%s' "$SQF"; exit 1; }
ok "frontier.sh marks a waiting key spelled with a space or quoted (flow or block) and not an empty one; resolve-ticket.sh drops its own spelled claimed key and refuses another session's"
}

sec_braces() {
# triple closing brace: the guard reads only the stamp lines a script wrote (lanework/scripts/lib.sh stamp_lines_ok), so a card whose
# labels line (an iconed kind) or body (a JSON example) holds `}}}` is still written, and a `}}}` in a stamp the script writes is still refused
needs fixture_plan_session
FB="$SK/lanework/scripts/found-board.sh"; FA=(--index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x)   # as the discovery section sets them
BQ="$T/Brace Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$BQ" --model smoke >/dev/null; mkguide "$BQ" 130
cp -R "$VAL" "$BQ/.schema"; printf '<!-- lanework-agent-guide v130 -->\n\nThis machine'"'"'s human answers to `@owner`.\n' > "$BQ/CLAUDE.md"
BLAB='{text: Low, rank: 3, icon: {glyph: arrow.down}, kind: {type: priority, text: Priority, icon: {glyph: flag}}}'
# bracecard <card index.md>: the iconed label kind in the labels (added to the list, or a new line), a JSON block at the end of the body
bracecard() { python3 - "$1" "$BLAB" <<'PY'
import sys, re
p, lab = sys.argv[1:]; t = open(p).read(); head, fm, body = t.split("---\n", 2)
lines = fm.split("\n")
for i, l in enumerate(lines):
    if l.startswith("labels: ["): lines[i] = l[:-1] + ", " + lab + "]"; break
else: lines.insert(len(lines) - 1, "labels: [" + lab + "]")
open(p, "w").write(head + "---\n" + "\n".join(lines) + "---\n" + body.rstrip("\n") + '\n\n```json\n{"a": {"b": {"c": 1}}}\n```\n')
PY
}
! bfirst false >/dev/null || { echo "bfirst hides a failing script"; exit 1; }
bodyof() { awk 'n >= 2 { print } /^---$/ { n++ }' "$1"; }
bsnap() { (cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 shasum) | shasum; }
# bholds <before copy> <after file>: the labels line and the whole old body are as they were (a body only grew by an appended ruling)
bholds() { [ "$(grep -m1 '^labels:' "$1")" = "$(grep -m1 '^labels:' "$2")" ] && [[ "$(bodyof "$2")" == "$(bodyof "$1")"* ]]; }
printf 'Is brace safe?\n\n## Options\n\n- A: yes\n- B: no\n\n## Recommended\n\nA. Simple.\n' > "$T/bq.md"
# bq's stderr goes to a file, printed (to stderr) when the call fails: under set -e a bare failure would end the suite unexplained
bq() { local rc=0; bfirst "$SK/discovery/scripts/file-question.sh" "$BQ" "$1" --round 1 --body "$T/bq.md" --model smoke 2>"$T/bq.err" || rc=$?; [ "$rc" = 0 ] || { echo "bq: file-question.sh failed (rc $rc) for '$1':" >&2; cat "$T/bq.err" >&2; return "$rc"; }; }
BQSELF=$( (BQ="$T/no-such-board.lanework"; bq "Self-check" >/dev/null) 2>&1 ) && { echo "bq hides a failing file-question.sh"; exit 1; }
grep -q "^bq: file-question.sh failed (rc [0-9]*) for 'Self-check':" <<<"$BQSELF" && [ "$(grep -c . <<<"$BQSELF")" -ge 2 ] || { echo "bq does not print why file-question.sh failed: $BQSELF"; exit 1; }
BQM=$(bq "Brace move"); BQA=$(bq "Brace ask"); BQS=$(bq "Brace settle"); BQR=$(bq "Brace record")
bcard() { ls "$BQ"/*/"$1"/index.md; }
for c in "$BQM" "$BQA" "$BQS" "$BQR"; do bracecard "$(bcard "$c")"; done
validate "$BQ" >/dev/null
bsave() { cp "$(bcard "$1")" "$T/brace.before"; }
bsave "$BQM"; "$SK/work/scripts/move-card.sh" "$BQ" "$BQM" Parked --model smoke >/dev/null; bholds "$T/brace.before" "$(bcard "$BQM")" && validate "$BQ" >/dev/null || { echo "move-card.sh refused or changed a card with }}} outside its stamps"; exit 1; }
ok "move-card.sh moves a card whose labels line and body hold a triple brace: labels and body byte for byte, board validates"
printf 'Ship the brace today?\n\nWhy now: it is ready.\nIf no answer: blocked.\nContext: the comment above.\n' > "$T/bask.md"
bsave "$BQA"; "$SK/work/scripts/post-ask.sh" "$BQ" "$BQA" --body "$T/bask.md" --for anyone --option "A: Ship it." --option "B: Hold it." --model smoke >/dev/null; bholds "$T/brace.before" "$(bcard "$BQA")" && grep -q '^waiting:' "$(bcard "$BQA")" && validate "$BQ" >/dev/null || { echo "post-ask.sh refused or changed a card with }}} outside its stamps"; exit 1; }
ok "post-ask.sh sets waiting on a card whose labels line and body hold a triple brace: labels and body byte for byte, board validates"
printf '**2026-11-20**: A. `{"a": {"b": {"c": 1}}}`\n' > "$T/bruling.md"
owner_comment "$(dirname "$(bcard "$BQS")")" 'A.'; bsave "$BQS"; "$SK/discovery/scripts/settle-question.sh" "$BQ" "$BQS" --ruling "$T/bruling.md" --model smoke >/dev/null; bholds "$T/brace.before" "$(bcard "$BQS")" && validate "$BQ" >/dev/null || { echo "settle-question.sh refused or changed a card with }}} outside its stamps"; exit 1; }
ok "settle-question.sh settles a card whose labels line and body hold a triple brace, with a triple brace in the ruling: labels and old body byte for byte, board validates"
printf 'The brace is fine.\n' > "$T/badr.md"
BR=$(bfirst "$SK/discovery/scripts/file-record.sh" "$BQ" "$BQR" --record ADR --title 'Braces }}} are fine' --body "$T/badr.md" --model smoke)
grep -q '^title: "Braces }}} are fine"$' "$(bcard "$BR")" && validate "$BQ" >/dev/null || { echo "file-record.sh refused a title with }}}"; exit 1; }
ok "file-record.sh files a record whose title holds a triple brace; the board validates"
BPL="$T/Brace Plan.lanework"; "$PS/found-plan-board.sh" "$BPL" --model smoke >/dev/null; mkguide "$BPL" 130; cp -R "$VAL" "$BPL/.schema"
printf 'A brace ticket.\n' > "$T/bt.md"
BTK=$(bfirst "$PS/file-ticket.sh" "$BPL" "Brace }}} ticket" --type grilling --body "$T/bt.md" --model smoke)
grep -q '^title: ".*Brace }}} ticket"$' "$BPL"/*/"$BTK"/index.md && validate "$BPL" >/dev/null || { echo "file-ticket.sh refused a title with }}}"; exit 1; }
BT2=$(bfirst "$PS/file-ticket.sh" "$BPL" "Second" --type grilling --body "$T/bt.md" --model smoke)
ok "file-ticket.sh files a ticket whose title holds a triple brace; the board validates"
bpcard() { ls "$BPL"/*/"$1"/index.md; }
bracecard "$(bpcard "$BTK")"; cp "$(bpcard "$BTK")" "$T/brace.before"
PE "$PS/claim-ticket.sh" "$BPL" "$BTK" --model smoke >/dev/null; bholds "$T/brace.before" "$(bpcard "$BTK")" && validate "$BPL" >/dev/null || { echo "claim-ticket.sh refused or changed a card with }}} outside its stamps"; exit 1; }
ok "claim-ticket.sh claims a ticket whose labels line and body hold a triple brace: labels and body byte for byte, board validates"
cp "$(bpcard "$BTK")" "$T/brace.before"; printf 'Done, `{"a": {"b": {"c": 1}}}`.\n' > "$T/bres.md"
PE "$PS/resolve-ticket.sh" "$BPL" "$BTK" --resolution "$T/bres.md" --model smoke >/dev/null; bholds "$T/brace.before" "$(bpcard "$BTK")" && validate "$BPL" >/dev/null || { echo "resolve-ticket.sh refused or changed a card with }}} outside its stamps"; exit 1; }
ok "resolve-ticket.sh resolves a ticket whose labels line and body hold a triple brace: labels and old body byte for byte, board validates"
# stamp values: one quoting rule (lanework/scripts/lib.sh by_of). Every script that stamps a name, model or session either exits 0 and the
# board validates, or exits non-zero and the board is unchanged. brace, quote, backslash, colon-space and hash values all come through quoted
SV=('{n}' 'a"b' 'a\' 'a\"}}}' 'x: y' '#x')
# svsame <case>: the call kept in $T/sv.err was not refused for post-comment.sh's same second, a refusal that writes nothing and would pass
svsame() { ! grep -qF 'one distinct second per comment' "$T/sv.err" || { echo "$1: refused for a comment in the same second:"; cat "$T/sv.err"; exit 1; }; }
svcheck() { local n=$1 b=$2; shift 2; local s rc=0; s=$(bsnap "$b"); "$@" >/dev/null 2>"$T/sv.err" || rc=$?
  svsame "$n"
  if [ "$rc" -eq 0 ]; then validate "$b" >/dev/null || { echo "$n: exit 0 but the board is invalid"; exit 1; }
  else [ "$s" = "$(bsnap "$b")" ] || { echo "$n: exit $rc and the board changed"; exit 1; }; fi; }
svrefused() { local n=$1 want=$2 b=$3; shift 3; local s rc=0; s=$(bsnap "$b"); "$@" >/dev/null 2>"$T/sv.err" || rc=$?
  svsame "$n"
  { [ "$rc" = "$want" ] || { [ "$want" = any ] && [ "$rc" -ne 0 ]; }; } && [ "$s" = "$(bsnap "$b")" ] || { echo "$n: exit $rc (want $want) or the board changed"; exit 1; }; }
# the snapshot and the guard themselves: bsnap differs after a changed byte, a new file and a removed file; a call refused for the same
# second (exit 1, nothing written) fails svcheck and svrefused any
SNP="$T/sv-snap"; mkdir -p "$SNP/a dir"; printf 'a\n' > "$SNP/a dir/a file"; printf 'b\n' > "$SNP/two"; SN0=$(bsnap "$SNP")
printf 'c\n' > "$SNP/two"; SN1=$(bsnap "$SNP"); [ "$SN0" != "$SN1" ] || { echo "bsnap misses a changed byte"; exit 1; }
printf 'n\n' > "$SNP/a dir/new"; SN2=$(bsnap "$SNP"); [ "$SN1" != "$SN2" ] || { echo "bsnap misses a new file"; exit 1; }
rm "$SNP/two"; [ "$SN2" != "$(bsnap "$SNP")" ] || { echo "bsnap misses a removed file"; exit 1; }
SVSTUB=(sh -c 'echo "one distinct second per comment" >&2; exit 1')
! (svcheck stub "$SNP" "${SVSTUB[@]}" >/dev/null) || { echo "svcheck passes a same-second refusal"; exit 1; }
! (svrefused stub any "$SNP" "${SVSTUB[@]}" >/dev/null) || { echo "svrefused any passes a same-second refusal"; exit 1; }
ok "the board snapshot differs after a changed byte, a new file and a removed file; svcheck and svrefused fail a same-second comment refusal"
byof() { grep -m1 '^modified:' "$1" | sed 's/.*by: //'; }
SBQ="$BQ"; BQ="$T/sv-bq.lanework"; cp -R "$SBQ" "$BQ"   # the boards under test are copies; BQ and BPL point at them until the block ends
SBPL="$BPL"; BPL="$T/sv-bpl.lanework"; cp -R "$SBPL" "$BPL"
SVBODY="$T/bask.md"
# start-card.sh stakes through lease.sh (PE) and moves into Active: a pipeline board of its own
BSP="$T/sv-bsp.lanework"; "$FB" "$BSP" "${FA[@]}" --model smoke >/dev/null; mkguide "$BSP" 130; cp -R "$VAL" "$BSP/.schema"; printf '**START: sv.**\n' > "$T/bstart.md"; SCS="$SK/work/scripts/start-card.sh"
SVSC=$(bfirst "$SK/work/scripts/file-card.sh" "$BSP" Approved "SV start refuse" --body "$T/bt.md" --model smoke)
for sv in "${SV[@]}"; do for k in name model session; do
  F=(--model smoke); case $k in model) F=(--model "$sv") ;; name) F+=(--name "$sv") ;; session) F+=(--session "$sv") ;; esac
  svcheck "file-card $k=$sv" "$BQ" "$SK/work/scripts/file-card.sh" "$BQ" Parked "SV card" --body "$SVBODY" "${F[@]}"
  svcheck "file-question $k=$sv" "$BQ" "$SK/discovery/scripts/file-question.sh" "$BQ" "SV q" --round 1 --body "$T/bq.md" "${F[@]}"
  SQ=$(bq "SV id $k $sv"); SQF=$(bcard "$SQ")
  svcheck "label-card $k=$sv" "$BQ" "$SK/work/scripts/label-card.sh" "$BQ" "$SQF" "Needs review" "${F[@]}"
  svcheck "post-ask $k=$sv" "$BQ" "$SK/work/scripts/post-ask.sh" "$BQ" "$SQ" --body "$SVBODY" --for anyone "${F[@]}"
  SQ2=$(bq "SV id2 $k $sv"); owner_comment "$(dirname "$(bcard "$SQ2")")" 'A.'
  svcheck "settle-question $k=$sv" "$BQ" "$SK/discovery/scripts/settle-question.sh" "$BQ" "$SQ2" --ruling "$T/bruling.md" "${F[@]}"
  SQ3=$(bq "SV id3 $k $sv"); owner_comment "$(dirname "$(bcard "$SQ3")")" 'A.'; "$SK/discovery/scripts/settle-question.sh" "$BQ" "$SQ3" --ruling "$T/bruling.md" --model smoke >/dev/null
  svcheck "file-record $k=$sv" "$BQ" "$SK/discovery/scripts/file-record.sh" "$BQ" "$SQ3" --record ADR --title "SV rec" --body "$T/badr.md" "${F[@]}"
  svcheck "file-ticket $k=$sv" "$BPL" "$PS/file-ticket.sh" "$BPL" "SV t" --type grilling --body "$T/bt.md" "${F[@]}"
  ST1=$(bfirst "$PS/file-ticket.sh" "$BPL" "SV claim" --type grilling --body "$T/bt.md" --model smoke)
  svcheck "claim-ticket $k=$sv" "$BPL" PE "$PS/claim-ticket.sh" "$BPL" "$ST1" "${F[@]}"
  ST2=$(bfirst "$PS/file-ticket.sh" "$BPL" "SV resolve" --type grilling --body "$T/bt.md" --model smoke); PE "$PS/claim-ticket.sh" "$BPL" "$ST2" --model smoke >/dev/null
  svcheck "resolve-ticket $k=$sv" "$BPL" PE "$PS/resolve-ticket.sh" "$BPL" "$ST2" --resolution "$T/bres.md" "${F[@]}"
  SC1=$(bfirst "$SK/work/scripts/file-card.sh" "$BSP" Approved "SV start" --body "$T/bt.md" --model smoke)
  svcheck "start-card $k=$sv" "$BSP" PE "$SCS" "$BSP" "$SC1" --comment "$T/bstart.md" "${F[@]}"
  # released at once: a live timer renews after 1000 polls, a write that would land under the refusal loops' snapshots of BSP below
  PE "$SK/lanework/scripts/lease.sh" release "$BSP" "$SC1" --model smoke >/dev/null 2>&1 || true
  # byte identity: the stamp's by is the same from a comment and from a card restamp
  SQ4=$(bq "SV same $k $sv"); SQD=$(dirname "$(bcard "$SQ4")"); ls "$SQD"/comments/*/index.md >/dev/null 2>&1 && C0=$(ls "$SQD"/comments/*/index.md) || C0=""
  # --ahead 3: file-question stamps its comments one and two seconds ahead, so a bare post-comment right after it is refused (one distinct second per comment)
  rc1=0; "$SK/work/scripts/post-comment.sh" "$BQ" "$SQ4" --body "$SVBODY" --ahead 3 "${F[@]}" >/dev/null 2>&1 || rc1=$?
  CN=$(comm -13 <(printf '%s\n' "$C0" | sort) <({ ls "$SQD"/comments/*/index.md 2>/dev/null || true; } | sort) | head -1); CB=$([ -n "$CN" ] && byof "$CN" || true)   # read before the move: it takes the card folder to another lane
  rc2=0; "$SK/work/scripts/move-card.sh" "$BQ" "$SQ4" Parked "${F[@]}" >/dev/null 2>&1 || rc2=$?
  rc3=0; "$SK/work/scripts/label-card.sh" "$BQ" "$(bcard "$SQ4")" "Needs review" "${F[@]}" >/dev/null 2>&1 || rc3=$?
  # every value here is writable: a refusal would skip the comparison, so it fails the case
  [ $rc1 -eq 0 ] && [ $rc2 -eq 0 ] && [ $rc3 -eq 0 ] || { echo "post-comment rc $rc1, move-card rc $rc2, label-card rc $rc3 for $k=$sv: each must write"; exit 1; }
  [ -n "$CB" ] && [ "$CB" = "$(byof "$(bcard "$SQ4")")" ] || { echo "by differs between post-comment and the card after move-card and label-card for $k=$sv: '$CB' vs '$(byof "$(bcard "$SQ4")")'"; exit 1; }
  validate "$BQ" >/dev/null || { echo "post-comment/move-card/label-card $k=$sv: board invalid"; exit 1; }
done; done
ok "file-card, file-question, post-ask, settle-question, file-record, file-ticket, claim-ticket, resolve-ticket, start-card, post-comment and move-card, given {n}, a\"b, a\\, a\\\"}}}, 'x: y' and #x as --name, --model and --session: exit 0 and the board validates, or nothing written; the stamp's by is the same from a comment and a card"
for sv in "${SV[@]}"; do for k in name model; do
  FBN="$T/sv-found.lanework"; rm -rf "$FBN"; F=(--model smoke); case $k in model) F=(--model "$sv") ;; name) F+=(--name "$sv") ;; esac
  rc=0; "$FB" "$FBN" "${FA[@]}" "${F[@]}" >/dev/null 2>&1 || rc=$?
  if [ $rc -eq 0 ]; then cp -R "$VAL" "$FBN/.schema"; validate "$FBN" >/dev/null || { echo "found-board $k=$sv: founded an invalid board"; exit 1; }
  else [ ! -e "$FBN" ] || { echo "found-board $k=$sv: exit $rc but a folder exists"; exit 1; }; fi
done; done
ok "found-board.sh given {n}, a\"b, a\\, a\\\"}}}, 'x: y' and #x as --name or --model: the board validates, or no folder is created"
# a control character in a stamp value is refused by every script with exit 2 and nothing written (stamp_args_ok); an empty --name too
NLV=$'a\nb'; TBV=$'a\tb'
SVQ=$(bq "SV refuse"); owner_comment "$(dirname "$(bcard "$SVQ")")" 'A.'
# the plan scripts run on a board of their own with no claim and no lease timer: nothing writes to it while the snapshots compare
# (stamp_args_ok runs before any state check, so an unclaimed ticket is refused with exit 2 by resolve-ticket.sh too)
SBPL2="$BPL"; BPL="$T/sv-bpl2.lanework"; "$PS/found-plan-board.sh" "$BPL" --model smoke >/dev/null; mkguide "$BPL" 130; cp -R "$VAL" "$BPL/.schema"
SVT=$(bfirst "$PS/file-ticket.sh" "$BPL" "SV refuse t" --type grilling --body "$T/bt.md" --model smoke); SVT2=$(bfirst "$PS/file-ticket.sh" "$BPL" "SV refuse t2" --type grilling --body "$T/bt.md" --model smoke)
C1V=$'a\xc2\x85b'   # a C1 control (U+0085), UTF-8 C2 85
FLS=(--name "$NLV" --model "$NLV" --session "$TBV" --name "" --name "$C1V" --model "$C1V" --session "$C1V")
for ((i = 0; i < ${#FLS[@]}; i += 2)); do
  FF=(--model smoke "${FLS[i]}" "${FLS[i+1]}"); [ "${FLS[i]}" = --model ] && FF=(--model "${FLS[i+1]}"); w=2; [ -z "${FLS[i+1]}" ] && w=any; fl="${FLS[i]}#$i"
  svrefused "file-card $fl" $w "$BQ" "$SK/work/scripts/file-card.sh" "$BQ" Parked "R" --body "$SVBODY" "${FF[@]}"
  svrefused "post-comment $fl" $w "$BQ" "$SK/work/scripts/post-comment.sh" "$BQ" "$SVQ" --body "$SVBODY" "${FF[@]}"
  svrefused "post-ask $fl" $w "$BQ" "$SK/work/scripts/post-ask.sh" "$BQ" "$SVQ" --body "$SVBODY" --for anyone "${FF[@]}"
  svrefused "label-card $fl" $w "$BQ" "$SK/work/scripts/label-card.sh" "$BQ" "$(bcard "$SVQ")" "Needs review" "${FF[@]}"
  svrefused "move-card $fl" $w "$BQ" "$SK/work/scripts/move-card.sh" "$BQ" "$SVQ" Parked "${FF[@]}"
  svrefused "file-question $fl" $w "$BQ" "$SK/discovery/scripts/file-question.sh" "$BQ" "R" --round 1 --body "$T/bq.md" "${FF[@]}"
  svrefused "settle-question $fl" $w "$BQ" "$SK/discovery/scripts/settle-question.sh" "$BQ" "$SVQ" --ruling "$T/bruling.md" "${FF[@]}"
  svrefused "file-record $fl" $w "$BQ" "$SK/discovery/scripts/file-record.sh" "$BQ" "$SQ3" --record ADR --title x --body "$T/badr.md" "${FF[@]}"
  svrefused "file-ticket $fl" $w "$BPL" "$PS/file-ticket.sh" "$BPL" "R" --type grilling --body "$T/bt.md" "${FF[@]}"
  svrefused "claim-ticket $fl" $w "$BPL" PE "$PS/claim-ticket.sh" "$BPL" "$SVT2" "${FF[@]}"
  svrefused "resolve-ticket $fl" $w "$BPL" PE "$PS/resolve-ticket.sh" "$BPL" "$SVT" --resolution "$T/bres.md" "${FF[@]}"
  svrefused "start-card $fl" $w "$BSP" PE "$SCS" "$BSP" "$SVSC" --comment "$T/bstart.md" "${FF[@]}"
done
for fl in --name --model; do
  rm -rf "$T/sv-found.lanework"; rc=0; "$FB" "$T/sv-found.lanework" "${FA[@]}" --model smoke "$fl" "$NLV" >/dev/null 2>&1 || rc=$?
  [ $rc -eq 2 ] && [ ! -e "$T/sv-found.lanework" ] || { echo "found-board $fl newline: exit $rc or a folder exists"; exit 1; }; done
ok "a newline or a C1 control in --name or --model, a tab or a C1 control in --session: exit 2 and nothing written from every stamping script; an empty --name is refused too"
# a reserved signer name (guide § Stamping: anyone, board, healer, shortcuts, tracker; any case), or a name with leading or trailing
# whitespace (refused, never trimmed), is refused by every stamping script, exit 2 and nothing written (stamp_args_ok);
# post-comment.sh and file-card.sh name it on stderr. lease.sh check on a never-held card exits 4 when it accepts the name
# padded: ASCII spaces, and the Unicode spaces Python's str.strip() removes (heal-board.py canon()): a leading U+00A0, a trailing U+3000, a leading U+2003
RNS=(anyone board healer shortcuts tracker Board); PNS=(' board' 'board ' ' alice ' $'\xc2\xa0board' $'alice\xe3\x80\x80' $'\xe2\x80\x83board')
for rn in "${RNS[@]}" "${PNS[@]}"; do
  FF=(--model smoke --name "$rn"); RNM="$rn is a reserved name"
  for p in "${PNS[@]}"; do [ "$p" != "$rn" ] || RNM="'$rn' has leading or trailing whitespace"; done
  for s in post-comment file-card; do
    S0=$(bsnap "$BQ"); rc=0
    if [ $s = post-comment ]; then "$SK/work/scripts/post-comment.sh" "$BQ" "$SVQ" --body "$SVBODY" "${FF[@]}" >/dev/null 2>"$T/rn.err" || rc=$?
    else "$SK/work/scripts/file-card.sh" "$BQ" Parked "R" --body "$SVBODY" "${FF[@]}" >/dev/null 2>"$T/rn.err" || rc=$?; fi
    [ "$rc" = 2 ] && grep -qxF "$s.sh: $RNM; sign as yourself; nothing written" "$T/rn.err" && [ "$S0" = "$(bsnap "$BQ")" ] \
      || { echo "$s --name $rn: exit $rc (want 2), or no message, or the board changed"; cat "$T/rn.err"; exit 1; }
  done
  svrefused "post-ask --name $rn" 2 "$BQ" "$SK/work/scripts/post-ask.sh" "$BQ" "$SVQ" --body "$SVBODY" --for anyone "${FF[@]}"
  svrefused "label-card --name $rn" 2 "$BQ" "$SK/work/scripts/label-card.sh" "$BQ" "$(bcard "$SVQ")" "Needs review" "${FF[@]}"
  svrefused "move-card --name $rn" 2 "$BQ" "$SK/work/scripts/move-card.sh" "$BQ" "$SVQ" Parked "${FF[@]}"
  svrefused "file-question --name $rn" 2 "$BQ" "$SK/discovery/scripts/file-question.sh" "$BQ" "R" --round 1 --body "$T/bq.md" "${FF[@]}"
  svrefused "settle-question --name $rn" 2 "$BQ" "$SK/discovery/scripts/settle-question.sh" "$BQ" "$SVQ" --ruling "$T/bruling.md" "${FF[@]}"
  svrefused "file-record --name $rn" 2 "$BQ" "$SK/discovery/scripts/file-record.sh" "$BQ" "$SQ3" --record ADR --title x --body "$T/badr.md" "${FF[@]}"
  svrefused "file-ticket --name $rn" 2 "$BPL" "$PS/file-ticket.sh" "$BPL" "R" --type grilling --body "$T/bt.md" "${FF[@]}"
  svrefused "claim-ticket --name $rn" 2 "$BPL" PE "$PS/claim-ticket.sh" "$BPL" "$SVT2" "${FF[@]}"
  svrefused "resolve-ticket --name $rn" 2 "$BPL" PE "$PS/resolve-ticket.sh" "$BPL" "$SVT" --resolution "$T/bres.md" "${FF[@]}"
  svrefused "start-card --name $rn" 2 "$BSP" PE "$SCS" "$BSP" "$SVSC" --comment "$T/bstart.md" "${FF[@]}"
  svrefused "lease check --name $rn" 2 "$BQ" PE "$SK/lanework/scripts/lease.sh" check "$BQ" "$SVQ" "${FF[@]}"
  rm -rf "$T/rn-found.lanework"; rc=0; "$FB" "$T/rn-found.lanework" "${FA[@]}" "${FF[@]}" >/dev/null 2>&1 || rc=$?
  [ $rc -eq 2 ] && [ ! -e "$T/rn-found.lanework" ] || { echo "found-board --name $rn: exit $rc (want 2) or a folder exists"; exit 1; }
done
ok "a reserved signer name (anyone, board, healer, shortcuts, tracker, any case) or a padded one (' board', 'board ', ' alice ', a leading U+00A0 or U+2003, a trailing U+3000) as --name: exit 2 and nothing written from every stamping script, lease.sh included, named on stderr"
# values YAML would not read back as the same string (null, ~, a bool word, a number) are quoted: valid, and the same bytes from every script
for nv in null '~' true 123 1e3; do for k in name model; do
  F=(--model smoke); case $k in model) F=(--model "$nv") ;; name) F+=(--name "$nv") ;; esac
  NQ=$(bq "NV same $k $nv"); NQD=$(dirname "$(bcard "$NQ")"); NC0=$({ ls "$NQD"/comments/*/index.md 2>/dev/null || true; } | sort)
  "$SK/work/scripts/post-comment.sh" "$BQ" "$NQ" --body "$SVBODY" --ahead 5 "${F[@]}" >/dev/null || { echo "post-comment.sh refused $k=$nv"; exit 1; }
  NCN=$(comm -13 <(printf '%s\n' "$NC0") <({ ls "$NQD"/comments/*/index.md 2>/dev/null || true; } | sort) | head -1); NCB=$(byof "$NCN")
  "$SK/work/scripts/move-card.sh" "$BQ" "$NQ" Parked "${F[@]}" >/dev/null || { echo "move-card.sh refused $k=$nv"; exit 1; }
  NMB=$(byof "$(bcard "$NQ")")
  svcheck "label-card $k=$nv" "$BQ" "$SK/work/scripts/label-card.sh" "$BQ" "$(bcard "$NQ")" "Needs review" "${F[@]}"
  svcheck "file-card $k=$nv" "$BQ" "$SK/work/scripts/file-card.sh" "$BQ" Parked "NV card" --body "$SVBODY" "${F[@]}"
  [ -n "$NCB" ] && [ "$NCB" = "$NMB" ] && grep -qF "$k: \"$nv\"" <<<"$NMB" && validate "$BQ" >/dev/null || { echo "$k=$nv: not quoted, invalid, or by differs: '$NCB' vs '$NMB'"; exit 1; }
done; done
ok "null, ~, true, 123 and 1e3 as --name or --model are written quoted by file-card, post-comment, move-card and label-card: the board validates and the by is the same from a comment and a card"
# stamp_lines_ok, the last guard, refuses a broken stamp line and passes a quoted brace (nothing now feeds it a bare brace, so it is tested directly)
( . "$SK/lanework/scripts/lib.sh"
  printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: n}}}\n---\nbody }}}\n' > "$T/sl-bad.md"
  printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: "n}}}", kind: agent}}\nlabels: [{text: a, kind: {type: b, icon: {glyph: c}}}]\n---\nbody }}}\n' > "$T/sl-ok.md"
  printf -- '---\nkind: comment\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: n}, kind: agent}}\n---\n' > "$T/sl-open.md"
  ! stamp_lines_ok "$T/sl-bad.md" created && ! stamp_lines_ok "$T/sl-open.md" created && stamp_lines_ok "$T/sl-ok.md" created ) || { echo "stamp_lines_ok: a broken stamp passed or a quoted brace was refused"; exit 1; }
ok "stamp_lines_ok refuses a triple brace and an unbalanced brace on the stamp lines, and passes a quoted brace and a copied iconed label"
# existing bare stamps are unchanged: no quotes, no churn
SVQ2=$(bq "SV bare"); "$SK/work/scripts/post-comment.sh" "$BQ" "$SVQ2" --body "$SVBODY" --model claude-fable-5-2 --name claude --session s-1_2 --ahead 5 >/dev/null
grep -q '^modified: {at: [^,]*, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "s-1_2"}}$' "$(dirname "$(bcard "$SVQ2")")"/comments/*/index.md || { echo "a bare stamp changed"; exit 1; }
ok "a plain --name and --model stay bare in the stamp, byte for byte as before"
# the merge driver's signer quotes model by the same rule, and drops a control character with a note
python3 - "$SK/merge/scripts/lanework-merge.py" <<'PY' || { echo "lanework-merge.py signer: model not quoted"; exit 1; }
import importlib.util, sys, yaml; sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("lm", sys.argv[1]); lm = importlib.util.module_from_spec(spec); spec.loader.exec_module(lm)
for m in ['a: b', '{n}', 'a"b', 'a\\', 'a\\"}}}', '#x', 'plain-1.2', 'null', 'Null', '~', 'true', 'Yes', '123', '1e3', '0x1F', '0o17', '.inf', '-.NaN', '1.5']:
    by = yaml.safe_load("by: " + lm.signer(m))["by"]
    assert by["model"] == m and by["session"] == "merge" and by["name"] == "claude", (m, by)
assert lm.signer("plain-1.2") == '{name: claude, kind: agent, model: plain-1.2, session: "merge"}'
for bad in ("a\nb", "a\x85b", "a\x9fb", "a\x7fb"):
    by = yaml.safe_load("by: " + lm.signer(bad))["by"]; assert "model" not in by, (bad, by)
assert lm.signer("claude-fable-5-2") == '{name: claude, kind: agent, model: claude-fable-5-2, session: "merge"}'
hs = importlib.util.spec_from_file_location("hd", sys.argv[1].replace("merge/scripts/lanework-merge.py", "heal/scripts/heal-descriptors.py")); hd = importlib.util.module_from_spec(hs); hs.loader.exec_module(hd)
for m in ["null", "~", "true", "123", "1e3", "0x1F", ".inf", "a: b"]:
    assert yaml.safe_load("v: " + hd.scalar(m))["v"] == m, m
for m in ["claude", "claude-fable-5-2", "smoke", "m"]:
    assert hd.scalar(m) == m, m
PY
ok "lanework-merge.py signer: model 'a: b', '{n}', a quote, a backslash and '#x' parse back unchanged, a plain model stays bare, a control character is dropped"
python3 - "$SK/merge/scripts/lanework-merge.py" <<'PY' || { echo "lanework-merge.py stamp_desc: a quoted name cut short"; exit 1; }
import importlib.util, sys; sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("lm", sys.argv[1]); lm = importlib.util.module_from_spec(spec); spec.loader.exec_module(lm)
for n in ['a, b "c" \\ d}', 'plain-name', 'x y']:
    q = n if n == 'plain-name' else '"' + n.replace('\\', '\\\\').replace('"', '\\"') + '"'   # the writer's yaml_quote
    e = [('modified', ['modified: {at: 2026-11-22T10:00:00Z, by: {name: %s, kind: agent, model: m}}' % q])]
    assert lm.stamp_desc(e) == '2026-11-22T10:00:00Z, ' + n, (n, lm.stamp_desc(e))
assert lm.stamp_desc([('modified', ['modified: {at: 2026-11-22T10:00:00Z}'])]) == '2026-11-22T10:00:00Z, the owner'
assert lm.stamp_desc([('modified', ['modified: {at: 2026-11-22T10:00:00Z, by: {name: "open, kind: agent}}'])]) == '2026-11-22T10:00:00Z, "open'
PY
ok "lanework-merge.py stamp_desc: a quoted name holding a comma, quotes, a backslash and a brace prints whole; a bare name and no name as before"
BQ="$SBQ"; BPL="$SBPL"
# by_of quotes `session` always: a brace, even a triple one, inside the quoted session is a valid stamp
for sv in 'a{b' 'x}' 'x}}}'; do
  BQS2=$(bq "Brace session $sv"); "$SK/work/scripts/move-card.sh" "$BQ" "$BQS2" Parked --model smoke --session "$sv" >/dev/null || { echo "move-card.sh refused --session $sv"; exit 1; }
  grep -qF "session: \"$sv\"" "$(bcard "$BQS2")" && validate "$BQ" >/dev/null || { echo "move-card.sh --session $sv: stamp or board wrong"; exit 1; }
done
BQS3=$(bq "Brace session comment"); "$SK/work/scripts/post-comment.sh" "$BQ" "$BQS3" --body "$T/bruling.md" --model smoke --session 'a{b}}}' --ahead 5 >/dev/null && validate "$BQ" >/dev/null || { echo "post-comment.sh refused a braced --session"; exit 1; }
ok "a --session holding a brace, or a triple brace, is a valid quoted stamp: move-card.sh and post-comment.sh write it and the board validates"
# a card whose front matter closes with trailing spaces after the --- : the guard stops there, so a body line that starts like a stamp key is not read
BQT=$(bq "Brace trailing fence"); BQTF=$(bcard "$BQT"); owner_comment "$(dirname "$BQTF")" 'A.'; python3 - "$BQTF" <<'PY'
import sys
p = sys.argv[1]; h, fm, b = open(p).read().split("---\n", 2)
open(p, "w").write(h + "---\n" + fm + "---  \n" + b.rstrip("\n") + '\n\nmodified: {"a": {"b": {"c": 1}}}\n')
PY
"$SK/discovery/scripts/settle-question.sh" "$BQ" "$BQT" --ruling "$T/bruling.md" --model smoke >/dev/null || { echo "settle-question.sh refused a card whose front matter closes with trailing spaces"; exit 1; }
grep -qxF 'modified: {"a": {"b": {"c": 1}}}' "$(bcard "$BQT")" || { echo "settle-question.sh changed the body line that looks like a stamp"; exit 1; }
ok "a card whose closing --- has trailing spaces: the guard stops at it, so a body line starting like a stamp key is not read (settle-question.sh exits 0, line unchanged)"
if grep -rn "grep -q '}}}'" "$SK" | grep -v '/lib.sh:' | grep -q .; then echo "a script still greps a whole file for a triple brace:"; grep -rn "grep -q '}}}'" "$SK" | grep -v '/lib.sh:'; exit 1; fi
ok "no script outside lib.sh greps a whole file for a triple brace"
}

sec_lint_ask() {
# work: lint-ask. A comment is a question if and only if its frontmatter carries `ask` (the app's Schema/1/ASK.md)
needs fixture_discovery
LA="$SK/work/scripts/lint-ask.sh"
# the shared conformance vectors (tests/fixtures/ask-vectors, copied from the app): every one, accept = no code, reject = exactly its codes
VX="$ROOT/tests/fixtures/ask-vectors"
python3 - "$VX" "$LA" > "$T/vectors.out" <<'PY' || { cat "$T/vectors.out"; exit 1; }
import json, subprocess, sys
d, la = sys.argv[1], sys.argv[2]
e = json.load(open(d + "/expected.json"))
assert len(e["codes"]) == 14, "the fixed list is 14 codes"
na = nr = 0; bad = []
for v in e["vectors"]:
    r = subprocess.run(["bash", la, d + "/" + v["file"]], capture_output=True, text=True)
    got = sorted({l.split(" ", 1)[0] for l in r.stdout.splitlines() if l.startswith("ask-")})
    assert all(c in e["codes"] for c in got), (v["file"], got)
    if v["verdict"] == "accept":
        if got or r.returncode != 0: bad.append("%s: accept, got %s rc %d" % (v["file"], got, r.returncode))
        else: na += 1
    else:
        if got != sorted(v["codes"]) or r.returncode != 1: bad.append("%s: want %s, got %s rc %d" % (v["file"], sorted(v["codes"]), got, r.returncode))
        else: nr += 1
print("accept %d, reject %d" % (na, nr))
for b in bad: print(b)
sys.exit(1 if bad or na != 14 or nr != 35 else 0)
PY
grep -q '"file": "reject/label-bare-yes.md"' "$VX/expected.json" && grep -q '{label: Yes, text: "Go"}' "$VX/reject/label-bare-yes.md" || { echo "the vectors lost the bare-Yes reject"; exit 1; }
ok "lint-ask.sh on the shared ask vectors: $(head -1 "$T/vectors.out") pass, each reject with exactly its reason codes; a bare label: Yes is ask-label-not-a-string"

# kc <name> <ask block or -> < body: a comment file with that key (- = none)
kc() { { printf -- '---\nschema: 1\nkind: comment\ncreated:  %s\nmodified: %s\n' "$STAMP" "$STAMP"; [ "$2" = - ] || printf '%s\n' "$2"; printf -- '---\n'; cat; } > "$T/$1.md"; }
K2='ask:
  for: anyone
  options:
    - {label: A, text: "Ship it"}
    - {label: B, text: "Hold it"}
    - {label: Recap, text: "Explain this in plain terms first"}'
K0='ask:
  for: anyone'
printf 'Should the drag fix go in now?\n\nWhy now: it blocks the build.\nIf no answer: blocked.\nContext: body.\n' | kc q-good "$K2"
printf 'Maybe ship it; worth a try? and also this?\n' | kc q-bad "$K2"
printf 'Run the drag check and reply here when done.\n\nIf no answer: blocked.\nContext: the comment above.\n' | kc q-noopt "$K0"
o=$("$LA" "$T/q-good.md") && [ -z "$o" ] || { echo "lint-ask: a clean question: $o"; exit 1; }
"$LA" "$T/q-noopt.md" >/dev/null || { echo "lint-ask failed a clean question with no options"; exit 1; }
o=$("$LA" "$T/q-bad.md") && { echo "lint-ask passed a hedged, chained question"; exit 1; }
grep -q 'question marks' <<<"$o" && grep -q 'semicolon' <<<"$o" && grep -q 'hedged' <<<"$o" && ! grep -q '^ask-' <<<"$o" || { echo "lint-ask: want the prose violations only: $o"; exit 1; }
W=$(printf 'Should the drag fix go in now?\n' | wc -w | tr -d ' ')
{ printf 'Should the drag fix go in now?'; for _ in $(seq 1 $((79 - W))); do printf ' word'; done; printf '\n'; } | kc q-79 "$K2"
{ printf 'Should the drag fix go in now?'; for _ in $(seq 1 $((80 - W))); do printf ' word'; done; printf '\n'; } | kc q-80 "$K2"
"$LA" "$T/q-79.md" >/dev/null || { echo "lint-ask failed a 79-word question"; exit 1; }
o=$("$LA" "$T/q-80.md") && { echo "lint-ask passed an 80-word question"; exit 1; }; grep -q '^80 words' <<<"$o" || { echo "want the word count: $o"; exit 1; }
printf 'Should [572e3b41](lanework://0b1e2a3c-4d5e-4f60-8a7b-9c0d1e2f3a4b/572e3b41-5762-44dc-993c-66875f954f6b) ship before 7259cd45?\n' | kc q-link "$K2"
o=$("$LA" "$T/q-link.md") && { echo "lint-ask passed a bare card id"; exit 1; }; grep -q 'card 7259cd45 named without' <<<"$o" && ! grep -q 572e3b41 <<<"$o" || { echo "want the bare id only: $o"; exit 1; }
ok "lint-ask on a question: a clean body passes (options or none), and the prose rules fail it: 80 words (79 pass), two question marks, a semicolon, hedging, a bare card id"
# skills-only warnings: never fail
printf '@anyone Should the drag fix go in now?\n\nOptions:\n- A: Ship it\n- B: Hold it\n\nIf no answer: blocked.\n' | kc q-oldbody "$K2"
o=$("$LA" "$T/q-oldbody.md") || { echo "lint-ask failed a question whose body keeps the old lines: $o"; exit 1; }
grep -q '^warning: the body opens with a handle' <<<"$o" && grep -q '^warning: an options block in the body' <<<"$o" || { echo "want both body warnings: $o"; exit 1; }
printf 'Should the drag fix go in now?\n' | kc q-norecap 'ask:
  for: anyone
  options:
    - {label: A, text: "Ship it"}
    - {label: B, text: "Hold it"}'
o=$("$LA" "$T/q-norecap.md") || { echo "lint-ask failed a question without Recap: $o"; exit 1; }; grep -q '^warning: the options do not end with the standing' <<<"$o" || { echo "want the Recap warning: $o"; exit 1; }
"$LA" "$T/q-noopt.md" | grep -q Recap && { echo "a question with no options got the Recap warning"; exit 1; }
ok "lint-ask warns, never fails, on an opening handle or option lines left in a question's body, and on options that do not end with Recap"
# no key: an ordinary comment. A look-alike prints one warning; post-comment.sh refuses it
printf '@kim Should we ship it?\n' | kc n-handle -
printf 'Should we ship it?\n\n- A: Ship\n- B: Hold\n' | kc n-qopts -
printf 'Pick one.\n\nOptions:\n- A: Ship\n- B: Hold\n' | kc n-optsline -
printf '**Shipped.**\n\nPer @kim we shipped it. Quoting `@anyone` in a span.\n\n- A: done\n- B: done\n' | kc n-record -
printf '@kim Should we ship it?\n' > "$T/n-bare.md"
for f in n-handle n-qopts n-optsline n-bare; do o=$("$LA" "$T/$f.md") && [ "$(grep -c '^warning: look-alike' <<<"$o")" = 1 ] || { echo "lint-ask, $f: want one look-alike warning and exit 0: $o"; exit 1; }; done
o=$("$LA" "$T/n-record.md") && [ -z "$o" ] || { echo "lint-ask, a record with a mid-sentence mention and a list: want silence: $o"; exit 1; }
ok "lint-ask on a comment with no key checks nothing: a leading handle, or option lines with a ? or Options:, prints one look-alike warning, exit 0; a record is silent"
rc=0; "$LA" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "lint-ask with no arguments: want exit 2, got $rc"; exit 1; }
rc=0; "$LA" "$T/q-good.md" "$T/no-such-board" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "lint-ask with a board that is no folder: want exit 2, got $rc"; exit 1; }
rc=0; "$LA" "$T/q-good.md" "$D" x >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "lint-ask with three arguments: want exit 2, got $rc"; exit 1; }
printf -- '---\nschema: 1\nkind: comment\nask: {for: [kim\n---\nBody.\n' > "$T/q-broken.md"
o=$("$LA" "$T/q-broken.md") && { echo "lint-ask passed a frontmatter that does not parse"; exit 1; }; grep -q '^unreadable frontmatter (unparseable-yaml)' <<<"$o" || { echo "want the unreadable line: $o"; exit 1; }
ok "lint-ask exits 2 on no argument, three, or a board that is no folder, and fails a frontmatter that does not parse"
# --board: the sweep's check, malformed keys and look-alikes on a board
LB="$T/LintAsk.lanework"; rm -rf "$LB"; mkdir -p "$LB/aaaa0000-0000-4000-8000-0000000000b1/aaaa0000-0000-4000-8000-0000000000c1/comments"
LC="$LB/aaaa0000-0000-4000-8000-0000000000b1/aaaa0000-0000-4000-8000-0000000000c1/comments"; printf -- '---\nschema: 1\nkind: board\ntitle: "L"\n---\n' > "$LB/index.md"
for n in 1 2 3 4; do mkdir -p "$LC/dddd0000-0000-4000-8000-00000000000$n"; done
cp "$T/q-good.md" "$LC/dddd0000-0000-4000-8000-000000000001/index.md"
cp "$VX/reject/one-option.md" "$LC/dddd0000-0000-4000-8000-000000000002/index.md"
cp "$T/n-handle.md" "$LC/dddd0000-0000-4000-8000-000000000003/index.md"
cp "$T/n-record.md" "$LC/dddd0000-0000-4000-8000-000000000004/index.md"
mkdir -p "$LB/.trash/x/comments/y"; cp "$VX/reject/one-option.md" "$LB/.trash/x/comments/y/index.md"
mkguide "$LB" 130
o=$("$LA" --board "$LB") && { echo "lint-ask --board: want exit 1"; exit 1; }
[ "$(grep -c . <<<"$o")" = 2 ] && grep -qx "malformed aaaa0000-0000-4000-8000-0000000000b1/aaaa0000-0000-4000-8000-0000000000c1/comments/dddd0000-0000-4000-8000-000000000002/index.md: ask-options-one at #/ask/options: one option is not a choice: write none, or two or more" <<<"$o" \
  && grep -q '^look-alike .*/dddd0000-0000-4000-8000-000000000003/index.md: the body opens with a handle' <<<"$o" || { echo "lint-ask --board: $o"; exit 1; }
rm -r "$LC/dddd0000-0000-4000-8000-000000000002" "$LC/dddd0000-0000-4000-8000-000000000003"
o=$("$LA" --board "$LB") && [ -z "$o" ] || { echo "lint-ask --board on a clean board: $o"; exit 1; }
ok "lint-ask --board reports a malformed key and a look-alike, one line each with the path and the reason code, skips .trash, and is silent on a clean board"

# --writing: a writer is about to post the key; a body that opens with a handle or carries an options block is refused, a prose list is not
o=$("$LA" --writing "$T/q-oldbody.md") && { echo "lint-ask --writing passed an old-form body under a key"; exit 1; }
[ "$(grep -c '^body-shape: ' <<<"$o")" = 2 ] && grep -q 'with --for' <<<"$o" && grep -q 'with --option' <<<"$o" || { echo "lint-ask --writing: want both body-shape lines naming the flags: $o"; exit 1; }
printf 'Should the drag fix go in now?\n\n- Fixed: the drag\n- Moved: the card\n\nWhy now: it blocks the build.\n' | kc q-prose "$K2"
printf 'Should the drag fix go in now?\n\nOptions:\n\n1. Ship\n2. Hold\n' | kc q-numbered "$K2"
o=$("$LA" --writing "$T/q-prose.md") && [ -z "$o" ] || { echo "lint-ask --writing refused a prose bullet list: $o"; exit 1; }
o=$("$LA" --writing "$T/q-numbered.md") && { echo "lint-ask --writing passed an Options: line over a numbered list"; exit 1; }
ok "lint-ask --writing refuses a keyed body that opens with a handle or carries an options block (an Options: line over any list, or the Recap line), naming --for and --option; a prose bullet list of Label: text lines passes"
# the delimiter as the app reads it, a byte-order mark, and the sweep on a key-less comment outside the reader's dialect
printf -- '--- \nschema: 1\nkind: comment\nask: anyone\n---\t\nWhich?\n' > "$T/q-spaced.md"
o=$("$LA" "$T/q-spaced.md") && { echo "lint-ask passed a malformed key under a --- line with trailing whitespace"; exit 1; }; grep -q '^ask-not-a-mapping' <<<"$o" || { echo "want ask-not-a-mapping: $o"; exit 1; }
{ printf '\xef\xbb\xbf'; cat "$T/q-good.md"; } > "$T/q-bom.md"
o=$("$LA" "$T/q-bom.md") && { echo "lint-ask passed a file with a byte-order mark"; exit 1; }; grep -q '^byte-order mark' <<<"$o" || { echo "want the byte-order mark line: $o"; exit 1; }
LD="$T/LintDialect.lanework"; rm -rf "$LD"; mkdir -p "$LD/l/c/comments/x" "$LD/l/c/comments/y"; printf -- '---\nschema: 1\nkind: board\n---\n' > "$LD/index.md"; mkguide "$LD" 130
printf -- '---\nschema: 1\nkind: comment\nnotes: |\n  a block scalar\n---\nA record.\n' > "$LD/l/c/comments/x/index.md"; cp "$T/q-spaced.md" "$LD/l/c/comments/y/index.md"
o=$("$LA" --board "$LD") && { echo "lint-ask --board: want exit 1"; exit 1; }
[ "$o" = "malformed l/c/comments/y/index.md: ask-not-a-mapping at #/ask: \`ask\` is string, not a mapping" ] || { echo "lint-ask --board: want the spaced-delimiter key only, never the key-less block scalar: $o"; exit 1; }
printf '\xef\xbb\xbf@anyone Which lane?\n' > "$T/bom-bare.md"; BB="$T/BomBelow.lanework"; rm -rf "$BB"; mkguide "$BB" 130
"$LA" "$T/bom-bare.md" >/dev/null && { echo "lint-ask with no board passed a file with a mark"; exit 1; }
"$LA" "$T/bom-bare.md" "$BB" >/dev/null && { echo "lint-ask with a board passed a file with a mark"; exit 1; }
ok "lint-ask reads --- with trailing whitespace as the app does (a malformed key there is reported, by --board too), reports a byte-order mark (with a board or none), and --board is silent on a key-less comment outside the reader's dialect"
# the floor: GUIDE_FLOOR is one bare 130 (the guide that teaches the key); lint-ask with a board below it, or with no guide, exits 2
AKG=$(sed -n 's/^GUIDE_FLOOR=\([0-9][0-9]*\)$/\1/p' "$SK/lanework/scripts/lib.sh")
[ "$AKG" = 130 ] && [ "$(grep -c '^GUIDE_FLOOR=' "$SK/lanework/scripts/lib.sh")" = 1 ] || { echo "GUIDE_FLOOR must be one bare 130 (the guide that teaches the key), got '$AKG'"; exit 1; }
KO="$T/KeyOnly.lanework"; KB="$T/KeyBelow.lanework"; mkguide "$KO" "$AKG"; mkguide "$KB" $((AKG - 1))
ko() { ( . "$SK/lanework/scripts/lib.sh"; guide_floor "$1" ) 2>/dev/null; }
ko "$KO" && ! ko "$KB" && ! ko "$T/no-such-board" || { echo "guide_floor: at $AKG true, below it false, with no guide false"; exit 1; }
o=$("$LA" "$T/n-handle.md" "$KO") && grep -q '^warning: look-alike' <<<"$o" || { echo "lint-ask at the floor: want the look-alike: $o"; exit 1; }
for b in "$KB" "$T/no-such-board-dir"; do mkdir -p "$b"; rc=0; "$LA" "$T/n-handle.md" "$b" >/dev/null 2>"$T/err.txt" || rc=$?
  [ "$rc" = 2 ] && grep -q 'run the heal skill, then migrate' "$T/err.txt" || { echo "lint-ask on a board below the floor ($b): want exit 2 and the floor line (rc $rc)"; cat "$T/err.txt"; exit 1; }
  rc=0; "$LA" --board "$b" >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "lint-ask --board on a board below the floor ($b): want exit 2, got $rc"; exit 1; }; done
ok "GUIDE_FLOOR is one bare 130; guide_floor is true at it, false below it and with no guide; lint-ask with such a board (one file or --board) exits 2 with the floor line; at it a key-less handle-led comment is a look-alike"

# guide_version reads the stamp, from AGENTS.md when CLAUDE.md is absent; owner_handle too
G118="$T/G118.lanework"; G114="$T/G114.lanework"; GNONE="$T/GNone.lanework"
mkguide "$G118" 118; mkguide "$G114" 114; mkdir -p "$GNONE"
{ [ "$(gv "$G118")" = 118 ] && [ "$(gv "$G114")" = 114 ] && [ -z "$(gv "$GNONE")" ]; } \
  || { echo "guide_version: 118=$(gv "$G118") 114=$(gv "$G114") none=$(gv "$GNONE")"; exit 1; }
GAG="$T/GAgents.lanework"; mkguide "$GAG" 118; mv "$GAG/CLAUDE.md" "$GAG/AGENTS.md"
[ "$(gv "$GAG")" = 118 ] || { echo "guide_version ignores AGENTS.md when CLAUDE.md is absent"; exit 1; }
[ "$( . "$SK/lanework/scripts/lib.sh"; owner_handle "$GAG" )" = kim ] || { echo "owner_handle ignores AGENTS.md when CLAUDE.md is absent"; exit 1; }
ok "guide_version reads the stamp, and owner_handle the handle, from AGENTS.md when CLAUDE.md is absent"
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/fq-any.md"
for g in 130; do
  FQ="$T/FQ$g Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$FQ" --model smoke >/dev/null; mkguide "$FQ" 130; mkguide "$FQ" "$g"
  O=$("$SK/discovery/scripts/file-question.sh" "$FQ" "Pricing" --round 1 --body "$T/fq-any.md" --model smoke 2>&1)
  ! grep -q 'lint-ask warning' <<<"$O" || { echo "$O"; exit 1; }
  FC="$(ls "$FQ"/*/"$(head -1 <<<"$O" | sed 's#.*/##')"/index.md)"; FA="$(dirname "$FC")/comments/$(sed -n 's/^ask comment //p' <<<"$O")/index.md"
  want=anyone
  grep -q "^waiting: {for: $want, " "$FC" && grep -qx "  for: $want" "$FA" && grep -qx '    - {label: A, text: "free"}' "$FA" && grep -qx '    - {label: Recap, text: "Explain this in plain terms first"}' "$FA" \
    && grep -qx 'Is sync free?' "$FA" && ! grep -q '^@\|^- \|^Options:' "$FA" && "$LA" "$FA" "$FQ" >/dev/null || { echo "file-question on v$g: want $want"; head -12 "$FC"; cat "$FA"; exit 1; }
done
printf 'Is sync free?\n\n## Options\n\n- A: free\n\n## Recommended\n\nA. Simple.\n' > "$T/fq-one.md"
FQ="$T/FQone Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$FQ" --model smoke >/dev/null; mkguide "$FQ" 130; mkguide "$FQ" 130; S0=$(sum "$FQ")
rc=0; O=$("$SK/discovery/scripts/file-question.sh" "$FQ" "One" --round 1 --body "$T/fq-one.md" --model smoke 2>&1) || rc=$?
[ "$rc" = 1 ] && grep -q '^ask-options-one' <<<"$O" && [ "$S0" = "$(sum "$FQ")" ] || { echo "file-question with one option: rc $rc, $O"; exit 1; }
# a board no app has opened (no guide), a guide with no readable number, both guide files unreadable, a dangling link or a directory
# for a guide: refused at the floor by the writers, one line naming it, nothing written; AGENTS.md's number behind an unstamped CLAUDE.md passes
NG="$T/NoGuide Pipeline.lanework"; "$SK/lanework/scripts/found-board.sh" "$NG" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --model smoke >/dev/null
[ ! -e "$NG/CLAUDE.md" ] && [ ! -e "$NG/AGENTS.md" ] || { echo "found-board.sh wrote a guide; the no-guide case needs none"; exit 1; }
printf 'Should we keep the lane?\n' > "$T/ng-q.md"
nonum() { printf 'no version here\n\n**This board'"'"'s human answers to `@kim` right now**\n' > "$1/CLAUDE.md"; }
NGN="$T/NoNumber Pipeline.lanework"; cp -R "$NG" "$NGN"; nonum "$NGN"
NGL="$T/Dangling Pipeline.lanework"; cp -R "$NG" "$NGL"; ln -s "$T/no-such-guide.md" "$NGL/CLAUDE.md"
NGR="$T/GuideDir Pipeline.lanework"; cp -R "$NG" "$NGR"; mkdir -p "$NGR/CLAUDE.md"
for c in "$NG|guide is missing" "$NGN|no readable version number" "$NGL|no readable version number" "$NGR|no readable version number"; do b=${c%%|*}; NS0=$(sum "$b"); rc=0
  "$SK/work/scripts/post-ask.sh" "$b" aaaa0000-0000-4000-8000-0000000000c1 --body "$T/ng-q.md" --model smoke --for anyone >/dev/null 2>"$T/err.txt" || rc=$?
  [ "$rc" = 1 ] && [ "$(grep -c . "$T/err.txt")" = 1 ] && grep -q "${c#*|}" "$T/err.txt" && [ "$NS0" = "$(sum "$b")" ] || { echo "post-ask.sh on $b: want exit 1 and one line naming '${c#*|}', nothing written (rc $rc)"; cat "$T/err.txt"; exit 1; }
done
NGD="$T/NoGuide Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$NGD" --model smoke >/dev/null
FQN="$T/FQNoNumber Discovery.lanework"; cp -R "$NGD" "$FQN"; nonum "$FQN"
for c in "$NGD|guide is missing" "$FQN|no readable version number"; do b=${c%%|*}; NS0=$(sum "$b"); rc=0
  O=$("$SK/discovery/scripts/file-question.sh" "$b" "Pricing" --round 1 --body "$T/fq-any.md" --model smoke 2>&1) || rc=$?
  [ "$rc" = 1 ] && grep -q "${c#*|}" <<<"$O" && [ "$NS0" = "$(sum "$b")" ] || { echo "file-question.sh on $b: want exit 1 naming '${c#*|}', nothing written (rc $rc): $O"; exit 1; }
done
if [ "$(id -u)" = 0 ]; then echo "# skip: guide files at mode 000 (running as root reads them)"
else GUR="$T/GUnreadable.lanework"; mkguide "$GUR" 130; cp "$GUR/CLAUDE.md" "$GUR/AGENTS.md"; chmod 000 "$GUR/CLAUDE.md" "$GUR/AGENTS.md"
  rc=0; ( . "$SK/lanework/scripts/lib.sh"; guide_floor "$GUR" ) 2>"$T/err.txt" || rc=$?; chmod 644 "$GUR/CLAUDE.md" "$GUR/AGENTS.md"
  [ "$rc" = 1 ] && grep -q 'no readable version number' "$T/err.txt" || { echo "guide_floor on both guide files at mode 000 (stamp 130): want 1 and no readable number (rc $rc)"; cat "$T/err.txt"; exit 1; }
fi
GSP="$T/GSplit.lanework"; mkguide "$GSP" 130; mv "$GSP/CLAUDE.md" "$GSP/AGENTS.md"; printf 'no version here\n' > "$GSP/CLAUDE.md"
( . "$SK/lanework/scripts/lib.sh"; guide_floor "$GSP" ) || { echo "guide_floor: AGENTS.md at 130 behind an unstamped CLAUDE.md must pass"; exit 1; }
ok "the floor: post-ask.sh and file-question.sh refuse a board with no guide (missing), a guide with no readable number, a dangling link or a directory for a guide (exit 1, one line naming it, nothing written); both guide files unreadable is no readable number; AGENTS.md at 130 behind an unstamped CLAUDE.md passes"
printf '@anyone Is sync free?\n\nOptions:\n- A: free\n- B: paid\n- Recap: Explain this in plain terms first\n' > "$T/fq-oldask.md"
rc=0; O=$("$SK/discovery/scripts/file-question.sh" "$FQ" "Old" --round 1 --body "$T/fq-any.md" --ask "$T/fq-oldask.md" --model smoke 2>&1) || rc=$?
[ "$rc" = 1 ] && grep -q '^body-shape: ' <<<"$O" && [ "$S0" = "$(sum "$FQ")" ] || { echo "file-question --ask with an old-form body: rc $rc, $O"; exit 1; }
ok "file-question.sh writes the ask key on a v130 board (for anyone, the body's options, Recap last) and a prose body; refuses one option, and an --ask body in the old form, writing nothing"
for s in "$SK/lanework/scripts/heal-board.py" "$SK/heal/scripts/heal-descriptors.py"; do
  AB="$T/AnyHeal.lanework"; rm -rf "$AB"; cp -R "$D" "$AB"
  S0=$(sum "$AB"); rc=0; "$s" "$AB" --apply --name anyone --model test >/dev/null 2>"$T/anyone.err" || rc=$?
  [ "$rc" -eq 64 ] && grep -q 'anyone is reserved for the app' "$T/anyone.err" && [ "$S0" = "$(sum "$AB")" ] || { echo "$s --name anyone: rc=$rc"; cat "$T/anyone.err"; exit 1; }
done
ok "heal-board and heal-descriptors refuse --name anyone, writing nothing"
# lint-ask.sh --board and post-ask.sh over board files that start with a UTF-8 byte-order mark, in both locales, on a board at the gate.
# --board reads a marked comment through the mark: a keyed one prints its byte-order mark line and the key's own faults, a key-less one is
# judged on its body (the same look-alike as unmarked). post-ask.sh refuses a marked card by name before anything lands
BA="$T/bom-ask.lanework"; bom_pipeline "$BA"; mkguide "$BA" 130; BAK="$BC/comments/f9000000-0000-4000-8000-0000000000a1"; BAL="$BC/comments/f9000000-0000-4000-8000-0000000000a2"
mkdir -p "$BAK" "$BAL"
printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:00Z, by: {name: claude, kind: agent, model: smoke}}\nask:\n  for: anyone\n  options:\n    - {label: A, text: "Only one"}\n---\nShip it?\n' > "$BAK/index.md"
printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:01Z, by: {name: claude, kind: agent, model: smoke}}\n---\n@kim Ship it today?\n' > "$BAL/index.md"
plain=$("$SK/work/scripts/lint-ask.sh" --board "$BA" || true)
grep -q '^malformed .*f9000000-0000-4000-8000-0000000000a1/index.md: ask-' <<<"$plain" && grep -q '^look-alike .*f9000000-0000-4000-8000-0000000000a2' <<<"$plain" \
  || { echo "lint-ask.sh --board unmarked: want a malformed key and a look-alike: $plain"; exit 1; }
bomify "$BAK/index.md"; bomify "$BAL/index.md"
for L in $BOM_LOCALES; do
  rc=0; out=$(LC_ALL=$L "$SK/work/scripts/lint-ask.sh" --board "$BA") || rc=$?
  { [ "$rc" = 1 ] && [ "$(grep -v 'byte-order mark' <<<"$out")" = "$plain" ] && grep -q '^malformed .*f9000000-0000-4000-8000-0000000000a1/index.md: byte-order mark' <<<"$out"; } \
    || { echo "lint-ask.sh --board through marks ($L): want the unmarked lines plus the keyed comment's mark line (rc $rc):"; echo "$out"; exit 1; }
done
printf 'Ship the thing today?\n' > "$T/bom-ask.md"; BAC=$("$SK/work/scripts/file-card.sh" "$BA" Ideas "Ask me" --body "$T/bom-body.md" --model smoke 2>/dev/null); bomify "$BAC/index.md"
for L in $BOM_LOCALES; do
  s0=$(sum "$BA"); rc=0
  LC_ALL=$L "$SK/work/scripts/post-ask.sh" "$BA" "$(basename "$BAC")" --body "$T/bom-ask.md" --for anyone --option "A: Ship" --option "B: Hold" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "post-ask.sh on a marked card ($L)" "$rc" "$T/bom-err" "$(basename "$BAC")" "$BA" "$s0"
done
ok "lint-ask.sh --board reads marked comments through the mark (a keyed one's faults, a key-less one's look-alike), and post-ask.sh refuses a marked card by name, nothing written (C and UTF-8)"
}

sec_lint_stamps() {
# work: lint-stamps (a copy of the discovery board, so the board under test is never edited in place)
needs fixture_discovery
needs fixture_sentinel
LS="$SK/work/scripts/lint-stamps.sh"; SB="$T/Stamps.lanework"; cp -R "$D" "$SB"
SC=$(ls "$SB"/*/*/index.md | head -1)
# setstamp <card file> modified|waiting <seconds-ahead>: set that stamp from the clock, ahead by N seconds
setstamp() { local ts; ts=$(date -u -v+${3}S +%FT%TZ)
  if [ "$2" = modified ]; then sed -i '' -E "s/^modified: \{at: [^,}]*/modified: {at: $ts/" "$1"
  else awk -v w="waiting: {for: rzen, since: $ts, comment: 11111111-1111-4111-8111-111111111111}" '/^waiting:/ {next} {print} /^modified:/ && !d {print w; d=1}' "$1" > "$1.new" && mv "$1.new" "$1"; fi; }
SBL=$(dirname "$(dirname "$SC")"); SBS="$SBL/f1000000-0000-4000-8000-000000000001"; sent_card "$SBL" "$(basename "$SBS")"
rc=0; out=$("$LS" "$SB" 2>&1) || rc=$?; [ "$rc" -eq 1 ] && [ "$(sed -E 's/is [0-9]+s ahead/is Ns ahead/' <<<"$out")" = "$SBS/index.md: modified.at $SENT_TS is Ns ahead" ] || { echo "lint-stamps on a board with only a sentinel finding: want exactly that line, exit 1, got $rc:"; echo "$out"; exit 1; }
rm -rf "$SBS"
rc=0; out=$("$LS" "$SB" 2>&1) || rc=$?; [ "$rc" -eq 0 ] && [ -z "$out" ] || { echo "lint-stamps on a clean board: want silent exit 0, got $rc:"; echo "$out"; exit 1; }
ok "lint-stamps finds exactly the sentinel card's stamp on a board of clean cards, and is silent and exits 0 once it is removed"
setstamp "$SC" modified 120
rc=0; out=$("$LS" "$SB") || rc=$?
[ "$rc" -eq 1 ] && grep -q "$(basename "$(dirname "$SC")").*modified" <<<"$out" && grep -q 'ahead' <<<"$out" || { echo "want exit 1 naming the card and modified, got $rc:"; echo "$out"; exit 1; }
ok "lint-stamps fails a modified.at 2 minutes ahead, naming the file and the field"
"$LS" "$SB" --slack 300 >/dev/null; ok "lint-stamps --slack 300 passes the 120 s case"
setstamp "$SC" modified 1; "$LS" "$SB"; ok "lint-stamps passes a stamp 1 s ahead (the ask offset stays legal)"
setstamp "$SC" waiting 120
rc=0; out=$("$LS" "$SB") || rc=$?
[ "$rc" -eq 1 ] && grep -q 'waiting' <<<"$out" || { echo "want exit 1 naming waiting, got $rc:"; echo "$out"; exit 1; }
rc=0; "$LS" "$SC" >/dev/null || rc=$?; [ "$rc" -eq 1 ] || { echo "single-file argument: want exit 1, got $rc"; exit 1; }
ok "lint-stamps fails a future waiting.since, and takes a single file"
rc=0; "$LS" "$T/no-such-board" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "missing path: want exit 2, got $rc"; exit 1; }
ok "lint-stamps exits 2 on a missing path"
# waiting in its other layouts: list-form for (flow) and the block form both read; neither crashes
ts=$(date -u -v+120S +%FT%TZ); setstamp "$SC" modified 0
awk -v t="$ts" '/^waiting:/ {next} /^  (for|since|comment):/ {next} {print} /^modified:/ && !d {printf "waiting:\n  for: [rzen, kim]\n  since: %s\n  comment: 11111111-1111-4111-8111-111111111111\n", t; d=1}' "$SC" > "$SC.new" && mv "$SC.new" "$SC"
rc=0; out=$("$LS" "$SB") || rc=$?; [ "$rc" -eq 1 ] && grep -q 'waiting.since' <<<"$out" || { echo "block-form waiting: want exit 1 naming waiting.since, got $rc:"; echo "$out"; exit 1; }
awk -v t="$(date -u +%FT%TZ)" '/^waiting:/ {next} /^  (for|since|comment):/ {next} {print} /^modified:/ && !d {print "waiting: {for: [rzen, kim], since: " t ", comment: 11111111-1111-4111-8111-111111111111}"; d=1}' "$SC" > "$SC.new" && mv "$SC.new" "$SC"
"$LS" "$SB"; ok "lint-stamps reads waiting.since in the block form, and passes a list-form for with a current since"

# lint-stamps: the forms a literal reader writes, and the argument edges
SB2="$T/Stamps2.lanework"; cp -R "$D" "$SB2"; SC2=$(ls "$SB2"/*/*/index.md | head -1); ahead=$(date -u -v+120S +%FT%TZ)
# putmod <file> <modified line>: replace the first modified line whole
putmod() { awk -v l="$2" '/^modified:/ && !d {print l; d=1; next} {print}' "$1" > "$1.new" && mv "$1.new" "$1"; }
BY='by: {name: x, kind: agent, model: m}'
rc=0; out=$(cd "$SB2" && sed -i '' -E "s/^modified: \{at: [^,}]*/modified: {at: $ahead/" "$SC2" && "$LS" . 2>&1) || rc=$?
[ "$rc" -eq 1 ] || { echo "lint-stamps . inside a board: want exit 1, got $rc:"; echo "$out"; exit 1; }
for form in "modified: {at: \"$ahead\", $BY}" "modified: {at: '$ahead', $BY}" "modified: {at:   $ahead, $BY}"; do
  putmod "$SC2" "$form"; rc=0; "$LS" "$SB2" >/dev/null || rc=$?; [ "$rc" -eq 1 ] || { echo "lint-stamps missed: $form (rc $rc)"; exit 1; }
done
putmod "$SC2" "modified: {at: $(date -u +%FT%TZ), by: {name: x, kind: agent, model: m, session: \"at: $ahead\"}}"
"$LS" "$SB2"; ok "lint-stamps: target '.', a quoted or double-spaced stamp are caught; an \"at: <future>\" inside by.session is not a stamp"
putmod "$SC2" "modified: {at: $ahead, $BY}"; sed -i '' $'s/$/\r/' "$SC2"
rc=0; "$LS" "$SB2" >/dev/null || rc=$?; [ "$rc" -eq 1 ] || { echo "lint-stamps skipped a CRLF file (rc $rc)"; exit 1; }
ok "lint-stamps reads a CRLF file"
sed -i '' $'s/\r$//' "$SC2"
putmod "$SC2" "modified: {by: {name: x, kind: agent, model: m, session: \"s\"}, at: $ahead}"
rc=0; "$LS" "$SB2" >/dev/null || rc=$?; [ "$rc" -eq 1 ] || { echo "lint-stamps missed a stamp with by before at (rc $rc)"; exit 1; }
putmod "$SC2" "$(printf 'modified:\t{at:\t%s, %s}' "$ahead" "$BY")"
rc=0; "$LS" "$SB2" >/dev/null || rc=$?; [ "$rc" -eq 1 ] || { echo "lint-stamps missed a stamp after tabs (rc $rc)"; exit 1; }
putmod "$SC2" "modified: {by: {name: x, kind: agent, model: m, session: \"at: $ahead\"}, at: $(date -u +%FT%TZ)}"
"$LS" "$SB2"; ok "lint-stamps finds at: anywhere at the top of the flow mapping (by first, tabs), and still ignores one inside a quoted string"
rc=0; perl -e 'alarm 5; exec @ARGV' "$LS" "$SB2" --slack >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "--slack with no value: want exit 2, got $rc"; exit 1; }
rc=0; "$LS" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "no arguments: want exit 2, got $rc"; exit 1; }
[ -z "$("$LS" "$T/no-such-board" 2>/dev/null)" ] || { echo "'no such path' went to stdout"; exit 1; }
ok "lint-stamps: --slack with no value and no arguments exit 2, and the error goes to stderr"
# a card that starts with a UTF-8 byte-order mark: lint-stamps.sh reads its stamps through the mark (the same finding as unmarked) and adds
# one line for the mark, in both locales
BS="$T/bom-stamps.lanework"; bom_pipeline "$BS"; BSF="$BC/index.md"
sed -i '' -E "s/^modified: \{at: [^,}]*/modified: {at: $(date -u -v+120S +%FT%TZ)/" "$BSF"
plain=$({ "$LS" "$BS" || true; } | sed -E 's/is [0-9]+s ahead/is Ns ahead/'); grep -q 'modified.at' <<<"$plain" || { echo "lint-stamps on the unmarked card: want its modified.at finding"; exit 1; }
bomify "$BSF"
for L in $BOM_LOCALES; do
  rc=0; out=$(LC_ALL=$L "$LS" "$BS") || rc=$?
  [ "$rc" = 1 ] && [ "$(sed -E 's/is [0-9]+s ahead/is Ns ahead/' <<<"$out" | sort)" = "$(printf '%s\n%s\n' "$plain" "$BSF: starts with a UTF-8 byte-order mark" | sort)" ] \
    || { echo "lint-stamps on a marked card ($L): want the unmarked finding plus the mark line, exit 1 (rc $rc):"; echo "$out"; exit 1; }
done
tail -c +4 "$BSF" > "$BSF.new" && mv "$BSF.new" "$BSF"; bomify "$(ls "$BS"/*/index.md | head -1)"
rc=0; out=$("$LS" "$BS") || rc=$?; [ "$rc" = 1 ] && grep -q 'starts with a UTF-8 byte-order mark' <<<"$out" || { echo "lint-stamps on a marked lane: want the mark line"; exit 1; }
ok "lint-stamps reads stamps through a byte-order mark and reports the mark itself, on a card or a lane (C and UTF-8)"
}

sec_lint_leases() {
# work: lint-leases (a copy of the discovery board with its cards removed and the comments, claimed keys and START records seeded here; read-only, so the tree is byte-identical after)
needs fixture_discovery
LL="$SK/work/scripts/lint-leases.sh"; LLB="$T/LeaseLint.lanework"; LLBASE="$T/LeaseLintBase.lanework"; cp -R "$D" "$LLBASE"
LLN=$(basename "$(dirname "$(ls "$LLBASE"/*/index.md | sed -n 2p)")"); rm -rf "${LLBASE:?}"/*/*/
LLPRE=$(. "$SK/lanework/scripts/lib.sh"; printf '%s' "$LEASE_LOST_PREFIX")
# every fixture time of a case is an offset from ONE epoch (LLNOW, taken by llfresh), so no two stamps straddle a second boundary
llago() { date -u -r $((LLNOW - $1)) +%Y-%m-%dT%H:%M:%SZ; }; llahead() { date -u -r $((LLNOW + $1)) +%Y-%m-%dT%H:%M:%SZ; }
# llfresh: a new board from the base; llcard <card> [claimed text]; llcom <card> <comment id> <at> <session> <first line> [crlf|block]
llfresh() { LLNOW=$(date -u +%s); rm -rf "${LLB:?}"; cp -R "$LLBASE" "$LLB"; }
llcard() { mkdir -p "$LLB/$LLN/$1"
  { printf -- '---\nschema: 1\nkind: card\ntitle: "Lint %s"\norder: 1024\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n' "$1"
    [ -z "${2:-}" ] || printf '%s\n' "$2"; printf -- '---\nBody.\n'; } > "$LLB/$LLN/$1/index.md"; }
llcom() { local d="$LLB/$LLN/$1/comments/$2" f; mkdir -p "$d"; f="$d/index.md"
  if [ "${6:-}" = block ]; then
    printf -- '---\nschema: 1\nkind: comment\ncreated:\n  at: %s\n  by: {name: x, kind: agent, model: smoke, session: "%s"}\n---\n%s\n' "$3" "$4" "$5" > "$f"
  else
    printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: {name: x, kind: agent, model: smoke, session: "%s"}}\nmodified: {at: %s, by: {name: x, kind: agent, model: smoke, session: "%s"}}\n---\n%s\n' "$3" "$4" "$3" "$4" "$5" > "$f"
  fi
  if [ "${6:-}" = crlf ]; then perl -pi -e 's/\n/\r\n/' "$f"; fi; }
# lint <args>: LO stdout, LE stderr, LR exit
lint() { LR=0; LO=$("$LL" "$@" 2>"$T/ll.err") || LR=$?; LE=$(cat "$T/ll.err"); }
llfail() { echo "$1"; echo "stdout: $LO"; echo "stderr: $LE"; echo "exit: $LR"; exit 1; }
LA=d1000000-0000-4000-8000-000000000001; LB2=d1000000-0000-4000-8000-000000000002; LC=d1000000-0000-4000-8000-000000000003
LD=d1000000-0000-4000-8000-000000000004; LH=d1000000-0000-4000-8000-000000000005; LF=d1000000-0000-4000-8000-000000000006; LG=d1000000-0000-4000-8000-000000000007

# 1. one-session STARTs only (flow, block and CRLF comments, a non-START comment, a card with no comment): silent, exit 0, tally on stderr
llfresh; llcard $LA; llcard $LB2; llcard $LC
llcom $LA c1000000-0000-4000-8000-000000000001 "$(llago 7200)" S-one '**START: first**'
llcom $LA c1000000-0000-4000-8000-000000000002 "$(llago 7100)" S-one 'START: again after a compaction' block
llcom $LA c1000000-0000-4000-8000-000000000003 "$(llago 7000)" S-one 'Just a note.'
llcom $LB2 c1000000-0000-4000-8000-000000000004 "$(llago 7200)" S-two '**START: b**' crlf
lint "$LLB"; [ "$LR" = 0 ] && [ -z "$LO" ] && [ "$LE" = "leased cards: 2, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 0" ] || llfail "lint-leases on one-session STARTs: want silent exit 0 and the tally on stderr"
ok "lint-leases is silent, exits 0 and tallies the leased cards on a board with only one-session STARTs (flow, block and CRLF comments read)"

# 2. a lease-lost record
llfresh; LT2=$(llago 600); llcard $LA; llcom $LA c2000000-0000-4000-8000-000000000001 "$LT2" S-gone "$LLPRE session S-gone no longer holds this card; session S-other does."
# not hits: the prefix quoted mid-line, and on the second line
llcom $LA c2000000-0000-4000-8000-000000000002 "$(llago 500)" S-gone "A note quoting $LLPRE mid-line, and nothing else."
llcom $LA c2000000-0000-4000-8000-000000000003 "$(llago 400)" S-gone $'A note whose second line starts it.\n'"$LLPRE not the opening."
lint "$LLB"
[ "$LR" = 1 ] && [ "$LO" = "$LLB/$LLN/$LA: lease lost c2000000-0000-4000-8000-000000000001 $LT2" ] && [ "$LE" = "leased cards: 1, lease lost: 1, two STARTs: 0, lapsed: 0, no lease: 0" ] || llfail "lint-leases on a lease-lost record"
ok "lint-leases finds a lease-lost record, naming the card and the comment id and its time"

# 3. two STARTs
llfresh; for c in $LD $LH $LF $LG; do llcard $c; done
llcom $LD c3000000-0000-4000-8000-000000000001 "$(llago 5000)" S-a '**START: d1**'; llcom $LD c3000000-0000-4000-8000-000000000002 "$(llago 4900)" S-b 'START: d2' block
llcom $LD c3000000-0000-4000-8000-000000000003 "$(llago 4000)" S-a 'The first session writes again.'
llcom $LH c3000000-0000-4000-8000-000000000004 "$(llago 5000)" S-a '**START: e1**'; llcom $LH c3000000-0000-4000-8000-000000000005 "$(llago 4900)" S-b '**START: e2**'
llcom $LF c3000000-0000-4000-8000-000000000006 "$(llago 5000)" S-a '**START: f1**'; llcom $LF c3000000-0000-4000-8000-000000000007 "$(llago 4900)" S-a '**START: f2**'
llcom $LG c3000000-0000-4000-8000-000000000008 "$(llago 5000)" S-a '**START: g1**'; llcom $LG c3000000-0000-4000-8000-000000000009 "$(llago 2000)" S-b '**START: g2**'
lint "$LLB"
[ "$LR" = 1 ] && [ "$(grep -c . <<<"$LO")" = 2 ] \
  && grep -qE ": two STARTs c3000000-0000-4000-8000-000000000001 c3000000-0000-4000-8000-000000000002 100s apart first session wrote again\$" <<<"$(grep "/$LD:" <<<"$LO")" \
  && grep -qE ": two STARTs c3000000-0000-4000-8000-000000000004 c3000000-0000-4000-8000-000000000005 100s apart\$" <<<"$(grep "/$LH:" <<<"$LO")" \
  && [ "$LE" = "leased cards: 4, lease lost: 0, two STARTs: 2, lapsed: 0, no lease: 0" ] || llfail "lint-leases two STARTs: want D tagged, E plain, F (one session) and G (3000 s apart) passed"
lint "$LLB" --window 4000; [ "$(grep -c . <<<"$LO")" = 3 ] && grep -q "/$LG: two STARTs .* 3000s apart\$" <<<"$LO" || llfail "--window 4000 should add G"
ok "lint-leases finds two STARTs from two sessions inside the window, tags first session wrote again, and passes two from one session and two from sessions farther apart than the window (--window widens it)"
# a shaper's START (shaping) then the lead's START, two sessions inside the window: a handoff, not two builders; the card still counts as leased
llfresh; llcard $LD
llcom $LD c3100000-0000-4000-8000-000000000001 "$(llago 1000)" S-a '**START (shaping): reading the ruling**'; llcom $LD c3100000-0000-4000-8000-000000000002 "$(llago 120)" S-b '**START: build**'
lint "$LLB"; [ "$LR" = 0 ] && [ -z "$LO" ] && [ "$LE" = "leased cards: 1, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 0" ] || llfail "lint-leases on a START (shaping) then a START: want silent exit 0, the card tallied as leased"
ok "lint-leases passes a START (shaping) followed by the lead's START from another session: no two-STARTs finding"
# the form writing.md prescribes (`START: shaping: <plan>`, bold or not, any case, also `shaping to ...`) is skipped too; a lead START naming shaping later, or a START that merely claims shaping, is not
for SH in '**START: shaping: reading the ruling**' 'START: Shaping to the board bar' '**START: shaping**'; do
  llfresh; llcard $LD
  llcom $LD c3200000-0000-4000-8000-000000000001 "$(llago 1000)" S-a "$SH"; llcom $LD c3200000-0000-4000-8000-000000000002 "$(llago 120)" S-b '**START: build**'
  lint "$LLB"; [ "$LR" = 0 ] && [ -z "$LO" ] && [ "$LE" = "leased cards: 1, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 0" ] || llfail "lint-leases on [$SH] then a START: want silent exit 0, the card tallied as leased"
done
for NS in 'START: shape this card' '**START: claimed for shaping by S-a**' 'START: build, after shaping'; do
  llfresh; llcard $LD
  llcom $LD c3300000-0000-4000-8000-000000000001 "$(llago 1000)" S-a "$NS"; llcom $LD c3300000-0000-4000-8000-000000000002 "$(llago 120)" S-b '**START: build**'
  lint "$LLB"; [ "$LR" = 1 ] && grep -q ": two STARTs " <<<"$LO" || llfail "lint-leases on [$NS] then a START: want a two-STARTs finding"
done
ok "lint-leases skips START: shaping (any case, bold or not) as a handoff, and still reports START: shape this card, a claimed-for-shaping START and a lead START that mentions shaping later"

# 4. a lapsed claimed
llfresh
llcard $LD "claimed: {by: {name: c, kind: agent, model: smoke, session: \"S-x\"}, until: $(llago 2000)}"
llcard $LH "claimed:
  by: {name: c, kind: agent, model: smoke, session: \"S-x\"}
  until: $(llago 2000)"
llcard $LF "claimed:
  by: {name: c, kind: agent, model: smoke, session: \"S-x\"}
  until: $(llahead 1500)"
llcard $LG "claimed: {by: {name: c, kind: agent, model: smoke, session: \"S-x\"}, until: $(llago 100)}"
lint "$LLB"
[ "$LR" = 1 ] && [ "$(grep -c . <<<"$LO")" = 2 ] && grep -qE "/$LD: claimed until 20[0-9-]+T[0-9:]+Z is 20[0-9][0-9]s lapsed\$" <<<"$LO" \
  && grep -qE "/$LH: claimed until 20[0-9-]+T[0-9:]+Z is 20[0-9][0-9]s lapsed\$" <<<"$LO" && [ "$LE" = "leased cards: 0, lease lost: 0, two STARTs: 0, lapsed: 2, no lease: 0" ] || llfail "lint-leases lapsed: want the flow and block claims 2000 s lapsed, the live one and the one inside the grace passed"
lint "$LLB" --grace 50; [ "$(grep -c . <<<"$LO")" = 3 ] && grep -q "/$LG: claimed until" <<<"$LO" || llfail "--grace 50 should add the 100 s lapse"
# a voided claim (until over 35 minutes ahead, or unreadable) is no lapse
llcard $LD "claimed: {by: {name: c, kind: agent, model: smoke, session: \"S-x\"}, until: $(llahead 9000)}"; llcard $LH "claimed: {by: {name: c, kind: agent, model: smoke, session: \"S-x\"}, until: tomorrow}"
rm -rf "${LLB:?}/$LLN/$LF" "${LLB:?}/$LLN/$LG"; lint "$LLB"; [ "$LR" = 0 ] && [ -z "$LO" ] || llfail "a voided claim (until far ahead or unreadable) must not be reported lapsed"
ok "lint-leases finds a claimed lapsed past the grace in flow and block form, passes a live lease and one lapsed inside the grace (--grace narrows it), and skips a voided claim"

# 5. --since and --first
llfresh; for c in $LA $LB2 $LC $LD; do llcard $c; done
llcom $LA c5000000-0000-4000-8000-000000000001 "$(llago 4000)" S-a '**START: a**'; llcom $LA c5000000-0000-4000-8000-000000000002 "$(llago 3900)" S-a "$LLPRE one"
llcom $LB2 c5000000-0000-4000-8000-000000000003 "$(llago 3000)" S-a '**START: b**'; llcom $LB2 c5000000-0000-4000-8000-000000000004 "$(llago 2950)" S-b '**START: b2**'
llcom $LC c5000000-0000-4000-8000-000000000005 "$(llago 2000)" S-a '**START: c**'
llcom $LD c5000000-0000-4000-8000-000000000006 "$(llago 1000)" S-a '**START: d**'; llcom $LD c5000000-0000-4000-8000-000000000007 "$(llago 900)" S-a "$LLPRE two"
lint "$LLB"; [ "$LE" = "leased cards: 4, lease lost: 2, two STARTs: 1, lapsed: 0, no lease: 0" ] || llfail "lint-leases with no --since: want all four cards"
lint "$LLB" --since "$(llago 3500)"; [ "$LE" = "leased cards: 3, lease lost: 1, two STARTs: 1, lapsed: 0, no lease: 0" ] && ! grep -q "/$LA:" <<<"$LO" && grep -q "/$LD: lease lost" <<<"$LO" || llfail "--since left card A's earlier START and lost record in"
lint "$LLB" --since "$(llago 2500)"; [ "$LE" = "leased cards: 2, lease lost: 1, two STARTs: 0, lapsed: 0, no lease: 0" ] || llfail "--since 2500 s ago: want C and D, the two-START card B out"
lint "$LLB" --first 2; [ "$LE" = "leased cards: 2, lease lost: 1, two STARTs: 1, lapsed: 0, no lease: 0" ] && grep -q "/$LA: lease lost" <<<"$LO" && grep -q "/$LB2: two STARTs" <<<"$LO" && ! grep -q "/$LD:" <<<"$LO" || llfail "--first 2 should keep A and B only"
lint "$LLB" --first 3 --since "$(llago 3500)"; [ "$LE" = "leased cards: 3, lease lost: 1, two STARTs: 1, lapsed: 0, no lease: 0" ] || llfail "--first 3 with --since: B, C, D"
lint "$LLB" --first 1 --since "$(llago 3500)"; [ "$LE" = "leased cards: 1, lease lost: 0, two STARTs: 1, lapsed: 0, no lease: 0" ] || llfail "--first 1 with --since: B only"
ok "lint-leases --since leaves out earlier STARTs and lost records and --first keeps the earliest n cards, for the tally and the findings"

# 6. read-only, and the exit-2 edges
llfresh; llcard $LA "claimed: {by: {name: c, kind: agent, model: smoke, session: \"S-x\"}, until: $(llago 2000)}"; llcom $LA c6000000-0000-4000-8000-000000000001 "$(llago 600)" S-gone "$LLPRE x"
llcom $LA c6000000-0000-4000-8000-000000000002 "$(llago 5000)" S-a '**START: a**'; llcom $LA c6000000-0000-4000-8000-000000000003 "$(llago 4900)" S-b '**START: b**'
S0=$(sum "$LLB"); lint "$LLB" --since "$(llago 9000)" --first 5; [ "$LR" = 1 ] && [ "$(grep -c . <<<"$LO")" = 3 ] || llfail "lint-leases did not find the three seeded findings"
lint "$LLB" "$LLB/"; [ "$LR" = 1 ] && [ "$S0" = "$(sum "$LLB")" ] || llfail "lint-leases changed the board"
mkdir -p "$T/not-a-board"; for a in "$T/no-such-board" "$T/not-a-board"; do lint "$a"; [ "$LR" = 2 ] && [ -z "$LO" ] && [ -n "$LE" ] || llfail "lint-leases $a: want exit 2, nothing on stdout, a message on stderr"; done
lint; [ "$LR" = 2 ] && [ -z "$LO" ] && grep -q '^usage: lint-leases.sh' <<<"$LE" || llfail "no board: want exit 2 and the usage on stderr"
for a in "--bogus" "--since" "--since yesterday" "--since 2026-13-01T00:00:00Z" "--since 2026-02-30T00:00:00Z" "--since 2026-01-01T24:00:00Z" "--first 0" "--first x" "--window -1" "--grace"; do lint "$LLB" $a; [ "$LR" = 2 ] && [ -z "$LO" ] && [ -n "$LE" ] || llfail "lint-leases $a: want exit 2"; done
ok "lint-leases leaves every file of the board unchanged (checksum before and after) and exits 2 on a missing path, a folder that is no board, no board, an unknown flag and a bad flag value"

# 8. a symlinked board reads like its target; 9. a board passed twice (any spelling) counts once, and the lines print the first spelling given
llfresh; llcard $LA "claimed: {by: {name: c, kind: agent, model: smoke, session: \"S-x\"}, until: $(llago 2000)}"; llcom $LA c8000000-0000-4000-8000-000000000001 "$(llago 600)" S-gone "$LLPRE x"
llcom $LA c8000000-0000-4000-8000-000000000002 "$(llago 5000)" S-a '**START: a**'
llnorm() { sed -E "s/is [0-9]+s lapsed/is Ns lapsed/"; }   # the lapsed seconds move with the lint's own clock; compare the rest
lint "$LLB"; LO1=$(llnorm <<<"$LO"); LE1=$LE; [ "$LR" = 1 ] && [ "$LE1" = "leased cards: 1, lease lost: 1, two STARTs: 0, lapsed: 1, no lease: 0" ] || llfail "case 8: the real folder"
ln -s "$LLB" "$T/LeaseLintLink.lanework"
lint "$T/LeaseLintLink.lanework"; [ "$LR" = 1 ] && [ "$LE" = "$LE1" ] && [ "$(llnorm <<<"$LO")" = "$(sed "s#^$LLB/#$T/LeaseLintLink.lanework/#" <<<"$LO1")" ] || llfail "case 8: a symlinked board must read like its target and print the spelling given"
lint "$T/LeaseLintLink.lanework/"; [ "$LR" = 1 ] && [ "$LE" = "$LE1" ] || llfail "case 8: a symlink with a trailing slash"
ok "lint-leases reads a symlinked board like the folder it points at, and prints the spelling it was given"
lint "$LLB" "$LLB"; [ "$LR" = 1 ] && [ "$(llnorm <<<"$LO")" = "$LO1" ] && [ "$LE" = "$LE1" ] || llfail "case 9: a board passed twice"
lint "$LLB" "$T/LeaseLintLink.lanework" "$LLB/"; [ "$LR" = 1 ] && [ "$(llnorm <<<"$LO")" = "$LO1" ] && [ "$LE" = "$LE1" ] || llfail "case 9: a board passed as itself, a symlink and with a slash"
(cd "$T" && LR=0 && LO=$("$LL" "./LeaseLint.lanework" "LeaseLint.lanework" "$LLB" 2>"$T/ll.err") || LR=$?; [ "$(llnorm <<<"$LO")" = "$(sed "s#^$LLB/#./LeaseLint.lanework/#" <<<"$LO1")" ] && [ "$(cat "$T/ll.err")" = "$LE1" ]) || llfail "case 9: X, ./X and the absolute path"
ok "lint-leases counts a board passed twice once, in the same spelling, as X and ./X, and through a symlink"

# 7. the real record: lease.sh loses a card (staked, its timer ended, claimed taken by another session, then checked); the lint finds it
LLT=$(mktemp -d "$T/lease-lint-tmp.XXXXXX"); sleep "$STANDIN_SECS" </dev/null >/dev/null 2>&1 & LLP=$!; disown "$LLP"; echo "$LLP" >> "$STANDINS"
llfresh; llcard $LA; LLK=$(printf '%s' "$(cd "$LLB" && pwd -P)" | shasum | cut -c1-16)
LLL() { CLAUDE_CODE_SESSION_ID=S-lintlease CLAUDE_PID="$LLP" TMPDIR="$LLT" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_NOTICE_WAIT=1.5 LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 "$SK/lanework/scripts/lease.sh" "$@"; }
LLL stake "$LLB" $LA --model smoke >/dev/null || { kill "$LLP"; echo "case 7: stake failed"; exit 1; }
LLTP=$(sed -n 's/^pid=//p' "$LLT/lanework-lease/S-lintlease/$LLK/$LA"); kill "$LLTP" 2>/dev/null || true
perl -0pi -e 's/^claimed:.*\n(?:[ \t].*\n)*//m; s/\A(---\n.*?\n)(---\n)/$1claimed:\n  by: {name: claude, kind: agent, model: smoke, session: "S-other"}\n  until: '"$(llahead 1500)"'\n$2/s' "$LLB/$LLN/$LA/index.md"
LLR=0; LLL check "$LLB" $LA --model smoke >/dev/null 2>&1 || LLR=$?; kill "$LLP" 2>/dev/null || true
LLREC=$(grep -l -F 'Lease lost' "$LLB/$LLN/$LA"/comments/*/index.md); LLID=$(basename "$(dirname "$LLREC")")
[ "$LLR" = 3 ] && [ "$(awk 'f && NF {print; exit} /^---$/ {n++; if (n == 2) f = 1}' "$LLREC" | cut -c1-${#LLPRE})" = "$LLPRE" ] || llfail "case 7: lease.sh check rc $LLR; the record does not open with LEASE_LOST_PREFIX: $(cat "$LLREC")"
lint "$LLB"; [ "$LR" = 1 ] && [ "$(grep -c . <<<"$LO")" = 1 ] && grep -qE "/$LA: lease lost $LLID 20[0-9-]+T[0-9:]+Z\$" <<<"$LO" && [ "$LE" = "leased cards: 1, lease lost: 1, two STARTs: 0, lapsed: 0, no lease: 0" ] || llfail "case 7: the lint did not find the real loss record"
ok "lint-leases finds the real lease-lost record lease.sh posts on a throwaway board, which opens with LEASE_LOST_PREFIX"

# 10. worked without a lease, the incident's shape (eight cards in Active, three here): agent comments stamped with a session that open
# "Building." and the like, none with START, no claimed. Each card prints one line naming its latest such comment; silent on a staked
# card, one at a gate (Proposed), one with an ask out (waiting), and cards whose only comments are a human's, a sessionless agent's, or
# the app's reserved names' (board, healer, shortcuts); silent on the same three cards staked
llfresh; LLWN=a1000000-0000-4000-8000-0000000000a1; LLGN=a1000000-0000-4000-8000-0000000000a2
lllane() { mkdir -p "$LLB/$1"; printf -- '---\nschema: 1\nkind: lane\ntitle: "%s"\norder: %s\ncreated:  {at: 2026-01-01T00:00:00Z}\nmodified: {at: 2026-01-01T00:00:00Z}\n---\nLane.\n' "$2" "$3" > "$LLB/$1/index.md"; }
llto() { mv "$LLB/$LLN/$1" "$LLB/$2/$1"; }   # llcard and llcom write into LLN: the card moves to its lane after
# llby <card> <comment id> <at> <by mapping> <first line>: a comment with the by written as given
llby() { local d="$LLB/$LLN/$1/comments/$2"; mkdir -p "$d"; printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n%s\n' "$3" "$4" "$3" "$4" "$5" > "$d/index.md"; }
LU1=d1000000-0000-4000-8000-0000000000b1; LU2=d1000000-0000-4000-8000-0000000000b2; LU3=d1000000-0000-4000-8000-0000000000b3
LS1=d1000000-0000-4000-8000-0000000000b4; LG1=d1000000-0000-4000-8000-0000000000b5; LW1=d1000000-0000-4000-8000-0000000000b6
LH1=d1000000-0000-4000-8000-0000000000b7; LA1=d1000000-0000-4000-8000-0000000000b8; LR1=d1000000-0000-4000-8000-0000000000b9
LLHUM='{name: "Kim", kind: "human"}'; LLNOS='{name: claude, kind: agent, model: smoke}'
llworked() {   # llworked [claimed text for the three]: the nine cards, the three in Active claimed when given
  lllane $LLWN Active 90000; lllane $LLGN Proposed 91000
  llcard $LU1 "${1:-}"; llcom $LU1 c1000000-0000-4000-8000-0000000000b1 "$(llago 3000)" "Lanework Pitwall" 'Building.'
  llcom $LU1 c1000000-0000-4000-8000-0000000000c1 "$(llago 2000)" "Lanework Pitwall" 'Landed the first half; the rest next.'; llto $LU1 $LLWN
  llcard $LU2 "${1:-}"; llcom $LU2 c1000000-0000-4000-8000-0000000000b2 "$(llago 2900)" "Lanework Pitwall" 'Building it as shaped.' block
  llby $LU2 c1000000-0000-4000-8000-0000000000c2 "$(llago 1000)" "$LLHUM" 'How is it going?'; llto $LU2 $LLWN
  llcard $LU3 "${1:-}"; llcom $LU3 c1000000-0000-4000-8000-0000000000b3 "$(llago 2800)" "Lanework Pitwall" '**Building, in two halves.**' crlf; llto $LU3 $LLWN
  llcard $LS1 "claimed: {by: {name: claude, kind: agent, model: smoke, session: \"S-held\"}, until: $(llahead 1200)}"
  llcom $LS1 c1000000-0000-4000-8000-0000000000b4 "$(llago 2700)" "Lanework Pitwall" 'Building.'; llto $LS1 $LLWN
  llcard $LG1; llcom $LG1 c1000000-0000-4000-8000-0000000000b5 "$(llago 2600)" "Lanework Pitwall" 'Proposal ready.'; llto $LG1 $LLGN
  llcard $LW1 'waiting: {for: kim, since: 2026-01-01T00:00:00Z, comment: c1000000-0000-4000-8000-0000000000b6}'
  llcom $LW1 c1000000-0000-4000-8000-0000000000b6 "$(llago 2500)" "Lanework Pitwall" '@kim Which one?'; llto $LW1 $LLWN
  llcard $LH1; llby $LH1 c1000000-0000-4000-8000-0000000000b7 "$(llago 2400)" "$LLHUM" 'Please build this.'; llto $LH1 $LLWN
  llcard $LA1; llby $LA1 c1000000-0000-4000-8000-0000000000b8 "$(llago 2300)" "$LLNOS" 'Building, no session.'; llto $LA1 $LLWN
  llcard $LR1; llby $LR1 c1000000-0000-4000-8000-0000000000b9 "$(llago 2200)" '{name: board, kind: agent, session: "app"}' 'moved'
  llby $LR1 c1000000-0000-4000-8000-0000000000c9 "$(llago 2100)" '{name: "Healer", kind: agent, model: x, session: "app"}' 'Healed.'
  llby $LR1 c1000000-0000-4000-8000-0000000000d9 "$(llago 2000)" '{name: shortcuts, kind: "agent", session: "app"}' 'Shortcut.'; llto $LR1 $LLWN; }
llworked
LUW=$(printf '%s\n' "$LLB/$LLWN/$LU1: worked without a lease c1000000-0000-4000-8000-0000000000c1 $(llago 2000)" \
  "$LLB/$LLWN/$LU2: worked without a lease c1000000-0000-4000-8000-0000000000b2 $(llago 2900)" "$LLB/$LLWN/$LU3: worked without a lease c1000000-0000-4000-8000-0000000000b3 $(llago 2800)")
lint "$LLB"; [ "$LR" = 1 ] && [ "$LO" = "$LUW" ] && [ "$LE" = "leased cards: 0, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 3" ] \
  || llfail "case 10: want one worked-without-a-lease line for each of the three Active cards worked by a session, naming the latest agent comment, and none for the staked, gate, asked, human-only, sessionless or app-only card"
llfresh; llworked "claimed: {by: {name: claude, kind: agent, model: smoke, session: \"S-lead\"}, until: $(llahead 1500)}"
lint "$LLB"; [ "$LR" = 0 ] && [ -z "$LO" ] && [ "$LE" = "leased cards: 0, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 0" ] || llfail "case 10: the same board staked must be silent"
ok "lint-leases, the incident's shape: each Active card with agent comments stamped with a session (\"Building.\", none opening START) and no claimed prints one line naming its latest such comment (3 of 9 cards); silent on a staked card, a card at a gate, one with an ask out, a human's, a sessionless agent's or the app's comments only, and the same board staked"
# a merge comment (session exactly "merge", signed claude with a model or merge without) is no work: no worked-without-a-lease line; the same
# card with a later comment carrying a real session still gets one
llfresh; lllane $LLWN Active 90000
LM1=d1000000-0000-4000-8000-0000000000e1; LM2=d1000000-0000-4000-8000-0000000000e2; LM3=d1000000-0000-4000-8000-0000000000e3
llcard $LM1; llby $LM1 c1000000-0000-4000-8000-0000000000e1 "$(llago 2000)" '{name: claude, kind: agent, model: smoke, session: "merge"}' 'Merged the board.'; llto $LM1 $LLWN
llcard $LM2; llby $LM2 c1000000-0000-4000-8000-0000000000e2 "$(llago 2000)" '{name: merge, kind: agent, session: "merge"}' 'Merged the board.'; llto $LM2 $LLWN
llcard $LM3; llby $LM3 c1000000-0000-4000-8000-0000000000e3 "$(llago 2000)" '{name: claude, kind: agent, model: smoke, session: "merge"}' 'Merged the board.'
llby $LM3 c1000000-0000-4000-8000-0000000000f3 "$(llago 1000)" '{name: claude, kind: agent, model: smoke, session: "Lanework Pitwall"}' 'Building.'; llto $LM3 $LLWN
# near misses are real sessions: `merged` (a prefix) and `Merge` (a case) each get a line naming the comment; a real session's comment
# then a later merge comment: the line names the real one
LMG=d1000000-0000-4000-8000-0000000000e4; LMC=d1000000-0000-4000-8000-0000000000e5; LMT=d1000000-0000-4000-8000-0000000000e6
llcard $LMG; llby $LMG c1000000-0000-4000-8000-0000000000e4 "$(llago 2000)" '{name: claude, kind: agent, model: smoke, session: "merged"}' 'Merged the board.'; llto $LMG $LLWN
llcard $LMC; llby $LMC c1000000-0000-4000-8000-0000000000e5 "$(llago 2000)" '{name: claude, kind: agent, model: smoke, session: "Merge"}' 'Merged the board.'; llto $LMC $LLWN
llcard $LMT; llby $LMT c1000000-0000-4000-8000-0000000000e6 "$(llago 1900)" '{name: claude, kind: agent, model: smoke, session: "Lanework Pitwall"}' 'Building.'
llby $LMT c1000000-0000-4000-8000-0000000000f6 "$(llago 1000)" '{name: claude, kind: agent, model: smoke, session: "merge"}' 'Merged the board.'; llto $LMT $LLWN
# created.by as a block map, one key a line, the same cards as arm_pass: a merge session before model, bare and quoted, and a healer
# named before kind, bare and quoted, are no work; the same shapes with a real session (S1) are work
# llblk <card> <comment id> <at> <first line> <by line>...: a comment whose created.by is written as a block map
llblk() { local d="$LLB/$LLN/$1/comments/$2" at=$3 body=$4; mkdir -p "$d"; shift 4
  { printf -- '---\nschema: 1\nkind: comment\ncreated:\n  at: %s\n  by:\n' "$at"; printf '    %s\n' "$@"; printf 'modified: {at: %s}\n---\n%s\n' "$at" "$body"; } > "$d/index.md"; }
LK1=d1000000-0000-4000-8000-0000000000e7; LK2=d1000000-0000-4000-8000-0000000000e8; LK3=d1000000-0000-4000-8000-0000000000e9; LK4=d1000000-0000-4000-8000-0000000000ea
LK5=d1000000-0000-4000-8000-0000000000eb; LK6=d1000000-0000-4000-8000-0000000000ec; LK7=d1000000-0000-4000-8000-0000000000ed
llcard $LK1; llblk $LK1 c1000000-0000-4000-8000-0000000000e7 "$(llago 2000)" 'Merged the board.' 'name: claude' 'kind: agent' 'session: merge' 'model: smoke'; llto $LK1 $LLWN
llcard $LK2; llblk $LK2 c1000000-0000-4000-8000-0000000000e8 "$(llago 2000)" 'Merged the board.' 'name: claude' 'kind: agent' 'session: "merge"' 'model: smoke'; llto $LK2 $LLWN
llcard $LK3; llblk $LK3 c1000000-0000-4000-8000-0000000000e9 "$(llago 2000)" 'Healed.' 'name: healer' 'kind: agent' 'session: app' 'model: smoke'; llto $LK3 $LLWN
llcard $LK4; llblk $LK4 c1000000-0000-4000-8000-0000000000ea "$(llago 2000)" 'Healed.' 'name: "healer"' 'kind: agent' 'session: "app"'; llto $LK4 $LLWN
llcard $LK5; llblk $LK5 c1000000-0000-4000-8000-0000000000eb "$(llago 2000)" 'Building.' 'name: claude' 'kind: agent' 'session: S1' 'model: smoke'; llto $LK5 $LLWN
llcard $LK6; llblk $LK6 c1000000-0000-4000-8000-0000000000ec "$(llago 2000)" 'Building.' 'name: claude' 'kind: agent' 'session: "S1"' 'model: smoke'; llto $LK6 $LLWN
llcard $LK7; llblk $LK7 c1000000-0000-4000-8000-0000000000ed "$(llago 2000)" 'Building.' 'name: "claude"' 'kind: agent' 'session: S1'; llto $LK7 $LLWN
LMW=$(printf '%s\n' "$LLB/$LLWN/$LM3: worked without a lease c1000000-0000-4000-8000-0000000000f3 $(llago 1000)" \
  "$LLB/$LLWN/$LMG: worked without a lease c1000000-0000-4000-8000-0000000000e4 $(llago 2000)" "$LLB/$LLWN/$LMC: worked without a lease c1000000-0000-4000-8000-0000000000e5 $(llago 2000)" \
  "$LLB/$LLWN/$LMT: worked without a lease c1000000-0000-4000-8000-0000000000e6 $(llago 1900)" "$LLB/$LLWN/$LK5: worked without a lease c1000000-0000-4000-8000-0000000000eb $(llago 2000)" \
  "$LLB/$LLWN/$LK6: worked without a lease c1000000-0000-4000-8000-0000000000ec $(llago 2000)" "$LLB/$LLWN/$LK7: worked without a lease c1000000-0000-4000-8000-0000000000ed $(llago 2000)")
lint "$LLB"; [ "$LR" = 1 ] && [ "$LO" = "$LMW" ] && [ "$LE" = "leased cards: 0, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 7" ] \
  || llfail "merge comment: want no worked-without-a-lease line for the merge-comment and healer cards, and one each naming the real-session comment (rc $LR): want $LMW / got $LO / $LE"
ok "lint-leases: a merge comment (session exactly merge, signed claude or merge, flow or block form, bare or quoted) and a block-form healer comment are no work: no worked-without-a-lease line; a session merged or Merge, a real session before or after a merge comment, and a block-form real session each get one naming that comment"
# a card and its comment that start with a UTF-8 byte-order mark: lint-leases.sh reads both through the mark, the same findings and tally
# as unmarked, in both locales (a card in Active with a session's START and no lease: one leased card, worked without a lease)
BLL="$T/bom-leases.lanework"; bom_pipeline "$BLL"; BLLD=$("$SK/work/scripts/move-card.sh" "$BLL" "$(basename "$BC")" Active --model smoke 2>/dev/null)
mkdir -p "$BLLD/comments/f9000000-0000-4000-8000-000000000001"
printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:05Z, by: {name: claude, kind: agent, model: smoke, session: "S-bom"}}\n---\nSTART: marked\n' > "$BLLD/comments/f9000000-0000-4000-8000-000000000001/index.md"
rc=0; plain=$("$LL" "$BLL" 2>"$T/bom-tally") || rc=$?; ptally=$(cat "$T/bom-tally")
[ "$rc" = 1 ] && grep -q 'worked without a lease' <<<"$plain" && grep -q 'leased cards: 1' <<<"$ptally" || { echo "lint-leases on the unmarked card: want worked without a lease, one leased card (rc $rc): $plain $ptally"; exit 1; }
bomify "$BLLD/index.md"; bomify "$BLLD/comments/f9000000-0000-4000-8000-000000000001/index.md"
for L in $BOM_LOCALES; do
  rc=0; out=$(LC_ALL=$L "$LL" "$BLL" 2>"$T/bom-tally") || rc=$?
  [ "$rc" = 1 ] && [ "$out" = "$plain" ] && [ "$(cat "$T/bom-tally")" = "$ptally" ] || { echo "lint-leases on a marked card and comment ($L): want the unmarked findings (rc $rc): $out / $(cat "$T/bom-tally")"; exit 1; }
done
ok "lint-leases reads a card and a comment through a byte-order mark: the unmarked findings and tally (C and UTF-8)"
# claimed and waiting keys spelled `key :` or "key": (flow or block) read as the plain keys: the same findings and tally
llfresh; llworked "claimed: {by: {name: claude, kind: agent, model: smoke, session: \"S-held\"}, until: $(llahead 1200)}"
lint "$LLB"; LP_R=$LR; LP_O=$LO; LP_E=$LE
[ "$LP_R" = 0 ] && [ -z "$LP_O" ] || llfail "lint-leases on the plain keys: want silence (the plain run of the comparison)"
llfresh; llworked; lint "$LLB"   # the control: the same cards with no claimed are worked without a lease, so the lint does read them
[ "$LR" = 1 ] && [ "$(grep -c 'worked without a lease' <<<"$LO")" -ge 3 ] || llfail "lint-leases with no claimed: want worked-without-a-lease lines for the three cards"
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block'; do
  read -r sps spf <<<"$v"; llfresh; llworked "claimed: {by: {name: claude, kind: agent, model: smoke, session: \"S-held\"}, until: $(llahead 1200)}"
  for u in $LU1 $LU2 $LU3 $LS1; do sp_key "$LLB/$LLWN/$u/index.md" claimed "$sps" "$spf"; done; sp_key "$LLB/$LLWN/$LW1/index.md" waiting "$sps" "$spf"
  lint "$LLB"; [ "$LR" = "$LP_R" ] && [ "$LO" = "$LP_O" ] && [ "$LE" = "$LP_E" ] || llfail "lint-leases with claimed and waiting spelled $v: want the plain findings and tally"
done
ok "lint-leases reads a claimed or waiting key spelled with a space or quoted (flow or block) as the plain key: the same findings and tally"
}

sec_lint_waiting() {
# work: lint-waiting-clears (the discovery board with its cards removed, so only the cards built here count; read-only, so the tree is byte-identical after)
needs fixture_discovery
WL="$SK/work/scripts/lint-waiting-clears.sh"; WB="$T/Clears.lanework"; cp -R "$D" "$WB"; mkguide "$WB" 130
WLANE=$(dirname "$(ls "$WB"/*/index.md | sed -n 2p)"); rm -rf "$WB"/*/*/
WC=c0000000-0000-4000-8000-00000000000; WA=a0000000-0000-4000-8000-00000000000; WH=b0000000-0000-4000-8000-00000000000   # card, agent comment, human comment ids, last digit appended
# wl_card <n> [<waiting lines, \n-separated>] [<folder>]: card n, in the lane or the given folder
wl_card() { local d="${3:-$WLANE}/$WC$1"; mkdir -p "$d/comments"
  { printf -- '---\nschema: 1\nkind: card\ntitle: "Card %s"\norder: 1024\ncreated: {at: 2026-11-01T00:00:00Z, by: {name: kim, kind: human}}\nmodified: {at: 2026-11-01T00:00:00Z, by: {name: kim, kind: human}}\n' "$1"
    [ -z "${2:-}" ] || printf "$2"; printf -- '---\nBody.\n'; } > "$d/index.md"; }
# wl_com <n> <id> <time hh:mm:ss> <agent|human> <in-reply-to or -> <body, printf format> [<folder>]: a comment on card n; an agent's
# body that opens with a handle (WASK) is an ask, so it carries the key (`ask: {for: anyone}`)
wl_com() { local d="${7:-$WLANE}/$WC$1/comments/$2"; mkdir -p "$d"; local by='{name: kim, kind: human}' irt='' ak=''
  case "$4" in agent) by='{name: claude, kind: agent, model: claude-sonnet-5-5}' ;; human) ;; *) by="{name: shortcuts, kind: $4}" ;; esac; [ "$5" = - ] || irt="in-reply-to: $5"$'\n'
  case "$4:$6" in agent:@*) ak='ask: {for: anyone}'$'\n' ;; esac
  { printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T%sZ, by: %s}\n%s%s---\n' "$3" "$by" "$irt" "$ak"; printf "$6"; } > "$d/index.md"; }
WASK='@anyone Which route?\n\nOptions:\n- A: x\n- Recap: Explain this in plain terms first\n'
WREC='**Owner ruled off the board.**\n\n> Yes, A.\n\n**Given**: chat, 2026-11-17\n'
# wl_expect <rc> <output, printf format>: run the lint on the board; its exit code and stdout must match
WLX=""   # extra arguments for the next wl_expect, word-split
wl_expect() { local rc=0 out; out=$("$WL" "$WB" $WLX 2>&1) || rc=$?; [ "$rc" -eq "$1" ] && [ "$out" = "$(printf "$2")" ] || { echo "lint-waiting-clears: want exit $1 and [$(printf "$2")], got $rc and [$out]"; exit 1; }; }
wl_reset() { rm -rf "$WLANE"/c0*; }
# wl_silent: the board must list nothing but a sentinel NO-QUOTE card built here, so silence proves the lint read the cards (a lint that skipped every card would pass a bare silent case)
wl_silent() { wl_card 9; wl_com 9 ${WA}9 12:00:00 agent - "$WASK"; wl_expect 1 "NO-QUOTE ${WC}9 ${WA}9\nQUOTED 0, NO-QUOTE 1"; rm -rf "$WLANE/${WC}9"; }
wl_silent
ok "lint-waiting-clears lists only the sentinel card on a board with no other cards"
wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WA}2 10:00:05 agent ${WA}1 "$WREC"
wl_expect 0 "QUOTED ${WC}1 ${WA}1\nQUOTED 1, NO-QUOTE 0"
ok "lint-waiting-clears: an agent ask, no waiting and a quoting record (in-reply-to, > line, Given line) is one QUOTED line, exit 0"
rm -rf "$WLANE/${WC}1/comments/${WA}2"; wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
wl_com 1 ${WA}2 10:00:05 agent ${WA}1 '**Owner ruled off the board.**\n\nYes, A.\n\n**Given**: chat, 2026-11-17\n'; wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
wl_com 1 ${WA}2 10:00:05 agent ${WA}1 '**Owner ruled off the board.**\n\n> Yes, A.\n'; wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
wl_com 1 ${WA}2 10:00:05 agent - "$WREC"; wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
ok "lint-waiting-clears: no record, a record with no > line, one with no Given line, and a quoting record not in reply to the ask are each NO-QUOTE, exit 1"
wl_reset; wl_card 1 'waiting: {for: anyone, since: 2026-11-17T10:00:00Z, comment: '${WA}1'}\n'; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"
wl_card 2 'waiting:\n  for: [rzen, bobsmith, carol, dave]\n  since: 2026-11-17T10:00:00Z\n  comment: '${WA}1'\n'; wl_com 2 ${WA}1 10:00:00 agent - "$WASK"
wl_silent
ok "lint-waiting-clears: an ask with waiting present is silent, in the flow and the block form"
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WH}1 10:30:00 human - 'Looks fine.\n'
wl_card 2; wl_com 2 ${WA}1 10:00:00 agent - "$WASK"; wl_com 2 ${WH}1 09:00:00 human ${WA}1 'A: Yes.\n'
wl_silent
ok "lint-waiting-clears: an ask followed by a human comment, or a human reply in-reply-to it, with waiting absent (the app's clear) is silent"
# kind read as the app reads it: an answer stamped Human, ' human ' or HUMAN clears the ask; robot does not
for kv in '"Human"' '" human "' 'HUMAN' "'Human'"; do
  wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WH}1 10:30:00 "$kv" ${WA}1 'A: Yes.\n'
  wl_silent
done
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WH}1 10:30:00 robot ${WA}1 'A: Yes.\n'
wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
for kv in $'"\thuman"' $'\thuman'; do
  wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WH}1 10:30:00 "$kv" ${WA}1 'A: Yes.\n'
  wl_silent
done
for kv in human '"Human"'; do   # block-form created.by, kind before session
  wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WH}1 10:30:00 robot ${WA}1 'A: Yes.\n'
  printf -- '---\nschema: 1\nkind: comment\nin-reply-to: %s\ncreated:\n  at: 2026-11-17T10:30:00Z\n  by:\n    name: kim\n    kind: %s\n    session: s1\n---\nA: Yes.\n' "${WA}1" "$kv" > "$WLANE/${WC}1/comments/${WH}1/index.md"
  wl_silent
done
for kv in human-bot human2 '"human x"'; do
  wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WH}1 10:30:00 "$kv" ${WA}1 'A: Yes.\n'
  wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
done
ok "lint-waiting-clears reads a comment's kind as the app does: Human, ' human ', HUMAN 'Human', a tab-led human and block-form by with kind before session answer the ask (silent); robot, human-bot, human2 and 'human x' do not (NO-QUOTE)"
# lib.sh by_kind: a block-form ` # comment`, a digit key after the value, and Unicode spaces (as whole UTF-8 sequences) read alike in every locale
BKY=('by:\n    name: kim\n    kind: human # me\n' 'by:\n    name: kim\n    kind: human\t# me\n' 'by:\n    kind: human\n    v2: x\n    name: kim\n' 'by:\n    name: kim\n    kind: human\n    v2: x\n'
  'by: {name: kim, kind: "human\302\240"}\n' 'by: {name: kim, kind: "\343\200\200human"}\n' 'by: {name: kim, kind: human\342\200\257}\n')
# the key rule: a next key quoted or dotted, a quoted kind key, subkind before kind; no blank after the colon is no key
BKY+=('by:\n    name: kim\n    kind: human\n    "q": y\n' 'by:\n    name: kim\n    kind: human\n    \047q\047: y\n' 'by:\n    name: kim\n    kind: human\n    .x: y\n'
  'by:\n    name: kim\n    "kind": human\n' 'by:\n    name: kim\n    \047kind\047: human\n' 'by: {subkind: robot, kind: human}\n')
BKN=('by:\n    name: kim\n    kind: human#me\n' 'by: {name: kim, kind: "human\302"}\n' 'by: {name: kim, kind: "human\240"}\n')   # no blank before #; half a no-break space either way
BKN+=('by: {name: kim, kind:human}\n' 'by:\n    name: kim\n    kind:human\n' 'by: {name: kim, kind: human x:y}\n')
bk_ans() { wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; mkdir -p "$WLANE/${WC}1/comments/${WH}1"
  printf -- "---\nschema: 1\nkind: comment\nin-reply-to: ${WA}1\ncreated:\n  at: 2026-11-17T10:30:00Z\n  $1---\nA: Yes.\n" > "$WLANE/${WC}1/comments/${WH}1/index.md"; }
bk_lint() { local rc=0 out; out=$(LC_ALL=$1 "$WL" "$WB" 2>&1) || rc=$?; [ "$rc" -eq "$2" ] && [ "$out" = "$(printf "$3")" ] || { echo "lint-waiting-clears under LC_ALL=$1, answer [$4]: want exit $2 and [$(printf "$3")], got $rc and [$out]"; exit 1; }; }
for loc in C en_US.UTF-8; do
  for kv in "${BKY[@]}"; do bk_ans "$kv"; wl_card 9; wl_com 9 ${WA}9 12:00:00 agent - "$WASK"; bk_lint $loc 1 "NO-QUOTE ${WC}9 ${WA}9\nQUOTED 0, NO-QUOTE 1" "$kv"; done   # card 9: the sentinel
  for kv in "${BKN[@]}"; do bk_ans "$kv"; bk_lint $loc 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1" "$kv"; done
done
ok "lint-waiting-clears (lib.sh by_kind), under LC_ALL=C and en_US.UTF-8: block-form kind: human # me and human<tab># me, a v2: key after kind (name before or after), a no-break space in the quotes, a leading ideographic and a trailing narrow no-break space, a quoted or dotted next key, a quoted kind key and subkind before kind answer the ask; human#me, half a no-break space, kind:human with no blank (flow and block) and kind: human x:y do not"
# an ask whose by is written kind:agent (a key named kind:agent, so no kind) is no ask: only the sentinel is listed
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"
printf -- "---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:00Z, by: {name: claude, kind:agent, model: x}}\n---\n@anyone Which route?\n" > "$WLANE/${WC}1/comments/${WA}1/index.md"
wl_card 9; wl_com 9 ${WA}9 12:00:00 agent - "$WASK"
for loc in C en_US.UTF-8; do bk_lint $loc 1 "NO-QUOTE ${WC}9 ${WA}9\nQUOTED 0, NO-QUOTE 1" 'an ask by kind:agent'; done
ok "lint-waiting-clears, under LC_ALL=C and en_US.UTF-8: an ask whose by is written kind:agent is no ask"
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WA}2 11:00:00 agent - "$WASK"
wl_expect 1 "NO-QUOTE ${WC}1 ${WA}2\nQUOTED 0, NO-QUOTE 1"
ok "lint-waiting-clears: two asks, the newer unanswered and unmarked with no record, names the newer ask's uuid only"
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - '**A record, no ask.**\n\nEvidence: none.\n'; wl_com 1 ${WH}1 10:01:00 human - '@anyone not an ask, a human wrote it\n'
wl_card 2 '' "$WB/.trash"; wl_com 2 ${WA}1 10:00:00 agent - "$WASK" "$WB/.trash"
wl_silent
ok "lint-waiting-clears: a record with no handle, a human comment that starts with @, and a card in .trash are silent"
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_card 2; wl_com 2 ${WA}1 10:00:00 agent - "$WASK"; wl_com 2 ${WA}2 10:00:05 agent ${WA}1 "$WREC"
SW=$(sum "$WB"); rc=0; out=$("$WL" "$WB") || rc=$?
[ "$rc" -eq 1 ] && [ "$(grep -c -E '^(QUOTED|NO-QUOTE) c0' <<<"$out")" -eq 2 ] && [ "$SW" = "$(sum "$WB")" ] || { echo "lint-waiting-clears: rc $rc, or it changed a file:"; echo "$out"; exit 1; }
ok "lint-waiting-clears leaves every file of the board byte-identical, with a QUOTED and a NO-QUOTE card listed"
rc=0; "$WL" "$T/no-such-board" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "missing path: want exit 2, got $rc"; exit 1; }
rc=0; "$WL" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "no arguments: want exit 2, got $rc"; exit 1; }
rc=0; "$WL" "$WB" --bogus >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "a bad flag: want exit 2, got $rc"; exit 1; }
[ -z "$("$WL" "$T/no-such-board" 2>/dev/null)" ] || { echo "'no such path' went to stdout"; exit 1; }
ok "lint-waiting-clears exits 2 on a missing path, no arguments or a bad flag, the message on stderr"
# --since: a card is listed when its clear time (the newest of the ask and the agent records in-reply-to it) is at or after the value
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WA}2 10:00:05 agent ${WA}1 "$WREC"
WLX="--since 2026-11-17T10:01:00Z"; wl_silent
WLX="--since 2026-11-17T10:00:05Z"; wl_expect 0 "QUOTED ${WC}1 ${WA}1\nQUOTED 1, NO-QUOTE 0"
ok "lint-waiting-clears --since: an ask and record both before it are silent, exit 0; at it, one QUOTED line"
WLX="--since 2026-11-17T10:00:03Z"; wl_expect 0 "QUOTED ${WC}1 ${WA}1\nQUOTED 1, NO-QUOTE 0"
ok "lint-waiting-clears --since: an old ask whose record comes after it is listed"
wl_reset; wl_card 1; wl_com 1 ${WA}1 09:00:00 agent - "$WASK"; wl_card 2; wl_com 2 ${WA}1 10:00:00 agent - "$WASK"; wl_com 2 ${WA}2 10:00:05 agent ${WA}1 "$WREC"
WLX="--since 2026-11-17T10:00:00Z"; wl_expect 0 "QUOTED ${WC}2 ${WA}1\nQUOTED 1, NO-QUOTE 0"
WLX=""; wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED ${WC}2 ${WA}1\nQUOTED 1, NO-QUOTE 1"
ok "lint-waiting-clears --since: the tally counts the listed cards only; without it every card counts"
for bad in "--since nonsense" "--since" "--since 2026-11-17T10:00:00Z --since 2026-11-17T11:00:00Z" "--since 2026-11-17T10:00:00"; do
  rc=0; err=$("$WL" "$WB" $bad 2>&1 >/dev/null) || rc=$?; [ "$rc" -eq 2 ] && [ -n "$err" ] || { echo "lint-waiting-clears $bad: want exit 2 and a message on stderr, got $rc [$err]"; exit 1; }
done
ok "lint-waiting-clears --since: a bad value, a missing value and a repeated flag exit 2 with a message on stderr"
# the five edges
wl_reset; WLX=""; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WA}2 10:00:05 agent ${WA}1 '**Owner ruled off the board.**\n\nYes, A.\n'; wl_com 1 ${WH}1 10:10:00 shortcut - 'Build finished.\n'
wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
ok "lint-waiting-clears: a shortcut comment after an agent clear is not a human answer, the clear is still listed"
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WH}1 10:02:00.123 human - 'Done.\n'
wl_silent
ok "lint-waiting-clears: a human comment stamped with fractional seconds is read, so the card is not a clear"
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WA}2 10:00:05 agent ${WA}1 '**Owner ruled off the board.**\n\n```\n> fake\n```\n\n**Given**: chat, 2026-11-17\n'
wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
ok "lint-waiting-clears: a > line inside a code fence is not a quote"
wl_com 1 ${WA}2 10:00:05 agent ${WA}1 '**Owner ruled off the board.**\n\n> Yes, A.\n\n**Given** chat, 2026-11-17\n'; wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
ok "lint-waiting-clears: a Given line with no colon does not count"
wl_com 1 ${WA}2 10:00:05 agent ${WA}1 '**Owner ruled off the board.**\n\n> **Given**: chat, 2026-11-17\n'; wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
ok "lint-waiting-clears: one quoted line carrying **Given**: is not both a quote and a Given line"
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; printf 'waiting: {for: anyone, since: 2026-11-17T10:00:00Z, comment: x}\n' >> "$WLANE/${WC}1/index.md"
wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
ok "lint-waiting-clears: a waiting: line in the card body is not the frontmatter key, the card is still listed"
# the ask key: a comment whose frontmatter carries `ask` is a question, malformed or not; a key-less handle-led one is none
# wl_comk <n> <id> <time> <agent|human> <ask lines, printf format> <body>: a comment with the key
wl_comk() { local d="$WLANE/$WC$1/comments/$2" by='{name: kim, kind: human}'; mkdir -p "$d"; [ "$4" != agent ] || by='{name: claude, kind: agent, model: claude-sonnet-5-5}'
  { printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T%sZ, by: %s}\n' "$3" "$by"; printf "$5"; printf -- '---\n'; printf "$6"; } > "$d/index.md"; }
WK='ask:\n  for: anyone\n  options:\n    - {label: A, text: "x"}\n    - {label: B, text: "y"}\n'; WKBAD='ask:\n  for: anyone\n  options:\n    - {label: A, text: "x"}\n'
WKQ='"ask": {for: kim}\n'
wl_silentk() { wl_card 9; wl_comk 9 ${WA}9 12:00:00 agent "$WK" 'Which route?\n'; wl_expect 1 "NO-QUOTE ${WC}9 ${WA}9\nQUOTED 0, NO-QUOTE 1"; rm -rf "$WLANE/${WC}9"; }   # wl_silent with a keyed sentinel: an ask on every board
WHF='Which route?\n\n- A: x\n- B: y\n- Recap: Explain this in plain terms first\n'
for g in none 129; do   # below the floor (lib.sh guide_floor): exit 2, nothing listed
  if [ "$g" = none ]; then rm -f "$WB/CLAUDE.md" "$WB/AGENTS.md"; else mkguide "$WB" "$g"; fi
  rc=0; out=$("$WL" "$WB" 2>"$T/err.txt") || rc=$?; [ "$rc" = 2 ] && [ -z "$out" ] && grep -q 'heal skill, then migrate' "$T/err.txt" || { echo "lint-waiting-clears below the floor ($g): want exit 2 and the floor line (rc $rc): $out"; cat "$T/err.txt"; exit 1; }
done
for g in 130 131; do mkguide "$WB" "$g"
  wl_reset; wl_card 1; wl_comk 1 ${WA}1 10:00:00 agent "$WK" 'Which route?\n'; wl_card 2; wl_comk 2 ${WA}1 10:00:00 agent "$WKBAD" 'Which route?\n'
  wl_card 3; wl_comk 3 ${WA}1 10:00:00 agent "$WKQ" 'Done yet?\n'
  wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nNO-QUOTE ${WC}2 ${WA}1\nNO-QUOTE ${WC}3 ${WA}1\nQUOTED 0, NO-QUOTE 3"
  wl_com 1 ${WA}2 10:00:05 agent ${WA}1 "$WREC"; wl_com 2 ${WH}1 10:30:00 human - 'Looks fine.\n'; rm -rf "$WLANE/${WC}3"
  wl_expect 0 "QUOTED ${WC}1 ${WA}1\nQUOTED 1, NO-QUOTE 0"
  wl_reset; wl_card 1; wl_comk 1 ${WA}1 10:00:00 human "$WK" 'Which route?\n'; wl_card 2; wl_com 2 ${WA}1 10:00:00 agent - "$WHF"
  wl_card 3 'waiting: {for: anyone, since: 2026-11-17T10:00:00Z, comment: '${WA}1'}\n'; wl_comk 3 ${WA}1 10:00:00 agent "$WK" 'Which route?\n'
  wl_silentk
  wl_card 4; wl_comk 4 ${WA}1 10:00:00 agent '' "$WASK"
  wl_silentk
done
mkguide "$WB" 130
ok "lint-waiting-clears: below the floor (no guide, 129) exit 2 with the floor line; at 130 and 131 an agent comment with the ask key (block, malformed, or a quoted key in flow form) is an ask and closes as any other; a human's keyed comment, a handle-free body, a marked ask and a key-less handle-led comment are silent"
wl_reset
# lint-waiting-clears.sh through a UTF-8 byte-order mark, in both locales: an ask in a marked comment (no `waiting`) is still listed, and a
# marked card that holds `waiting` is still not; the same output as unmarked
BW2="$T/bom-waiting.lanework"; bom_pipeline "$BW2"; mkguide "$BW2" 130; BWA="$BC"
BWB=$("$SK/work/scripts/file-card.sh" "$BW2" Ideas "Waiting" --body "$T/bom-body.md" --model smoke 2>/dev/null)
for c in "$BWA" "$BWB"; do mkdir -p "$c/comments/f9000000-0000-4000-8000-00000000000a"
  printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:00Z, by: {name: claude, kind: agent, model: smoke}}\nask: {for: anyone}\n---\nWhich route?\n' > "$c/comments/f9000000-0000-4000-8000-00000000000a/index.md"; done
awk '{ print } /^modified:/ && !d { print "waiting: {for: anyone, since: 2026-11-17T10:00:00Z, comment: f9000000-0000-4000-8000-00000000000a}"; d = 1 }' "$BWB/index.md" > "$BWB/index.md.new" && mv "$BWB/index.md.new" "$BWB/index.md"
rc=0; plain=$("$SK/work/scripts/lint-waiting-clears.sh" "$BW2") || rc=$?
[ "$rc" = 1 ] && [ "$plain" = "NO-QUOTE $(basename "$BWA") f9000000-0000-4000-8000-00000000000a"$'\n'"QUOTED 0, NO-QUOTE 1" ] || { echo "lint-waiting-clears unmarked: want one NO-QUOTE (rc $rc): $plain"; exit 1; }
bomify "$BWA/comments/f9000000-0000-4000-8000-00000000000a/index.md"; bomify "$BWB/index.md"
for L in $BOM_LOCALES; do
  rc=0; out=$(LC_ALL=$L "$SK/work/scripts/lint-waiting-clears.sh" "$BW2") || rc=$?
  [ "$rc" = 1 ] && [ "$out" = "$plain" ] || { echo "lint-waiting-clears through marks ($L): want the unmarked output (rc $rc): $out"; exit 1; }
done
ok "lint-waiting-clears reads a marked ask comment and a marked card's waiting through the mark: the unmarked output (C and UTF-8)"
# lint-waiting-clears.sh: a keyed ask comment that starts with a UTF-8 byte-order mark is still the card's ask, as
# unmarked, in both locales
BWK="$T/bom-waiting-key.lanework"; bom_pipeline "$BWK"; mkguide "$BWK" 130; BWKC="$BC/comments/f9000000-0000-4000-8000-0000000000b1"; mkdir -p "$BWKC"
printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:00Z, by: {name: claude, kind: agent, model: smoke}}\nask:\n  for: anyone\n---\nShip it today?\n' > "$BWKC/index.md"
rc=0; plain=$("$SK/work/scripts/lint-waiting-clears.sh" "$BWK") || rc=$?
[ "$rc" = 1 ] && grep -q "^NO-QUOTE $(basename "$BC") f9000000-0000-4000-8000-0000000000b1" <<<"$plain" || { echo "lint-waiting-clears, keyed ask unmarked: want NO-QUOTE (rc $rc): $plain"; exit 1; }
bomify "$BWKC/index.md"
for L in $BOM_LOCALES; do
  rc=0; out=$(LC_ALL=$L "$SK/work/scripts/lint-waiting-clears.sh" "$BWK") || rc=$?
  [ "$rc" = 1 ] && [ "$out" = "$plain" ] || { echo "lint-waiting-clears, marked keyed ask ($L): want the unmarked output (rc $rc): $out"; exit 1; }
done
# an Add Context click (the fixed body, human, in reply to an agent comment with no ask key) is no later human comment: the ask stays listed
CTXB='Context: Add the context this record leaves out'
wl_reset; wl_card 1; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; wl_com 1 ${WA}2 10:10:00 agent ${WA}1 'What the ask left out.\n'; wl_com 1 ${WH}1 10:30:00 human ${WA}2 "$CTXB\n"
wl_expect 1 "NO-QUOTE ${WC}1 ${WA}1\nQUOTED 0, NO-QUOTE 1"
ok "lint-waiting-clears: an ask, a record, then an Add Context click on the record with waiting absent is NO-QUOTE, not silent"
wl_reset
wl_card 2; wl_com 2 ${WA}1 10:00:00 agent - "$WASK"; wl_com 2 ${WH}1 10:30:00 human - "$CTXB\n"
wl_card 3; wl_com 3 ${WA}1 10:00:00 agent - "$WASK"; wl_com 3 ${WH}2 10:20:00 human - 'Hm.\n'; wl_com 3 ${WH}1 10:30:00 human ${WH}2 "$CTXB\n"
wl_card 4; wl_com 4 ${WA}1 10:00:00 agent - "$WASK"; wl_com 4 ${WA}2 10:10:00 agent ${WA}1 'What the ask left out.\n'; wl_com 4 ${WH}1 10:30:00 human ${WA}2 "$CTXB please\n"
wl_silent
ok "lint-waiting-clears: the click body in reply to a human comment, at the top level, or with one more word is an ordinary human comment: silent"
ok "lint-waiting-clears reads a keyed ask comment through a byte-order mark: the unmarked output (C and UTF-8)"
# a waiting key spelled `waiting :` or "waiting": (flow or block) is a mark, as the plain key is: the ask with it is not listed
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block'; do
  read -r sps spf <<<"$v"; wl_reset
  wl_card 1 'waiting: {for: anyone, since: 2026-11-17T10:00:00Z, comment: '${WA}1'}\n'; wl_com 1 ${WA}1 10:00:00 agent - "$WASK"; sp_key "$WLANE/${WC}1/index.md" waiting "$sps" "$spf"
  wl_silent
done
wl_reset
ok "lint-waiting-clears: a waiting key spelled with a space or quoted (flow or block) marks its card: an ask with it is not listed"
}

sec_lint_symlinks() {
# work: the lints follow a symlinked board and exit 2 with `could not read <path>` when part of it is unreadable (lanework/scripts/lib.sh board_index_files)
needs fixture_discovery
needs fixture_sentinel
LS="$SK/work/scripts/lint-stamps.sh"; LL="$SK/work/scripts/lint-leases.sh"; WL="$SK/work/scripts/lint-waiting-clears.sh"   # the three lints, as their sections set them
UB="$T/Unread.lanework"; cp -R "$D" "$UB"; UL=$(dirname "$(ls "$UB"/*/index.md | sed -n 2p)"); rm -rf "$UB"/*/*/   # no cards but the one built here
UC="$UL/e0000000-0000-4000-8000-000000000001"; UI="$UC/index.md"; mkdir -p "$UC/comments/e1000000-0000-4000-8000-000000000001"
printf -- '---\nschema: 1\nkind: card\ntitle: "Unread"\norder: 1024\ncreated: {at: 2026-11-01T00:00:00Z, by: {name: kim, kind: human}}\nmodified: {at: 2026-11-01T00:00:00Z, by: {name: kim, kind: human}}\n---\nBody.\n' > "$UI"
printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-01T00:00:00Z, by: {name: kim, kind: human}}\n---\nA note.\n' > "$UC/comments/e1000000-0000-4000-8000-000000000001/index.md"
USEN=f9000000-0000-4000-8000-000000000009; sent_card "$UL" "$USEN"   # the card a readable run must find
unr_restore() { chmod 755 "$UL" "$UC" 2>/dev/null || true; chmod 644 "$UI" 2>/dev/null || true; }
trap unr_restore EXIT
# unr_run <script> <board>: UO stdout, UE stderr, UR exit
unr_run() { UR=0; UO=$("$1" "$2" 2>"$T/unr.err") || UR=$?; UE=$(cat "$T/unr.err"); }
unr_fail() { echo "$1"; echo "stdout: $UO"; echo "stderr: $UE"; echo "exit: $UR"; exit 1; }
# a symlinked board with a future stamp reads like the folder
USB="$T/UnrStamps.lanework"; cp -R "$D" "$USB"; USC=$(ls "$USB"/*/*/index.md | sed -n 1p)
sed -i '' -E "s/^modified: \{at: [^,}]*/modified: {at: $(date -u -v+600S +%FT%TZ)/" "$USC"
unr_run "$LS" "$USB"; [ "$UR" = 1 ] && [ -n "$UO" ] || unr_fail "lint-stamps on the real path: want exit 1 and findings"
UREAL=$(sed -E "s/is [0-9]+s ahead/is Ns ahead/" <<<"$UO"); ln -s "$USB" "$T/UnrStampsLink.lanework"
unr_run "$LS" "$T/UnrStampsLink.lanework"; [ "$UR" = 1 ] && [ "$(sed -E "s#^$T/UnrStampsLink.lanework/#$USB/#; s/is [0-9]+s ahead/is Ns ahead/" <<<"$UO")" = "$UREAL" ] || unr_fail "lint-stamps on a symlink: want exit 1 and the same findings as the real path"
ok "lint-stamps follows a symlinked board: exit 1 with the same findings as the real path"
# a mode-000 lane, card folder and card index.md each give exit 2 and a could-not-read line on stderr, for the three lints
if [ "$(id -u)" = 0 ]; then echo "skip: running as root, mode 000 stays readable"; else
  for U in "$LS" "$LL" "$WL"; do
    unr_run "$U" "$UB"; sent_check "$U" "$UB" "$UL" "$USEN"
    for what in lane card index; do
      case $what in lane) X=$UL ;; card) X=$UC ;; index) X=$UI ;; esac
      chmod 000 "$X"; if [ -r "$X" ]; then unr_restore; unr_fail "$what is still readable after chmod 000"; fi
      unr_run "$U" "$UB"; unr_restore
      [ "$UR" = 2 ] && grep -q "^$(basename "$U"): could not read " <<<"$UE" || unr_fail "$(basename "$U") with the $what at mode 000: want exit 2 and a could not read line on stderr"
    done
    unr_run "$U" "$UB"; sent_check "$U" "$UB" "$UL" "$USEN"
  done
  ok "lint-stamps, lint-leases and lint-waiting-clears: a lane, a card folder and a card index.md at mode 000 each exit 2 with a could not read line; a readable board finds exactly its sentinel card"
fi
# a board path starting with - is a path, not a find option; a path that vanished between find and the read check is a moved card, not an error
UW="$T/UnrAsk.lanework"; cp -R "$UB" "$UW"; mkdir -p "$UW/$(basename "$UL")/$(basename "$UC")/comments/e2000000-0000-4000-8000-000000000001"
printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-02T00:00:00Z, by: {name: claude, kind: agent, model: smoke}}\nask:\n  for: anyone\n  options:\n    - {label: A, text: "x"}\n    - {label: B, text: "y"}\n---\nWhich route?\n' > "$UW/$(basename "$UL")/$(basename "$UC")/comments/e2000000-0000-4000-8000-000000000001/index.md"
# a board with findings, under a plain name and under one starting with -: same exit code, same number of lines
cp -R "$UW" "$T/-dashask.lanework"; cp -R "$USB" "$T/-dashstamps.lanework"
for pair in "$WL:UnrAsk.lanework:-dashask.lanework" "$LS:UnrStamps.lanework:-dashstamps.lanework"; do
  U=${pair%%:*}; r=${pair#*:}; plain=${r%%:*}; dash=${r#*:}
  unr_run "$U" "$T/$plain"; PR=$UR; PN=$(grep -c . <<<"$UO" || true)
  UR=0; UO=$(cd "$T" && "$U" "$dash" 2>"$T/unr.err") || UR=$?; UE=$(cat "$T/unr.err")
  [ "$PR" = 1 ] && [ "$PN" -ge 1 ] && [ "$UR" = "$PR" ] && [ "$(grep -c . <<<"$UO")" = "$PN" ] && [ -z "$UE" ] || unr_fail "$(basename "$U") on $dash: want exit $PR and $PN lines like the plain name (plain rc $PR, $PN lines)"
done
UO=$(. "$SK/lanework/scripts/lib.sh"; printf '%s\n' "$UB/moved-away/index.md" | unreadable_files 2>"$T/unr.err") && UR=0 || UR=$?; UE=$(cat "$T/unr.err")
[ "$UR" = 0 ] && [ -z "$UO" ] && [ -z "$UE" ] || unr_fail "a listed path that no longer exists: want it skipped silently, exit 0"
ok "the lints read a board whose name starts with -, and a path that vanished after find listed it is skipped, not reported"
unr_restore

# work: the lints read symlinked lanes and names with a newline, print the path as the caller spelled it, and a smoke line that greps nothing still reaches its message
NB="$T/NewCases.lanework"; cp -R "$D" "$NB"; NL=$(dirname "$(ls "$NB"/*/index.md | sed -n 2p)"); rm -rf "$NB"/*/*/
SLX="$T/ExtLane"; mkdir -p "$SLX"; cp "$NL/index.md" "$SLX/index.md"; SLC=f2000000-0000-4000-8000-000000000002; sent_card "$SLX" "$SLC"
ln -s "$SLX" "$NB/f2000000-0000-4000-8000-0000000000ff"   # a lane that is a symlink to a folder elsewhere
for U in "$LS" "$LL" "$WL"; do unr_run "$U" "$NB"; sent_check "$U" "$NB" "$NB/f2000000-0000-4000-8000-0000000000ff" "$SLC"; done
rm "$NB/f2000000-0000-4000-8000-0000000000ff"
ok "lint-stamps, lint-leases and lint-waiting-clears read a lane that is a symlink: each reports that lane's card"
NLN=f3000000-0000-4000-8000-000000000003$'\n'x; NLC=$'\n'y; sent_card "$NL" "$NLN" "$NLC"   # a card folder and its comment folders with a newline in the name
for U in "$LS" "$LL" "$WL"; do unr_run "$U" "$NB"; sent_check "$U" "$NB" "$NL" "$NLN" "$NLC"; done
rm -rf "$NL/$NLN"
NLT=f5000000-0000-4000-8000-000000000005$'\n'; sent_card "$NL" "$NLT"   # a card folder whose name ends in a newline
for U in "$LS" "$LL" "$WL"; do unr_run "$U" "$NB"; sent_check "$U" "$NB" "$NL" "$NLT"; done
rm -rf "$NL/$NLT"
ok "lint-stamps, lint-leases and lint-waiting-clears read a card and a comment folder with a newline in the name, and print them escaped"
# one finding is one line: a tab, newline, carriage return or backslash in a name prints as \t, \n, \r or \\ (lanework/scripts/lib.sh show_name)
SHN=$'a\tb\\t\n\rz'; [ "$(. "$SK/lanework/scripts/lib.sh"; show_name "$SHN")" = 'a\tb\\t\n\rz' ] && [ "$(. "$SK/lanework/scripts/lib.sh"; show_name "plain name-1")" = "plain name-1" ] \
  && [ "$(. "$SK/lanework/scripts/lib.sh"; T="$SHN" awk "$SHOW_NAME_AWK"'BEGIN { print show_name(ENVIRON["T"]) }')" = 'a\tb\\t\n\rz' ] || { echo "show_name: want a<TAB>b\\t<NL><CR>z -> a\\tb\\\\t\\n\\rz, plain names unchanged, shell and awk alike"; exit 1; }
TN=f6000000-0000-4000-8000-000000000006$'\t'x; TC=$'\t'z; sent_card "$NL" "$TN" "$TC"; TO=f0000000-0000-4000-8000-00000000000c
mkdir -p "$NL/$TN/comments/$TO$TC"; printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:10Z, by: {name: claude, kind: agent, model: smoke, session: "S-other"}}\n---\nSTART: other\n' > "$NL/$TN/comments/$TO$TC/index.md"
tab_check() { local n="$1" w
  unr_run "$LS" "$NB"; [ "$UR" = 1 ] && [ "$(grep -c '' <<<"$UO")" = 1 ] && [ "$(sed -E 's/is [0-9]+s ahead/is Ns ahead/' <<<"$UO")" = "$(esc "$NL/$TN/index.md"): modified.at $SENT_TS is Ns ahead" ] \
    && w=$(sed -E 's/.* is ([0-9]+)s ahead/\1/' <<<"$UO") && w=$((w - ($(date -j -u -f %Y-%m-%dT%H:%M:%SZ "$SENT_TS" +%s) - $(date -u +%s)))) && [ "$w" -ge -3 ] && [ "$w" -le 3 ] || unr_fail "lint-stamps $n: want one line with the escaped path and the true seconds ahead (the stamp minus now, within 3 s)"
  unr_run "$WL" "$NB"; [ "$UR" = 1 ] && [ "$UO" = "NO-QUOTE $(esc "$TN") $(esc "$SENT_ASK$TC")"$'\n'"QUOTED 0, NO-QUOTE 1" ] || unr_fail "lint-waiting-clears $n: want the escaped card name and ask id, tally 1"
  unr_run "$LL" "$NB"; [ "$UR" = 1 ] && [ "$UO" = "$(esc "$NL/$TN"): two STARTs $(esc "$SENT_START$TC") $(esc "$TO$TC") 5s apart" ] && [ "$UE" = "leased cards: 1, lease lost: 0, two STARTs: 1, lapsed: 0, no lease: 0" ] || unr_fail "lint-leases $n: want one escaped two-STARTs line, leased cards 1"; }
tab_check "on a card and comment folder with a tab in the name"
ok "lint-stamps, lint-leases and lint-waiting-clears print a tab in a card or comment name as \\t, one line per finding, with the true seconds"
ln -s "$(basename "$NL")" "$NB/zz-sibling"   # a lane that is a symlink to a sibling lane: each card is read once
tab_check "with a lane symlinked to a sibling lane"
rm -rf "$NL/$TN"; sent_card "$NL" f7000000-0000-4000-8000-000000000007
for U in "$LS" "$LL" "$WL"; do unr_run "$U" "$NB"; sent_check "$U" "$NB" "$NL" f7000000-0000-4000-8000-000000000007; done
rm -rf "$NL/f7000000-0000-4000-8000-000000000007"
rm "$NB/zz-sibling"
ok "a lane that is a symlink to a sibling lane lists each card once in all three lints (leased cards: 1)"
# CDPATH set and a relative board path: no cd in the dedupe prints a folder or breaks it; each card is still listed once
ln -s "$(basename "$NL")" "$NB/zz-sibling"; sent_card "$NL" f7000000-0000-4000-8000-000000000007
for U in "$LS" "$LL" "$WL"; do UR=0; UO=$(cd "$T" && CDPATH=.: "$U" NewCases.lanework 2>"$T/unr.err") || UR=$?; UE=$(cat "$T/unr.err")
  case "$(basename "$U")" in lint-leases.sh) [ "$UE" = "leased cards: 1, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 0" ] && [ -z "$UO" ] ;; *) [ "$(grep -c '' <<<"$UO")" -le 2 ] && [ "$(grep -c 'f7000000' <<<"$UO")" = 1 ] ;; esac || unr_fail "$(basename "$U") with CDPATH set and a relative board path: want the card once"; done
rm -rf "$NL/f7000000-0000-4000-8000-000000000007" "$NB/zz-sibling"
# a newline in a name shifts realpath's lines: the dedupe falls back to one folder at a time and still lists the card once
ln -s "$(basename "$NL")" "$NB/zz-sibling"; sent_card "$NL" "$NLN" "$NLC"
for U in "$LS" "$LL" "$WL"; do unr_run "$U" "$NB"; sent_check "$U" "$NB" "$NL" "$NLN" "$NLC"; done
rm -rf "$NL/$NLN" "$NB/zz-sibling"
# the same board under CDPATH with a relative path: the fallback's cd must print nothing, or a folder is listed twice
ln -s "$(basename "$NL")" "$NB/zz-sibling"; sent_card "$NL" "$NLN" "$NLC"
for U in "$LS" "$LL" "$WL"; do UR=0; UO=$(cd "$T" && CDPATH=.: "$U" NewCases.lanework 2>"$T/unr.err") || UR=$?; UE=$(cat "$T/unr.err")
  case "$(basename "$U")" in lint-leases.sh) [ "$UE" = "leased cards: 1, lease lost: 0, two STARTs: 0, lapsed: 0, no lease: 0" ] && [ -z "$UO" ] ;; *) [ "$(grep -c '' <<<"$UO")" -le 2 ] && [ "$(grep -c 'f3000000' <<<"$UO")" = 1 ] ;; esac \
    || unr_fail "$(basename "$U") with CDPATH set, a relative board path, a card named with a newline and a lane linked to a sibling: want the card once"; done
rm -rf "$NL/$NLN" "$NB/zz-sibling"
# a real \001 byte in a name prints as \001 in all three lints, one finding per line
SOH=f8000000-0000-4000-8000-000000000008$'\001'y; sent_card "$NL" "$SOH" $'\001'z
for U in "$LS" "$LL" "$WL"; do unr_run "$U" "$NB"; sent_check "$U" "$NB" "$NL" "$SOH" $'\001'z; done
rm -rf "$NL/$SOH"
# an ask id holding a backslash, answered by an agent record in-reply-to it: still QUOTED (ids match as written, only the print is escaped)
BA='f9100000-0000-4000-8000-000000000009\x'; sent_card "$NL" f9100000-0000-4000-8000-0000000000aa; rm -rf "$NL"/f9100000-0000-4000-8000-0000000000aa/comments/*
mkdir -p "$NL/f9100000-0000-4000-8000-0000000000aa/comments/$BA" "$NL/f9100000-0000-4000-8000-0000000000aa/comments/rep1"
printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-11-17T10:00:00Z, by: {name: claude, kind: agent, model: smoke}}\nask:\n  for: anyone\n  options:\n    - {label: A, text: "x"}\n    - {label: B, text: "y"}\n---\nWhich route?\n' > "$NL/f9100000-0000-4000-8000-0000000000aa/comments/$BA/index.md"
printf -- '---\nschema: 1\nkind: comment\nin-reply-to: %s\ncreated: {at: 2026-11-17T10:00:05Z, by: {name: claude, kind: agent, model: smoke}}\n---\n**Owner ruled.**\n\n> A.\n\n**Given**: chat, 2026-11-17\n' "$BA" > "$NL/f9100000-0000-4000-8000-0000000000aa/comments/rep1/index.md"
unr_run "$WL" "$NB"; [ "$UO" = "QUOTED f9100000-0000-4000-8000-0000000000aa f9100000-0000-4000-8000-000000000009\\\\x"$'\n'"QUOTED 1, NO-QUOTE 0" ] && [ "$UR" = 0 ] || unr_fail "lint-waiting-clears: an ask id with a backslash, quoted in reply, want QUOTED with the id printed escaped"
rm -rf "$NL/f9100000-0000-4000-8000-0000000000aa"
ok "a CDPATH and a relative board path list each card once; a newline-named card in a sibling-symlinked lane is listed once; a \\001 byte in a name prints escaped in all three lints; an ask id with a backslash still reads QUOTED"
if [ "$(id -u)" != 0 ]; then
  N4=f4000000-0000-4000-8000-000000000004; sent_card "$NL" "$N4"; N4I="$NL/$N4/comments/$SENT_START/index.md"
  chmod 000 "$N4I"; unr_run "$WL" "$NB"; chmod 644 "$N4I"
  [ "$UR" = 2 ] && [ "$UE" = "lint-waiting-clears.sh: could not read $N4I" ] || unr_fail "lint-waiting-clears with an unreadable comment: want exit 2 and only its own could-not-read line on stderr"
  ok "lint-waiting-clears with a comment index.md at mode 000 prints its could-not-read line and no awk error, exit 2"
  ln -s "$NB" "$T/BL.lanework"; chmod 000 "$N4I"
  for U in "$LS" "$LL" "$WL"; do unr_run "$U" "$T/BL.lanework"
    [ "$UR" = 2 ] && grep -q "^$(basename "$U"): could not read $T/BL.lanework/" <<<"$UE" || { chmod 644 "$N4I"; unr_fail "$(basename "$U") on a symlinked board with an unreadable card: want the path as given ($T/BL.lanework/...)"; }
  done
  chmod 644 "$N4I"; rm -rf "$NL/$N4"
  ok "all three lints name an unreadable path in the spelling given for a symlinked board, not the resolved folder"
fi
mkdir -p "$T/-dashnew.lanework"; cp -R "$USB"/. "$T/-dashnew.lanework"/
UO=$(cd "$T" && "$LS" -dashnew.lanework 2>&1) || true
[ -n "$UO" ] && ! grep -v '^-dashnew.lanework/' <<<"$UO" >/dev/null && UR=0 || unr_fail "lint-stamps on a - board: every finding must begin -dashnew.lanework/, not ./"
: > "$T/-f"; UO=$(cd "$T" && "$WL" -f 2>&1) && UR=0 || UR=$?
[ "$UR" = 2 ] && [ "$UO" = "lint-waiting-clears.sh: not a board folder: -f" ] || unr_fail "lint-waiting-clears -f (a file): want not a board folder: -f"
ok "lint-stamps prints a - board's paths as given, and lint-waiting-clears names a - file as given"
P1='PR=$UR; PN=$(grep -c . <<<"$UO" '; P2='|| true)'   # split, so this line does not match itself
grep -qF "$P1$P2" "$0" || unr_fail "the dash case's PN line must keep || true: a silent plain run must reach its message"
ok "a grep -c that counts nothing does not stop smoke before its message"
}

sec_post_comment() {
# work: post-comment (a second copy of the discovery board, whose founding comments sit 1-2 s ahead, so posts go --ahead 10 and up; stamps from the clock, never typed)
needs fixture_discovery
PC="$SK/work/scripts/post-comment.sh"; PB="$T/Posts.lanework"; cp -R "$D" "$PB"
PCARD=$(basename "$(dirname "$(ls "$PB"/*/*/index.md | head -1)")")
printf 'Checked the clock rule.\n\n**Evidence**: none yet.\n' > "$T/pc.md"
NC() { { ls "$PB"/*/"$PCARD"/comments 2>/dev/null || true; } | wc -l | tr -d ' '; }   # the first card may have no comments yet
n0=$(NC); LANE=$(dirname "$(dirname "$(ls "$PB"/*/"$PCARD"/index.md)")")
# refuse_same_second <real|flow|block> <ahead>: a comment already carries the second a post --ahead N will stamp (a real post, or a
# seeded flow-form line without by, or a block-form one); the next post must exit 1 naming --ahead. Aligned to the start of a second;
# if the clock still ticks between the two, both are undone and it retries, so the case does not depend on machine speed.
refuse_same_second() { local form=$1 a=$2 try rc seed id="" sid=00000000-1111-4111-8111-00000000000$2 d="$LANE/$PCARD/comments"
  for try in 1 2 3 4 5; do
    perl -MTime::HiRes=time,sleep -e '$t = time; sleep(1.02 - ($t - int $t))'
    seed=$(date -u -v+${a}S +%FT%TZ)
    case $form in
      real)  id=$("$PC" "$PB" "$PCARD" --body "$T/pc.md" --model smoke --ahead "$a") ;;
      flow)  mkdir -p "$d/$sid"; printf -- '---\nschema: 1\nkind: comment\ncreated: {at: %s}\nmodified: {at: %s}\n---\nseed\n' "$seed" "$seed" > "$d/$sid/index.md" ;;
      block) mkdir -p "$d/$sid"; printf -- '---\nschema: 1\nkind: comment\ncreated:\n  at: %s\n  by: {name: x, kind: agent, model: m}\nmodified: {at: %s}\n---\nseed\n' "$seed" "$seed" > "$d/$sid/index.md" ;;
    esac
    rc=0; "$PC" "$PB" "$PCARD" --body "$T/pc.md" --model smoke --ahead "$a" 2>"$T/err.txt" >"$T/out.txt" || rc=$?
    [ "$rc" -eq 0 ] && rm -rf "$d/$(cat "$T/out.txt")"
    rm -rf "$d/$sid" ${id:+"$d/$id"}; id=""
    [ "$rc" -eq 1 ] && grep -q -- '--ahead' "$T/err.txt" && return 0
  done; echo "same second ($form): want exit 1 naming --ahead, got $rc:"; cat "$T/err.txt"; exit 1; }
perl -MTime::HiRes=time,sleep -e '$t = time; sleep(1.02 - ($t - int $t))'   # start of a second, so the stamp check below holds
t0=$(date -u -v+10S +%FT%TZ)
U1=$("$PC" "$PB" "$PCARD" --body "$T/pc.md" --model smoke --session smoke --ahead 10) || { echo "post-comment failed"; exit 1; }
t1=$(date -u -v+10S +%FT%TZ)
CF=$(ls "$PB"/*/"$PCARD"/comments/"$U1"/index.md)
[ "$(NC)" -eq $((n0 + 1))  ] && [[ "$U1" =~ ^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$ ]] && grep -q 'kind: comment' "$CF" \
  && grep -q 'by: {name: claude, kind: agent, model: smoke, session: "smoke"}' "$CF" && grep -q 'Checked the clock rule' "$CF" || { echo "bad comment:"; cat "$CF"; exit 1; }
[ "$(grep -o "^created:  {at: [^,]*" "$CF" | sed "s/.*at: //")" = "$(grep -o "^modified: {at: [^,]*" "$CF" | sed "s/.*at: //")" ] || { echo "created and modified differ"; exit 1; }
CA=$(grep -o "^created:  {at: [^,]*" "$CF" | sed "s/.*at: //")
[[ ! "$CA" < "$t0" && ! "$CA" > "$t1" ]] || { echo "created.at $CA is not the clock + 10 s ($t0 .. $t1)"; exit 1; }
validate "$PB" >/dev/null; "$SK/work/scripts/lint-stamps.sh" "$PB"
ok "post-comment.sh lands one comment stamped by the clock, prints its uuid, and the board validates and lints clean"
refuse_same_second real 20; [ "$(NC)" -eq $((n0 + 1)) ] || { echo "a refused post wrote something"; exit 1; }
U2=$("$PC" "$PB" "$PCARD" --body "$T/pc.md" --model smoke --ahead 11 --in-reply-to "$U1")
grep -q "^in-reply-to: $U1\$" "$PB"/*/"$PCARD"/comments/"$U2"/index.md && [ "$(NC)" -eq $((n0 + 2)) ] || { echo "--ahead 1 / --in-reply-to not honoured"; exit 1; }
validate "$PB" >/dev/null; "$SK/work/scripts/lint-stamps.sh" "$PB"
ok "post-comment.sh refuses a second comment in the same second, and with --ahead and --in-reply-to lands it, still within the stamp slack"
PH=$(. "$SK/lanework/scripts/lib.sh"; owner_handle "$PB" || echo owner)
printf '@%s maybe ship it; worth a try? and also this?\n' "$PH" > "$T/badask.md"; printf -- '---\nkind: comment\n---\nx\n' > "$T/fm.md"
S5=$(sum "$PB")
rc=0; "$PC" "$PB" "$PCARD" --body "$T/badask.md" --model smoke --ahead 12 >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "a failing ask: want exit 1, got $rc"; exit 1; }
rc=0; "$PC" "$PB" "$PCARD" --body "$T/fm.md" --model smoke --ahead 12 >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "a body with frontmatter: want exit 1, got $rc"; exit 1; }
rc=0; "$PC" "$PB" 00000000-0000-4000-8000-000000000000 --body "$T/pc.md" --model smoke --ahead 12 >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "an unknown card: want exit 2, got $rc"; exit 1; }
refused post-comment "$PC" "$PB" "$PCARD" --body "$T/pc.md" --ahead 12
[ "$S5" = "$(sum "$PB")" ] || { echo "a refused post wrote something"; exit 1; }
ok "post-comment.sh refuses an ask that fails lint-ask, a body with frontmatter, an unknown card, and no model (exit 2), writing nothing"
PK="$T/PostKey.lanework"; rm -rf "$PK"; cp -R "$PB" "$PK"; mkguide "$PK" 130; SK0=$(sum "$PK")
printf '@kim Should we ship it?\n' > "$T/lookalike1.md"; printf 'Should we ship it?\n\n- A: Ship\n- B: Hold\n' > "$T/lookalike2.md"
for f in lookalike1 lookalike2; do rc=0; "$PC" "$PK" "$PCARD" --body "$T/$f.md" --model smoke --ahead 14 >/dev/null 2>"$T/err.txt" || rc=$?
  [ "$rc" = 1 ] && grep -q 'post it with post-ask.sh' "$T/err.txt" || { echo "post-comment at the gate, $f: want exit 1, a look-alike"; cat "$T/err.txt"; exit 1; }; done
[ "$SK0" = "$(sum "$PK")" ] || { echo "a refused look-alike wrote something"; exit 1; }
ok "post-comment.sh on a board at the ask-key gate refuses a look-alike (a leading handle, or options under a ?), writing nothing: a question goes through post-ask.sh"
# record warnings: warn-only, on stderr, after every refusal; a clean record, code, quotes, --attach and an ask through post-ask.sh print none
words() { perl -e 'print join(" ", map { "w$_" } 1..$ARGV[0]), "\n"' "$1"; }
pw() { local a=$1 rc=0; shift; "$PC" "$PB" "$PCARD" --model smoke --ahead "$a" "$@" >"$T/out.txt" 2>"$T/err.txt" || rc=$?
  [ "$rc" = 0 ] && [ -f "$(ls "$PB"/*/"$PCARD"/comments/"$(cat "$T/out.txt")"/index.md)" ] || { echo "a record with warnings: want exit 0 and the comment written (rc $rc)"; cat "$T/err.txt"; exit 1; }; }
{ words 41; printf '\nShort after.\n'; } > "$T/w1.md"; pw 15 --body "$T/w1.md"
[ "$(grep -c 'warning:' "$T/err.txt")" = 1 ] && grep -qx 'post-comment.sh: warning: the first line runs 41 words: it is the conclusion, one sentence' "$T/err.txt" || { echo "long first line: want one warning"; cat "$T/err.txt"; exit 1; }
{ printf 'Short conclusion.\n\n'; words 340; } > "$T/w2.md"; pw 16 --body "$T/w2.md"
[ "$(grep -c 'warning:' "$T/err.txt")" = 1 ] && grep -qx 'post-comment.sh: warning: 342 words and nothing attached: attach bulky output with --attach, link what the thread already holds' "$T/err.txt" || { echo "long record: want one warning"; cat "$T/err.txt"; exit 1; }
{ printf 'Attached the log.\n\n'; words 340; } > "$T/w2a.md"; printf 'log\n' > "$T/w2.log"; pw 17 --body "$T/w2a.md" --attach "$T/w2.log"
! grep -q 'warning:' "$T/err.txt" || { echo "a long record with --attach: want no warning"; cat "$T/err.txt"; exit 1; }
printf 'Done.\n\nStill open: ship it\n\nShould we ship this?  **\n' > "$T/w3.md"; pw 18 --body "$T/w3.md"
[ "$(grep -c 'warning:' "$T/err.txt")" = 1 ] && grep -qx 'post-comment.sh: warning: line 5 asks a question: a record asks nothing, post it with post-ask.sh' "$T/err.txt" || { echo "a record that asks: want one warning naming line 5"; cat "$T/err.txt"; exit 1; }
printf 'Clean record.\n\nWhat ran is below.\n' > "$T/w4.md"; pw 19 --body "$T/w4.md"
[ ! -s "$T/err.txt" ] || { echo "a clean short record: want no stderr"; cat "$T/err.txt"; exit 1; }
printf 'Clean record.\n\n```\nwhy is it so?\n```\n\nThe `why?` span is code.\n\n> quoted: why?\n' > "$T/w5.md"; pw 20 --body "$T/w5.md"
! grep -q 'warning:' "$T/err.txt" || { echo "a ? in a fence, a code span or a quote: want no warning"; cat "$T/err.txt"; exit 1; }
printf 'Which lane do we build?\n' > "$T/w6.md"; rc=0
"$SK/work/scripts/post-ask.sh" "$PB" "$PCARD" --body "$T/w6.md" --model smoke --for anyone --option "A: Keep" --option "B: Move" >"$T/out.txt" 2>"$T/err.txt" || rc=$?
[ "$rc" = 0 ] && ! grep -q 'warning:' "$T/err.txt" || { echo "post-ask with a ?: want no warning (rc $rc)"; cat "$T/err.txt"; exit 1; }
ok "post-comment.sh warns, writing the comment and exiting 0, on a first line over 40 words, a record over 340 words with nothing attached, and a record with a line asking a question; it stays quiet on a clean record, a ? in a fence, a code span or a quote, a long record with --attach, and an ask posted by post-ask.sh"
# post-ask at the gate refuses the v0.12.0 calling style (handles and options in the body, no --option): nothing written, the card byte-identical
printf '@kim Which lane do we build?\n\nOptions:\n- A: Keep\n- B: Move\n- Recap: Explain this in plain terms first\n' > "$T/oldstyle.md"
printf 'Which lane do we build?\n\nOptions:\n- A: Keep\n- B: Move\n' > "$T/oldopts.md"
for f in oldstyle oldopts; do rc=0; "$SK/work/scripts/post-ask.sh" "$PK" "$PCARD" --body "$T/$f.md" --model smoke --for anyone >"$T/out.txt" 2>"$T/err.txt" || rc=$?
  [ "$rc" = 1 ] && grep -q '^body-shape: ' "$T/out.txt" && [ "$SK0" = "$(sum "$PK")" ] || { echo "post-ask at the gate, $f: want exit 1 and body-shape, nothing written (rc $rc)"; cat "$T/out.txt" "$T/err.txt"; exit 1; }; done
rc=0; "$SK/work/scripts/post-ask.sh" "$PK" "$PCARD" --body "$T/oldstyle.md" --model smoke --for anyone >"$T/out.txt" 2>&1 || rc=$?; grep -q 'with --for' "$T/out.txt" && grep -q 'with --option' "$T/out.txt" || { echo "post-ask: the refusal must name --for and --option"; cat "$T/out.txt"; exit 1; }
printf 'Which lane do we build?\n\nWhat each does:\n\n- Keep: the bar stays\n- Move: the bar goes to the seam\n\nWhy now: it blocks.\n' > "$T/prosebullets.md"
PQ=$("$SK/work/scripts/post-ask.sh" "$PK" "$PCARD" --body "$T/prosebullets.md" --model smoke --for anyone --option "A: Keep" --option "B: Move") \
  && grep -qxF -- '- Keep: the bar stays' "$(ls "$PK"/*/"$PCARD"/comments/"$PQ"/index.md)" || { echo "post-ask at the gate refused a prose body with an ordinary bullet list"; exit 1; }
ok "post-ask.sh at the gate refuses a body that opens with a handle or carries an Options: block (exit 1, body-shape lines naming --for and --option, the board byte-identical), and posts a prose body with an ordinary bullet list"
# --body from a pipe or /dev/stdin, under and over 64 KB: post-ask.sh (reads it once: a pin) and post-comment.sh land it byte for byte
printf 'one\ntwo\n' > "$T/pipe-small.md"
{ printf 'one\ntwo\n'; awk 'BEGIN { for (i = 1; i <= 1000; i++) printf "row %04d %090d\n", i, i }'; } > "$T/pipe-big.md"
[ "$(wc -c < "$T/pipe-big.md")" -gt 65536 ] || { echo "the big body is not over 64 KB"; exit 1; }
PP="$T/PipePost.lanework"; bom_pipeline "$PP"; PPC=$(basename "$BC"); PPT="$T/pipe-post-tmp"; mkdir -p "$PPT" "$T/pipe-dir"
# pposts <script path> <big body> [args...]: the four posts (an ask stays under 80 words, so its big body is one 70 KB word); each comment is checked, then removed, so no two posts meet one second
pposts() { local n how src rc id got s=$1 w big=$2; w=${1##*/}; shift 2
  for n in small big; do for how in pipe stdin; do
    src="$T/pipe-$n.md"; [ $n = small ] || src=$big; rc=0
    if [ $how = pipe ]; then id=$(TMPDIR="$PPT" "$s" "$PP" "$PPC" --body <(cat "$src") --model smoke "$@" 2>"$T/pipe-err") || rc=$?
    else id=$(TMPDIR="$PPT" "$s" "$PP" "$PPC" --body /dev/stdin --model smoke "$@" < "$src" 2>"$T/pipe-err") || rc=$?; fi
    [ "$rc" = 0 ] && [ -n "$id" ] || { echo "$w --body from $how ($n): rc $rc"; cat "$T/pipe-err"; exit 1; }
    got="$BC/comments/$id/index.md"
    sed '1,/^---$/d' "$got" | cmp -s - "$src" || { echo "$w --body from $how ($n): comment $(sed '1,/^---$/d' "$got" | wc -c | tr -d ' ') bytes, source $(wc -c < "$src" | tr -d ' ')"; exit 1; }
    rm -rf "${BC:?}/comments/${id:?}"
  done; done; }
{ printf 'Ship the thing today?\n\n'; awk 'BEGIN { for (i = 0; i < 70000; i++) printf "x"; print "" }'; } > "$T/pipe-ask-big.md"
pposts "$SK/work/scripts/post-ask.sh" "$T/pipe-ask-big.md" --for anyone
ok "post-ask.sh: --body from a pipe and from /dev/stdin, under and over 64 KB, lands byte for byte"
pposts "$SK/work/scripts/post-comment.sh" "$T/pipe-big.md"
printf 'See [the log](attach:pipe-log.txt).\n\nIs it done?\n' > "$T/pipe-att.md"; printf 'raw\n' > "$T/pipe-log.txt"; rc=0
id=$(TMPDIR="$PPT" "$SK/work/scripts/post-comment.sh" "$PP" "$PPC" --body <(cat "$T/pipe-att.md") --attach "$T/pipe-log.txt" --model smoke 2>"$T/pipe-err") || rc=$?
[ "$rc" = 0 ] && grep -qx 'post-comment.sh: warning: line 3 asks a question: a record asks nothing, post it with post-ask.sh' "$T/pipe-err" \
  && grep -q '^See \[the log\](attachments/[0-9a-f-]*/blob\.txt)\.$' "$BC/comments/$id/index.md" && grep -qx 'Is it done?' "$BC/comments/$id/index.md" \
  || { echo "post-comment, a piped body with an attach: link and a question: want the link rewritten and the warning (rc $rc)"; cat "$T/pipe-err" "$BC/comments/$id/index.md"; exit 1; }
S0=$(sum "$PP"); rc=0; TMPDIR="$PPT" "$SK/work/scripts/post-comment.sh" "$PP" "$PPC" --body <(printf -- '---\nkind: comment\n---\nx\n') --ahead 5 --model smoke >/dev/null 2>"$T/pipe-err" || rc=$?
[ "$rc" = 1 ] && grep -q 'bare body: no frontmatter' "$T/pipe-err" && [ "$S0" = "$(sum "$PP")" ] || { echo "post-comment, piped body with frontmatter: want exit 1, nothing written (rc $rc)"; cat "$T/pipe-err"; exit 1; }
rc=0; TMPDIR="$PPT" "$SK/work/scripts/post-comment.sh" "$PP" "$PPC" --body "$T/pipe-dir" --ahead 5 --model smoke >"$T/pipe-out" 2>"$T/pipe-err" || rc=$?
[ "$rc" = 1 ] && [ ! -s "$T/pipe-out" ] && [ "$(cat "$T/pipe-err")" = "post-comment.sh: cannot read --body $T/pipe-dir" ] && [ "$S0" = "$(sum "$PP")" ] \
  || { echo "post-comment, a directory as --body: want exit 1, the one unreadable line, nothing written (rc $rc)"; cat "$T/pipe-err"; exit 1; }
[ -z "$(ls -A "$PPT")" ] || { echo "post-comment or post-ask left a stage folder:"; ls -A "$PPT"; exit 1; }
ok "post-comment.sh: --body from a pipe and from /dev/stdin, under and over 64 KB, lands byte for byte; through a pipe attach: links and warnings work and frontmatter is refused; a directory exits 1 with the unreadable line; no stage folder left"
printf '\xef\xbb\xbfWhich lane do we build?\n' > "$T/bombody.md"; rc=0
"$SK/work/scripts/post-ask.sh" "$PK" "$PCARD" --body "$T/bombody.md" --model smoke --for anyone >"$T/out.txt" 2>&1 || rc=$?
[ "$rc" = 1 ] && grep -q 'byte-order mark' "$T/out.txt" || { echo "post-ask at the gate: a body opening with a byte-order mark must be refused (rc $rc)"; cat "$T/out.txt"; exit 1; }
printf '@Observable models: the store keeps one.\n\nWhich store do we use?\n' > "$T/atprose.md"
"$SK/work/scripts/post-ask.sh" "$PK" "$PCARD" --body "$T/atprose.md" --model smoke --for anyone >/dev/null 2>"$T/err.txt" || { echo "post-ask at the gate refused @Observable prose"; cat "$T/err.txt"; exit 1; }
ok "post-ask.sh at the gate refuses a body opening with a byte-order mark, and posts one opening with @Observable prose (a word then a colon)"
# the opening-handle rule at the gate: @anyone, a --for handle or the board's own handle is always refused, emphasis or punctuation after it too
SG0=$(sum "$PK")
for spec in 'ann|@ann Question: which store?' 'anyone|@anyone Decision: keep or move?' 'anyone|@anyone Q: which one?' 'kim|@kim Ship: yes?' 'anyone|@kim Ship: yes?' \
            'ann|@ann. Which store?' 'ann|**@ann** Which store?' 'anyone|@anyone Options:\n- A: x\n- B: y'; do
  printf '%b\n' "${spec#*|}" > "$T/hb.md"; rc=0; "$SK/work/scripts/post-ask.sh" "$PK" "$PCARD" --body "$T/hb.md" --model smoke --for "${spec%%|*}" >"$T/out.txt" 2>&1 || rc=$?
  [ "$rc" = 1 ] && grep -q '^body-shape: the body opens with a handle' "$T/out.txt" || { echo "post-ask at the gate, --for ${spec%%|*}, [${spec#*|}]: want the opening-handle refusal (rc $rc)"; cat "$T/out.txt"; exit 1; }
done
[ "$SG0" = "$(sum "$PK")" ] || { echo "a refused opening-handle post-ask wrote something"; exit 1; }
printf '@ann. Which store?\n' > "$T/hb.md"; python3 -I -B "$SK/work/scripts/ask-key.py" emit --for ann > "$T/hb.yml"; rc=0
"$PC" "$PK" "$PCARD" --body "$T/hb.md" --ask "$T/hb.yml" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] && [ "$SG0" = "$(sum "$PK")" ] || { echo "post-comment --ask must refuse what post-ask refuses (rc $rc)"; exit 1; }
printf '@2x assets: ship both.\n\nWhich store do we use?\n' > "$T/atprose2.md"
"$SK/work/scripts/post-ask.sh" "$PK" "$PCARD" --body "$T/atprose2.md" --model smoke --for anyone >/dev/null 2>"$T/err.txt" || { echo "post-ask at the gate refused @2x prose"; cat "$T/err.txt"; exit 1; }
ok "post-ask.sh at the gate refuses a body opening with @anyone, a --for handle or the board's handle, with a colon word after it, a period or ** emphasis, or Options: on line 1, the board unchanged (post-comment.sh --ask alike); @Observable and @2x prose post"
# the floor is a refusal (lib.sh guide_floor): post-comment.sh --ask on a board below it, or with no guide, writes nothing
gbd() { rm -rf "$1"; "$SK/lanework/scripts/found-board.sh" "$1" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --model smoke >/dev/null; mkguide "$1" 130
  mkguide "$1" 130; printf 'Idea body\n' > "$T/gb-card.md"; "$SK/work/scripts/file-card.sh" "$1" Ideas "Gate card" --body "$T/gb-card.md" --model smoke 2>/dev/null | xargs -n1 basename; }
printf 'Which store do we use?\n' > "$T/gate-q.md"; python3 -I -B "$SK/work/scripts/ask-key.py" emit --for anyone --option "A: Keep" --option "B: Move" --recap > "$T/gate-k.yml"
for g in 129 130 none; do GB="$T/GateAsk$g.lanework"; GU=$(gbd "$GB"); if [ "$g" = none ]; then rm "$GB/CLAUDE.md"; else mkguide "$GB" "$g"; fi; G0=$(sum "$GB"); rc=0
  "$PC" "$GB" "$GU" --body "$T/gate-q.md" --ask "$T/gate-k.yml" --model smoke >"$T/gate-out.txt" 2>"$T/gate-err.txt" || rc=$?
  if [ "$g" != 130 ]; then
    if [ "$g" = none ]; then want='guide is missing'; else want='guide line is 129'; fi
    [ "$rc" = 1 ] && [ -z "$(cat "$T/gate-out.txt")" ] && [ "$G0" = "$(sum "$GB")" ] && [ "$(grep -c . "$T/gate-err.txt")" = 1 ] && grep -q "$want" "$T/gate-err.txt" && grep -q "$(sed -n 's/^GUIDE_FLOOR=\([0-9][0-9]*\)$/\1/p' "$SK/lanework/scripts/lib.sh")" "$T/gate-err.txt" \
      || { echo "post-comment --ask on a $g board: want exit 1, one line naming '$want' and the floor, nothing written (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; exit 1; }
  else
    [ "$rc" = 0 ] && grep -qx 'ask:' "$GB"/*/"$GU"/comments/"$(cat "$T/gate-out.txt")"/index.md || { echo "post-comment --ask on a $g board: want the key written (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; exit 1; }
  fi
done
ok "post-comment.sh --ask refuses below GUIDE_FLOOR (v129, and no guide: exit 1, nothing written, one line naming it and the floor) and writes the key at the floor"
gl() { local rc=0; "$SK/work/scripts/post-ask.sh" "$@" --body "$T/gate-q.md" --model smoke --option "A: x" --option "B: y" >"$T/gate-out.txt" 2>"$T/gate-err.txt" || rc=$?; echo "$rc"; }
for g in 130 131; do GB="$T/GateList$g.lanework"; GU=$(gbd "$GB"); mkguide "$GB" "$g"
  rc=$(gl "$GB" "$GU" --for kim --for bob)
  [ "$rc" = 0 ] && grep -q '^waiting: {for: \[kim, bob\], ' "$GB"/*/"$GU"/index.md || { echo "post-ask --for kim --for bob on a v$g board: want the list written (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; exit 1; }
done
ok "post-ask.sh with two --for handles writes the list at v130 and v131"
# a guide file with no readable number, or one below the floor, is refused by the floor in one line naming it, never an empty number
noempty() { ! grep -qE "(line|board's) is ([^0-9]|\$)" "$1"; }
GN="$T/GateNoNumber.lanework"; GU=$(gbd "$GN"); printf 'no version here\n\n**This board'"'"'s human answers to `@kim` right now**\n' > "$GN/CLAUDE.md"; G0=$(sum "$GN"); rc=0
"$PC" "$GN" "$GU" --body "$T/gate-q.md" --ask "$T/gate-k.yml" --model smoke >"$T/gate-out.txt" 2>"$T/gate-err.txt" || rc=$?
[ "$rc" = 1 ] && [ ! -s "$T/gate-out.txt" ] && [ "$G0" = "$(sum "$GN")" ] && [ "$(grep -c . "$T/gate-err.txt")" = 1 ] && grep -q 'guide has no readable version number' "$T/gate-err.txt" && noempty "$T/gate-err.txt" \
  || { echo "post-comment --ask on a numberless guide: want exit 1, nothing written, one line saying the guide has no readable version number (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; exit 1; }
for f in "kim --for lee" kim; do rc=$(gl "$GN" "$GU" --for $f)
  [ "$rc" = 1 ] && [ "$G0" = "$(sum "$GN")" ] && [ "$(grep -c . "$T/gate-err.txt")" = 1 ] && grep -q 'guide has no readable version number' "$T/gate-err.txt" && noempty "$T/gate-err.txt" \
    || { echo "post-ask --for $f on a numberless guide: want exit 1, nothing written, no readable version number named (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; exit 1; }; done
GO="$T/GateOlder100.lanework"; GU=$(gbd "$GO"); mkguide "$GO" 100; G0=$(sum "$GO"); rc=$(gl "$GO" "$GU" --for kim --for lee)
[ "$rc" = 1 ] && [ "$G0" = "$(sum "$GO")" ] && grep -q 'guide line is 100' "$T/gate-err.txt" \
  || { echo "post-ask --for kim --for lee on a v100 board: want exit 1, nothing written, guide line 100 named (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; exit 1; }
ok "a numberless guide is refused at the floor: post-comment.sh --ask and post-ask.sh (one --for or two) in one line naming no readable version number; at v100 the line names guide line 100; no refusal prints an empty number"
# a repeated --for handle (compared ignoring case, first spelling kept) counts once: for the list gate, the `anyone` rule and the written list
for g in 130 131; do for pair in "kim kim" "kim Kim"; do set -- $pair
  GR="$T/GateRepeat$g.lanework"; GU=$(gbd "$GR"); mkguide "$GR" "$g"; rc=$(gl "$GR" "$GU" --for "$1" --for "$2"); GA=$(ls "$GR"/*/"$GU"/comments/"$(cat "$T/gate-out.txt")"/index.md 2>/dev/null || true)
  [ "$rc" = 0 ] && [ -n "$GA" ] && grep -q '^waiting: {for: kim, ' "$GR"/*/"$GU"/index.md && ! grep -q 'for: \[' "$GR"/*/"$GU"/index.md \
    && grep -qx '  for: kim' "$GA" && ! grep -q 'kim, ' "$GA" \
    || { echo "post-ask --for $1 --for $2 on a v$g board: want one handle written, not a list (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; [ -z "$GA" ] || cat "$GA"; exit 1; }
done; done
GR="$T/GateRepeatAny.lanework"; GU=$(gbd "$GR"); mkguide "$GR" 130; rc=$(gl "$GR" "$GU" --for anyone --for anyone)
[ "$rc" = 0 ] && grep -q '^waiting: {for: anyone, ' "$GR"/*/"$GU"/index.md \
  || { echo "post-ask --for anyone --for anyone: want one anyone written (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; exit 1; }
GR="$T/GateRepeatTwo.lanework"; GU=$(gbd "$GR"); mkguide "$GR" 130; rc=$(gl "$GR" "$GU" --for kim --for lee --for Kim)
[ "$rc" = 0 ] && grep -q '^waiting: {for: \[kim, lee\], ' "$GR"/*/"$GU"/index.md \
  || { echo "post-ask --for kim --for lee --for Kim on a v130 board: want [kim, lee] (rc $rc)"; cat "$T/gate-out.txt" "$T/gate-err.txt"; exit 1; }
ok "post-ask.sh counts a repeated --for handle once: kim kim and kim Kim post at v130 and v131 as one handle (waiting and ask key not a list), anyone anyone posts one anyone, kim lee Kim writes [kim, lee]"
# post-ask.sh refuses a card it cannot restamp before anything lands: a CR anywhere in it (lib.sh cr_free), a first line that is not ---,
# a closing fence (the first later line starting ---) missing or not exactly ---. Each: exit 1, no comment folder, the board byte-identical, the message on stderr.
FB=""   # every failing shape is named before the exit
fence_case() { # fence_case <label> <guide> <message on stderr> <perl program over the whole card text>
  local b="$T/Fence.lanework" u c s0 rc=0 n
  u=$(gbd "$b"); mkguide "$b" "$2"; c=$(ls "$b"/*/"$u"/index.md); perl -0pi -e "$4" "$c"; s0=$(sum "$b"); cp "$c" "$T/fence-card.md"
  rc=$(gl "$b" "$u" --for anyone)
  n=$({ ls "$(dirname "$c")/comments" 2>/dev/null || true; } | wc -l | tr -d ' ')
  [ "$rc" = 1 ] && [ "$n" = 0 ] && cmp -s "$c" "$T/fence-card.md" && [ "$s0" = "$(sum "$b")" ] && grep -qF -- "$3" "$T/gate-err.txt" && return 0
  echo "post-ask, $1: want exit 1 '$3', nothing written; got rc $rc, $n comment(s), card $(cmp -s "$c" "$T/fence-card.md" && echo unchanged || echo written), waiting lines $(grep -c '^waiting:' "$c" || true), stderr: $(cat "$T/gate-err.txt")"; FB=1
}
CRM='holds a carriage return'; NFM='has no frontmatter; nothing written'; CFM='closing frontmatter fence is missing or not exactly ---; nothing written'
CLOSE='s/\A(---\n.*?\n)---\n/$1--- \n/s'; NOMOD='s/^modified:.*\n//m; '
fence_case "a CRLF card" 130 "$CRM" 's/\n/\r\n/g'
fence_case "LF frontmatter, a CR in the body" 130 "$CRM" '$_ .= "A line.\r\n"'
fence_case "a blank first line" 130 "$NFM" 's/\A/\n/'
fence_case "no frontmatter" 130 "$NFM" '$_ = "Just a body.\n"'
fence_case "a first line --- with a trailing blank" 130 "$NFM" 's/\A---\n/--- \n/'
fence_case "a closing --- with a trailing blank, no modified key" 130 "$CFM" "$NOMOD$CLOSE"
fence_case "a closing --- with a trailing blank, with modified" 130 "$CFM" "$CLOSE"
fence_case "a closing --- with a trailing blank, body lines waiting: and modified:" 130 "$CFM" "$NOMOD$CLOSE"'; $_ .= "waiting: on the vendor\n  an indented line\nmodified: last week\n\n---\n"'
fence_case "no closing fence, with modified" 130 "$CFM" 's/\A(---\n.*?\n)---\n/$1/s'
fence_case "no closing fence, no modified key" 130 "$CFM" "$NOMOD"'s/\A(---\n.*?\n)---\n/$1/s'
# bytes after the closing --- that are no space or tab, a later --- line in the body: the check must stop at the fence, not read on to that one
FF='s/\A(---\n.*?\n)---\n/$1---\f\n/s; $_ .= "\n---\ntail\n"'; NBSP='s/\A(---\n.*?\n)---\n/$1---\xc2\xa0\n/s; $_ .= "\n---\ntail\n"'
fence_case "a form feed after the closing ---, a later --- line, with modified" 130 "$CFM" "$FF"
fence_case "a form feed after the closing ---, a later --- line, no modified key" 130 "$CFM" "$NOMOD$FF"
fence_case "a no-break space after the closing ---, a later --- line, with modified" 130 "$CFM" "$NBSP"
fence_case "a no-break space after the closing ---, a later --- line, no modified key" 130 "$CFM" "$NOMOD$NBSP"
[ -z "$FB" ] || exit 1
ok "post-ask.sh refuses a card with a carriage return anywhere, a first line that is not ---, and a closing fence that is missing or has anything after the --- (space, form feed, no-break space): exit 1, no comment, the board byte-identical, each cause named"
FL="$T/FenceLF.lanework"; FU=$(gbd "$FL"); mkguide "$FL" 130; FC=$(ls "$FL"/*/"$FU"/index.md); printf '\nwaiting: a body line\n\n---\nmodified: another\n' >> "$FC"; cp "$FC" "$T/fence-card.md"
rc=$(gl "$FL" "$FU" --for anyone); FQ=$(cat "$T/gate-out.txt")
[ "$rc" = 0 ] && grep -q "^waiting: {for: anyone, since: [^,]*, comment: $FQ}\$" "$FC" && [ -f "$(dirname "$FC")/comments/$FQ/index.md" ] \
  && [ "$(grep -v "comment: $FQ}\$" "$FC" | sed -e '1,/^---$/!b' -e '/^modified:/d')" = "$(sed -e '1,/^---$/!b' -e '/^modified:/d' "$T/fence-card.md")" ] \
  || { echo "post-ask on an LF card: want the question posted, waiting set, nothing else but modified changed (rc $rc)"; cat "$T/gate-err.txt"; diff "$T/fence-card.md" "$FC" || true; exit 1; }
ok "post-ask.sh on an LF card with exact fences posts and sets waiting, only waiting and modified changing (body lines waiting:, --- and modified: kept)"
# the reserved handle is written `anyone` whatever case --for was typed in (the key's for, waiting.for, the old form's @ handle); people's handles keep the spelling typed.
# Every failing case is named before the exit.
AB=""
for sp in Anyone ANYONE; do
  AR="$T/AnyoneKey$sp.lanework"; AU=$(gbd "$AR"); mkguide "$AR" 130; rc=$(gl "$AR" "$AU" --for "$sp"); AA=$(ls "$AR"/*/"$AU"/comments/"$(cat "$T/gate-out.txt")"/index.md 2>/dev/null || true)
  [ "$rc" = 0 ] && [ -n "$AA" ] && grep -qx '  for: anyone' "$AA" && grep -q '^waiting: {for: anyone, ' "$AR"/*/"$AU"/index.md && ! grep -q 'Anyone\|ANYONE' "$AA" "$AR"/*/"$AU"/index.md \
    || { echo "post-ask --for $sp on a v130 board: want 'for: anyone' in the key and waiting, no $sp in either file (rc $rc)"; cat "$T/gate-err.txt"; [ -z "$AA" ] || cat "$AA"; grep '^waiting:' "$AR"/*/"$AU"/index.md || true; AB=1; }
done
AR="$T/AnyoneRepeat.lanework"; AU=$(gbd "$AR"); mkguide "$AR" 130; rc=$(gl "$AR" "$AU" --for Anyone --for anyone); AA=$(ls "$AR"/*/"$AU"/comments/"$(cat "$T/gate-out.txt")"/index.md 2>/dev/null || true)
[ "$rc" = 0 ] && [ -n "$AA" ] && grep -qx '  for: anyone' "$AA" && grep -q '^waiting: {for: anyone, ' "$AR"/*/"$AU"/index.md && ! grep -q 'Anyone' "$AA" "$AR"/*/"$AU"/index.md \
  || { echo "post-ask --for Anyone --for anyone on a v130 board: want one handle, anyone, exit 0 (rc $rc)"; cat "$T/gate-err.txt"; [ -z "$AA" ] || cat "$AA"; grep '^waiting:' "$AR"/*/"$AU"/index.md || true; AB=1; }
# pins, green before and after: anyone beside a person is still refused with nothing written; a person's handle keeps its spelling
AR="$T/AnyoneKim.lanework"; AU=$(gbd "$AR"); mkguide "$AR" 130; A0=$(sum "$AR"); rc=$(gl "$AR" "$AU" --for Anyone --for kim)
[ "$rc" = 2 ] && [ "$A0" = "$(sum "$AR")" ] || { echo "post-ask --for Anyone --for kim: want exit 2, board byte-identical (rc $rc)"; cat "$T/gate-err.txt"; AB=1; }
AR="$T/AnyoneKimCase.lanework"; AU=$(gbd "$AR"); mkguide "$AR" 130; rc=$(gl "$AR" "$AU" --for Kim); AA=$(ls "$AR"/*/"$AU"/comments/"$(cat "$T/gate-out.txt")"/index.md 2>/dev/null || true)
[ "$rc" = 0 ] && [ -n "$AA" ] && grep -qx '  for: Kim' "$AA" && grep -q '^waiting: {for: Kim, ' "$AR"/*/"$AU"/index.md || { echo "post-ask --for Kim: want Kim written as typed (rc $rc)"; cat "$T/gate-err.txt"; AB=1; }
[ -z "$AB" ] || exit 1
ok "post-ask.sh writes the reserved handle as anyone in any typed case: --for Anyone and --for ANYONE at v130 give key for: anyone and waiting for: anyone with the typed spelling in neither file, Anyone beside anyone posts one anyone"
ok "post-ask.sh still refuses anyone beside a person's handle (--for Anyone --for kim: exit 2, board byte-identical) and keeps a person's spelling (--for Kim written Kim)"
# post-ask.sh and a card that is not valid UTF-8 (lib.sh utf8_free), anywhere in it: refused before anything lands, with the session id set
# (lease check) and unset (restamp) alike, under a UTF-8 locale (a C locale does not reproduce the awk crash). The validator names
# not-utf8 on each such card. Every failing shape is named before the exit
U8B=""; U8T="$T/u8-tmp"; mkdir -p "$U8T"
U8M='is not valid UTF-8, which the app and the validator refuse: save it as UTF-8, then run again; nothing written'
u8_post() { # u8_post <locale> <set|unset> <board> <card-uuid>: rc on stdout
  local rc=0 e=(env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID LC_ALL="$1" TMPDIR="$U8T")
  [ "$2" = unset ] || e+=(CLAUDE_CODE_SESSION_ID=S-utf8 CLAUDE_PID=999999)
  "${e[@]}" "$SK/work/scripts/post-ask.sh" "$3" "$4" --body "$T/gate-q.md" --for anyone --model smoke >"$T/u8-out.txt" 2>"$T/u8-err.txt" || rc=$?
  echo "$rc"
}
u8_case() { # u8_case <label> <locale> <perl program over the whole card bytes>
  local b="$T/Utf8.lanework" s u c s0 rc n v
  for s in set unset; do
    u=$(gbd "$b"); mkguide "$b" 130; c=$(ls "$b"/*/"$u"/index.md); perl -0pi -e "$3" "$c"; cp "$c" "$T/u8-card.md"; s0=$(sum "$b")
    v=$(python3 "$VAL/bin/lanework-validate.py" --schema "$VAL" "$b" 2>&1 || true)
    grep -F -- "$u" <<<"$v" | grep -F not-utf8 >/dev/null || { echo "post-ask, $1: the validator does not report not-utf8 on the card:"; echo "$v"; U8B=1; }
    rc=$(u8_post "$2" "$s" "$b" "$u")
    n=$({ ls "$(dirname "$c")/comments" 2>/dev/null || true; } | wc -l | tr -d ' ')
    [ "$rc" = 1 ] && [ "$n" = 0 ] && [ ! -s "$T/u8-out.txt" ] && cmp -s "$c" "$T/u8-card.md" && [ "$s0" = "$(sum "$b")" ] \
      && LC_ALL=C grep -qF -- "post-ask.sh: $c $U8M" "$T/u8-err.txt" && ! LC_ALL=C grep -q 'awk:' "$T/u8-err.txt" && continue
    echo "post-ask, $1 ($2, session $s): want exit 1 with the UTF-8 message, nothing written; got rc $rc, $n comment(s), card $(cmp -s "$c" "$T/u8-card.md" && echo unchanged || echo written), stderr: $(cat "$T/u8-err.txt")"; U8B=1
  done
}
U8K='s/^(kind: card)$/$1\nx: '
u8_case "a Latin-1 byte in a quoted title" en_US.UTF-8 's/^title: .*$/title: "Caf\xe9"/m'
u8_case "0xFF in a second key" en_US.UTF-8 "$U8K"'\xff/m'
u8_case "a cut-off two-byte sequence" en_US.UTF-8 "$U8K"'\xc3/m'
u8_case "an encoded surrogate" en_US.UTF-8 "$U8K"'\xed\xa0\x80/m'
u8_case "an overlong pair" en_US.UTF-8 "$U8K"'\xc0\xaf/m'
u8_case "a code point above U+10FFFF" en_US.UTF-8 "$U8K"'\xf4\x90\x80\x80/m'
u8_case "a bad byte in the body only" en_US.UTF-8 '$_ .= "A line \xff.\n"'
u8_case "0xFF in a second key, C locale" C "$U8K"'\xff/m'
[ -z "$U8B" ] || exit 1
ok "post-ask.sh refuses a card that is not valid UTF-8 (six frontmatter shapes and the body only, session set and unset; one under LC_ALL=C): exit 1, no comment, the board byte-identical, the file and the fix named, no awk line; the validator reports not-utf8 on each"
for s in set unset; do
  GB="$T/Utf8Ok.lanework"; GU=$(gbd "$GB"); mkguide "$GB" 130; c=$(ls "$GB"/*/"$GU"/index.md)
  perl -0pi -e 's/^title: .*$/title: "Caf\xc3\xa9 \xe6\x97\xa5\xe6\x9c\xac\xe8\xaa\x9e"/m' "$c"; rc=$(u8_post en_US.UTF-8 "$s" "$GB" "$GU"); co=$(cat "$T/u8-out.txt")
  [ "$rc" = 0 ] && [ -f "$(dirname "$c")/comments/$co/index.md" ] && grep -q "^waiting: {for: anyone, since: [^,]*, comment: $co}\$" "$c" && validate "$GB" >/dev/null \
    || { echo "post-ask on a valid accented and CJK title (session $s): want it posted, marked and valid (rc $rc)"; cat "$T/u8-err.txt"; exit 1; }
done
ok "post-ask.sh posts and marks a card with a valid accented and CJK title (session set and unset); the board validates"
# a restamp that fails after the post: an awk first on PATH that fails only for the restamp (the one run with LW_W set)
mkdir -p "$T/u8-bin"; printf '#!/bin/sh\n[ -z "${LW_W+x}" ] || exit 2\nexec %s "$@"\n' "$(command -v awk)" > "$T/u8-bin/awk"; chmod +x "$T/u8-bin/awk"
GB="$T/Utf8Late.lanework"; GU=$(gbd "$GB"); mkguide "$GB" 130; c=$(ls "$GB"/*/"$GU"/index.md); cp "$c" "$T/u8-card.md"
rc=0; PATH="$T/u8-bin:$PATH" "$SK/work/scripts/post-ask.sh" "$GB" "$GU" --body "$T/gate-q.md" --for anyone --model smoke >"$T/u8-out.txt" 2>"$T/u8-err.txt" || rc=$?
n=$({ ls "$(dirname "$c")/comments" 2>/dev/null || true; } | wc -l | tr -d ' ')
[ "$rc" = 1 ] && [ "$n" = 1 ] && cmp -s "$c" "$T/u8-card.md" && [ ! -s "$T/u8-out.txt" ] \
  && grep -qx "post-ask.sh: ask $(ls "$(dirname "$c")/comments") landed, but the card could not be restamped; set waiting by hand" "$T/u8-err.txt" \
  || { echo "post-ask with a failing restamp: want exit 1, the set-by-hand message, one comment, the card unchanged (rc $rc, $n comment(s))"; cat "$T/u8-err.txt"; exit 1; }
ok "post-ask.sh whose restamp fails after the post exits 1 with the set-by-hand message: one comment, the card unchanged"

# post-comment: the stamp stays near the clock, the card is found by its index.md, the same-second check is a check
S6=$(sum "$PB")
for a in 31 3600 -5 abc ""; do rc=0; "$PC" "$PB" "$PCARD" --body "$T/pc.md" --model smoke --ahead "$a" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "--ahead '$a': want exit 2, got $rc"; exit 1; }; done
[ "$S6" = "$(sum "$PB")" ] || { echo "a refused --ahead wrote something"; exit 1; }
GH="$PB/00000000-0000-4000-8000-000000000000"; mkdir -p "$GH/$PCARD"
U3=$("$PC" "$PB" "$PCARD" --body "$T/pc.md" --model smoke --ahead 13)
[ -f "$LANE/$PCARD/comments/$U3/index.md" ] && [ ! -e "$GH/$PCARD/comments" ] || { echo "the comment did not land in the real card, or went into the ghost folder"; exit 1; }
DUP="$PB/00000000-0000-4000-8000-000000000001"; mkdir -p "$DUP"; cp -R "$LANE/$PCARD" "$DUP/$PCARD"; S7=$(sum "$PB")
rc=0; "$PC" "$PB" "$PCARD" --body "$T/pc.md" --model smoke --ahead 14 >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] && [ "$S7" = "$(sum "$PB")" ] || { echo "two cards with one uuid: want exit 2 and nothing written, got $rc"; exit 1; }
rm -rf "$DUP" "$GH"
ok "post-comment.sh caps --ahead at 30 s (exit 2 above it, negative or not a number), finds the card by its index.md past an index-less folder, and refuses two cards with one uuid"
refuse_same_second flow 21; refuse_same_second block 22
ok "post-comment.sh's same-second check reads a created line with one space and no by, and in block form"
# post-comment.sh and a card that starts with a UTF-8 byte-order mark: a comment lands under it as ever (a new file); --release, which would
# write the card, is refused by name before the comment lands (C and UTF-8)
BPC="$T/bom-post.lanework"; bom_pipeline "$BPC"; BPID=$(basename "$BC"); bomify "$BC/index.md"; printf 'A note.\n' > "$T/bom-note.md"
for L in $BOM_LOCALES; do
  s0=$(sum "$BPC"); rc=0
  LC_ALL=$L "$SK/work/scripts/post-comment.sh" "$BPC" "$BPID" --body "$T/bom-note.md" --release --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "post-comment.sh --release on a marked card ($L)" "$rc" "$T/bom-err" "$BPID" "$BPC" "$s0"
  co=$(LC_ALL=$L "$SK/work/scripts/post-comment.sh" "$BPC" "$BPID" --body "$T/bom-note.md" --ahead $([ "$L" = C ] && echo 0 || echo 2) --model smoke 2>/dev/null) && [ -f "$BC/comments/$co/index.md" ] \
    || { echo "post-comment.sh under a marked card ($L): want the comment to land"; exit 1; }
done
ok "post-comment.sh lands a comment under a card that starts with a byte-order mark, and refuses --release (a write to the card) by name first, nothing written (C and UTF-8)"
# post-comment.sh --attach: each file lands as <comment>/attachments/<uuid>/blob[.<ext>] with its index.md, in the comment's own mv;
# an attach:<basename> link in the body is rewritten to the relative path; a link in code is left alone
AB="$T/Attach.lanework"; AC=$(gbd "$AB"); AD="$T/attach-src"; rm -rf "$AD"; mkdir -p "$AD/a" "$AD/b"
printf 'line 1\nline 2\n' > "$AD/review-r1.md"; printf 'raw output\n' > "$AD/LOG"
printf 'Done: see [the full walk](attach:review-r1.md).\n\nIn code it stays: `[x](attach:review-r1.md)`.\n' > "$T/att-body.md"
AO=$("$PC" "$AB" "$AC" --body "$T/att-body.md" --model smoke --attach "$AD/review-r1.md" --attach "$AD/LOG") || { echo "post-comment --attach failed"; exit 1; }
[[ "$AO" =~ ^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$ ]] || { echo "post-comment --attach: stdout must be the comment uuid alone, got: $AO"; exit 1; }
ACD=$(dirname "$(ls "$AB"/*/"$AC"/comments/"$AO"/index.md)"); ACF="$ACD/index.md"
[ "$(ls "$ACD/attachments" | wc -l | tr -d ' ')" = 2 ] || { echo "post-comment --attach: want two attachment folders"; ls -R "$ACD"; exit 1; }
AST=$(grep '^created:' "$ACF"); AMS=$(grep '^modified:' "$ACF"); AMD=""; ANX=""
for d in "$ACD"/attachments/*; do
  [[ "$(basename "$d")" =~ ^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$ ]] || { echo "attachment folder is not a lowercase uuid: $d"; exit 1; }
  if [ -f "$d/blob.md" ]; then AMD=$d; else ANX=$d; fi
  [ "$(grep '^created:' "$d/index.md")" = "$AST" ] && [ "$(grep '^modified:' "$d/index.md")" = "$AMS" ] || { echo "attachment stamps differ from the comment's"; cat "$d/index.md"; exit 1; }
done
[ -n "$AMD" ] && [ -n "$ANX" ] && cmp -s "$AMD/blob.md" "$AD/review-r1.md" && cmp -s "$ANX/blob" "$AD/LOG" && [ "$(ls "$AMD" | tr '\n' ' ')" = "blob.md index.md " ] && [ "$(ls "$ANX" | tr '\n' ' ')" = "blob index.md " ] \
  || { echo "post-comment --attach: want blob.md and blob (no extension), byte-identical, each beside an index.md"; ls -R "$ACD"; exit 1; }
[ "$(sed -n '1,/^title:/p' "$AMD/index.md")" = "$(printf -- '---\nschema: 1\nkind: attachment\ntitle: "review-r1"')" ] && grep -qx 'extension: md' "$AMD/index.md" \
  && grep -qx 'title: "LOG"' "$ANX/index.md" && ! grep -q '^extension:' "$ANX/index.md" && [ "$(grep -c . "$AMD/index.md")" = 8 ] && [ "$(grep -c . "$ANX/index.md")" = 7 ] \
  || { echo "post-comment --attach: bad attachment index.md"; cat "$AMD/index.md" "$ANX/index.md"; exit 1; }
validate "$AB" >/dev/null || { echo "post-comment --attach: board invalid"; exit 1; }
ok "post-comment.sh --attach copies each file into the comment's attachments/<uuid>/ as blob.<ext> (or blob with no extension) beside an index.md of schema, kind, title, extension and the comment's own stamps; stdout is the comment uuid alone; the board validates"
ALK="attachments/$(basename "$AMD")/blob.md"
grep -qxF "Done: see [the full walk]($ALK)." "$ACF" && [ -f "$ACD/$ALK" ] && grep -qxF 'In code it stays: `[x](attach:review-r1.md)`.' "$ACF" \
  || { echo "post-comment --attach: the attach: link must become $ALK and resolve from the comment's folder; a link in code stays"; cat "$ACF"; exit 1; }
ok "post-comment.sh rewrites a body link attach:<basename> to the relative attachments/<uuid>/blob.<ext> path, which resolves from the comment's folder; a link in a code span is left as written"
# refusals: exit 2, one line on stderr, the board byte-identical
printf 'x\n' > "$AD/a/dup.txt"; printf 'y\n' > "$AD/b/dup.txt"; : > "$AD/empty.txt"; printf 'z\n' > "$AD/locked.txt"; chmod 000 "$AD/locked.txt"
printf 'See [it](attach:gone.txt).\n' > "$T/att-miss.md"; printf 'Which one?\n' > "$T/att-q.md"
python3 -I -B "$SK/work/scripts/ask-key.py" emit --for anyone --option "A: Keep" --option "B: Move" > "$T/att-k.yml"
A0=$(sum "$AB")
for spec in "a link naming no --attach|$T/att-miss.md|$AD/review-r1.md" "two files with one basename|$T/att-body.md|$AD/a/dup.txt|$AD/b/dup.txt" \
            "a missing file|$T/att-body.md|$AD/review-r1.md|$AD/nope.txt" "an empty file|$T/att-body.md|$AD/review-r1.md|$AD/empty.txt" \
            "an unreadable file|$T/att-body.md|$AD/review-r1.md|$AD/locked.txt" "a directory|$T/att-body.md|$AD/review-r1.md|$AD/a" \
            "--ask|$T/att-q.md|$AD/review-r1.md|--ask|$T/att-k.yml"; do
  IFS='|' read -r what body rest <<<"$spec"; IFS='|' read -r -a extra <<<"$rest"; args=()
  i=0; while [ $i -lt ${#extra[@]} ]; do if [ "${extra[$i]}" = --ask ]; then args+=(--ask "${extra[$((i + 1))]}"); i=$((i + 2)); else args+=(--attach "${extra[$i]}"); i=$((i + 1)); fi; done
  rc=0; "$PC" "$AB" "$AC" --body "$body" --model smoke "${args[@]}" >"$T/att-out.txt" 2>"$T/att-err.txt" || rc=$?
  [ "$rc" = 2 ] && [ ! -s "$T/att-out.txt" ] && [ "$(grep -c . "$T/att-err.txt")" = 1 ] && grep -q 'nothing written' "$T/att-err.txt" && [ "$A0" = "$(sum "$AB")" ] \
    || { echo "post-comment --attach, $what: want exit 2, one line, nothing written (rc $rc)"; cat "$T/att-out.txt" "$T/att-err.txt"; exit 1; }
done
chmod 600 "$AD/locked.txt"
ok "post-comment.sh --attach refuses a body link naming no --attach file, two files with one basename, a missing, empty or unreadable file, a directory, and --attach with --ask: exit 2, one line, the board byte-identical"
# post-ask.sh over a card whose waiting key is spelled `waiting :` or "waiting": (flow or block): one waiting, canonical, naming the new ask
PSB="$T/PostSpell.lanework"; rm -rf "$PSB"; "$SK/discovery/scripts/found-discovery-board.sh" "$PSB" --model smoke >/dev/null; mkguide "$PSB" 130
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/ps-q.md"
printf 'Ship it today?\n\nWhy now: it is ready.\nIf no answer: blocked.\nContext: the comment above.\n' > "$T/ps-ask.md"
PSF=""
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block'; do
  read -r sps spf <<<"$v"; c=$(bfirst "$SK/discovery/scripts/file-question.sh" "$PSB" "Spelled $v" --round 1 --body "$T/ps-q.md" --model smoke); f=$(ls "$PSB"/*/"$c"/index.md)
  sp_key "$f" waiting "$sps" "$spf"; rk_keys "$f" waiting | grep -qv '^waiting:' || { echo "post-ask spellings: the fixture's waiting is not spelled ($v)"; cat "$f"; exit 1; }
  rc=0; au=$("$SK/work/scripts/post-ask.sh" "$PSB" "$c" --body "$T/ps-ask.md" --for anyone --option "A: Ship it." --option "B: Hold it." --model smoke 2>"$T/ps-err") || rc=$?
  { [ "$rc" = 0 ] && [ "$(rk_keys "$f" waiting | grep -c .)" = 1 ] && rk_keys "$f" waiting | grep -q "^waiting: {for: anyone, since: .*, comment: $au}\$" && fm_parses "$f"; } \
    || PSF="${PSF}$v: want exit 0 and one canonical waiting naming the new ask (rc $rc): $(rk_keys "$f" waiting | tr '\n' '|') $(cat "$T/ps-err")"$'\n'
done
validate "$PSB" >/dev/null || PSF="${PSF}the board does not validate"$'\n'
[ -z "$PSF" ] || { echo "post-ask.sh over spelled waiting keys:"; printf '%s' "$PSF"; exit 1; }
ok "post-ask.sh replaces a waiting key spelled with a space or quoted (flow or block): one canonical waiting naming the new ask, the board validates"
}

sec_watch() {
# watch: two boards, one watcher; a comment posted by renaming .draft/ is reported with its board
needs fixture_pipeline
needs fixture_discovery
if command -v fswatch >/dev/null; then
  C=$(ls -d "$D"/*/"$C1"); W="$T/watch.log"
  "$SK/watch/scripts/watch-boards.sh" "$T/snap" "$P" "$D" > "$W" 2>&1 & WP=$!
  sleep 2; mkdir -p "$C/comments/.draft"; printf -- '---\nkind: comment\n---\nx\n' > "$C/comments/.draft/index.md"; sleep 1.5
  mv "$C/comments/.draft" "$C/comments/dddd0000-0000-4000-8000-000000000004"; sleep 1.5
  pkill -P "$WP" 2>/dev/null || true; kill "$WP" 2>/dev/null || true; wait "$WP" 2>/dev/null || true
  grep -q "^CHANGED Sync: v2 Discovery.lanework/.*/comments/dddd0000-0000-4000-8000-000000000004/index.md$" "$W" && ! grep -q "\.draft" "$W" || { cat "$W"; exit 1; }
  ok "watch-boards: comment post on the 2nd board reported with its board, draft not reported"
  # two same-size writes to one file inside one whole second, 0.6 s apart: both reported (snapshot mtime has sub-second digits)
  # self-checking: an attempt whose writes land in different whole seconds proves nothing (retry, 3 attempts; skip only if none landed in one second);
  # same second with one CHANGED line may be a late snapshot folding both writes: retried once, failing on both tries,
  # or when no later attempt landed in one second to clear it
  TW="$T/Twice.lanework"; TWC="$TW/lane/cccc0000-0000-4000-8000-000000000001/index.md"; WT="$T/watch-twice.log"; mkdir -p "${TWC%/*}"
  printf -- '---\nkind: board\n---\n# Twice\n' > "$TW/index.md"; tw_pass=0; tw_fold=0
  for tw_try in 1 2 3; do
    printf -- '---\nkind: card\norder: 1024\n---\nx\n' > "$TWC"
    "$SK/watch/scripts/watch-boards.sh" "$T/snap-twice-$tw_try" "$TW" > "$WT" 2>&1 & WP=$!
    sleep 2; s0=$(date +%s); while [ "$(date +%s)" = "$s0" ]; do sleep 0.01; done
    printf -- '---\nkind: card\norder: 1111\n---\nx\n' > "$TWC"; tw_m1=$(stat -f %m "$TWC")
    sleep 0.6; printf -- '---\nkind: card\norder: 2222\n---\nx\n' > "$TWC"; tw_m2=$(stat -f %m "$TWC"); sleep 2
    pkill -P "$WP" 2>/dev/null || true; kill "$WP" 2>/dev/null || true; wait "$WP" 2>/dev/null || true
    [ "$tw_m1" = "$tw_m2" ] || continue
    tw_n=$(grep -c '^CHANGED Twice.lanework/lane/cccc0000-0000-4000-8000-000000000001/index.md$' "$WT" || true)
    if [ "$tw_n" = 2 ]; then tw_pass=1; break; fi
    tw_fold=$((tw_fold+1)); cp "$WT" "$WT.fold"; tw_fn=$tw_n
    [ "$tw_fold" -lt 2 ] || { echo "two same-second same-size writes not both reported (failed on both tries, $tw_n CHANGED lines on the last):"; cat "$WT"; exit 1; }
  done
  if [ "$tw_pass" = 1 ]; then ok "watch-boards: a second same-size write in the same second is reported (two CHANGED lines)"
  elif [ "$tw_fold" -gt 0 ]; then echo "a same-second attempt showed $tw_fn CHANGED lines, not 2, and no later attempt landed in one second to confirm or clear it:"; cat "$WT.fold"; exit 1
  else echo "skip - watch-boards two-write case: no attempt of 3 landed both writes in one whole second (proved nothing, not a pass)"; fi
  if "$SK/watch/scripts/watch-boards.sh" "$T/snap2" "$P" "$P/" 2>/dev/null; then exit 1; fi; ok "watch-boards refuses two boards with one folder name"
  [ ! -e "$T/snap.skills" ] || { echo "no --skills, yet a .skills state file appeared"; exit 1; }; ok "watch-boards: without --skills no .skills state file is written"

  # watch --skills: a rule-file edit emits SKILLS CHANGED once, live and across a restart; a non-rule file emits nothing
  # scratch skills copy + scratch board, outside the repo; polling a bounded wait, never a fixed sleep
  S2="$T/skills-copy"; PB="$T/Probe.lanework"; W2="$T/watch-skills.log"; mkdir -p "$PB"; cp -R "$SK" "$S2"; printf -- '---\nkind: board\n---\n# Probe\n' > "$PB/index.md"
  wait_for() { local i; for i in $(seq 1 100); do grep -q -- "$2" "$1" 2>/dev/null && return 0; sleep 0.1; done; return 1; }
  # probe [<board> [<log>]]: a new board file the watcher must report (default $PB, $W2); retried, because fswatch may still be starting
  pn=0; probe() { local b="${1:-$PB}" l="${2:-$W2}" t; for t in 1 2 3 4 5 6 7 8; do pn=$((pn+1)); printf 'x\n' > "$b/probe-$pn.md"; wait_for "$l" "^CHANGED ${b##*/}/probe-$pn.md$" && return 0; done; echo "watcher never reported a probe file:"; cat "$l"; exit 1; }
  stop_watch() { pkill -P "$WP" 2>/dev/null || true; kill "$WP" 2>/dev/null || true; wait "$WP" 2>/dev/null || true; }
  nchanged() { grep -c '^SKILLS CHANGED$' "$W2" || true; }
  : > "$W2"; "$SK/watch/scripts/watch-boards.sh" --skills "$S2" "$T/snap3" "$PB" > "$W2" 2>&1 & WP=$!
  wait_for "$T/snap3.skills" '.' || { echo "no skills fingerprint stored:"; cat "$W2"; exit 1; }
  probe   # fswatch is live
  [ "$(nchanged)" = 0 ] || { echo "SKILLS CHANGED with no edit"; cat "$W2"; exit 1; }
  printf '\nan edit\n' >> "$S2/work/references/writing.md"
  wait_for "$W2" '^SKILLS CHANGED$' || { echo "live rule-file edit not reported:"; cat "$W2"; exit 1; }
  probe; probe; [ "$(nchanged)" = 1 ] || { echo "SKILLS CHANGED not exactly once after a live edit:"; cat "$W2"; exit 1; }
  ok "watch-boards --skills: a live rule-file edit emits SKILLS CHANGED once"
  printf '\nan edit\n' >> "$S2/work/templates/ask.md"; printf '\nan edit\n' >> "$S2/lanework/references/writes.md"; printf '\nan edit\n' >> "$S2/lanework/SKILL.md"
  probe; probe; [ "$(nchanged)" = 1 ] || { echo "a non-rule file edit emitted SKILLS CHANGED:"; cat "$W2"; exit 1; }
  ok "watch-boards --skills: an edit to a template or a non-rule reference emits nothing"
  stop_watch
  printf '\nan edit\n' >> "$S2/lanework/references/authority.md"
  : > "$W2"; "$SK/watch/scripts/watch-boards.sh" --skills "$S2" "$T/snap3" "$PB" > "$W2" 2>&1 & WP=$!
  wait_for "$W2" '^SKILLS CHANGED$' || { echo "restart after a rule-file edit did not report it:"; cat "$W2"; exit 1; }
  probe; [ "$(nchanged)" = 1 ] || { echo "SKILLS CHANGED not exactly once at start:"; cat "$W2"; exit 1; }
  stop_watch
  : > "$W2"; "$SK/watch/scripts/watch-boards.sh" --skills "$S2" "$T/snap3" "$PB" > "$W2" 2>&1 & WP=$!
  wait_for "$T/snap3.skills" '.'; probe; stop_watch
  [ "$(nchanged)" = 0 ] || { echo "a restart with no edit reported SKILLS CHANGED:"; cat "$W2"; exit 1; }
  ok "watch-boards --skills: a restart after a rule-file edit emits it at start, and a second restart emits nothing"

  # per-skill symlink install: a root of symlinks into a real copy; edits land through the real path
  S3="$T/skills-real"; SL="$T/skills-links"; cp -R "$SK" "$S3"; mkdir -p "$SL"; for n in watch work lanework; do ln -s "$S3/$n" "$SL/$n"; done
  : > "$W2"; "$SK/watch/scripts/watch-boards.sh" --skills "$SL" "$T/snap4" "$PB" > "$W2" 2>&1 & WP=$!
  wait_for "$T/snap4.skills" '.' || { echo "no skills fingerprint stored (symlinked root):"; cat "$W2"; exit 1; }
  probe; printf '\nan edit\n' >> "$S3/watch/references/events.md"
  wait_for "$W2" '^SKILLS CHANGED$' || { echo "edit through the real path of a symlinked skill not reported:"; cat "$W2"; exit 1; }
  probe; [ "$(nchanged)" = 1 ] || { echo "not exactly once (symlinked root):"; cat "$W2"; exit 1; }
  ok "watch-boards --skills: a root of per-skill symlinks reports an edit made through the real path, once"
  stop_watch
  printf '\nan edit\n' >> "$S3/work/SKILL.md"
  : > "$W2"; "$SK/watch/scripts/watch-boards.sh" --skills "$SL" "$T/snap4" "$PB" > "$W2" 2>&1 & WP=$!
  wait_for "$W2" '^SKILLS CHANGED$' || { echo "restart after an edit not reported (symlinked root):"; cat "$W2"; exit 1; }
  probe; stop_watch; [ "$(nchanged)" = 1 ] || { echo "not exactly once at start (symlinked root):"; cat "$W2"; exit 1; }
  ok "watch-boards --skills: a restart after an edit through a symlinked skill emits it at start"
  # bounded: a watcher that is not refused would run forever
  "$SK/watch/scripts/watch-boards.sh" --skills "$SK/watch" "$T/snap5" "$PB" >/dev/null 2>&1 & WP=$!
  for i in $(seq 1 50); do kill -0 "$WP" 2>/dev/null || break; sleep 0.1; done
  if kill -0 "$WP" 2>/dev/null; then stop_watch; echo "a root without watch/SKILL.md was not refused"; exit 1; fi
  rc=0; wait "$WP" || rc=$?
  [ "$rc" = 2 ] && [ ! -e "$T/snap5" ] || { echo "a root without watch/SKILL.md was not refused with exit 2 (rc=$rc)"; exit 1; }
  rc=0; out=$("$SK/watch/scripts/watch-boards.sh" --skills 2>&1) || rc=$?
  [ "$rc" = 2 ] && grep -q 'usage: watch-boards.sh \[--check\] \[--skills' <<<"$out" || { echo "bad usage text: $out"; exit 1; }
  ok "watch-boards --skills: a root with no watch/SKILL.md is refused with exit 2, and the usage text prints"
  # events.md item 9: an edit to the board sheet, a lane body or the guide prints one CHANGED line with the path the rule names
  # (documents existing behavior: the rule's inputs stay what it says); polling a bounded wait, one edit at a time
  I9="$T/Item9.lanework"; W9="$T/watch-item9.log"; mkdir -p "$I9/lane"
  printf -- '---\nkind: board\n---\n# Item9\n' > "$I9/index.md"; printf -- '---\nkind: lane\n---\nLane.\n' > "$I9/lane/index.md"; printf 'Guide.\n' > "$I9/CLAUDE.md"
  : > "$W9"; "$SK/watch/scripts/watch-boards.sh" "$T/snap-item9" "$I9" > "$W9" 2>&1 & WP=$!
  probe "$I9" "$W9"   # fswatch is live
  for i9 in index.md lane/index.md CLAUDE.md; do
    printf '\nan edit\n' >> "$I9/$i9"
    wait_for "$W9" "^CHANGED Item9.lanework/$i9\$" || { stop_watch; echo "item 9: an edit to $i9 was not reported:"; cat "$W9"; exit 1; }
    sleep 1; [ "$(grep -c "^CHANGED Item9.lanework/$i9\$" "$W9" || true)" = 1 ] || { stop_watch; echo "item 9: an edit to $i9 not reported exactly once:"; cat "$W9"; exit 1; }
  done
  stop_watch
  ok "watch-boards: an edit to the board index.md, a lane index.md and CLAUDE.md each prints one CHANGED line (events.md item 9)"
else
  echo "skip - fswatch not installed"
fi
}

sec_arm_pass() {
# arm-pass.sh: the arming pass classes each card from its files and the card leases (read through lease.sh list); Done is never swept,
# a held or lapsed lease is reported and never worked, a START comment is no claim
AB="$T/Arm Pipeline.lanework"; AN="${AB##*/}"
"$SK/lanework/scripts/found-board.sh" "$AB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Arm --var verified=make --model smoke >/dev/null; mkguide "$AB" 130
alane() { dirname "$(lane_of "$AB" "$1")"; }
AP="$SK/watch/scripts/arm-pass.sh"; NOWS=$(date -u +%FT%TZ); OLD='2026-10-01T00:00:00Z'; AGENT='{name: claude, kind: agent, model: x}'
OLD2H=$(date -u -v-2H +%FT%TZ); OLD3H=$(date -u -v-3H +%FT%TZ); HUMAN='{name: "Rouslan Z", kind: "human"}'
# acard <lane> <uuid> <title> <order> [<until>]: a lease is hand-written into the front matter (no lease.sh stake: no timer)
acard() { local cl=""; [ -z "${5:-}" ] || cl=$(printf 'claimed:\n  by: {name: claude, kind: agent, model: x, session: "s-%s"}\n  until: %s\n' "$2" "$5")
  mkdir -p "$(alane "$1")/$2"; printf -- '---\nschema: 1\nkind: card\ntitle: "%s"\norder: %s\ncreated:  {at: %s}\nmodified: {at: %s}\n%s---\nBody.\n' "$3" "$4" "$OLD" "$OLD" "${cl:+$cl
}" > "$(alane "$1")/$2/index.md"; }
# acom <lane> <card> <uuid> <at> <by or ""> <in-reply-to or ""> <body>: an agent's body that opens with a handle is an ask, so it carries
# the key (`ask: {for: anyone}`), unless ACOM_NOKEY is set
acom() { local d ak=""; d="$(alane "$1")/$2/comments/$3"; mkdir -p "$d"
  case "$5|$7" in *kind:\ agent*\|@*) [ -n "${ACOM_NOKEY:-}" ] || ak='ask: {for: anyone}
' ;; esac
  printf -- '---\nschema: 1\nkind: comment\n%screated:  {at: %s%s}\nmodified: {at: %s%s}\n%s---\n%s\n' "${6:+in-reply-to: $6
}" "$4" "${5:+, by: $5}" "$4" "${5:+, by: $5}" "$ak" "$7" > "$d/index.md"; }
UP20=$(date -u -v+20M +%FT%TZ); DN10=$(date -u -v-10M +%FT%TZ); UP50=$(date -u -v+50M +%FT%TZ)
A1=e1000000-0000-4000-8000-000000000001; acard Ideas $A1 "Ideas: owner question" 1024;   acom Ideas $A1 f1000000-0000-4000-8000-000000000001 "$OLD2H" "" "" "Why?"
A2=e1000000-0000-4000-8000-000000000002; acard Ideas $A2 "Ideas: answered" 2048;         acom Ideas $A2 f1000000-0000-4000-8000-000000000002 "$OLD3H" "$HUMAN" "" "Why?"; acom Ideas $A2 f1000000-0000-4000-8000-000000000003 "$OLD2H" "$AGENT" f1000000-0000-4000-8000-000000000002 "Because."
A3=e1000000-0000-4000-8000-000000000003; acard Proposed $A3 "Proposed: owner question" 1024; acom Proposed $A3 f1000000-0000-4000-8000-000000000004 "$OLD2H" "" "" "Why?"
# Done: an old question, a START never closed, and a live lease: none of it is swept
A4=e1000000-0000-4000-8000-000000000004; acard Done $A4 "Done: old question" 1024 "$UP20"; acom Done $A4 f1000000-0000-4000-8000-000000000005 "$OLD2H" "" "" "Why?"; acom Done $A4 f1000000-0000-4000-8000-000000000006 "$OLD3H" "$AGENT" "" "**START: never closed.**"
# a START with no lease is no claim: an old one and a fresh one are both arms
A5=e1000000-0000-4000-8000-000000000005; acard Shaping $A5 "Shaping: START only, old" 1024;   acom Shaping $A5 f1000000-0000-4000-8000-000000000007 "$OLD2H" "$AGENT" "" "**START: shaping.**"
A6=e1000000-0000-4000-8000-000000000006; acard Shaping $A6 "Shaping: START only, fresh" 2048; acom Shaping $A6 f1000000-0000-4000-8000-000000000008 "$NOWS" "$AGENT" "" "**START: shaping.**"
A7=e1000000-0000-4000-8000-000000000007; acard Shaping $A7 "Shaping: unclaimed" 3072
A8=e1000000-0000-4000-8000-000000000008; acard Shaping $A8 "Shaping: START only, owner waiting" 4096; acom Shaping $A8 f1000000-0000-4000-8000-000000000009 "$OLD3H" "$AGENT" "" "START: plain"; acom Shaping $A8 f1000000-0000-4000-8000-00000000000a "$OLD2H" "" "" "Status?"
# a lapsed lease (until 10 minutes ago), and an until 50 minutes ahead (over the 35-minute clock guard: no lease)
AL2=e1000000-0000-4000-8000-000000000021; acard Shaping $AL2 "Shaping: lapsed lease" 5120 "$DN10"
AL3=e1000000-0000-4000-8000-000000000022; acard Shaping $AL3 "Shaping: until too far ahead" 6144 "$UP50"; acom Shaping $AL3 f1000000-0000-4000-8000-000000000010 "$NOWS" "$AGENT" "" "**START: x.**"
# two cards with one title, one leased: the lease joins by uuid, never by title
AT1=e1000000-0000-4000-8000-000000000024; acard Shaping $AT1 "Shaping: twin title" 7168 "$UP20"
AT2=e1000000-0000-4000-8000-000000000025; acard Shaping $AT2 "Shaping: twin title" 8192
A9=e1000000-0000-4000-8000-000000000009; acard Approved $A9 "Approved: top" 1024;        acard Approved e1000000-0000-4000-8000-00000000000a "Approved: second" 2048
AB1=e1000000-0000-4000-8000-00000000000b; acard Active $AB1 "Active: closed START" 1024; acom Active $AB1 f1000000-0000-4000-8000-00000000000b "$OLD3H" "$AGENT" "" "**START: building.**"; acom Active $AB1 f1000000-0000-4000-8000-00000000000c "$OLD2H" "$AGENT" "" "**Merged: landed.**"
# a live lease (until 20 minutes ahead), alone and with an unanswered owner comment
AL1=e1000000-0000-4000-8000-000000000020; acard Active $AL1 "Active: held lease" 2048 "$UP20"
AL4=e1000000-0000-4000-8000-000000000023; acard Active $AL4 "Active: held lease, owner waiting" 3072 "$UP20"; acom Active $AL4 f1000000-0000-4000-8000-00000000000f "$OLD2H" "" "" "Status?"
# a by-stamped owner comment is an owner's whatever the quote (the app writes kind: "human"; YAML allows 'human'); a CRLF file is read
A10=e1000000-0000-4000-8000-000000000010; acard Issues $A10 "Issues: app-stamped owner" 1024; acom Issues $A10 f1000000-0000-4000-8000-000000000010 "$OLD2H" '{name: Bob, kind: "human"}' "" "Why?"
A11=e1000000-0000-4000-8000-000000000011; acard Issues $A11 "Issues: single-quoted owner" 2048; acom Issues $A11 f1000000-0000-4000-8000-000000000011 "$OLD2H" "{name: Bob, kind: 'human'}" "" "Why?"
A14=e1000000-0000-4000-8000-000000000014; acard Tasks $A14 "Tasks: CRLF owner" 1024; acom Tasks $A14 f1000000-0000-4000-8000-000000000014 "$OLD2H" "" "" "Why?"
sed -i '' 's/$/\r/' "$(alane Tasks)/$A14/comments/f1000000-0000-4000-8000-000000000014/index.md"
# an app move receipt (signed board, with a moved: key) is no reply: it does not clear an owner comment
AR='{name: board, kind: agent}'
acom Shaping $A5 f1000000-0000-4000-8000-00000000000d "$NOWS" "$AR" "" "moved"
acom Ideas $A1 f1000000-0000-4000-8000-00000000000e "$NOWS" "$AR" f1000000-0000-4000-8000-000000000001 "moved"
find "$AB" -type f -exec shasum {} + | sort -k2 | shasum > "$T/arm.before"
AO=$("$AP" "$AB"); AOX=$(sed -E 's/\t(1[0-9]|20|9)m$/\tXm/' <<<"$AO")
find "$AB" -type f -exec shasum {} + | sort -k2 | shasum > "$T/arm.after"
al() { printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$AN" "$2" "$3" "$4" "$5" "$6"; }   # kind uuid lane title author paths
cm() { printf 'comment\t%s\t%s\t%s\t%s\towner\t%s/%s/comments/%s/index.md\n' "$AN" "$2" "$1" "$3" "$(basename "$(alane "$1")")" "$2" "$4"; }
exp=$(cm Ideas $A1 "Ideas: owner question" f1000000-0000-4000-8000-000000000001
  cm Issues $A10 "Issues: app-stamped owner" f1000000-0000-4000-8000-000000000010
  cm Issues $A11 "Issues: single-quoted owner" f1000000-0000-4000-8000-000000000011
  cm Tasks $A14 "Tasks: CRLF owner" f1000000-0000-4000-8000-000000000014
  al arm $A5 Shaping "Shaping: START only, old" - -
  al arm $A6 Shaping "Shaping: START only, fresh" - -
  al arm $A7 Shaping "Shaping: unclaimed" - -
  cm Shaping $A8 "Shaping: START only, owner waiting" f1000000-0000-4000-8000-00000000000a
  al stale $AL2 Shaping "Shaping: lapsed lease" - Xm
  al arm $AL3 Shaping "Shaping: until too far ahead" - -
  al held $AT1 Shaping "Shaping: twin title" - Xm
  al arm $AT2 Shaping "Shaping: twin title" - -
  cm Proposed $A3 "Proposed: owner question" f1000000-0000-4000-8000-000000000004
  al arm $A9 Approved "Approved: top" - -
  al arm $AB1 Active "Active: closed START" - -
  al held $AL1 Active "Active: held lease" - Xm
  cm Active $AL4 "Active: held lease, owner waiting" f1000000-0000-4000-8000-00000000000f
  al held $AL4 Active "Active: held lease, owner waiting" - Xm)
[ "$AOX" = "$exp" ] || { echo "arm-pass.sh lines:"; echo "want:"; echo "$exp"; echo "got:"; echo "$AO"; exit 1; }
ok "arm-pass.sh: every line of the arming pass on the fixture board, in reading order (comment lines, arm lines for agent-lane cards without a lease, Approved its top card only, held and stale lines for leases, Done nothing)"
# 1: a valid lease in an agent lane: one held line with the minutes left, no arm
[ "$(grep -c "	$AL1	" <<<"$AO")" = 1 ] && grep -qE "^held	$AN	$AL1	Active	Active: held lease	-	(19|20)m$" <<<"$AO" || { echo "no single held line with 19m or 20m for the leased Active card:"; echo "$AO"; exit 1; }
ok "arm-pass.sh: a card with a valid lease in an agent lane is no arm and prints one held line with the minutes left"
# 2: a lapsed lease: a stale line with the minutes since until, no arm
[ "$(grep -c "	$AL2	" <<<"$AO")" = 1 ] && grep -qE "^stale	$AN	$AL2	Shaping	Shaping: lapsed lease	-	(10|11)m$" <<<"$AO" || { echo "no single stale line with 10m or 11m for the lapsed card:"; echo "$AO"; exit 1; }
ok "arm-pass.sh: a lapsed lease prints a stale line with the minutes since until, and no arm"
# 3: a START comment is not a claim (old or fresh), and a START in a closed shape neither
for u in $A5 $A6 $AB1; do grep -qE "^arm	$AN	$u	" <<<"$AO" && ! grep -qE "^(held|stale)	$AN	$u	" <<<"$AO" || { echo "a card with only a START comment is not an arm: $u"; echo "$AO"; exit 1; }; done
ok "arm-pass.sh: a START comment with no lease is an arm"
# 4: the clock guard (until over 35 minutes ahead) is no lease, so an arm
grep -qE "^arm	$AN	$AL3	" <<<"$AO" && ! grep -qE "^(held|stale)	$AN	$AL3	" <<<"$AO" || { echo "an until 50 minutes ahead was read as a lease:"; echo "$AO"; exit 1; }
ok "arm-pass.sh: an until more than 35 minutes ahead is no lease, so the card is an arm"
# 5: Done is never swept, a lease or not
[ "$(grep -c "$A4" <<<"$AO")" = 0 ] || { echo "a Done card was swept:"; echo "$AO"; exit 1; }
ok "arm-pass.sh: a leased card in Done prints nothing"
# 6: an unanswered owner comment on a held card: comment, then held, no arm
[ "$(grep -n "	$AL4	" <<<"$AO" | cut -d: -f2 | cut -f1 | paste -sd, -)" = "comment,held" ] || { echo "the held card with an owner comment must print comment then held:"; echo "$AO"; exit 1; }
ok "arm-pass.sh: an unanswered owner comment on a held card prints comment, then held"
# 7: the pass writes nothing
cmp -s "$T/arm.before" "$T/arm.after" || { echo "arm-pass.sh changed a file on the board"; exit 1; }
ok "arm-pass.sh: leaves every card file byte-identical"
[ "$("$AP" "$AB" Ideas | grep '^arm' | cut -f3-4)" = "$(printf '%s\tIdeas' $A2)" ] || { echo "arm-pass.sh: the agent lane titles on the command line are ignored"; exit 1; }
! "$AP" "$T" 2>/dev/null || { echo "arm-pass.sh accepted a non-board"; exit 1; }
ok "arm-pass.sh: lane titles on the command line replace the board-kinds.md agent rows; a non-board exits non-zero"
# two cards sharing a title, one leased: the leased one is held, the other an arm
{ grep -qE "^held	$AN	$AT1	" <<<"$AO" && grep -qE "^arm	$AN	$AT2	" <<<"$AO" && ! grep -qE "^(held|stale)	$AN	$AT2	" <<<"$AO" && ! grep -qE "^arm	$AN	$AT1	" <<<"$AO"; } || { echo "two cards with one title, one leased: the lease must join by uuid:"; echo "$AO"; exit 1; }
ok "arm-pass.sh: of two cards sharing a title, the leased one prints held and the other arm (the lease joins by uuid)"
# lease.sh missing: no lease is known, so no arm, held or stale line; the comment lines still print, exit 1, a note on stderr
SNL="$T/skills-nolease"; cp -R "$SK" "$SNL"; rm "$SNL/lanework/scripts/lease.sh"; rc=0; out=$("$SNL/watch/scripts/arm-pass.sh" "$AB" 2>"$T/arm.err") || rc=$?
{ [ "$rc" = 1 ] && grep -q '^comment	' <<<"$out" && ! grep -qE '^(arm|held|stale)	' <<<"$out" && grep -q 'lease.sh list failed or is missing' "$T/arm.err"; } || { echo "arm-pass.sh without lease.sh (rc=$rc):"; echo "$out"; cat "$T/arm.err"; exit 1; }
ok "arm-pass.sh: with lease.sh missing it prints comment lines only, says so on stderr and exits 1"
# lease.sh list failing: its own stderr reaches ours, beside the arm-pass note
printf '#!/bin/bash\necho "boom: no lease today" >&2\nexit 1\n' > "$SNL/lanework/scripts/lease.sh"; rc=0; out=$("$SNL/watch/scripts/arm-pass.sh" "$AB" 2>"$T/arm.err") || rc=$?
{ [ "$rc" = 1 ] && ! grep -qE '^(arm|held|stale)	' <<<"$out" && grep -q 'boom: no lease today' "$T/arm.err" && grep -q 'lease.sh list failed or is missing' "$T/arm.err"; } || { echo "arm-pass.sh with a failing lease.sh list (rc=$rc):"; cat "$T/arm.err"; exit 1; }
ok "arm-pass.sh: a failing lease.sh list has its own stderr passed through, beside the arm-pass note, and exit 1"
validate "$AB" >/dev/null; ok "the arm-pass fixture board validates"

# pick order: read-board.sh prints a card's priority after its id; arm-pass.sh arms the first Approved card by (rank, order)
RBS="$SK/lanework/scripts/read-board.sh"; FC="$SK/work/scripts/file-card.sh"
PB="$T/Prio Pipeline.lanework"
"$SK/lanework/scripts/found-board.sh" "$PB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Prio --var verified=make --labels priority --model smoke >/dev/null; mkguide "$PB" 130
# pfile <lane> <title> [file-card flags]: files on $PB (or $PFB), prints the card's index.md
pfile() { local c; c=$("$FC" "${PFB:-$PB}" "$1" "$2" --body "$T/arm.body" --model smoke "${@:3}" 2>/dev/null) || return 1; echo "${c%/}/index.md"; }
printf 'Body.\n' > "$T/arm.body"
PH=$(pfile Ideas "Card High" --label High:priority); PLO=$(pfile Ideas "Card Low" --label Low:priority); PN=$(pfile Ideas "Card None")
PZ=$(pfile Ideas "Card Zed"); PM=$(pfile Ideas "Card Multi" --label Medium:priority)
python3 - "$PZ" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read().split("---\n", 2)
s[1] = s[1].rstrip("\n") + '\nlabels: [{text: "Zed", kind: {type: "priority", text: "Priority"}}]\n'
open(p, "w").write("---\n".join(s))
PY
RO=$("$RBS" "$PB" | sed -n '/^== Ideas/,/^== /p')
grep -qE "^   [0-9.]+ +Card High  \[$(pid "$PH" | cut -c1-8)\]  priority: High \(1\)$" <<<"$RO" \
  && grep -qE "^   [0-9.]+ +Card Low  \[$(pid "$PLO" | cut -c1-8)\]  priority: Low \(3\)$" <<<"$RO" \
  && grep -qE "^   [0-9.]+ +Card None  \[$(pid "$PN" | cut -c1-8)\]$" <<<"$RO" \
  && grep -qE "^   [0-9.]+ +Card Zed  \[$(pid "$PZ" | cut -c1-8)\]  priority: Zed \(-\)$" <<<"$RO" \
  || { echo "read-board.sh priority suffixes:"; echo "$RO"; exit 1; }
ok "read-board.sh: a card prints priority: <text> (<rank>) after its id, (-) for a priority with no readable rank, and a card with no priority prints with nothing after the id"
# both on-disk forms: the app's one-line flow form reads the same as the block form scripts write
grep -q '^labels:$' "$PH" || { echo "file-card.sh no longer writes the block form"; exit 1; }
python3 - "$PH" <<'PY'
import sys
p = sys.argv[1]; head, fm, body = open(p).read().split("---\n", 2)
out, skip = [], False
for l in fm.splitlines():
    if l == "labels:": skip = True; out.append('labels: [{text: "High", rank: 1, color: "#E07A1F", icon: {glyph: "exclamationmark"}, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}]'); continue
    if skip and l.startswith(" "): continue
    skip = False; out.append(l)
open(p, "w").write("---\n" + "\n".join(out) + "\n---\n" + body)
PY
grep -q '^labels: \[{' "$PH" || { echo "the flow-form rewrite of High's labels did not land"; exit 1; }; RO2=$("$RBS" "$PB" | sed -n '/^== Ideas/,/^== /p')
[ "$RO2" = "$RO" ] || { echo "block and flow form read differently:"; diff <(echo "$RO") <(echo "$RO2"); exit 1; }
ok "read-board.sh: the block form and the app's one-line flow form of a priority print the same"
# several priority entries on one card: the lowest rank prints
python3 - "$PM" <<'PY'
import sys
p = sys.argv[1]; head, fm, body = open(p).read().split("---\n", 2)
out, skip = [], False
for l in fm.splitlines():
    if l.startswith("labels:"): skip = l == "labels:"; out.append('labels: [{text: "Low", rank: 3, kind: {type: "priority"}}, {text: "Urgent", rank: 0, kind: {type: "priority"}}, {text: "Medium", rank: 2, kind: {type: "priority"}}]'); continue
    if skip and l.startswith(" "): continue
    skip = False; out.append(l)
open(p, "w").write("---\n" + "\n".join(out) + "\n---\n" + body)
PY
RM=$("$RBS" "$PB"); grep -qE "^   [0-9.]+ +Card Multi  \[$(pid "$PM" | cut -c1-8)\]  priority: Urgent \(0\)$" <<<"$RM" || { echo "Card Multi:"; grep Multi <<<"$RM"; exit 1; }
ok "read-board.sh: a card with several priority entries prints the lowest rank"
# a board with no priority kind prints exactly the old format
NB="$T/NoPrio Pipeline.lanework"
"$SK/lanework/scripts/found-board.sh" "$NB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=NoPrio --var verified=make --model smoke >/dev/null; mkguide "$NB" 130
PFB="$NB" pfile Ideas "Plain one" >/dev/null; PFB="$NB" pfile Ideas "Plain two" >/dev/null
RN=$("$RBS" "$NB" | sed -n '/^== Ideas/,/^== /p'); [ "$(grep -cE '^   [0-9.]+ +Plain (one|two)  \[[0-9a-f]{8}\]$' <<<"$RN")" -eq 2 ] || { echo "$RN"; exit 1; }
ok "read-board.sh: a board with no priority kind prints every card line as before (nothing after the id)"
# read-board.sh ties and titles: equal `order` goes by folder name (as arm-pass.sh and the app), a folded title prints whole, a tab can't shift the id
RTB="$T/Ties Pipeline.lanework"
"$SK/lanework/scripts/found-board.sh" "$RTB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Ties --var verified=make --model smoke >/dev/null; mkguide "$RTB" 130
RTS=$(dirname "$(lane_of "$RTB" Shaping)"); RTI=$(dirname "$(lane_of "$RTB" Ideas)")
# rtcard <dir> <title line(s)> <order> [<prefix>]: a card or lane index.md written by hand, kind from the folder depth
rtcard() { local k=card; [ "$(dirname "$1")" = "$RTB" ] && k=lane; mkdir -p "$1"
  printf -- '%s---\nschema: 1\nkind: %s\n%s\norder: %s\ncreated:  {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' "${4:-}" "$k" "$2" "$3" > "$1/index.md"; }
rtcard "$RTS/bbbbbbbb-0000-4000-8000-000000000002" 'title: "Apple"' 1024; rtcard "$RTS/aaaaaaaa-0000-4000-8000-000000000001" 'title: "Zebra"' 1024
RTO=$("$RBS" "$RTB" | sed -n '/^== Shaping/,/^== /p' | grep -oE '\[[0-9a-f]{8}\]' | tr -d '[]' | tr '\n' ' ')
RTA=$("$SK/watch/scripts/arm-pass.sh" "$RTB" | awk -F'\t' '$1 == "arm" && $4 == "Shaping" { printf "%s ", substr($3, 1, 8) }')
[ "$RTO" = "aaaaaaaa bbbbbbbb " ] && [ "$RTA" = "$RTO" ] || { echo "tied cards: read-board.sh '$RTO', arm-pass.sh '$RTA', want 'aaaaaaaa bbbbbbbb '"; exit 1; }
ok "read-board.sh: two cards with equal order print in folder-name order, not title order, and arm-pass.sh lists them the same"
rtcard "$RTB/c1000000-0000-4000-8000-000000000002" 'title: "Alder"' 500; rtcard "$RTB/c1000000-0000-4000-8000-000000000001" 'title: "Yonder"' 500
[ "$("$RBS" "$RTB" | grep '^== ' | sed -n 1,2p | tr '\n' '|')" = "== Yonder (order 500)|== Alder (order 500)|" ] || { echo "tied lanes:"; "$RBS" "$RTB" | grep '^== '; exit 1; }
ok "read-board.sh: two lanes with equal order print in folder-name order"
rtcard "$RTI/dddddddd-0000-4000-8000-000000000004" $'title: long text, folded over\n  a second line' 1024
rtcard "$RTI/cccccccc-0000-4000-8000-000000000003" $'title: "tab\tinside"' 2048
RTL=$("$RBS" "$RTB" | sed -n '/^== Ideas/,/^== /p')
grep -qE '^   1024 +long text, folded over a second line  \[dddddddd\]$' <<<"$RTL" || { echo "folded title:"; echo "$RTL"; exit 1; }
ok "read-board.sh: a title folded over two lines prints whole on one line"
grep -qE '^   2048 +tab inside  \[cccccccc\]$' <<<"$RTL" || { echo "tabbed title:"; echo "$RTL" | cat -t; exit 1; }
ok "read-board.sh: a title holding a tab prints with a space and its correct 8-character id"
validate "$RTB" >/dev/null; ok "the read-board ties fixture board validates"
rtcard "$RTI/eeeeeeee-0000-4000-8000-000000000005" 'title: "Marked card"' 3072 $'\xef\xbb\xbf'
mkdir -p "$RTI/ffffffff-0000-4000-8000-000000000006"; printf -- '---\nkind: card\ntitle: "Broken card\norder: 4096\n' > "$RTI/ffffffff-0000-4000-8000-000000000006/index.md"
RTL=$("$RBS" "$RTB" | sed -n '/^== Ideas/,/^== /p')
grep -qE '^   3072 +Marked card  \[eeeeeeee\]$' <<<"$RTL" && grep -qE '^   4096 +Broken card  \[ffffffff\]$' <<<"$RTL" || { echo "marked and broken cards:"; echo "$RTL"; exit 1; }
ok "read-board.sh: a card with a byte-order mark and a card whose frontmatter never closes both still print"
# lib.sh fm_title: a tabbed or folded title prints whole on one line, no tab: arm-pass.sh keeps 7 fields (a card's title, a lane's), read-board.sh agrees, card_ref links it whole
FTB="$T/Title Pipeline.lanework"; FTS=$(dirname "$("$SK/lanework/scripts/found-board.sh" "$FTB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Titles --var verified=make --model smoke >/dev/null; mkguide "$FTB" 130; lane_of "$FTB" Shaping)")
ftcard() { mkdir -p "$1"; printf -- '---\nschema: 1\nkind: %s\n%s\norder: %s\ncreated:  {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' "$2" "$3" "$4" > "$1/index.md"; }
FT1=f7a00001-0000-4000-8000-000000000001; FT2=f7a00002-0000-4000-8000-000000000002; FT3=f7a00003-0000-4000-8000-000000000003; FT4=f7a00004-0000-4000-8000-000000000004
FTL="$FTB/f7a0000a-0000-4000-8000-00000000000a"; ftcard "$FTL" lane $'title: "Tab\tlane"' 99328
ftcard "$FTS/$FT1" card $'title: "tab\tinside"' 1024; ftcard "$FTS/$FT2" card $'title: long text, folded over\n  a second line' 2048; ftcard "$FTS/$FT3" card 'title: "plain title"' 3072
ftcard "$FTL/$FT4" card 'title: "lane card"' 1024; mkdir -p "$FTL/$FT4/comments/f7b00001-0000-4000-8000-000000000001"
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nWhy?\n' > "$FTL/$FT4/comments/f7b00001-0000-4000-8000-000000000001/index.md"
validate "$FTB" >/dev/null || { echo "the title fixture board does not validate"; exit 1; }
FTO=$("$SK/watch/scripts/arm-pass.sh" "$FTB" Shaping) || { echo "arm-pass.sh on the title board failed"; exit 1; }
ftf() { awk -F'\t' -v c="$1" '$3 == c { print NF "|" $4 "|" $5 }' <<<"$FTO"; }
[ "$(ftf $FT1)" = "7|Shaping|tab inside" ] && [ "$(ftf $FT2)" = "7|Shaping|long text, folded over a second line" ] && [ "$(ftf $FT3)" = "7|Shaping|plain title" ] \
  && [ "$(ftf $FT4)" = "7|Tab lane|lane card" ] && [ -z "$(awk -F'\t' 'NF != 7' <<<"$FTO")" ] || { echo "arm-pass.sh titles: want 7 fields, titles on one line; got:"; cat -t <<<"$FTO"; exit 1; }
ok "arm-pass.sh: a card titled with a tab, a folded card, a plain card and a card in a lane titled with a tab print 7 fields each, the titles whole with a space"
FTR=$("$RBS" "$FTB")
for c in $FT1 $FT2 $FT3 $FT4; do
  rb=$(grep -E "  \[${c:0:8}\]\$" <<<"$FTR" | sed -E 's/^ +[0-9.]+ +//; s/  \[[0-9a-f]{8}\]$//'); ap=$(awk -F'\t' -v c="$c" '$3 == c { print $5; exit }' <<<"$FTO")
  [ -n "$rb" ] && [ "$rb" = "$ap" ] || { echo "title of $c: read-board.sh [$rb], arm-pass.sh [$ap]"; exit 1; }
done
ok "read-board.sh and arm-pass.sh print the same title for a tabbed, a folded and a plain card"
ftref() { bash -c 'source "$1"; card_ref "$2"' _ "$SK/lanework/scripts/lib.sh" "$1"; }
[ "$(ftref "$FTS/$FT2/index.md")" = "long text, folded over a second line" ] && [ "$(ftref "$FTS/$FT1/index.md")" = "tab inside" ] \
  || { echo "card_ref: folded [$(ftref "$FTS/$FT2/index.md")], tabbed [$(ftref "$FTS/$FT1/index.md" | cat -t)]"; exit 1; }
ok "card_ref: a link to a folded card carries the whole title, a tabbed title as one space"
# fm_title reads the same in every locale, by read-board.sh's rule (Python str.split whitespace, literal or decoded): a quoted title and a plain one
# whose U+00A0 is no YAML blank (its # stays text); and a 9000-character title of short words reads whole in 10 s (it took minutes when the collapse was quadratic)
ftt() { LC_ALL="$1" bash -c 'source "$1"; fm_title "$2"' _ "$SK/lanework/scripts/lib.sh" "$2"; }
printf -- '---\nkind: card\ntitle: "  a\302\240b\342\200\203c\343\200\200d\034e \\u00a0 f\\u2003g\342\200\224h\t "\n---\n' > "$T/ft-hostile1.md"
printf -- '---\nkind: card\ntitle: a\302\240#b  \342\200\257 c\n---\n' > "$T/ft-hostile2.md"
for lc in C en_US.UTF-8; do
  [ "$(ftt $lc "$T/ft-hostile1.md")" = $'a b c d e f g\342\200\224h' ] && [ "$(ftt $lc "$T/ft-hostile2.md")" = 'a #b c' ] \
    || { echo "fm_title under LC_ALL=$lc: [$(ftt $lc "$T/ft-hostile1.md" | od -c)] [$(ftt $lc "$T/ft-hostile2.md" | od -c)]"; exit 1; }
done
{ printf -- '---\nkind: card\ntitle: "'; perl -e 'print "ab  " x 2250'; printf '"\n---\n'; } > "$T/ft-long.md"
for lc in C en_US.UTF-8; do
  out=$(perl -e 'alarm 10; exec @ARGV' env LC_ALL=$lc bash -c 'source "$1"; fm_title "$2"' _ "$SK/lanework/scripts/lib.sh" "$T/ft-long.md") \
    && [ "$out" = "$(perl -e 'print join(" ", ("ab") x 2250)')" ] || { echo "fm_title on a 9000-character title under LC_ALL=$lc: not read whole within 10 s"; exit 1; }
done
ok "fm_title: a title holding Unicode and control whitespace reads the same under LC_ALL=C and UTF-8, as read-board.sh reads it; a 9000-character title reads in under 10 s in both"
# a duplicated title, cite-as or order reads from its last occurrence (the app's reading): read-board.sh, fm_title, card_ref, fm_last, and arm-pass.sh's card order agree
RLB="$T/Last Pipeline.lanework"; RLS=$(dirname "$("$SK/lanework/scripts/found-board.sh" "$RLB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Last --var verified=make --model smoke >/dev/null; mkguide "$RLB" 130; lane_of "$RLB" Shaping)")
rlcard() { mkdir -p "$1"; printf -- '---\nschema: 1\nkind: card\n%s\ncreated:  {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' "$2" > "$1/index.md"; }
RL1=a1a00001-0000-4000-8000-000000000001; RL2=a1a00002-0000-4000-8000-000000000002; RL3=a1a00003-0000-4000-8000-000000000003; RL4=a1a00004-0000-4000-8000-000000000004
rlcard "$RLS/$RL1" $'title: first\ntitle: second\norder: 20\norder: 5'; rlcard "$RLS/$RL2" $'title: Ten\norder: 10'
rlcard "$RLS/$RL3" $'cite-as: Q1\ncite-as: Q2\ntitle: Cited\norder: 30'; rlcard "$RLS/$RL4" $'title: Folded one\n  and more\ntitle: Last folded\n  over two\norder: 40'
validate "$RLB" >/dev/null || { echo "the duplicate-key fixture board does not validate"; exit 1; }
RLR=$("$RBS" "$RLB" | sed -n '/^== Shaping/,/^== /p' | grep -E '^   [0-9]')
[ "$(sed -E 's/ +/ /g' <<<"$RLR" | tr '\n' '|')" = " 5 second [a1a00001]| 10 Ten [a1a00002]| 30 Q2: Cited [a1a00003]| 40 Last folded over two [a1a00004]|" ] \
  || { echo "read-board.sh on duplicated title, order and cite-as: want last of each (5 second, 10 Ten, 30 Q2: Cited, 40 Last folded over two); got:"; echo "$RLR"; exit 1; }
ok "read-board.sh: a card with two title lines, two order lines or two cite-as lines prints and sorts by the last of each, a folded last title whole"
RLA=$("$SK/watch/scripts/arm-pass.sh" "$RLB" | awk -F'\t' '$1 == "arm" && $4 == "Shaping" { printf "%s ", substr($3, 1, 8) }')
[ "$RLA" = "a1a00001 a1a00002 a1a00003 a1a00004 " ] && [ "$RLA" = "$(grep -oE '\[[0-9a-f]{8}\]' <<<"$RLR" | tr -d '[]' | tr '\n' ' ')" ] || { echo "arm-pass.sh card order on duplicated order lines: '$RLA', read-board.sh lists $(grep -oE '\[[0-9a-f]{8}\]' <<<"$RLR" | tr -d '[]' | tr '\n' ' ')"; exit 1; }
ok "arm-pass.sh: the same board lists its cards in read-board.sh's order (by the last order line)"
rlv() { bash -c 'source "$1"; "$2" "$3" "$4"' _ "$SK/lanework/scripts/lib.sh" "$@"; }
[ "$(rlv fm_last "$RLS/$RL1/index.md" order)" = 5 ] && [ -z "$(rlv fm_last "$RLS/$RL1/index.md" nokey)" ] && [ "$(rlv fm_value "$RLS/$RL1/index.md" order)" = 20 ] \
  || { echo "fm_last order: [$(rlv fm_last "$RLS/$RL1/index.md" order)] (want 5), fm_value order [$(rlv fm_value "$RLS/$RL1/index.md" order)] (want 20, still first)"; exit 1; }
[ "$(rlv fm_title "$RLS/$RL1/index.md")" = second ] && [ "$(rlv fm_title "$RLS/$RL4/index.md")" = "Last folded over two" ] && [ "$(rlv card_ref "$RLS/$RL1/index.md")" = second ] \
  || { echo "fm_title/card_ref on duplicated titles: [$(rlv fm_title "$RLS/$RL1/index.md")] [$(rlv fm_title "$RLS/$RL4/index.md")] [$(rlv card_ref "$RLS/$RL1/index.md")]"; exit 1; }
ok "lib.sh: fm_last reads the last order line and fm_value still the first; fm_title and card_ref read the last title, a folded one whole"
# a valid card whose LAST title and cite-as are not strings (a number): read-board.sh and arm-pass.sh print the same, the last one (red on the first-wins fallback)
RL5=a1a00005-0000-4000-8000-000000000005; rlcard "$RLS/$RL5" $'title: Real\ncite-as: Q1\ncite-as: 7\ntitle: 2027\norder: 50'
validate "$RLB" >/dev/null || { echo "the non-string duplicate fixture does not validate"; exit 1; }
RLN=$("$RBS" "$RLB" | grep -E "  \[${RL5:0:8}\]\$" | sed -E 's/^ +[0-9.]+ +//; s/  \[[0-9a-f]{8}\]$//'); RLP=$("$SK/watch/scripts/arm-pass.sh" "$RLB" | awk -F'\t' -v c="$RL5" '$3 == c { print $5; exit }')
[ "$RLN" = "7: 2027" ] && [ "$RLP" = 2027 ] || { echo "non-string last title and cite-as: read-board.sh [$RLN] (want '7: 2027'), arm-pass.sh [$RLP] (want 2027)"; exit 1; }
ok "read-board.sh and arm-pass.sh: a card whose last title and last cite-as are numbers print the last title (2027), read-board.sh with the last cite-as (7)"
# coverage for arm-pass.sh's other two order reads: a lane written with two order lines sorts by the last in both scripts; two Approved cards whose duplicated order flips the pick
RLAL=$(dirname "$(lane_of "$RLB" Approved)"); perl -pi -e 's/^order: .*/order: 9000\norder: 100/' "$RLAL/index.md"
rlcard "$RLAL/a1b00001-0000-4000-8000-000000000001" $'title: P1\norder: 1\norder: 100'; rlcard "$RLAL/a1b00002-0000-4000-8000-000000000002" $'title: P2\norder: 50'
validate "$RLB" >/dev/null || { echo "the duplicate lane and pick fixture does not validate"; exit 1; }
RLL=$("$RBS" "$RLB" | grep '^== ' | sed -E 's/ \(order.*//; s/^== //' | tr '\n' '|'); RLX=$("$SK/watch/scripts/arm-pass.sh" "$RLB" | awk -F'\t' '$1 == "arm" { printf "%s/%s|", $4, $5 }')
[ "${RLL#Approved|}" != "$RLL" ] && [ "${RLX#Approved/P2|}" != "$RLX" ] || { echo "duplicate lane order and Approved pick: read-board.sh lanes [$RLL] (want Approved first), arm-pass.sh arm rows [$RLX] (want Approved/P2 first)"; exit 1; }
ok "a lane written with two order lines sorts by the last in read-board.sh and arm-pass.sh, and a duplicated order flips arm-pass.sh's Approved pick to the card the last lines rank first (coverage: green before the fix too)"
# read-board.sh without its parser: python3 off the path, heal-board.py missing: one stderr line naming it, nothing on stdout, exit 2 (not 127 or a traceback)
RBN="$T/rb-nopy"; mkdir -p "$RBN/bin"
for t in dirname sed awk tr cat perl grep basename head; do ln -s "$(command -v $t)" "$RBN/bin/$t"; done
RC=0; RBE=$(PATH="$RBN/bin" /bin/bash "$RBS" "$RTB" 2>&1 >"$RBN/out") || RC=$?
[ $RC = 2 ] && [ ! -s "$RBN/out" ] && [ "$RBE" = "read-board.sh: python3 not found" ] || { echo "read-board.sh without python3: rc $RC, stdout $(wc -c <"$RBN/out") bytes, stderr: $RBE"; exit 1; }
ok "read-board.sh: with python3 off the path it prints one 'python3 not found' line on stderr, nothing on stdout, and exits 2"
mkdir -p "$RBN/lib"; cp "$RBS" "$SK/lanework/scripts/lib.sh" "$RBN/lib/"
RC=0; RBE=$("$RBN/lib/read-board.sh" "$RTB" 2>&1 >"$RBN/out") || RC=$?
[ $RC = 2 ] && [ ! -s "$RBN/out" ] && [ "$(wc -l <<<"$RBE" | tr -d ' ')" = 1 ] && grep -qF 'heal-board.py' <<<"$RBE" || { echo "read-board.sh without heal-board.py: rc $RC, stdout $(wc -c <"$RBN/out") bytes, stderr: $RBE"; exit 1; }
ok "read-board.sh: with no heal-board.py beside it it prints one stderr line naming heal-board.py, nothing on stdout, and exits 2"
# timing: 1200 generated cards (most in Done, one in seven with a priority) read in under 5 seconds
RBB="$T/Big Pipeline.lanework"
"$SK/lanework/scripts/found-board.sh" "$RBB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Big --var verified=make --labels priority --model smoke >/dev/null; mkguide "$RBB" 130
python3 - "$(dirname "$(lane_of "$RBB" Done)")" "$(dirname "$(lane_of "$RBB" Ideas)")" <<'PY'
import os, sys, uuid
for n in range(1200):
    d = os.path.join(sys.argv[1] if n >= 100 else sys.argv[2], str(uuid.UUID(int=n + 1)))
    os.makedirs(d)
    lab = 'labels: [{text: "High", rank: 1, kind: {type: "priority", text: "Priority"}}]\n' if n % 7 == 0 else ""
    open(os.path.join(d, "index.md"), "w").write('---\nschema: 1\nkind: card\ntitle: "Card %d"\norder: %d\n%screated:  {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' % (n, (n % 600) * 1024, lab))
PY
RBT0=$(perl -MTime::HiRes=time -e 'printf "%.3f", time'); RBO=$("$RBS" "$RBB"); RBT=$(perl -MTime::HiRes=time -e 'printf "%.3f", time - $ARGV[0]' "$RBT0")
[ "$(grep -cE '^   [0-9]+ +Card [0-9]+  \[[0-9a-f]{8}\]' <<<"$RBO")" -eq 1200 ] && [ "$(grep -c '  priority: High (1)$' <<<"$RBO")" -eq 172 ] || { echo "1200-card board: $(grep -c '^   ' <<<"$RBO") card lines"; exit 1; }
awk -v t="$RBT" 'BEGIN { exit !(t < 5) }' || { echo "read-board.sh took ${RBT}s on 1200 cards (limit 5s)"; exit 1; }
ok "read-board.sh: 1200 cards read in ${RBT}s (under 5s), every card line and its priority printed"
# arm-pass.sh: Approved arms the first card by (rank, order)
AP2="$SK/watch/scripts/arm-pass.sh"; AGP='Approved'
PA1=$(pfile Approved "Rank three first" --label Low:priority); PA2=$(pfile Approved "Rank one second" --label High:priority); PA3=$(pfile Approved "Unranked third")
arm_ids() { "$AP2" "$PB" | awk -F'\t' '$1 == "arm" && $4 == "Approved" { print $3 }'; }
[ "$(arm_ids)" = "$(pid "$PA2")" ] || { echo "arm-pass.sh Approved arms:"; arm_ids; exit 1; }
ok "arm-pass.sh: Approved holds a rank-3 card at the top by order and a rank-1 card below: only the rank-1 card arms"
# a lease on the first in pick order still blocks the next
python3 - "$PA2" <<'PY'
import sys, datetime
p = sys.argv[1]; head, fm, body = open(p).read().split("---\n", 2)
u = (datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(minutes=20)).strftime("%Y-%m-%dT%H:%M:%SZ")
fm += 'claimed:\n  by: {name: claude, kind: agent, model: x, session: "s-p"}\n  until: %s\n' % u
open(p, "w").write("---\n".join([head, fm, body]))
PY
AH=$("$AP2" "$PB"); [ -z "$(arm_ids)" ] && grep -q "^held	.*	$(pid "$PA2")	" <<<"$AH" || { echo "leased first card:"; "$AP2" "$PB"; exit 1; }
ok "arm-pass.sh: a leased first-in-pick-order Approved card is held and the next card does not arm"
# all unranked: the first by order, as before
UB="$T/Unranked Pipeline.lanework"
"$SK/lanework/scripts/found-board.sh" "$UB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=U --var verified=make --labels priority --model smoke >/dev/null; mkguide "$UB" 130
U1=$(PFB="$UB" pfile Approved "First"); PFB="$UB" pfile Approved "Second" >/dev/null
[ "$("$AP2" "$UB" | awk -F'\t' '$1 == "arm" { print $3 }')" = "$(pid "$U1")" ] || { echo "unranked Approved:"; "$AP2" "$UB"; exit 1; }
ok "arm-pass.sh: Approved cards with no priority arm the first by order, as before"
# a rank that overflows ("1e400") is no readable rank and stops nothing; a huge finite rank still sorts before an unranked card
XB="$T/Overflow Pipeline.lanework"
"$SK/lanework/scripts/found-board.sh" "$XB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=X --var verified=make --labels priority --model smoke >/dev/null; mkguide "$XB" 130
xlabel() { python3 - "$1" "$2" <<'PY'
import sys
p, lab = sys.argv[1:]; head, fm, body = open(p).read().split("---\n", 2)
open(p, "w").write("---\n".join([head, fm.rstrip("\n") + "\nlabels: [" + lab + "]\n", body]))
PY
}
X1=$(PFB="$XB" pfile Approved "Overflow first"); X2=$(PFB="$XB" pfile Approved "Normal second"); X3=$(PFB="$XB" pfile Approved "Huge third")
xlabel "$X1" '{text: "Big", rank: "1e400", kind: {type: "priority"}}'; xlabel "$X2" '{text: "High", rank: 1, kind: {type: "priority"}}'
RX=$("$RBS" "$XB"); grep -qE "^   [0-9.]+ +Overflow first  \[$(pid "$X1" | cut -c1-8)\]  priority: Big \(-\)$" <<<"$RX" && grep -qE "^   [0-9.]+ +Normal second  \[$(pid "$X2" | cut -c1-8)\]  priority: High \(1\)$" <<<"$RX" \
  || { echo "rank 1e400 then a normal rank:"; echo "$RX"; exit 1; }
ok "read-board.sh: a card with rank 1e400 prints (-) and the card after it still prints its priority"
xlabel "$X3" '{text: "Far", rank: 1e300, kind: {type: "priority"}}'; xlabel "$X2" '{text: "High", rank: 5, kind: {type: "priority"}}'
AXI=$("$AP2" "$XB" | awk -F'\t' '$1 == "arm" && $4 == "Approved" { print $3 }')
[ "$AXI" = "$(pid "$X2")" ] || { echo "arm-pass.sh with rank 5, rank 1e300 and rank 1e400:"; echo "$AXI"; exit 1; }
xlabel "$X2" '{text: "Far", rank: 1e300, kind: {type: "priority"}}'; sed -i '' '/^labels:/d' "$X2"; xlabel "$X2" '{text: "x", kind: {type: "text"}}'
[ "$("$AP2" "$XB" | awk -F'\t' '$1 == "arm" && $4 == "Approved" { print $3 }')" = "$(pid "$X3")" ] || { echo "arm-pass.sh: a rank of 1e300 must sort before an unranked card:"; "$AP2" "$XB"; exit 1; }
ok "arm-pass.sh: a rank of 1e300 still sorts before unranked cards, and a rank of 1e400 counts as unranked"
# an existing board whose Approved lane body still says "top first" is still armed (arm-pass.sh reads no lane body)
AL=$(lane_of "$XB" Approved); sed -i '' '$d' "$AL"; echo 'The build queue, top first. Approval is the go-ahead: an agent takes the top card into Active unasked. The spec is frozen: a scope change bounces the card to Shaping.' >> "$AL"
[ -n "$("$AP2" "$XB" | awk -F'\t' '$1 == "arm" && $4 == "Approved" { print $3 }')" ] || { echo "arm-pass.sh stopped arming a board with the old Approved wording"; exit 1; }
ok "arm-pass.sh: a board whose Approved lane body still has the old 'top first' wording is still armed"
validate "$PB" >/dev/null; validate "$XB" >/dev/null; validate "$NB" >/dev/null; ok "the pick-order fixture boards validate"
# unstaked, the incident's shape (eight cards in Active, three here): cards a session worked with no lease, its comments opening
# "Building." and the like (none START), print an unstaked line each, after their arm line, naming the latest agent comment with a
# session; none for a staked card, a card at a gate (Proposed), one with an ask out, or one whose comments are a human's, a
# sessionless agent's or the app's only
AB="$T/Unstaked Pipeline.lanework"; AN="${AB##*/}"
"$SK/lanework/scripts/found-board.sh" "$AB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Unstaked --var verified=make --model smoke >/dev/null; mkguide "$AB" 130
AWS='{name: claude, kind: agent, model: x, session: "Lanework Pitwall"}'
AU1=e2000000-0000-4000-8000-000000000001; AU2=e2000000-0000-4000-8000-000000000002; AU3=e2000000-0000-4000-8000-000000000003
AUS=e2000000-0000-4000-8000-000000000004; AUG=e2000000-0000-4000-8000-000000000005; AUW=e2000000-0000-4000-8000-000000000006; AUN=e2000000-0000-4000-8000-000000000007
AUH=e2000000-0000-4000-8000-000000000008; AUR=e2000000-0000-4000-8000-000000000009
acard Active $AU1 "Active: worked one" 1024; acom Active $AU1 f2000000-0000-4000-8000-000000000001 "$OLD3H" "$AWS" "" "Building."
acom Active $AU1 f2000000-0000-4000-8000-000000000011 "$OLD2H" "$AWS" "" "First half landed."
acard Active $AU2 "Active: worked two" 2048; acom Active $AU2 f2000000-0000-4000-8000-000000000002 "$OLD3H" "$AWS" "" "Building it as shaped."
acom Active $AU2 f2000000-0000-4000-8000-000000000012 "$OLD2H" "$HUMAN" "" "Thanks."
acard Active $AU3 "Active: worked three" 3072; acom Active $AU3 f2000000-0000-4000-8000-000000000003 "$OLD2H" "$AWS" "" "**Building, in two halves.**"
acard Active $AUS "Active: worked, staked" 4096 "$UP20"; acom Active $AUS f2000000-0000-4000-8000-000000000004 "$OLD2H" "$AWS" "" "Building."
acard Proposed $AUG "Proposed: worked" 1024; acom Proposed $AUG f2000000-0000-4000-8000-000000000005 "$OLD2H" "$AWS" "" "Proposal ready."
acard Active $AUW "Active: worked, asked" 5120; acom Active $AUW f2000000-0000-4000-8000-000000000006 "$OLD2H" "$AWS" "" "@kim Which one?"
AW_SINCE="$OLD2H" perl -0pi -e 's/\n---\nBody/\nwaiting: {for: kim, since: $ENV{AW_SINCE}, comment: f2000000-0000-4000-8000-000000000006}\n---\nBody/' "$(alane Active)/$AUW/index.md"
acard Active $AUN "Active: a sessionless agent only" 6144; acom Active $AUN f2000000-0000-4000-8000-000000000007 "$OLD2H" "$AGENT" "" "Building, no session."
acard Active $AUH "Active: a human only" 7168; acom Active $AUH f2000000-0000-4000-8000-000000000008 "$OLD2H" "$HUMAN" "" "Please build this."
acard Active $AUR "Active: the app only" 8192; acom Active $AUR f2000000-0000-4000-8000-000000000009 "$OLD3H" '{name: healer, kind: agent, model: x, session: "app"}' "" "Healed."
acom Active $AUR f2000000-0000-4000-8000-000000000019 "$OLD2H" '{name: shortcuts, kind: agent, session: "app"}' "" "Shortcut."
AUO=$("$AP" "$AB") || { echo "arm-pass.sh on the unstaked board failed"; exit 1; }
AAL=$(basename "$(alane Active)")
exp=$(printf 'unstaked\t%s\t%s\tActive\t%s\t-\t%s/%s/comments/%s/index.md\n' "$AN" $AU1 "Active: worked one" "$AAL" $AU1 f2000000-0000-4000-8000-000000000011 \
  "$AN" $AU2 "Active: worked two" "$AAL" $AU2 f2000000-0000-4000-8000-000000000002 "$AN" $AU3 "Active: worked three" "$AAL" $AU3 f2000000-0000-4000-8000-000000000003)
[ "$(grep '^unstaked	' <<<"$AUO" || true)" = "$exp" ] || { echo "arm-pass.sh unstaked lines:"; echo "want:"; echo "$exp"; echo "got:"; echo "$AUO"; exit 1; }
# AU2's owner comment is unanswered: comment prints in place of arm (arming.md), then unstaked
for u in $AU1 $AU3; do [ "$(grep "	$u	" <<<"$AUO" | cut -f1 | paste -sd, -)" = "arm,unstaked" ] || { echo "want arm then unstaked for $u:"; echo "$AUO"; exit 1; }; done
[ "$(grep "	$AU2	" <<<"$AUO" | cut -f1 | paste -sd, -)" = "comment,unstaked" ] || { echo "want comment then unstaked for $AU2:"; echo "$AUO"; exit 1; }
grep -qE "^held	$AN	$AUS	" <<<"$AUO" || { echo "the staked Active card is not held:"; echo "$AUO"; exit 1; }
ok "arm-pass.sh, the incident's shape: three Active cards a session worked with no lease (comments opening Building., none START) print arm (or comment, for an unanswered owner comment) then unstaked, naming the latest agent comment with a session; none for a staked card, one at a gate, one with an ask out, or a human's, a sessionless agent's or the app's comments only"
validate "$AB" >/dev/null; ok "the unstaked fixture board validates"
# a merge comment (session exactly "merge", signed claude with a model or merge without) is no work: arm, no unstaked; a later comment
# with a real session on the same card still prints unstaked naming it
AMM=e2000000-0000-4000-8000-0000000000a1; AMN=e2000000-0000-4000-8000-0000000000a2; AMR=e2000000-0000-4000-8000-0000000000a3
acard Active $AMM "Active: merge comment with a model" 9216; acom Active $AMM f2000000-0000-4000-8000-0000000000a1 "$OLD2H" '{name: claude, kind: agent, model: x, session: "merge"}' "" "Merged the board."
acard Active $AMN "Active: merge comment, no model" 10240; acom Active $AMN f2000000-0000-4000-8000-0000000000a2 "$OLD2H" '{name: merge, kind: agent, session: "merge"}' "" "Merged the board."
acard Active $AMR "Active: merge comment then real work" 11264; acom Active $AMR f2000000-0000-4000-8000-0000000000a3 "$OLD3H" '{name: claude, kind: agent, model: x, session: "merge"}' "" "Merged the board."
acom Active $AMR f2000000-0000-4000-8000-0000000000b3 "$OLD2H" "$AWS" "" "Building."
# near misses are real sessions: `merged` (a prefix) and `Merge` (a case) print unstaked naming the comment; a real session's comment
# then a later merge comment: unstaked naming the real one
AMG=e2000000-0000-4000-8000-0000000000a4; AMC=e2000000-0000-4000-8000-0000000000a5; AMT=e2000000-0000-4000-8000-0000000000a6
acard Active $AMG "Active: session merged" 12288; acom Active $AMG f2000000-0000-4000-8000-0000000000a4 "$OLD2H" '{name: claude, kind: agent, model: x, session: "merged"}' "" "Merged the board."
acard Active $AMC "Active: session Merge" 13312; acom Active $AMC f2000000-0000-4000-8000-0000000000a5 "$OLD2H" '{name: claude, kind: agent, model: x, session: "Merge"}' "" "Merged the board."
acard Active $AMT "Active: real work then a merge comment" 14336; acom Active $AMT f2000000-0000-4000-8000-0000000000a6 "$OLD3H" "$AWS" "" "Building."
acom Active $AMT f2000000-0000-4000-8000-0000000000b6 "$OLD2H" '{name: claude, kind: agent, model: x, session: "merge"}' "" "Merged the board."
# created.by as a block map, one key a line (lint-leases.sh reads it; a value must not run on into the next key): a merge session before
# model, bare and quoted, and a healer named before kind, bare and quoted, are no work; the same shapes with a real session (S1) are work
# acomb <lane> <card> <uuid> <at> <body> <by line>...: a comment whose created.by is written as a block map
acomb() { local d at=$4 body=$5; d="$(alane "$1")/$2/comments/$3"; mkdir -p "$d"; shift 5
  { printf -- '---\nschema: 1\nkind: comment\ncreated:\n  at: %s\n  by:\n' "$at"; printf '    %s\n' "$@"; printf 'modified: {at: %s}\n---\n%s\n' "$at" "$body"; } > "$d/index.md"; }
AK1=e2000000-0000-4000-8000-0000000000a7; AK2=e2000000-0000-4000-8000-0000000000a8; AK3=e2000000-0000-4000-8000-0000000000a9; AK4=e2000000-0000-4000-8000-0000000000aa
AK5=e2000000-0000-4000-8000-0000000000ab; AK6=e2000000-0000-4000-8000-0000000000ac; AK7=e2000000-0000-4000-8000-0000000000ad
acard Active $AK1 "Active: block merge, bare" 15360; acomb Active $AK1 f2000000-0000-4000-8000-0000000000a7 "$OLD2H" "Merged the board." 'name: claude' 'kind: agent' 'session: merge' 'model: x'
acard Active $AK2 "Active: block merge, quoted" 16384; acomb Active $AK2 f2000000-0000-4000-8000-0000000000a8 "$OLD2H" "Merged the board." 'name: claude' 'kind: agent' 'session: "merge"' 'model: x'
acard Active $AK3 "Active: block healer, bare" 17408; acomb Active $AK3 f2000000-0000-4000-8000-0000000000a9 "$OLD2H" "Healed." 'name: healer' 'kind: agent' 'session: app' 'model: x'
acard Active $AK4 "Active: block healer, quoted" 18432; acomb Active $AK4 f2000000-0000-4000-8000-0000000000aa "$OLD2H" "Healed." 'name: "healer"' 'kind: agent' 'session: "app"'
acard Active $AK5 "Active: block S1, bare" 19456; acomb Active $AK5 f2000000-0000-4000-8000-0000000000ab "$OLD2H" "Building." 'name: claude' 'kind: agent' 'session: S1' 'model: x'
acard Active $AK6 "Active: block S1, quoted" 20480; acomb Active $AK6 f2000000-0000-4000-8000-0000000000ac "$OLD2H" "Building." 'name: claude' 'kind: agent' 'session: "S1"' 'model: x'
acard Active $AK7 "Active: block S1, name before kind" 21504; acomb Active $AK7 f2000000-0000-4000-8000-0000000000ad "$OLD2H" "Building." 'name: "claude"' 'kind: agent' 'session: S1'
AMO=$("$AP" "$AB") || { echo "arm-pass.sh on the merge-comment board failed"; exit 1; }
for u in $AMM $AMN $AK1 $AK2 $AK3 $AK4; do [ "$(grep "	$u	" <<<"$AMO" | cut -f1 | paste -sd, -)" = "arm" ] || { echo "want arm and no unstaked for a merge or healer comment card $u:"; echo "$AMO"; exit 1; }; done
# amwork <card> <title> <comment>: the card prints arm then unstaked naming that comment
amwork() { local x; x=$(printf 'unstaked\t%s\t%s\tActive\t%s\t-\t%s/%s/comments/%s/index.md' "$AN" "$1" "$2" "$AAL" "$1" "$3")
  { [ "$(grep "	$1	" <<<"$AMO" | cut -f1 | paste -sd, -)" = "arm,unstaked" ] && grep -qxF "$x" <<<"$AMO"; } || { echo "want arm then unstaked naming $3 for \"$2\" ($1):"; echo "$AMO"; exit 1; }; }
amwork $AMR "Active: merge comment then real work" f2000000-0000-4000-8000-0000000000b3
amwork $AMG "Active: session merged" f2000000-0000-4000-8000-0000000000a4; amwork $AMC "Active: session Merge" f2000000-0000-4000-8000-0000000000a5
amwork $AMT "Active: real work then a merge comment" f2000000-0000-4000-8000-0000000000a6
amwork $AK5 "Active: block S1, bare" f2000000-0000-4000-8000-0000000000ab; amwork $AK6 "Active: block S1, quoted" f2000000-0000-4000-8000-0000000000ac
amwork $AK7 "Active: block S1, name before kind" f2000000-0000-4000-8000-0000000000ad
ok "arm-pass.sh: a merge comment (session exactly merge, signed claude or merge, flow or block form, bare or quoted) and a block-form healer comment are no work: arm and no unstaked; a session merged or Merge, a real session before or after a merge comment, and a block-form real session each print unstaked naming that comment"
# unmarked: an ask (agent comment with the ask key) with no owner comment after it or in reply to it and no waiting on its card
AB="$T/Unmarked Pipeline.lanework"; AN="${AB##*/}"
"$SK/lanework/scripts/found-board.sh" "$AB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Unmarked --var verified=make --model smoke >/dev/null; mkguide "$AB" 130
mkguide "$AB" 130
AK1=e3000000-0000-4000-8000-000000000001; AK2=e3000000-0000-4000-8000-000000000002; AK3=e3000000-0000-4000-8000-000000000003
AK4=e3000000-0000-4000-8000-000000000004; AK5=e3000000-0000-4000-8000-000000000005; AK6=e3000000-0000-4000-8000-000000000006
AK7=e3000000-0000-4000-8000-000000000007; AK8=e3000000-0000-4000-8000-000000000008; AK9=e3000000-0000-4000-8000-000000000009
AKA=e3000000-0000-4000-8000-00000000000a; AKB=e3000000-0000-4000-8000-00000000000b; AKC=e3000000-0000-4000-8000-00000000000c; AKD=e3000000-0000-4000-8000-00000000000d
acard Ideas $AK1 "Ideas: ask, no mark" 1024; acom Ideas $AK1 f3000000-0000-4000-8000-000000000001 "$OLD2H" "$AGENT" "" "@anyone Which one?"
acard Shaping $AK2 "Shaping: ask, no mark" 1024; acom Shaping $AK2 f3000000-0000-4000-8000-000000000002 "$OLD2H" "$AGENT" "" "@anyone Which one?"
acard Ideas $AK3 "Ideas: ask, marked" 2048; acom Ideas $AK3 f3000000-0000-4000-8000-000000000003 "$OLD2H" "$AGENT" "" "@anyone Which one?"
AW_SINCE="$OLD2H" perl -0pi -e 's/\n---\nBody/\nwaiting: {for: anyone, since: $ENV{AW_SINCE}, comment: f3000000-0000-4000-8000-000000000003}\n---\nBody/' "$(alane Ideas)/$AK3/index.md"
acard Ideas $AK4 "Ideas: ask, answered later" 3072; acom Ideas $AK4 f3000000-0000-4000-8000-000000000004 "$OLD3H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AK4 f3000000-0000-4000-8000-000000000014 "$OLD2H" "$HUMAN" "" "The first."
acard Ideas $AK5 "Ideas: ask, answered by reply" 4096; acom Ideas $AK5 f3000000-0000-4000-8000-000000000005 "$OLD2H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AK5 f3000000-0000-4000-8000-000000000015 "$OLD3H" "$HUMAN" f3000000-0000-4000-8000-000000000005 "The first."
acard Ideas $AK6 "Ideas: record only" 5120; acom Ideas $AK6 f3000000-0000-4000-8000-000000000006 "$OLD2H" "$AGENT" "" "Done: see @anyone for the rest."
acard Done $AK7 "Done: ask, no mark" 1024; acom Done $AK7 f3000000-0000-4000-8000-000000000007 "$OLD2H" "$AGENT" "" "@anyone Which one?"
acard Ideas $AK8 "Ideas: first ask answered, second open" 6144; acom Ideas $AK8 f3000000-0000-4000-8000-000000000008 "$OLD3H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AK8 f3000000-0000-4000-8000-000000000018 "$OLD2H" "$HUMAN" "" "The first."; acom Ideas $AK8 f3000000-0000-4000-8000-000000000028 "$NOWS" "$AGENT" "" "@anyone And then?"
acard Ideas $AK9 "Ideas: ask, agent reply only" 7168; acom Ideas $AK9 f3000000-0000-4000-8000-000000000009 "$OLD3H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AK9 f3000000-0000-4000-8000-000000000019 "$OLD2H" "$AGENT" f3000000-0000-4000-8000-000000000009 "Withdrawn."
acard Active $AKA "Active: worked, ask, no mark" 1024; acom Active $AKA f3000000-0000-4000-8000-00000000000a "$OLD2H" "$AWS" "" "@anyone Which one?"
acard Ideas $AKB "Ideas: ask, human comment older" 8192; acom Ideas $AKB f3000000-0000-4000-8000-00000000001b "$OLD3H" "$HUMAN" "" "Hm."; acom Ideas $AKB f3000000-0000-4000-8000-00000000000b "$OLD2H" "$AGENT" "" "@anyone Which one?"
acard Ideas $AKC "Ideas: owner comment opens with a handle" 9216; acom Ideas $AKC f3000000-0000-4000-8000-00000000000c "$OLD2H" "$HUMAN" "" "@anyone note to self."
acard Ideas $AKD "Ideas: ask and human comment, same second" 10240; acom Ideas $AKD f3000000-0000-4000-8000-00000000000d "$OLD2H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AKD f3000000-0000-4000-8000-00000000001d "$OLD2H" "$HUMAN" "" "Hm."
# settled off the board: the trial'"'"'s ruling record closes an ask; a lane the actor table marks none (Rejected) is not swept for unmarked asks
AKE=e3000000-0000-4000-8000-00000000000e; AKF=e3000000-0000-4000-8000-00000000000f; AKG=e3000000-0000-4000-8000-000000000010
AKH=e3000000-0000-4000-8000-000000000011; AKI=e3000000-0000-4000-8000-000000000012; AKJ=e3000000-0000-4000-8000-000000000013
mkdir -p "$AB/e3000000-0000-4000-8000-0000000000a1"
printf -- '---\nschema: 1\nkind: lane\ntitle: "Rejected"\norder: 7168\ncreated:  {at: %s}\nmodified: {at: %s}\n---\nRejected. The owner rules a card out; it ends here.\n' "$OLD" "$OLD" > "$AB/e3000000-0000-4000-8000-0000000000a1/index.md"
TRIAL=$'**Owner ruled off the board.**\n\n> Go with the first.\n\n**Given**: the owner, in chat'
acard Ideas $AKE "Ideas: ask closed by the trial record" 11264; acom Ideas $AKE f3000000-0000-4000-8000-00000000000e "$OLD3H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AKE f3000000-0000-4000-8000-00000000001e "$OLD2H" "$AGENT" f3000000-0000-4000-8000-00000000000e "$TRIAL"
acard Rejected $AKF "Rejected: ask, no mark" 1024; acom Rejected $AKF f3000000-0000-4000-8000-00000000000f "$OLD2H" "$AGENT" "" "@anyone Which one?"
acard Ideas $AKG "Ideas: ask closed by a plain relayed ruling" 12288; acom Ideas $AKG f3000000-0000-4000-8000-000000000010 "$OLD3H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AKG f3000000-0000-4000-8000-000000000020 "$OLD2H" "$AGENT" f3000000-0000-4000-8000-000000000010 $'The owner ruled in chat: the first.\n\nGiven: the owner'
# the three small differences: a by with no kind is not the owner; an offset stamp is unreadable; a CRLF card with waiting is marked
acard Ideas $AKH "Ideas: ask, then a comment by with no kind" 13312; acom Ideas $AKH f3000000-0000-4000-8000-000000000011 "$OLD3H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AKH f3000000-0000-4000-8000-000000000021 "$OLD2H" '{name: claude}' "" "Noted."
acard Ideas $AKI "Ideas: ask stamped with an offset" 14336; acom Ideas $AKI f3000000-0000-4000-8000-000000000012 "2026-11-28T10:00:00+01:00" "$AGENT" "" "@anyone Which one?"
acard Ideas $AKJ "Ideas: CRLF card with waiting" 15360; acom Ideas $AKJ f3000000-0000-4000-8000-000000000013 "$OLD2H" "$AGENT" "" "@anyone Which one?"
AW_SINCE="$OLD2H" perl -0pi -e 's/\n---\nBody/\nwaiting: {for: anyone, since: $ENV{AW_SINCE}, comment: f3000000-0000-4000-8000-000000000013}\n---\nBody/; s/\n/\r\n/g' "$(alane Ideas)/$AKJ/index.md"
# a trial record closes an ask only when it is a real record: readable stamp, a quote with text, outside a fence, in reply to the newest ask itself
AKK=e3000000-0000-4000-8000-000000000014; AKM=e3000000-0000-4000-8000-000000000015; AKN=e3000000-0000-4000-8000-000000000016
AKP=e3000000-0000-4000-8000-000000000017; AKQ=e3000000-0000-4000-8000-000000000018; AKR=e3000000-0000-4000-8000-000000000019
AKT=e3000000-0000-4000-8000-00000000001a; AKX=e3000000-0000-4000-8000-00000000001b
mk_trial() { # <uuid-suffix> <title> <order> <reply at> <reply body>: an ask, then a reply to it by an agent
  acard Ideas "e3000000-0000-4000-8000-0000000000$1" "$2" "$3"; acom Ideas "e3000000-0000-4000-8000-0000000000$1" "f3000000-0000-4000-8000-0000000000$1" "$OLD3H" "$AGENT" "" "@anyone Which one?"
  acom Ideas "e3000000-0000-4000-8000-0000000000$1" "f3000000-0000-4000-8000-0000000001$1" "$4" "$AGENT" "f3000000-0000-4000-8000-0000000000$1" "$5"; }
mk_trial 14 "Ideas: trial record stamped with an offset" 16384 "2026-11-28T08:00:00+01:00" "$TRIAL"
mk_trial 15 "Ideas: trial record with an empty quote" 17408 "$OLD2H" $'**Owner ruled off the board.**\n\n>\n\n**Given**: the owner, in chat'
mk_trial 16 "Ideas: trial record inside a backtick fence" 18432 "$OLD2H" $'```\n> Go with the first.\n**Given**: the owner, in chat\n```'
mk_trial 19 "Ideas: trial record inside a tilde fence" 19456 "$OLD2H" $'~~~\n> Go with the first.\n**Given**: the owner, in chat\n~~~'
acard Ideas $AKP "Ideas: second ask after a trial record" 20480; acom Ideas $AKP f3000000-0000-4000-8000-000000000017 "$OLD3H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AKP f3000000-0000-4000-8000-000000000117 "$OLD2H" "$AGENT" f3000000-0000-4000-8000-000000000017 "$TRIAL"; acom Ideas $AKP f3000000-0000-4000-8000-000000000217 "$NOWS" "$AGENT" "" "@anyone And then?"
acard Ideas $AKQ "Ideas: trial record in reply to another uuid" 21504; acom Ideas $AKQ f3000000-0000-4000-8000-000000000018 "$OLD3H" "$AGENT" "" "@anyone Which one?"; acom Ideas $AKQ f3000000-0000-4000-8000-000000000118 "$OLD2H" "$AGENT" f3000000-0000-4000-8000-0000000009ff "$TRIAL"
# a stamp that is not UTC still orders the thread: it decides no ask, but it is the newest owner comment, unanswered; and the newest session comment
acard Ideas $AKT "Ideas: owner comment stamped with an offset, newest" 22528; acom Ideas $AKT f3000000-0000-4000-8000-00000000001a "$OLD3H" "$HUMAN" "" "Why?"; acom Ideas $AKT f3000000-0000-4000-8000-00000000011a "$OLD2H" "$AGENT" f3000000-0000-4000-8000-00000000001a "Because."; acom Ideas $AKT f3000000-0000-4000-8000-00000000021a "2099-01-01T00:00:00+01:00" "" "" "And now?"
acard Active $AKX "Active: worked, newer session comment stamped with an offset" 23552; acom Active $AKX f3000000-0000-4000-8000-00000000001b "$OLD3H" "$AWS" "" "Building."; acom Active $AKX f3000000-0000-4000-8000-00000000011b "2099-01-01T00:00:00+01:00" "$AWS" "" "Still building."
AKO=$("$AP" "$AB") || { echo "arm-pass.sh on the unmarked board failed"; exit 1; }
AKL=$(basename "$(alane Ideas)"); AKS=$(basename "$(alane Shaping)"); AKV=$(basename "$(alane Active)")
ukp() { printf 'unmarked\t%s\t%s\t%s\t%s\t-\t%s/%s/comments/%s/index.md\n' "$AN" "$1" "$2" "$3" "$4" "$1" "$5"; }
exp=$(ukp $AK1 Ideas "Ideas: ask, no mark" $AKL f3000000-0000-4000-8000-000000000001
  ukp $AK2 Shaping "Shaping: ask, no mark" $AKS f3000000-0000-4000-8000-000000000002
  ukp $AK8 Ideas "Ideas: first ask answered, second open" $AKL f3000000-0000-4000-8000-000000000028
  ukp $AK9 Ideas "Ideas: ask, agent reply only" $AKL f3000000-0000-4000-8000-000000000009
  ukp $AKA Active "Active: worked, ask, no mark" $AKV f3000000-0000-4000-8000-00000000000a
  ukp $AKB Ideas "Ideas: ask, human comment older" $AKL f3000000-0000-4000-8000-00000000000b
  ukp $AKD Ideas "Ideas: ask and human comment, same second" $AKL f3000000-0000-4000-8000-00000000000d
  ukp $AKG Ideas "Ideas: ask closed by a plain relayed ruling" $AKL f3000000-0000-4000-8000-000000000010
  ukp $AKH Ideas "Ideas: ask, then a comment by with no kind" $AKL f3000000-0000-4000-8000-000000000011
  ukp $AKK Ideas "Ideas: trial record stamped with an offset" $AKL f3000000-0000-4000-8000-000000000014
  ukp $AKM Ideas "Ideas: trial record with an empty quote" $AKL f3000000-0000-4000-8000-000000000015
  ukp $AKN Ideas "Ideas: trial record inside a backtick fence" $AKL f3000000-0000-4000-8000-000000000016
  ukp $AKR Ideas "Ideas: trial record inside a tilde fence" $AKL f3000000-0000-4000-8000-000000000019
  ukp $AKP Ideas "Ideas: second ask after a trial record" $AKL f3000000-0000-4000-8000-000000000217
  ukp $AKQ Ideas "Ideas: trial record in reply to another uuid" $AKL f3000000-0000-4000-8000-000000000018)
got=$(grep '^unmarked	' <<<"$AKO" | sort || true)
[ "$got" = "$(sort <<<"$exp")" ] || { echo "arm-pass.sh unmarked lines:"; echo "want:"; sort <<<"$exp"; echo "got:"; echo "$got"; exit 1; }
[ "$(grep -c '^unmarked	' <<<"$AKO")" = 15 ] || { echo "arm-pass.sh: want fifteen unmarked lines:"; echo "$AKO"; exit 1; }
ok "arm-pass.sh: an ask with no owner comment after or in reply to it and no waiting prints one unmarked line naming the ask, in any lane but Done (newest ask only; an agent's reply or a withdrawal answers nothing); marked, answered, record-only and Done print none; the trial's ruling record closes an ask (a plain relayed ruling does not), a Rejected lane is not swept, an offset stamp is unreadable, a by with no kind is no owner, a CRLF card's waiting counts"
! grep -q "^arm	$AN	$AK2	" <<<"$AKO" || { echo "unmarked card $AK2 still prints arm:"; echo "$AKO"; exit 1; }
[ "$(grep "	$AKA	" <<<"$AKO" | cut -f1 | paste -sd, -)" = "unmarked,unstaked" ] || { echo "want unmarked then unstaked for $AKA:"; echo "$AKO"; exit 1; }
AKAP=$(printf 'comment\t%s\t%s\tIdeas\tIdeas: owner comment stamped with an offset, newest\towner\t%s/%s/comments/%s/index.md' "$AN" $AKT $AKL $AKT f3000000-0000-4000-8000-00000000021a)
grep -qxF "$AKAP" <<<"$AKO" || { echo "an offset-stamped newest owner comment must still print comment:"; echo "want: $AKAP"; echo "$AKO"; exit 1; }
AKUS=$(printf 'unstaked\t%s\t%s\tActive\tActive: worked, newer session comment stamped with an offset\t-\t%s/%s/comments/%s/index.md' "$AN" $AKX $AKV $AKX f3000000-0000-4000-8000-00000000011b)
grep -qxF "$AKUS" <<<"$AKO" || { echo "unstaked must name the newest session comment whatever its stamp:"; echo "want: $AKUS"; echo "$AKO"; exit 1; }
ok "arm-pass.sh: a stamp that is not UTC still orders the thread: an offset-stamped owner comment that is newest and unanswered prints comment, and unstaked names the newest session comment"
# the none rows are read when lane titles are passed too: an open ask in Rejected still prints no unmarked line
AKT2=$("$AP" "$AB" Shaping Approved Active) || { echo "arm-pass.sh with lane titles failed"; exit 1; }
! grep -q "^unmarked	$AN	$AKF	" <<<"$AKT2" || { echo "lane titles given: Rejected still prints unmarked:"; echo "$AKT2"; exit 1; }
[ "$(grep -c '^unmarked	' <<<"$AKT2")" = 15 ] || { echo "lane titles given: want fifteen unmarked lines:"; echo "$AKT2"; exit 1; }
ok "arm-pass.sh: with lane titles passed, the none lanes of board-kinds.md are still not swept for unmarked asks"
ok "arm-pass.sh: an unmarked card in an agent lane is no arm (it waits on the owner); one with no lease worked by a session prints unmarked then unstaked"
# the lint and the arming pass name the same cards: the arming pass's unmarked cards are the lint's NO-QUOTE cards minus Done and the none lanes (Rejected)
LWO=$("$SK/work/scripts/lint-waiting-clears.sh" "$AB") || true
LWC=$(awk '$1 == "NO-QUOTE" { print $2 }' <<<"$LWO" | sort); AKC2=$(awk -F'\t' '$1 == "unmarked" { print $3 }' <<<"$AKO" | sort)
[ "$LWC" = "$(printf '%s\n%s\n%s\n' "$AKC2" "$AK7" "$AKF" | sort)" ] || { echo "lint-waiting-clears.sh and arm-pass.sh name different cards:"; echo "lint:"; echo "$LWC"; echo "arm-pass:"; echo "$AKC2"; exit 1; }
[ "$(awk 'NF == 3 && $1 == "QUOTED" { print $2 }' <<<"$LWO")" = "$AKE" ] || { echo "lint-waiting-clears.sh: want QUOTED for $AKE only:"; echo "$LWO"; exit 1; }
for u in $AKE $AKF $AKI $AKJ $AKT; do ! grep -q "^unmarked	$AN	$u	" <<<"$AKO" || { echo "arm-pass.sh prints unmarked for $u:"; echo "$AKO"; exit 1; }; done
ok "lint-waiting-clears.sh and arm-pass.sh name the same cards on one fixture (the lint also lists Done and Rejected; the trial record is QUOTED there and no unmarked line here)"
validate "$AB" >/dev/null; ok "the unmarked fixture board validates"
# the ask key: an agent comment with `ask` in its frontmatter is an ask, `unmarked` when no mark and no answer; a key-less `@` one is none
# akom <lane> <card> <id> <at> <by> <ask lines> <body>: a comment carrying the key
akom() { local d; d="$(alane "$1")/$2/comments/$3"; mkdir -p "$d"; printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n%s\n---\n%s\n' "$4" "$5" "$4" "$5" "$6" "$7" > "$d/index.md"; }
HK=$'ask:\n  for: anyone\n  options:\n    - {label: A, text: "x"}\n    - {label: B, text: "y"}'; HKB=$'ask:\n  for: anyone\n  options:\n    - {label: A, text: "x"}'
HFA=$'Which route?\n\n- A: x\n- B: y\n- Recap: Explain this in plain terms first'
H1=e4000000-0000-4000-8000-000000000001; H2=e4000000-0000-4000-8000-000000000002; H3=e4000000-0000-4000-8000-000000000003; H4=e4000000-0000-4000-8000-000000000004; H5=e4000000-0000-4000-8000-000000000005
H6=e4000000-0000-4000-8000-000000000006
acard Ideas $H1 "Ideas: keyed ask, no mark" 31744; akom Ideas $H1 f4000000-0000-4000-8000-000000000001 "$OLD2H" "$AGENT" "$HK" "Which route?"
acard Shaping $H2 "Shaping: malformed keyed ask, no mark" 32768; akom Shaping $H2 f4000000-0000-4000-8000-000000000002 "$OLD2H" "$AGENT" "$HKB" "Which route?"
acard Shaping $H3 "Shaping: handle-free body, no key" 33792; acom Shaping $H3 f4000000-0000-4000-8000-000000000003 "$OLD2H" "$AGENT" "" "$HFA"
acard Ideas $H4 "Ideas: handle-led ask, no key, no mark" 34816; ACOM_NOKEY=1 acom Ideas $H4 f4000000-0000-4000-8000-000000000004 "$OLD2H" "$AGENT" "" "@anyone Which one?"
acard Ideas $H5 "Ideas: keyed ask, answered" 35840; akom Ideas $H5 f4000000-0000-4000-8000-000000000005 "$OLD3H" "$AGENT" "$HK" "Which route?"; acom Ideas $H5 f4000000-0000-4000-8000-000000000015 "$OLD2H" "$HUMAN" "" "A."
acard Ideas $H6 "Ideas: keyed ask, offset stamp" 36864; akom Ideas $H6 f4000000-0000-4000-8000-000000000006 "2026-11-28T10:00:00+01:00" "$AGENT" "$HK" "Which route?"
hf_unm() { "$AP" "$AB" | awk -F'\t' '$1 == "unmarked" && $3 ~ /^e4000000/ { print $3 }' | sort | paste -sd, -; }
for g in none 129; do   # below the floor (lib.sh guide_floor): exit 2, nothing printed
  if [ "$g" = none ]; then rm -f "$AB/CLAUDE.md" "$AB/AGENTS.md"; else mkguide "$AB" "$g"; fi
  rc=0; out=$("$AP" "$AB" 2>"$T/err.txt") || rc=$?; [ "$rc" = 2 ] && [ -z "$out" ] && grep -q 'heal skill, then migrate' "$T/err.txt" || { echo "arm-pass.sh below the floor ($g): want exit 2 and the floor line (rc $rc): $out"; cat "$T/err.txt"; exit 1; }
done
for g in 130 131; do mkguide "$AB" "$g"; want="$H1,$H2"
  AHE=$("$AP" "$AB" 2>&1 >/dev/null || true)
  [ "$(hf_unm)" = "$want" ] && [ -z "$AHE" ] || { echo "arm-pass.sh with guide $g: want unmarked for $want, got $(hf_unm), stderr [$AHE]"; exit 1; }
  AHO=$("$AP" "$AB"); ! grep -q "^arm	$AN	$H2	" <<<"$AHO" && grep -q "^arm	$AN	$H3	" <<<"$AHO" || { echo "arm-pass.sh with guide $g: want no arm for the unmarked $H2, an arm for $H3"; exit 1; }
  LWO=$("$SK/work/scripts/lint-waiting-clears.sh" "$AB" 2>&1 || true); [ "$(awk '$1 == "NO-QUOTE" && $2 ~ /^e4000000/ { print $2 }' <<<"$LWO" | sort | paste -sd, -)" = "$want" ] || { echo "with guide $g the clear lint names other cards than arm-pass.sh:"; echo "$LWO"; exit 1; }
done
mkguide "$AB" 130
ok "arm-pass.sh: below the floor (no guide, 129) exit 2 with the floor line; at 130 and 131 an agent comment with the ask key, malformed or not, with no waiting and no answer is unmarked, as the clear lint lists it; a key-less handle-led ask is not; a handle-free body, an answered ask and an offset stamp are not; nothing on stderr"
# a leading UTF-8 byte-order mark is dropped from a comment and from a card's index.md: the file reads as it does without the mark (as the waiting-clear lint reads it)
BM1=e5000000-0000-4000-8000-000000000001; BM2=e5000000-0000-4000-8000-000000000002; BM3=e5000000-0000-4000-8000-000000000003; BM4=e5000000-0000-4000-8000-000000000004
for u in "$BM1" "$BM2" "$BM3" "$BM4"; do acard Ideas "$u" "Ideas: byte-order mark $u" 30000; done
for u in "$BM1" "$BM2" "$BM3"; do acom Ideas "$u" "f5000000-0000-4000-8000-0000000000${u: -2}" "$OLD2H" "$AGENT" "" "@anyone Which one?"; done
acom Ideas "$BM4" f5000000-0000-4000-8000-000000000004 "$OLD2H" "" "" "Why?"
# BM1: plain ask; BM2: the ask comment has the mark; BM3: the ask comment and the card's index.md carry the mark, and the card waits; BM4: an owner comment with the mark
bomify "$(alane Ideas)/$BM2/comments/f5000000-0000-4000-8000-000000000002/index.md"
bomify "$(alane Ideas)/$BM3/comments/f5000000-0000-4000-8000-000000000003/index.md"
bomify "$(alane Ideas)/$BM4/comments/f5000000-0000-4000-8000-000000000004/index.md"
AW_SINCE="$OLD2H" perl -0pi -e 's/\n---\nBody/\nwaiting: {for: anyone, since: $ENV{AW_SINCE}, comment: f5000000-0000-4000-8000-000000000003}\n---\nBody/' "$(alane Ideas)/$BM3/index.md"
bomify "$(alane Ideas)/$BM3/index.md"
head -c 3 "$(alane Ideas)/$BM3/index.md" | cmp -s - <(printf '\357\273\277') || { echo "bomify did not write a mark"; exit 1; }
AMO=$("$AP" "$AB") || { echo "arm-pass.sh on the byte-order-mark cards failed"; exit 1; }
bml() { grep "	$1	" <<<"$AMO" | cut -f1,7 | paste -sd, - | sed -E 's#[^,	]*/comments/##g'; }
[ "$(bml "$BM1")" = "$(bml "$BM2" | sed "s/$BM2/$BM1/;s/f5000000-0000-4000-8000-000000000002/f5000000-0000-4000-8000-000000000001/")" ] \
  || { echo "arm-pass.sh: a marked ask comment reads unlike the same one without: [$(bml "$BM1")] vs [$(bml "$BM2")]"; exit 1; }
[ "$(bml "$BM1")" = "unmarked	f5000000-0000-4000-8000-000000000001/index.md" ] || { echo "BM1: want unmarked, got [$(bml "$BM1")]"; exit 1; }
[ -z "$(bml "$BM3")" ] || { echo "BM3: a marked card with waiting still prints [$(bml "$BM3")]"; exit 1; }
AMOC=$(LC_ALL=C "$AP" "$AB") || { echo "arm-pass.sh under LC_ALL=C on the byte-order-mark cards failed"; exit 1; }   # a UTF-8 locale's awk compares "---" by collation and ignores the mark: only the C locale pins has_waiting
[ -z "$(grep "	$BM3	" <<<"$AMOC")" ] || { echo "BM3 under LC_ALL=C: a marked card with waiting still prints:"; grep "	$BM3	" <<<"$AMOC"; exit 1; }
[ "$(bml "$BM4")" = "comment	f5000000-0000-4000-8000-000000000004/index.md" ] || { echo "BM4: want a comment line for a marked owner comment, got [$(bml "$BM4")]"; exit 1; }
ok "arm-pass.sh: a leading byte-order mark on a comment or on a card's index.md reads as the file without it (a marked ask is unmarked as an unmarked-file ask is; a marked card with waiting is marked; a marked owner comment is a comment line)"
# kind read as the app reads it (IntegrityRules.isHuman): trimmed of spaces and tabs, lowercased. An ask with waiting removed and an answer in reply to it
KB="$T/Kind Case Pipeline.lanework"; KN="${KB##*/}"
"$SK/lanework/scripts/found-board.sh" "$KB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=ArmKind --var verified=make --model smoke >/dev/null; mkguide "$KB" 130
KLANE=$(dirname "$(lane_of "$KB" Issues)"); KC=e2000000-0000-4000-8000-000000000001; KQ=f2000000-0000-4000-8000-000000000001; KR=f2000000-0000-4000-8000-000000000002
mkdir -p "$KLANE/$KC/comments/$KQ" "$KLANE/$KC/comments/$KR"
printf -- '---\nschema: 1\nkind: card\ntitle: "Kind case"\norder: 1024\ncreated:  {at: %s}\nmodified: {at: %s}\n---\nBody.\n' "$OLD" "$OLD" > "$KLANE/$KC/index.md"
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: %s}\nask:\n  for: anyone\n---\nWhich route?\n' "$OLD2H" "$AGENT" > "$KLANE/$KC/comments/$KQ/index.md"
for kv in '"Human"' '" human "' 'HUMAN' "'Human'" $'"\thuman"'; do
  printf -- '---\nschema: 1\nkind: comment\nin-reply-to: %s\ncreated:  {at: %s, by: {name: Bob, kind: %s}}\n---\nA.\n' "$KQ" "$NOWS" "$kv" > "$KLANE/$KC/comments/$KR/index.md"
  out=$("$AP" "$KB"); grep -q "^comment	$KN	$KC	" <<<"$out" && ! grep -q "^unmarked	$KN	$KC	" <<<"$out" || { echo "arm-pass.sh, answer stamped kind: $kv: want comment and no unmarked:"; echo "$out"; exit 1; }
done
for kv in robot agent; do
  printf -- '---\nschema: 1\nkind: comment\nin-reply-to: %s\ncreated:  {at: %s, by: {name: Bob, kind: %s}}\n---\nA.\n' "$KQ" "$NOWS" "$kv" > "$KLANE/$KC/comments/$KR/index.md"
  out=$("$AP" "$KB"); grep -q "^unmarked	$KN	$KC	" <<<"$out" && ! grep -q "^comment	$KN	$KC	" <<<"$out" || { echo "arm-pass.sh, answer stamped kind: $kv: want unmarked and no comment:"; echo "$out"; exit 1; }
done
# block-form created.by with kind not last (the value ends at its own end), and a value that only starts with human
for kv in human '"Human"'; do
  printf -- '---\nschema: 1\nkind: comment\nin-reply-to: %s\ncreated:\n  at: %s\n  by:\n    name: Bob\n    kind: %s\n    session: s1\n---\nA.\n' "$KQ" "$NOWS" "$kv" > "$KLANE/$KC/comments/$KR/index.md"
  out=$("$AP" "$KB"); grep -q "^comment	$KN	$KC	" <<<"$out" && ! grep -q "^unmarked	$KN	$KC	" <<<"$out" || { echo "arm-pass.sh, block-form by, kind: $kv before session: want comment and no unmarked:"; echo "$out"; exit 1; }
done
for kv in human-bot human2 '"human x"'; do
  printf -- '---\nschema: 1\nkind: comment\nin-reply-to: %s\ncreated:  {at: %s, by: {name: Bob, kind: %s}}\n---\nA.\n' "$KQ" "$NOWS" "$kv" > "$KLANE/$KC/comments/$KR/index.md"
  out=$("$AP" "$KB"); grep -q "^unmarked	$KN	$KC	" <<<"$out" && ! grep -q "^comment	$KN	$KC	" <<<"$out" || { echo "arm-pass.sh, answer stamped kind: $kv: want unmarked and no comment:"; echo "$out"; exit 1; }
done
ok "arm-pass.sh reads a comment's kind as the app does: Human, ' human ', HUMAN, 'Human' and a tab-led human, block-form by with kind before session are the owner's (comment, no unmarked); robot, agent, human-bot, human2 and 'human x' are not (unmarked)"
# lib.sh by_kind: the shapes of sec_lint_waiting's BKY (the owner's) and BKN (not), each under LC_ALL=C and en_US.UTF-8
AKY=('by:\n    name: Bob\n    kind: human # me\n' 'by:\n    name: Bob\n    kind: human\t# me\n' 'by:\n    kind: human\n    v2: x\n    name: Bob\n' 'by:\n    name: Bob\n    kind: human\n    v2: x\n'
  'by: {name: Bob, kind: "human\302\240"}\n' 'by: {name: Bob, kind: "\343\200\200human"}\n' 'by: {name: Bob, kind: human\342\200\257}\n')
AKN=('by:\n    name: Bob\n    kind: human#me\n' 'by: {name: Bob, kind: "human\302"}\n' 'by: {name: Bob, kind: "human\240"}\n')
AKY+=('by:\n    name: Bob\n    kind: human\n    "q": y\n' 'by:\n    name: Bob\n    kind: human\n    \047q\047: y\n' 'by:\n    name: Bob\n    kind: human\n    .x: y\n'
  'by:\n    name: Bob\n    "kind": human\n' 'by:\n    name: Bob\n    \047kind\047: human\n' 'by: {subkind: robot, kind: human}\n')
AKN+=('by: {name: Bob, kind:human}\n' 'by:\n    name: Bob\n    kind:human\n' 'by: {name: Bob, kind: human x:y}\n')
# ak_arm <locale> <by lines> <want line kind> <unwanted line kind>
ak_arm() { local out; printf -- "---\nschema: 1\nkind: comment\nin-reply-to: $KQ\ncreated:\n  at: $NOWS\n  $2---\nA.\n" > "$KLANE/$KC/comments/$KR/index.md"
  out=$(LC_ALL=$1 "$AP" "$KB"); grep -q "^$3	$KN	$KC	" <<<"$out" && ! grep -q "^$4	$KN	$KC	" <<<"$out" || { echo "arm-pass.sh under LC_ALL=$1, answer [$2]: want $3 and no $4:"; echo "$out"; exit 1; }; }
for loc in C en_US.UTF-8; do
  for kv in "${AKY[@]}"; do ak_arm $loc "$kv" comment unmarked; done
  for kv in "${AKN[@]}"; do ak_arm $loc "$kv" unmarked comment; done
done
# rows are bytes now (by_kind under LC_ALL=C): a comment byte that is not UTF-8, in a first body line or a session, in an earlier lane, must not stop the sweep under a UTF-8 locale
ak_arm C "${AKN[0]}" unmarked comment   # the Issues card: an unanswered ask
AKB=e2000000-0000-4000-8000-000000000002; AKL=$(dirname "$(lane_of "$KB" Ideas)"); mkdir -p "$AKL/$AKB/comments/f2000000-0000-4000-8000-000000000003" "$AKL/$AKB/comments/f2000000-0000-4000-8000-000000000004"
printf -- '---\nschema: 1\nkind: card\ntitle: "Bad byte"\norder: 1024\ncreated:  {at: %s}\nmodified: {at: %s}\n---\nBody.\n' "$OLD" "$OLD" > "$AKL/$AKB/index.md"
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: %s}\n---\nCaf\351 note.\n' "$OLD2H" "$AGENT" > "$AKL/$AKB/comments/f2000000-0000-4000-8000-000000000003/index.md"
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: {name: claude, kind: agent, model: x, session: "s\351"}}\n---\nNote.\n' "$OLD3H" > "$AKL/$AKB/comments/f2000000-0000-4000-8000-000000000004/index.md"
for loc in en_US.UTF-8 C; do
  rc=0; out=$(LC_ALL=$loc "$AP" "$KB" 2>&1) || rc=$?
  [ "$rc" -eq 0 ] && grep -q "^unmarked	$KN	$KC	" <<<"$out" || { echo "arm-pass.sh under LC_ALL=$loc, a non-UTF-8 byte in an earlier lane's comments: want exit 0 and the later lane's unmarked row, got $rc:"; echo "$out"; exit 1; }
done
rm -rf "${AKL:?}/$AKB"
ok "arm-pass.sh (lib.sh by_kind), under LC_ALL=C and en_US.UTF-8, a non-UTF-8 byte in an earlier lane's comment body or session stops nothing (exit 0, the later unmarked row): block-form kind: human # me and human<tab># me, a v2: key after kind (name before or after), a no-break space in the quotes, a leading ideographic and a trailing narrow no-break space are the owner's (comment, no unmarked), as are a quoted or dotted next key, a quoted kind key and subkind before kind; human#me, half a no-break space, kind:human with no blank (flow and block) and kind: human x:y are not (unmarked)"
# one line-end and key rule in lib.sh fm_value, fm_last, fm_title and read-board.sh: a CR before a LF dropped, blanks before the colon, a key in quotes
CRB="$T/Readers Pipeline.lanework"; "$SK/lanework/scripts/found-board.sh" "$CRB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Readers --var verified=make --model smoke >/dev/null; mkguide "$CRB" 130
CRS=$(dirname "$(lane_of "$CRB" Shaping)")
crcard() { mkdir -p "$CRS/$1"; printf -- '---\nschema: 1\nkind: card\n%s\ncreated:  {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' "$2" > "$CRS/$1/index.md"; }
CR1=c2000001-0000-4000-8000-000000000001; CR2=c2000002-0000-4000-8000-000000000002; CR3=c2000003-0000-4000-8000-000000000003; CR4=c2000004-0000-4000-8000-000000000004; CR5=c2000005-0000-4000-8000-000000000005
crcard $CR1 $'title: Crlf\norder: 500\norder: 100'; perl -pi -e 's/\n/\r\n/' "$CRS/$CR1/index.md"
crcard $CR2 $'title: A\ntitle : B\norder: 200'; crcard $CR3 $'title: Spaced order\norder : 30'
crcard $CR4 $'"title": Quoted\n"order": 40'; crcard $CR5 $'\'title\': Single\n\'order\': 60'
validate "$CRB" >/dev/null || { echo "the readers fixture board does not validate"; exit 1; }
# crsame <card> <order> <title>: read-board.sh, arm-pass.sh and the lib.sh readers print that order and title
crsame() { local f="$CRS/$1/index.md" rb ap
  rb=$("$RBS" "$CRB" | grep -E "  \[${1:0:8}\]\$" | sed -E 's/^ +//; s/ +/|/; s/  \[[0-9a-f]{8}\]$//'); ap=$("$SK/watch/scripts/arm-pass.sh" "$CRB" | awk -F'\t' -v c="$1" '$3 == c { print $5 }')   # awk reads to the end: an early exit would break the pipe
  [ "$rb" = "$2|$3" ] && [ "$ap" = "$3" ] && [ "$(rlv fm_title "$f")" = "$3" ] && [ "$(rlv fm_last "$f" order)" = "$2" ] \
    || { echo "card ${1:0:8}: want [$2|$3]; read-board.sh [$rb], arm-pass.sh title [$ap], fm_title [$(rlv fm_title "$f")], fm_last order [$(rlv fm_last "$f" order)]"; exit 1; }; }
crsame $CR1 100 Crlf; ok "a CRLF card with two order lines and a CRLF title read the same in read-board.sh, arm-pass.sh, fm_title and fm_last"
crsame $CR2 200 B; ok "title : B after title: A reads B in read-board.sh, arm-pass.sh and fm_title"
crsame $CR3 30 "Spaced order"; [ "$(rlv fm_value "$CRS/$CR3/index.md" order)" = 30 ] || { echo "fm_value on order : 30: [$(rlv fm_value "$CRS/$CR3/index.md" order)]"; exit 1; }
ok "order : N reads as N in read-board.sh, fm_value and fm_last"
crsame $CR4 40 Quoted; crsame $CR5 60 Single; [ "$(rlv fm_value "$CRS/$CR4/index.md" title)" = Quoted ] && [ "$(rlv fm_value "$CRS/$CR5/index.md" order)" = 60 ] || { echo "fm_value on a quoted key"; exit 1; }
ok "a key in double or single quotes reads as the bare key in read-board.sh, arm-pass.sh and the lib.sh readers"
CRO=$("$SK/watch/scripts/arm-pass.sh" "$CRB" | awk -F'\t' '$1 == "arm" && $4 == "Shaping" { printf "%s ", substr($3, 1, 8) }')
[ "$CRO" = "c2000003 c2000004 c2000005 c2000001 c2000002 " ] && [ "$CRO" = "$("$RBS" "$CRB" | sed -n '/^== Shaping/,/^== /p' | grep -oE '\[[0-9a-f]{8}\]' | tr -d '[]' | tr '\n' ' ')" ] \
  || { echo "arm-pass.sh and read-board.sh card order across the key shapes: arm-pass.sh [$CRO]"; exit 1; }
ok "arm-pass.sh lists the CRLF, spaced-key and quoted-key cards in read-board.sh's order"
# the Python mirror of fm_value: a card its parser cannot read (the frontmatter never closes)
CR6=c2000006-0000-4000-8000-000000000006; mkdir -p "$CRS/$CR6"; printf -- '---\r\nschema: 1\r\nkind: card\r\n"title" : Mirror\r\norder : 70\r\n' > "$CRS/$CR6/index.md"
python3 -B - "$SK/lanework/scripts/heal-board.py" "$CRS/$CR6/index.md" <<'PY' || { echo "the mirror case's card parses: it does not reach the Python fm_value"; exit 1; }
import importlib.util, sys
spec = importlib.util.spec_from_file_location("hb", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
try: hb.Doc(sys.argv[2])
except Exception: sys.exit(0)
sys.exit(1)
PY
crsame $CR6 70 Mirror
# an Add Context click (human or no by, the fixed body, in reply to an agent comment with no ask key) still prints comment, but covers no ask: unmarked
AB="$T/Context Pipeline.lanework"; AN="${AB##*/}"
"$SK/lanework/scripts/found-board.sh" "$AB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Context --var verified=make --model smoke >/dev/null; mkguide "$AB" 130
mkguide "$AB" 130
CK='Context: Add the context this record leaves out'; CBOM=$(printf '\xef\xbb\xbf'); CT1=$(date -u -v-1H +%FT%TZ)
# ctxcard <n> <title>: an Ideas card with a keyed ask (f5..1), an agent record in reply to it (f5..2) and a human comment (f5..3), all in reply order
ctxcard() { acard Ideas "e5000000-0000-4000-8000-00000000000$1" "$2" "$((1024 * $1))"; akom Ideas "e5000000-0000-4000-8000-00000000000$1" "f500000$1-0000-4000-8000-000000000001" "$OLD3H" "$AGENT" "$HK" "Which route?"
  acom Ideas "e5000000-0000-4000-8000-00000000000$1" "f500000$1-0000-4000-8000-000000000002" "$OLD2H" "$AGENT" "" "What the ask left out."; }
# ctxclick <n> <by or ""> <in-reply-to> <body> [<before the frontmatter>]: the click, written by hand so a mark or a missing by can be given
ctxclick() { local d; d="$(alane Ideas)/e5000000-0000-4000-8000-00000000000$1/comments/f500000$1-0000-4000-8000-000000000003"; mkdir -p "$d"
  printf -- '%s---\nschema: 1\nkind: comment\n%screated:  {at: %s%s}\nmodified: {at: %s%s}\n---\n%b' "${5:-}" "${3:+in-reply-to: $3
}" "$CT1" "${2:+, by: $2}" "$CT1" "${2:+, by: $2}" "$4" > "$d/index.md"; }
for n in 1 2 3 4 5 6 7 8; do ctxcard $n "Context $n"; done
R2="f500000%s-0000-4000-8000-000000000002"; R1="f500000%s-0000-4000-8000-000000000001"
ctxclick 1 "$HUMAN" "$(printf "$R2" 1)" "$CK\n"                                  # the click
ctxclick 2 "$HUMAN" "$(printf "$R1" 2)" "$CK\n"                                  # in reply to the ask itself
acom Ideas e5000000-0000-4000-8000-000000000003 f5000003-0000-4000-8000-000000000009 "$OLD2H" "$HUMAN" "" "Hm."
ctxclick 3 "$HUMAN" f5000003-0000-4000-8000-000000000009 "$CK\n"                 # in reply to a human comment
ctxclick 4 "$HUMAN" "" "$CK\n"                                                   # at the top level
ctxclick 5 "" "$(printf "$R2" 5)" "$CK\n\n\n\n" "$CBOM"                          # no by, a mark before the frontmatter, trailing blank lines
ctxclick 6 "$HUMAN" "$(printf "$R2" 6)" "$CK extra\n"                            # one extra word
ctxclick 7 "$HUMAN" "$(printf "$R2" 7)" "\n  $CK  \n"                            # blank space around it
ctxclick 8 "$HUMAN" "$(printf "$R2" 8)" "$CBOM$CK\n"                             # a mark before the body
CXO=$("$AP" "$AB") || { echo "arm-pass.sh on the Add Context board failed"; exit 1; }
cxid() { printf 'e5000000-0000-4000-8000-00000000000%s' "$1"; }
for n in 1 5 7 8; do
  grep -q "^unmarked	$AN	$(cxid $n)	" <<<"$CXO" && grep -q "^comment	$AN	$(cxid $n)	" <<<"$CXO" || { echo "arm-pass.sh: an Add Context click on card $n: want comment and unmarked:"; echo "$CXO"; exit 1; }
done
for n in 2 3 4 6; do
  ! grep -q "^unmarked	$AN	$(cxid $n)	" <<<"$CXO" || { echo "arm-pass.sh: card $n (not a click) must not print unmarked:"; echo "$CXO"; exit 1; }
done
ok "arm-pass.sh: an Add Context click on a record (a mark, no by, blank space round it all read) prints comment and unmarked; the same body in reply to the ask or to a human comment, at the top level, or with an extra word covers the ask (no unmarked)"
CXL=$("$SK/work/scripts/lint-waiting-clears.sh" "$AB" || true)
[ "$(awk '$1 == "NO-QUOTE" { print $2 }' <<<"$CXL" | sort)" = "$(awk -F'\t' '$1 == "unmarked" { print $3 }' <<<"$CXO" | sort)" ] && [ "$(grep -c '^unmarked	' <<<"$CXO")" = 4 ] || { echo "lint-waiting-clears.sh and arm-pass.sh disagree on the Add Context board:"; echo "$CXL"; echo "$CXO"; exit 1; }
ok "lint-waiting-clears.sh and arm-pass.sh name the same four cards on the Add Context board"
ok "read-board.sh's Python fm_value, on a card its parser cannot read (CRLF, a quoted and a spaced key), prints what the lib.sh readers print"
# a waiting key spelled `waiting :` or "waiting": (flow or block) is a mark: no unmarked line for its ask, no unstaked line for its worked card
AB="$T/Spelled Pipeline.lanework"; AN="${AB##*/}"
"$SK/lanework/scripts/found-board.sh" "$AB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Spelled --var verified=make --model smoke >/dev/null; mkguide "$AB" 130
AWS='{name: claude, kind: agent, model: x, session: "Lanework Pitwall"}'; SPAF=""; spn=0
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block' plain; do
  spn=$((spn + 1)); read -r sps spf <<<"$v"
  SU=e6000000-0000-4000-8000-00000000000$spn; SW=e6000000-0000-4000-8000-0000000000a$spn
  acard Ideas $SU "Ideas: ask, waiting $v" $((spn * 1024)); acom Ideas $SU f6000000-0000-4000-8000-00000000000$spn "$OLD2H" "$AGENT" "" "@anyone Which one?"
  AW_SINCE="$OLD2H" AW_C=f6000000-0000-4000-8000-00000000000$spn perl -0pi -e 's/\n---\nBody/\nwaiting: {for: anyone, since: $ENV{AW_SINCE}, comment: $ENV{AW_C}}\n---\nBody/' "$(alane Ideas)/$SU/index.md"
  acard Active $SW "Active: worked, asked, waiting $v" $((spn * 1024)); acom Active $SW f6000000-0000-4000-8000-0000000000a$spn "$OLD2H" "$AWS" "" "@kim Which one?"
  AW_SINCE="$OLD2H" AW_C=f6000000-0000-4000-8000-0000000000a$spn perl -0pi -e 's/\n---\nBody/\nwaiting: {for: kim, since: $ENV{AW_SINCE}, comment: $ENV{AW_C}}\n---\nBody/' "$(alane Active)/$SW/index.md"
  [ "$v" = plain ] || { sp_key "$(alane Ideas)/$SU/index.md" waiting "$sps" "$spf"; sp_key "$(alane Active)/$SW/index.md" waiting "$sps" "$spf"; }
done
validate "$AB" >/dev/null || SPAF="${SPAF}the board does not validate"$'\n'
SPO=$("$AP" "$AB") || { echo "arm-pass.sh on the spelled-waiting board failed"; exit 1; }
for spn in 1 2 3 4 5; do
  ! grep -q "^unmarked	$AN	e6000000-0000-4000-8000-00000000000$spn	" <<<"$SPO" || SPAF="${SPAF}card $spn: a waiting key marks its ask, yet unmarked is printed"$'\n'
  ! grep -q "^unstaked	$AN	e6000000-0000-4000-8000-0000000000a$spn	" <<<"$SPO" || SPAF="${SPAF}card $spn: a waiting key marks its worked card, yet unstaked is printed"$'\n'
done
[ -z "$SPAF" ] || { echo "arm-pass.sh over spelled waiting keys:"; printf '%s' "$SPAF"; echo "$SPO"; exit 1; }
ok "arm-pass.sh reads a waiting key spelled with a space or quoted (flow or block) as the plain key: its ask is no unmarked line, its worked card no unstaked line"
}

sec_by_read() {
# lib.sh by_read: one table of created.by shapes (expected values written from the YAML reading), three checks a row: the reader called
# directly (session|name|garbled, shown through show_name; empty = no value), arm-pass.sh's unstaked line and lint-leases.sh's worked
# without a lease line (W: both print one, N: neither); the scripts under LC_ALL=C and en_US.UTF-8. Every card sits in Active, no lease.
RB="$T/ByRead Pipeline.lanework"
"$SK/lanework/scripts/found-board.sh" "$RB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=ByRead --var verified=make --model smoke >/dev/null; mkguide "$RB" 130
RBL=$(dirname "$(lane_of "$RB" Active)"); RBN=0; RBA=2026-10-01T00:00:00Z; : > "$T/br.rows"; mkdir -p "$T/br.blk"
# brow <want, direct> <W|N> <the created lines>: a card in Active with one comment, created written as given
brow() { local id; RBN=$((RBN + 1)); id=$(printf 'b0000000-0000-4000-8000-%012d' "$RBN"); mkdir -p "$RBL/$id/comments/c${id#b}"
  printf -- '---\nschema: 1\nkind: card\ntitle: "Row %s"\norder: %s\ncreated:  {at: %s}\nmodified: {at: %s}\n---\nBody.\n' "$RBN" "$RBN" "$RBA" "$RBA" > "$RBL/$id/index.md"
  printf -- '---\nschema: 1\nkind: comment\n%s\n---\nBuilding.\n' "$3" > "$RBL/$id/comments/c${id#b}/index.md"
  printf '%s' "$3" > "$T/br.blk/$RBN"; printf '%s\t%s\t%s\t%s\n' "$RBN" "$id" "$2" "$1" >> "$T/br.rows"; }
bf() { brow "$1" "$2" "created: {at: $RBA, by: $3}"; }   # flow
bb() { local w=$1 v=$2 l b="created:"$'\n'"  at: $RBA"$'\n'"  by:"; shift 2; for l in "$@"; do b="$b"$'\n'"    $l"; done; brow "$w" "$v" "$b"; }   # block
bf 'merge|claude|0' N '{name: claude, kind: agent, model: x, session: "merge" }'
bf 'merge"|claude|0' W '{name: claude, kind: agent, model: x, session: merge"}'
bb 'merge|claude|0' N 'name: claude' 'kind: agent' 'session: "merge"   ' '' '  '
bb 'merge|claude|0' N 'name: claude' 'kind: agent' 'session: "merge" # c'
bb 'merge|claude|0' N 'name: claude' 'kind: agent' 'session: merge # c'
bf 'merge x:y|claude|0' W '{name: claude, kind: agent, model: x, session: merge x:y}'
bb 'merge x:y|claude|0' W 'name: claude' 'kind: agent' 'session: merge x:y'
bb 'fix: a|claude|1' W 'name: claude' 'kind: agent' 'session: fix: a'
bf 'merge|x|claude|0' W '{name: claude, kind: agent, model: x, session: merge|x}'
bf 'me"rge|claude|0' W '{name: claude, kind: agent, model: x, session: "me\"rge"}'
bf "it's|claude|0" W "{name: claude, kind: agent, model: x, session: 'it''s'}"
bf 'a|b|claude|0' W '{name: claude, kind: agent, model: x, session: "a|b"}'
bb 'ab cd|claude|0' W 'name: claude' 'kind: agent' 'session: "ab' '  cd"'
bb 'ab|claude|0' W 'name: claude' 'kind: agent' 'session: ab' '  cd'
bf 's1|a session: merge|0' W '{name: "a session: merge", kind: agent, session: s1}'
bf 's1|claude|0' W '{name: claude, kind: agent, model: x, "session": "s1"}'
bf '|claude|0' N '{name: claude, kind: agent, model: x, session:abc}'
bf 's1|healer|0' N '{name: "healer" , kind: agent, session: s1}'
bf 's1|board|0' N '{kind: agent, session: s1, name: "board" ,}'
bf 's1|healer"|0' W '{name: healer", kind: agent, session: s1}'
bb 's1|board|0' N 'kind: agent' 'session: s1' 'name: board'
bb 's1|healer|0' N 'name: healer # c' 'kind: agent' 'session: s1'
bb 's1|board|0' N 'name: board # c' 'kind: agent' 'session: s1'
bf 's1|healer|0' N '{"name": healer, kind: agent, session: s1}'
# text after a closing quote; session beside by, in a map under by, by as a bare name; the many-line stamp; a byte that is not UTF-8
bf '"merge" x|claude|1' W '{name: claude, kind: agent, model: x, session: "merge" x}'
brow '|claude|0' N "created: {at: $RBA, session: s1, by: {name: claude, kind: agent, model: x}}"
bf '|claude|0' N '{name: claude, kind: agent, model: x, via: {session: s1}}'
brow '||0' N "created:"$'\n'"  at: $RBA"$'\n'"  by: claude"$'\n'"  kind: agent"$'\n'"  session: s1"
bb 'S-block|claude|0' W 'name: claude' 'kind: agent' 'model: x' 'session: S-block'
bf $'s\351|claude|0' W $'{name: claude, kind: agent, model: x, session: "s\351"}'
# a key written twice, both orders; a quote never closed; no value: ~, null, ""
bf 'merge\ns1|claude|1' W '{name: claude, kind: agent, model: x, session: merge, session: s1}'
bf 's1\nmerge|claude|1' W '{name: claude, kind: agent, model: x, session: s1, session: merge}'
bb '"merge|claude|1' W 'name: claude' 'kind: agent' 'session: "merge'
bf '|claude|0' N '{name: claude, kind: agent, model: x, session: ~}'
bb '|claude|0' N 'name: claude' 'kind: agent' 'session: null'
bf '|claude|0' N '{name: claude, kind: agent, model: x, session: ""}'
# the value on the line below its key; a list or a map is no session. An anchor before by: a bare value holding `: `, garbled, so the block
# decides (work, as YAML reads it); an anchor before created: no map read (a limit: YAML reads s1)
bb 's1|claude|0' W 'name: claude' 'kind: agent' 'session:' '  s1'
bb 'merge|claude|0' N 'name: claude' 'kind: agent' 'session:' '  merge'
bf '|claude|0' N '{name: claude, kind: agent, model: x, session: [a, b]}'
bf '|claude|0' N '{name: claude, kind: agent, model: x, session: {a: b}}'
bf 'session: s1}}||1' W '&b {name: claude, kind: agent, model: x, session: s1}'
bf 'session: "merge"}}||1' W '&b {name: claude, kind: agent, model: x, session: "merge"}'   # a departure: YAML reads merge, the exception
brow '||0' N "created: &a {at: $RBA, by: {name: claude, kind: agent, model: x, session: s1}}"
# garbled stamps are judged from the block as written: work when it holds a session key and its kind is not human. An unclosed quote on
# name, model, kind, a single-quoted name, a \" before a comma; block: a quote closed by a later line, a key one deeper, by one deeper than
# at, an unclosed quote on at. No session key, or human: not work
bf 'session: "s1"}}|"claude, kind: agent, model: x, session: "s1"|1' W '{name: "claude, kind: agent, model: x, session: "s1"}'
bf 'session: "s1"}}|claude|1' W '{name: claude, kind: agent, model: "x, session: "s1"}'
bf 'session: "s1"}}|claude|1' W '{name: claude, kind: "agent, model: x, session: "s1"}'
bf "session: \"s1\"}}|'it''s, kind: agent, model: x, session: \"s1\"}}|1" W "{name: 'it''s, kind: agent, model: x, session: \"s1\"}"
bf 'session: "s1"}}|"claude\\", kind: agent, model: x, session: "s1"|1' W '{name: "claude\", kind: agent, model: x, session: "s1"}'
bb 's1|"claude\n    kind: agent\n    model: "x"|1' W 'name: "claude' 'kind: agent' 'model: "x"' 'session: s1'
bb 's1|claude|1' W 'name: claude' ' kind: agent' 'session: s1'
brow 'session: s1||1' W "created:"$'\n'"  at: $RBA"$'\n'"   by:"$'\n'"    name: claude"$'\n'"    kind: agent"$'\n'"    session: s1"
brow 'session: s1}}||1' W "created: {at: \"$RBA, by: {name: claude, kind: agent, model: x, session: s1}}"
bf '|"claude, kind: agent}}|1' N '{name: "claude, kind: agent}'
bf 'session: s1}}|"kim, kind: human, session: s1}}|1' N '{name: "kim, kind: human, session: s1}'
# by_of shapes: a trailing blank, a tab; by as a block sequence; block scalars (the indicator is the value: >- then merge counts, a limit)
bf 'merge |claude|0' W '{name: claude, kind: agent, model: x, session: "merge "}'
bf 'a\tb|claude|0' W $'{name: claude, kind: agent, model: x, session: "a\tb"}'
brow '||0' N "created:"$'\n'"  at: $RBA"$'\n'"  by:"$'\n'"    - name: claude"$'\n'"      kind: agent"$'\n'"      session: s1"
bb '||claude|0' W 'name: claude' 'kind: agent' 'session: |' '  s1'
bb '>-|claude|0' W 'name: claude' 'kind: agent' 'session: >-' '  merge'
# created written twice: both scripts hand the reader the last block (the verdict); the reader on both blocks reads the first (direct)
brow 'merge|claude|0' W "created: {at: $RBA, by: {name: claude, kind: agent, model: x, session: merge}}"$'\n'"created: {at: $RBA, by: {name: claude, kind: agent, model: x, session: s1}}"
brow 's1|claude|0' N "created: {at: $RBA, by: {name: claude, kind: agent, model: x, session: s1}}"$'\n'"created: {at: $RBA, by: {name: claude, kind: agent, model: x, session: merge}}"
# kind, from by_kind: a block comment after agent, no blank after the colon, a name holding kind:, a capital
bb 's1|claude|0' W 'name: claude' 'kind: agent # c' 'session: s1'
bf 's1|claude|0' N '{name: claude, kind:agent, session: s1}'
bf 's1|x kind: human|0' W '{name: "x kind: human", kind: agent, model: x, session: s1}'
bf 's1|claude|0' W '{name: claude, kind: Agent, session: s1}'
bf 's1|kim|0' N '{name: kim, kind: human, session: s1}'
# the writers: by_of (an escaped quote), the merge skill's two comments, the app's owner comment and move receipt
bf 'a"b|claude|0' W '{name: claude, kind: agent, model: claude-x, session: "a\"b"}'
bf 'merge|claude|0' N '{name: claude, kind: agent, model: m, session: "merge"}'
bf 'merge|merge|0' N '{name: merge, kind: agent, session: "merge"}'
bf '|Rouslan Z|0' N '{name: "Rouslan Z", kind: "human"}'
bf '|board|0' N '{name: board, kind: agent}'
# the reader called directly, under LC_ALL=C as every caller splices it
while IFS=$'\t' read -r n id verdict want; do
  got=$(LW_BLK=$(cat "$T/br.blk/$n") bash -c '. "$1"; LC_ALL=C awk "$SHOW_NAME_AWK$BY_KIND_AWK${BY_READ_AWK:-}"'"'"'BEGIN { by_read(ENVIRON["LW_BLK"]); printf "%s|%s|%d", show_name(by_ses), show_name(by_nm), by_bad }'"'"' 2>&1' _ "$SK/lanework/scripts/lib.sh") || true
  [ "$got" = "$want" ] || { echo "lib.sh by_read, row $n: want [$want], got [$got]:"; cat "$T/br.blk/$n"; echo; exit 1; }
done < "$T/br.rows"
ok "lib.sh by_read reads session, name and the garbled mark of $RBN created.by shapes as the YAML reading of the by map gives them"
for L in C en_US.UTF-8; do
  ao=$(LC_ALL=$L "$SK/watch/scripts/arm-pass.sh" "$RB") || { echo "arm-pass.sh on the by_read board ($L) failed"; exit 1; }
  rc=0; lo=$(LC_ALL=$L "$SK/work/scripts/lint-leases.sh" "$RB" 2>/dev/null) || rc=$?; [ "$rc" -le 1 ] || { echo "lint-leases.sh on the by_read board ($L): exit $rc"; exit 1; }
  while IFS=$'\t' read -r n id verdict want; do
    a=N; ! grep -q "^unstaked	[^	]*	$id	" <<<"$ao" || a=W
    l=N; ! grep -q "/$id: worked without a lease c${id#b} $RBA\$" <<<"$lo" || l=W
    [ "$a$l" = "$verdict$verdict" ] || { echo "by_read row $n ($L): want $verdict from both, arm-pass.sh $a, lint-leases.sh $l:"; cat "$T/br.blk/$n"; echo; exit 1; }
  done < "$T/br.rows"
done
ok "arm-pass.sh (unstaked) and lint-leases.sh (worked without a lease) give each of the $RBN shapes the YAML verdict, the same from both, under LC_ALL=C and en_US.UTF-8"
# two sessions that differ only in | against /: two STARTs in the lint
RBP=b1000000-0000-4000-8000-000000000001; mkdir -p "$RBL/$RBP/comments/c1000000-0000-4000-8000-000000000001" "$RBL/$RBP/comments/c1000000-0000-4000-8000-000000000002"
printf -- '---\nschema: 1\nkind: card\ntitle: "Pair"\norder: 9000\ncreated:  {at: %s}\nmodified: {at: %s}\n---\nBody.\n' "$RBA" "$RBA" > "$RBL/$RBP/index.md"
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: 2026-10-01T00:00:00Z, by: {name: claude, kind: agent, model: x, session: "a|b"}}\n---\n**START: one**\n' > "$RBL/$RBP/comments/c1000000-0000-4000-8000-000000000001/index.md"
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: 2026-10-01T00:01:00Z, by: {name: claude, kind: agent, model: x, session: "a/b"}}\n---\n**START: two**\n' > "$RBL/$RBP/comments/c1000000-0000-4000-8000-000000000002/index.md"
rc=0; lo=$("$SK/work/scripts/lint-leases.sh" "$RB" 2>/dev/null) || rc=$?
grep -qx "$RB/$(basename "$RBL")/$RBP: two STARTs c1000000-0000-4000-8000-000000000001 c1000000-0000-4000-8000-000000000002 60s apart" <<<"$lo" || { echo "lint-leases.sh: sessions a|b and a/b must pair as two STARTs (rc $rc):"; echo "$lo"; exit 1; }
ok "lint-leases.sh pairs a START from session a|b and one from a/b as two STARTs"
# neither script holds its own pattern for session, name or kind: agent (code lines; comment lines aside)
for f in "$SK/watch/scripts/arm-pass.sh" "$SK/work/scripts/lint-leases.sh"; do
  hits=$(grep -nE "session[\"'\\]?[ \\t]*:|\"(session|name)\"|name[ \\t*]*:|kind:.*agent" "$f" | grep -vE '^[0-9]+:[[:space:]]*#' || true)
  [ -z "$hits" ] || { echo "${f##*/} reads session, name or kind: agent with its own pattern:"; echo "$hits"; exit 1; }
done
ok "arm-pass.sh and lint-leases.sh hold no pattern of their own for session, name or kind: agent: both read them through lib.sh"
}

sec_start_card() {
# work: start-card.sh stakes the lease, moves the card into Active and posts the START in one call; move-card.sh notes a never-held
# move into a working lane; lint-leases.sh and arm-pass.sh on the same board across held, never-held and lost leases. A copy of the
# pipeline board with the borrowed .schema, fake session ids, a stand-in CLAUDE_PID, a TMPDIR of its own; this board's timers killed by pid on exit
needs fixture_pipeline
SCS="$SK/work/scripts/start-card.sh"; SMC="$SK/work/scripts/move-card.sh"; SLS="$SK/lanework/scripts/lease.sh"
SB="$T/Start Pipeline.lanework"; cp -R "$P" "$SB"; rm -rf "${SB:?}/.schema"; cp -R "$VAL" "$SB/.schema"; SBR=$(cd "$SB" && pwd -P)
SCT=$(mktemp -d "$T/start-tmp.XXXXXX"); sleep "$STANDIN_SECS" </dev/null >/dev/null 2>&1 & SCP=$!; disown "$SCP"; echo "$SCP" >> "$STANDINS"
sc_cleanup() { local p; stop_standin "$SCP"; for p in $(timers_left 0 "_timer $SBR/"); do kill "$p" 2>/dev/null || true; done
  chmod -R u+w "$SB" 2>/dev/null || true; }   # cases 10 and 11 make a folder read-only
trap sc_cleanup EXIT
# AS <session> <cmd...>: the command as that session, under the stand-in and the test knobs; no timer renews within the section
# (a renewal is a write: it would land under the byte-for-byte snapshots of cases 3 and 7)
AS() { local s="$1"; shift; CLAUDE_CODE_SESSION_ID="$s" CLAUDE_PID="$SCP" TMPDIR="$SCT" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_NOTICE_WAIT=1.5 LEASE_TEST_POLL=0.2 \
  LEASE_TEST_RENEW_EVERY=1000000 "$@"; }
printf 'Body.\n' > "$T/sc-b.md"; printf '**START: build it.**\n\n- **Scope**: the thing\n' > "$T/sc-start.md"
printf 'Not a start.\n' > "$T/sc-not.md"; printf '**START: shaping: hand it on.**\n' > "$T/sc-shape.md"
scard() { bfirst "$SK/work/scripts/file-card.sh" "$SB" "$1" "$2" --body "$T/sc-b.md" --model smoke; }
scf() { ls "$SB"/*/"$1"/index.md; }
sclane() { sed -n 's/^title: "\(.*\)"$/\1/p' "$(dirname "$(dirname "$(scf "$1")")")/index.md"; }
scsess() { awk 'NR > 1 && $0 == "---" { exit } /^claimed:/ { c = 1 } c && match($0, /session: "[^"]*"/) { print substr($0, RSTART + 10, RLENGTH - 11); exit }' "$(scf "$1")"; }
scn() { { grep -l -F -- "$2" "$(dirname "$(scf "$1")")"/comments/*/index.md 2>/dev/null || true; } | grep -c . || true; }
scmem() { printf '%s' "$SCT/lanework-lease/$1/$(printf '%s' "$SBR" | shasum | cut -c1-16)/$2"; }
scfail() { echo "$1"; echo "stdout: ${O:-}"; echo "stderr: $(cat "$T/sc.err" 2>/dev/null)"; exit 1; }
sctake() { AS S-other "$SLS" release "$SB" "$1" --model smoke --force >/dev/null && AS S-other "$SLS" stake "$SB" "$1" --model smoke >/dev/null; }   # another session takes the card
SNOTE() { printf 'move-card.sh: note: %s went into Active unstaked: this session holds no lease on it (never-held); start a card with work/scripts/start-card.sh' "${1:0:8}"; }

# 1. move-card.sh's note: a never-held card moved into Active with a session id; none when held, with no session id, into another lane, or lost
M1=$(scard Approved "Note never-held"); rc=0; O=$(AS S-st "$SMC" "$SB" "$M1" Active --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 0 ] && [ "$O" = "$(dirname "$(scf "$M1")")" ] && [ "$(sclane "$M1")" = Active ] && [ "$(cat "$T/sc.err")" = "$(SNOTE "$M1")" ] || scfail "1: never-held into Active (rc $rc): want the move and one note"
M5=$(scard Approved "Note held by another"); AS S-other "$SLS" stake "$SB" "$M5" --model smoke >/dev/null
rc=0; O=$(AS S-st "$SMC" "$SB" "$M5" Active --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 0 ] && [ "$(sclane "$M5")" = Active ] && [ "$(cat "$T/sc.err")" = "$(SNOTE "$M5")" ] || scfail "1: another session's card into Active (rc $rc): want the move and one note"
M2=$(scard Approved "Note held"); AS S-st "$SLS" stake "$SB" "$M2" --model smoke >/dev/null
rc=0; O=$(AS S-st "$SMC" "$SB" "$M2" Active --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 0 ] && [ "$(sclane "$M2")" = Active ] && [ ! -s "$T/sc.err" ] || scfail "1: held into Active (rc $rc): want the move, no note"
M3=$(scard Approved "Note no session"); rc=0; O=$("$SMC" "$SB" "$M3" Active --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 0 ] && [ "$(sclane "$M3")" = Active ] && [ ! -s "$T/sc.err" ] || scfail "1: no session id into Active (rc $rc): want the move, no note"
M6=$(scard Ideas "Note to Shaping"); rc=0; O=$(AS S-st "$SMC" "$SB" "$M6" Shaping --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 0 ] && [ "$(sclane "$M6")" = Shaping ] && [ ! -s "$T/sc.err" ] || scfail "1: never-held into Shaping (rc $rc): want the move, no note"
M4=$(scard Approved "Note lost"); AS S-st "$SLS" stake "$SB" "$M4" --model smoke >/dev/null; sctake "$M4"
rc=0; O=$(AS S-st "$SMC" "$SB" "$M4" Active --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 3 ] && [ "$(sclane "$M4")" = Approved ] && ! grep -q 'note:' "$T/sc.err" || scfail "1: lost (rc $rc): want exit 3, unmoved, no note"
ok "move-card.sh into Active, never-held with a session id (free, or another session's): one note on stderr, the move as ever (exit 0, the new path on stdout); no note when held, with no session id, or into Shaping; lost: exit 3, unmoved, no note"

# 2. start-card.sh on a free card: leased, moved, the START posted, in one call
C1=$(scard Approved "Start free"); rc=0; O=$(AS S-st "$SCS" "$SB" "$C1" --comment "$T/sc-start.md" --model smoke --session "lead label" 2>"$T/sc.err") || rc=$?
SCID=$(sed -n 's/^id: //p' "$SB/index.md"); SCC=$(grep -l -F '**START: build it.**' "$(dirname "$(scf "$C1")")"/comments/*/index.md 2>/dev/null || true)
[ "$rc" = 0 ] && [ "$O" = "started ${C1:0:8} in Active"$'\n'"lanework://$SCID/$C1" ] && [ ! -s "$T/sc.err" ] && [ "$(sclane "$C1")" = Active ] && [ "$(scsess "$C1")" = S-st ] \
  && [ "$(scn "$C1" '**START: build it.**')" = 1 ] && grep -q 'session: "lead label"' "$SCC" && timer_alive "$(sed -n 's/^pid=//p' "$(scmem S-st "$C1")")" " $C1 " \
  || scfail "2: start on a free card (rc $rc): want leased by S-st, in Active, one START stamped with the label, a live timer"
validate "$SB" >/dev/null || scfail "2: the board does not validate"
ok "start-card.sh on a free Approved card, in one call: the lease is this session's (timer live), the card is in Active, one START posted with the --session label; prints started and the link; the board validates"

# 3. a card another session holds: refused, nothing moved, nothing posted
C2=$(scard Approved "Start held"); AS S-other "$SLS" stake "$SB" "$C2" --model smoke >/dev/null; H=$(sum "$SB")
rc=0; O=$(AS S-st "$SCS" "$SB" "$C2" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 1 ] && [ "$H" = "$(sum "$SB")" ] && grep -q 'held by session S-other' "$T/sc.err" && [ "$(sclane "$C2")" = Approved ] && [ "$(scsess "$C2")" = S-other ] && [ "$(scn "$C2" START)" = 0 ] \
  || scfail "3: start on another session's card (rc $rc): want exit 1, the board byte for byte, the holder named"
ok "start-card.sh on a card another session holds: exit 1, the holder named on stderr, the board byte for byte (unmoved, no START)"

# 4. the move fails after a fresh stake (a folder of the card's id already in Active): the stake is released, no lease left;
# a lease held before the call is kept on the same failure; once the way is clear, the held card starts
C3=$(scard Approved "Start blocked"); SACT=$(dirname "$(lane_of "$SB" Active)"); mkdir "${SACT:?}/${C3:?}"
rc=0; O=$(AS S-st "$SCS" "$SB" "$C3" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 1 ] && grep -q 'already exists' "$T/sc.err" && grep -q 'the move failed' "$T/sc.err" && [ "$(sclane "$C3")" = Approved ] && ! grep -q '^claimed:' "$(scf "$C3")" \
  && [ ! -e "$(scmem S-st "$C3")" ] && [ "$(scn "$C3" START)" = 0 ] && [ -z "$(timers_left 0 " $C3 ")" ] && [ -z "$(AS S-st "$SLS" list "$SB" | awk -F'\t' -v c="$C3" '$1 == c')" ] \
  || scfail "4: a failed move after a fresh stake (rc $rc): want exit 1, no claimed, no memory, no timer, no START"
AS S-st "$SLS" stake "$SB" "$C3" --model smoke >/dev/null
rc=0; O=$(AS S-st "$SCS" "$SB" "$C3" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 1 ] && [ "$(scsess "$C3")" = S-st ] && [ -e "$(scmem S-st "$C3")" ] && [ "$(sclane "$C3")" = Approved ] || scfail "4: a failed move on a card held before the call (rc $rc): want exit 1, the lease kept"
rmdir "${SACT:?}/${C3:?}"; rc=0; O=$(AS S-st "$SCS" "$SB" "$C3" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 0 ] && [ "$(sclane "$C3")" = Active ] && [ "$(scsess "$C3")" = S-st ] && [ "$(scn "$C3" START)" = 1 ] || scfail "4: the held card, the way clear (rc $rc): want it started"
ok "start-card.sh: a move that fails after its own stake exits 1 and leaves no lease (no claimed, memory or timer) and no START; a lease held before the call is kept on the same failure, and the card starts once the way is clear"

# 5. a re-start: the card already in Active and held: no move, a fresh START, the lease renewed
sleep 1.1; rc=0; O=$(AS S-st "$SCS" "$SB" "$C1" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 0 ] && [ "$(sclane "$C1")" = Active ] && [ "$(scsess "$C1")" = S-st ] && [ "$(scn "$C1" '**START: build it.**')" = 2 ] || scfail "5: a re-start in Active (rc $rc)"
ok "start-card.sh on a card already in Active that this session holds: exit 0, no move, a second START, still held"

# 6. lost: a card this session staked, taken by another session: exit 3, unmoved, no START, the Lease lost record posted
C4=$(scard Approved "Start lost"); AS S-st "$SLS" stake "$SB" "$C4" --model smoke >/dev/null; sctake "$C4"
rc=0; O=$(AS S-st "$SCS" "$SB" "$C4" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 3 ] && [ "$(sclane "$C4")" = Approved ] && [ "$(scsess "$C4")" = S-other ] && [ "$(scn "$C4" START)" = 0 ] && [ "$(scn "$C4" '**Lease lost**')" = 1 ] \
  || scfail "6: lost (rc $rc): want exit 3, unmoved, S-other still holding, one Lease lost record"
ok "start-card.sh on a card this session lost: exit 3, unmoved, no START, the other session still holds it, one Lease lost record"

# 7. refused with nothing written: no session id, no CLAUDE_PID, a body that is no START, a shaping START, a plan board; no --comment: exit 2
C5=$(scard Approved "Start refused"); H=$(sum "$SB")
scref() { local want=$1 why=$2; shift 2; rc=0; O=$("$@" 2>"$T/sc.err") || rc=$?; [ "$rc" = "$want" ] && [ "$H" = "$(sum "$SB")" ] || scfail "7: $why: want exit $want and the board byte for byte (rc $rc)"; }
scref 1 "no session id" env -u CLAUDE_CODE_SESSION_ID CLAUDE_PID="$SCP" TMPDIR="$SCT" "$SCS" "$SB" "$C5" --comment "$T/sc-start.md" --model smoke
scref 1 "no CLAUDE_PID" env -u CLAUDE_PID CLAUDE_CODE_SESSION_ID=S-st TMPDIR="$SCT" "$SCS" "$SB" "$C5" --comment "$T/sc-start.md" --model smoke
scref 1 "a body that is no START" AS S-st "$SCS" "$SB" "$C5" --comment "$T/sc-not.md" --model smoke
scref 1 "a shaping START" AS S-st "$SCS" "$SB" "$C5" --comment "$T/sc-shape.md" --model smoke
scref 1 "no such card" AS S-st "$SCS" "$SB" ffffffff-0000-4000-8000-000000000000 --comment "$T/sc-start.md" --model smoke
scref 2 "no --comment" AS S-st "$SCS" "$SB" "$C5" --model smoke
SPB="$T/Start Plan.lanework"; "$PS/found-plan-board.sh" "$SPB" --model smoke >/dev/null; mkguide "$SPB" 130
SPT=$(bfirst "$PS/file-ticket.sh" "$SPB" "A ticket" --type task --body "$T/sc-b.md" --model smoke); HP=$(sum "$SPB")
rc=0; AS S-st "$SCS" "$SPB" "$SPT" --comment "$T/sc-start.md" --model smoke >/dev/null 2>"$T/sc.err" || rc=$?
[ "$rc" = 1 ] && [ "$HP" = "$(sum "$SPB")" ] && grep -q 'claim-ticket.sh' "$T/sc.err" || scfail "7: a plan board: want exit 1, the board byte for byte, claim-ticket.sh named (rc $rc)"
ok "start-card.sh writes nothing and exits 1 with no session id, no CLAUDE_PID, a --comment that is no START or a shaping one, no such card, or on a plan board (naming claim-ticket.sh); exit 2 with no --comment"

# 8. the lint and the arming pass on this board, across held, never-held and lost: the cards started with no lease are reported, one
# line each (a never-held move with its START, and a START moved in by a script run with no session id but a --session label);
# silent on the held cards (C1, C3, M2), the lost one (C8, now another session's), and the moves with no START (M1, M3, M5)
N1=$(scard Approved "Started unstaked"); AS S-st "$SMC" "$SB" "$N1" Active --model smoke --session "board watch" --comment "$T/sc-start.md" >/dev/null 2>&1
N2=$(scard Approved "Started with no session id"); "$SMC" "$SB" "$N2" Active --model smoke --session "board watch" --comment "$T/sc-start.md" >/dev/null 2>&1
C8=$(scard Approved "Started, then lost"); AS S-st "$SCS" "$SB" "$C8" --comment "$T/sc-start.md" --model smoke --session "lead label" >/dev/null; sctake "$C8"
AS S-st "$SLS" check "$SB" "$C8" --model smoke >/dev/null 2>&1 || true   # the loss recorded now, not on the timer's next poll
SAL=$(basename "$SACT"); rc=0; O=$("$SK/work/scripts/lint-leases.sh" "$SB" 2>"$T/sc.err") || rc=$?
SNW=$(for c in $N1 $N2; do printf '%s\n' "$SB/$SAL/$c: worked without a lease $(basename "$(dirname "$(grep -l -F 'START' "$(dirname "$(scf "$c")")"/comments/*/index.md)")")"; done | sort)
[ "$rc" = 1 ] && [ "$(grep 'worked without a lease' <<<"$O" | sed -E 's/ 20[0-9-]+T[0-9:]+Z$//')" = "$SNW" ] && grep -q ', no lease: 2$' "$T/sc.err" \
  && [ "$(grep ': lease lost ' <<<"$O" | sed -E 's#^.*/([0-9a-f-]{36}): lease lost .*#\1#' | sort)" = "$(printf '%s\n' "$C4" "$C8" "$M4" | sort)" ] \
  || scfail "8: lint-leases on held, never-held and lost (rc $rc): want the two unstaked cards as worked without a lease, the three lost ones as lease lost"
rc=0; O=$("$SK/watch/scripts/arm-pass.sh" "$SB") || rc=$?
[ "$rc" = 0 ] && [ "$(awk -F'\t' '$1 == "unstaked" { print $3 }' <<<"$O" | sort)" = "$(printf '%s\n' "$N1" "$N2" | sort)" ] \
  && [ "$(awk -F'\t' '$1 == "held" { print $3 }' <<<"$O" | sort)" = "$(printf '%s\n' "$C1" "$C2" "$C3" "$C4" "$C8" "$M2" "$M4" "$M5" | sort)" ] || scfail "8: arm-pass.sh on held, never-held and lost (rc $rc)"
validate "$SB" >/dev/null || scfail "8: the board does not validate"
ok "lint-leases.sh and arm-pass.sh on the same board: the two cards worked with no lease are reported (one line each), none of the held, lost or comment-less ones (the lost ones are the lint's lease lost lines); the board validates"
# 9. the source lane: on a board with Approved, a card in Proposed, Ideas or Done is refused, byte for byte, the lane named (Approved and
# a re-start pass: cases 2 and 5); a board with no Approved lane starts a card from any lane
for l in Proposed Ideas Done; do
  SL=$(scard "$l" "Start from $l"); H=$(sum "$SB"); rc=0; O=$(AS S-st "$SCS" "$SB" "$SL" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
  [ "$rc" = 1 ] && [ "$H" = "$(sum "$SB")" ] && grep -q "is in $l, not Approved" "$T/sc.err" && [ "$(sclane "$SL")" = "$l" ] || scfail "9: a card in $l (rc $rc): want exit 1, the board byte for byte, the lane named"
done
SB2="$T/Start Ready Pipeline.lanework"; cp -R "$P" "$SB2"; rm -rf "${SB2:?}/.schema"; cp -R "$VAL" "$SB2/.schema"
sed -i '' 's/^title: "Approved"$/title: "Ready"/' "$(lane_of "$SB2" Approved)"
SR=$(bfirst "$SK/work/scripts/file-card.sh" "$SB2" Ready "Start from Ready" --body "$T/sc-b.md" --model smoke)
rc=0; O=$(AS S-st "$SCS" "$SB2" "$SR" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
SRF=$(ls "$SB2"/*/"$SR"/index.md); [ "$rc" = 0 ] && [ "$(sed -n 's/^title: "\(.*\)"$/\1/p' "$(dirname "$(dirname "$SRF")")/index.md")" = Active ] && grep -q '^claimed:' "$SRF" \
  || scfail "9: a board with no Approved lane (rc $rc): want the card from Ready started"
AS S-st "$SLS" release "$SB2" "$SR" --model smoke >/dev/null
ok "start-card.sh on a board with Approved refuses a card in Proposed, Ideas or Done (exit 1, the board byte for byte, the lane named); on a board with no Approved lane a card starts from any lane"

# 10. the move fails at its mv (the Active lane folder read-only): exit 1, the card in Approved, no START, no lease
R1=$(scard Approved "Start, Active read-only"); chmod a-w "$SACT"
rc=0; O=$(AS S-st "$SCS" "$SB" "$R1" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?; chmod u+w "$SACT"
[ "$rc" = 1 ] && grep -q 'the move failed' "$T/sc.err" && grep -q -F "${R1:0:8} not started: in Approved, lease none, no START by this call" "$T/sc.err" \
  && [ "$(sclane "$R1")" = Approved ] && ! grep -q '^claimed:' "$(scf "$R1")" && [ "$(scn "$R1" START)" = 0 ] && [ ! -e "$(scmem S-st "$R1")" ] \
  || scfail "10: a move failing at its mv (rc $rc): want exit 1, the card in Approved, no START, no lease, the state named"
ok "start-card.sh: a move failing at its mv (Active read-only) exits 1 with the card in Approved, no START and no lease, and says so on stderr"

# 11. the record fails after the move (the card's comments folder read-only): the card goes back to Approved, the stake is released, no START
F1=$(scard Approved "Start, record refused"); F1C="$(dirname "$(scf "$F1")")/comments"; mkdir "$F1C"; chmod a-w "$F1C"
rc=0; O=$(AS S-st "$SCS" "$SB" "$F1" --comment "$T/sc-start.md" --model smoke 2>"$T/sc.err") || rc=$?
F1C="$(dirname "$(scf "$F1")")/comments"; chmod u+w "$F1C"
[ "$rc" = 1 ] && grep -q 'the record failed' "$T/sc.err" && grep -q -F "${F1:0:8} not started: in Approved, lease none, no START by this call" "$T/sc.err" \
  && [ "$(sclane "$F1")" = Approved ] && ! grep -q '^claimed:' "$(scf "$F1")" && [ -z "$(ls -A "$F1C")" ] && [ ! -e "$(scmem S-st "$F1")" ] \
  || scfail "11: a record failing after the move (rc $rc): want exit 1, the card back in Approved, no lease, no START"
validate "$SB" >/dev/null || scfail "11: the board does not validate"
ok "start-card.sh: a record failing after the move (comments read-only) puts the card back in Approved, releases the stake, posts no START, exits 1 and names the state; the board validates"

# 12. the move note with stderr closed: exit and stdout as a held move's (exit 0, the new path)
M7=$(scard Approved "Note, stderr closed"); M8=$(scard Approved "Held, stderr closed"); AS S-st "$SLS" stake "$SB" "$M8" --model smoke >/dev/null
r7=0; O7=$(AS S-st "$SMC" "$SB" "$M7" Active --model smoke 2>&-) || r7=$?
r8=0; O8=$(AS S-st "$SMC" "$SB" "$M8" Active --model smoke 2>&-) || r8=$?
[ "$r7" = 0 ] && [ "$r8" = 0 ] && [ "$O7" = "$(dirname "$(scf "$M7")")" ] && [ "$O8" = "$(dirname "$(scf "$M8")")" ] && [ "$(sclane "$M7")" = Active ] \
  || { echo "12: stderr closed: never-held rc $r7 stdout '$O7', held rc $r8 stdout '$O8'"; exit 1; }
ok "move-card.sh with stderr closed: a never-held move into Active exits 0 with its new path on stdout, as a held move does"
# 12b. the move note with stderr a pipe whose reader has gone (fd 9): stdout the new path alone
M9=$(scard Approved "Note, dead pipe"); rm -f "$T/sc-fifo"; mkfifo "$T/sc-fifo"; exec 8<>"$T/sc-fifo" 9>"$T/sc-fifo" 8>&-
r9=0; O9=$(AS S-st "$SMC" "$SB" "$M9" Active --model smoke 2>&9) || r9=$?; exec 9>&-
[ "$r9" = 0 ] && [ "$O9" = "$(dirname "$(scf "$M9")")" ] && [ "$(sclane "$M9")" = Active ] || { echo "12b: stderr a dead pipe: rc $r9 stdout '$O9'"; exit 1; }
ok "move-card.sh with stderr a pipe with no reader: a never-held move into Active exits 0 with its new path alone on stdout"

# 13-16 on a staged copy of the skills: move-card.sh and post-comment.sh behind stand-ins that, on a marker in SG, hold the first call
# until SG/go (marking SG/in-<name>), or make a named folder read-only and fail. scbg starts start-card.sh from the copy in the
# background (SCBG = its own pid, not a subshell's); sctrap waits until its temp file is gone (the EXIT trap has begun), so a signal
# sent to start-card.sh alone has landed before the held step goes on: no timing race
SLOW="$T/sc-slow"; cp -R "$SK" "$SLOW"; SG="$T/sc-gate"; mkdir "$SG"
cat > "$T/sc-wrap.tmpl" <<'EOF'
#!/bin/bash
# smoke stand-in for NAME.sh: SC_GATE/fail-NAME (a folder path inside) makes that folder read-only and exits 1; SC_GATE/hold-NAME
# holds the first call (SC_GATE/in-NAME marked) until SC_GATE/go; else the real script
G="${SC_GATE:-}"; n=NAME
if [ -n "$G" ] && [ -f "$G/fail-$n" ]; then chmod a-w "$(cat "$G/fail-$n")"; rm -f "$G/fail-$n"; exit 1; fi
if [ -n "$G" ] && [ -f "$G/hold-$n" ]; then rm -f "$G/hold-$n"; : > "$G/in-$n"; i=0
  while [ ! -f "$G/go" ] && [ "$i" -lt 600 ]; do sleep 0.05; i=$((i + 1)); done; rm -f "$G/go"; fi
exec "$(dirname "$0")/$n.real.sh" "$@"
EOF
for n in move-card post-comment; do mv "$SLOW/work/scripts/$n.sh" "$SLOW/work/scripts/$n.real.sh"; sed "s/NAME/$n/g" "$T/sc-wrap.tmpl" > "$SLOW/work/scripts/$n.sh"; chmod +x "$SLOW/work/scripts/$n.sh"; done
scbg() { env CLAUDE_CODE_SESSION_ID=S-st CLAUDE_PID="$SCP" TMPDIR="$SCT" SC_GATE="$SG" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_NOTICE_WAIT=1.5 LEASE_TEST_POLL=0.2 \
  LEASE_TEST_RENEW_EVERY=1000000 "$SLOW/work/scripts/start-card.sh" "$1" "$2" --comment "$T/sc-start.md" --model smoke >"$T/sc.out" 2>"$T/sc.err" & SCBG=$!; }
scin() { local i=0; while [ ! -f "$SG/in-$1" ] && [ "$i" -lt 400 ]; do sleep 0.05; i=$((i + 1)); done; [ -f "$SG/in-$1" ] && rm -f "$SG/in-$1"; }
sctrap() { local i=0; while ls "$SCT"/start-card.* >/dev/null 2>&1 && [ "$i" -lt 400 ]; do sleep 0.05; i=$((i + 1)); done; }
scorder() { sed -n '/^order: /{s///p;q;}' "$(scf "$1")"; }

# 13. TERM to start-card.sh alone while its post-comment.sh runs: the record lands after the signal; the trap reads it from the board
# and keeps the start (Active, this session's lease, one START), naming each from the board; exit 143
G1=$(scard Approved "Start, TERM in the record"); : > "$SG/hold-post-comment"; scbg "$SB" "$G1"
scin post-comment || scfail "13: post-comment.sh never ran"; kill -TERM "$SCBG"; sctrap; : > "$SG/go"; rc=0; wait "$SCBG" || rc=$?
G1S=$(grep -l -F '**START: build it.**' "$(dirname "$(scf "$G1")")"/comments/*/index.md 2>/dev/null || true)
[ "$rc" = 143 ] && [ "$(sclane "$G1")" = Active ] && [ "$(scsess "$G1")" = S-st ] && [ "$(scn "$G1" START)" = 1 ] && [ -e "$(scmem S-st "$G1")" ] \
  && grep -q -F "${G1:0:8} started, interrupted after the record: in Active, lease this session's, START $(basename "$(dirname "$G1S")"); nothing undone" "$T/sc.err" \
  && ! grep -q 'not started' "$T/sc.err" || scfail "13: TERM to start-card.sh alone during the record (rc $rc): want the start kept (Active, leased, one START) and said so"
AS S-st "$SLS" release "$SB" "$G1" --model smoke >/dev/null
ok "start-card.sh: a TERM to it alone while post-comment.sh runs: the record lands, the trap reads it from the board and keeps the start (Active, this session's lease, one START), and its stderr line names each from the board; exit 143"

# 14. TERM to start-card.sh alone while its move runs: the move lands, the trap finds no START and undoes it: the card back in Approved
# at its old order, no lease, no START, said so; exit 143
G2=$(scard Approved "Start, TERM in the move"); G2O=$(scorder "$G2"); : > "$SG/hold-move-card"; scbg "$SB" "$G2"
scin move-card || scfail "14: move-card.sh never ran"; kill -TERM "$SCBG"; sctrap; : > "$SG/go"; rc=0; wait "$SCBG" || rc=$?
[ "$rc" = 143 ] && [ "$(sclane "$G2")" = Approved ] && [ "$(scorder "$G2")" = "$G2O" ] && ! grep -q '^claimed:' "$(scf "$G2")" && [ ! -e "$(scmem S-st "$G2")" ] \
  && [ "$(scn "$G2" START)" = 0 ] && grep -q -F "${G2:0:8} not started: in Approved, lease none, no START by this call" "$T/sc.err" \
  || scfail "14: TERM to start-card.sh alone during the move (rc $rc): want the card back in Approved at order $G2O, no lease, no START, said so"
validate "$SB" >/dev/null || scfail "14: the board does not validate"
ok "start-card.sh: a TERM to it alone while move-card.sh runs: the move lands, the trap finds no START and undoes it (back in Approved at its old order, no lease, no START), says so; exit 143"

# 14b. a second TERM while the undo's move back runs: the undo, once begun, finishes (the trap ignores INT, TERM and HUP): back in
# Approved at its old order, no lease, no START, said so; exit 143. The stand-in is re-armed before the move goes on, so the move
# back is held too; the second TERM lands before it goes on (the script gone, or given 2 s to go)
G4=$(scard Approved "Start, TERM twice"); G4O=$(scorder "$G4"); : > "$SG/hold-move-card"; scbg "$SB" "$G4"
scin move-card || scfail "14b: move-card.sh never ran"; kill -TERM "$SCBG"; sctrap; : > "$SG/hold-move-card"; : > "$SG/go"
scin move-card || scfail "14b: the move back never ran"; kill -TERM "$SCBG" 2>/dev/null || true
i=0; while kill -0 "$SCBG" 2>/dev/null && [ "$i" -lt 40 ]; do sleep 0.05; i=$((i + 1)); done; : > "$SG/go"; rc=0; wait "$SCBG" || rc=$?
i=0; while [ "$(sclane "$G4")" = Active ] && [ "$i" -lt 200 ]; do sleep 0.05; i=$((i + 1)); done   # an orphaned move back, when the trap died
[ "$rc" = 143 ] && [ "$(sclane "$G4")" = Approved ] && [ "$(scorder "$G4")" = "$G4O" ] && ! grep -q '^claimed:' "$(scf "$G4")" && [ ! -e "$(scmem S-st "$G4")" ] \
  && [ "$(scn "$G4" START)" = 0 ] && grep -q -F "${G4:0:8} not started: in Approved, lease none, no START by this call" "$T/sc.err" \
  || scfail "14b: a second TERM during the undo's move back (rc $rc): want the undo finished: Approved at order $G4O, no lease, no START, said so"
ok "start-card.sh: a second TERM while the undo's move back runs: the undo finishes (back in Approved at its old order, no lease, no START) and says so; exit 143"

# 15. the undo keeps the pick order: two Approved cards on a board of their own, the top one's start fails at the record (its comments
# folder read-only): its order unchanged, and arm-pass.sh still arms it first
SB3="$T/Start Order Pipeline.lanework"; "$SK/lanework/scripts/found-board.sh" "$SB3" --index "$SK/lanework/templates/pipeline-index.md" \
  --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified='`make check`' --model smoke >/dev/null; mkguide "$SB3" 130
rm -rf "${SB3:?}/.schema"; cp -R "$VAL" "$SB3/.schema"
O1=$(bfirst "$SK/work/scripts/file-card.sh" "$SB3" Approved "First in line" --body "$T/sc-b.md" --model smoke)
O2=$(bfirst "$SK/work/scripts/file-card.sh" "$SB3" Approved "Second in line" --body "$T/sc-b.md" --model smoke)
O1F=$(ls "$SB3"/*/"$O1"/index.md); O1O=$(sed -n '/^order: /{s///p;q;}' "$O1F"); mkdir "$(dirname "$O1F")/comments"; chmod a-w "$(dirname "$O1F")/comments"
rc=0; AS S-st "$SCS" "$SB3" "$O1" --comment "$T/sc-start.md" --model smoke >/dev/null 2>"$T/sc.err" || rc=$?
O1F=$(ls "$SB3"/*/"$O1"/index.md); chmod u+w "$(dirname "$O1F")/comments"
AO=$("$SK/watch/scripts/arm-pass.sh" "$SB3" | awk -F'\t' '$1 == "arm" { print $3 }')
[ "$rc" = 1 ] && [ "$(sed -n '/^order: /{s///p;q;}' "$O1F")" = "$O1O" ] && [ "$(basename "$(dirname "$(dirname "$O1F")")")" = "$(basename "$(dirname "$(lane_of "$SB3" Approved)")")" ] \
  && ! grep -q '^claimed:' "$O1F" && [ "$AO" = "$O1" ] || scfail "15: a failed start of the top Approved card (rc $rc): want its order $O1O kept and arm-pass arming it, got '$AO'"
validate "$SB3" >/dev/null || scfail "15: the board does not validate"
ok "start-card.sh: a start of the top Approved card that fails at the record puts it back at its old order: arm-pass.sh still arms it first, not the card below"

# 16. the move back fails (the record fails and Approved turns read-only): the card stays in Active under this call's lease, no START,
# the failed move back and the kept lease said so on stderr
G3=$(scard Approved "Start, no way back"); SAPP=$(dirname "$(lane_of "$SB" Approved)"); printf '%s' "$SAPP" > "$SG/fail-post-comment"
rc=0; scbg "$SB" "$G3"; wait "$SCBG" || rc=$?; chmod u+w "$SAPP"
[ "$rc" = 1 ] && [ "$(sclane "$G3")" = Active ] && [ "$(scsess "$G3")" = S-st ] && [ -e "$(scmem S-st "$G3")" ] && [ "$(scn "$G3" START)" = 0 ] \
  && grep -q -E "${G3:0:8} not started: in Active, lease this session's, no START by this call \(the move back failed, exit [0-9]+: this call's lease not released, for the tidy-up\)" "$T/sc.err" \
  || scfail "16: a failed move back (rc $rc): want the card in Active, this session's lease kept, no START, said so"
AS S-st "$SMC" "$SB" "$G3" Approved --model smoke >/dev/null && AS S-st "$SLS" release "$SB" "$G3" --model smoke >/dev/null
ok "start-card.sh: a move back that fails leaves the card in Active under this call's lease (the session that tidies it holds it), no START, and says so on stderr"
# start-card.sh on an Approved card that starts with a UTF-8 byte-order mark: refused by name before the stake, nothing written (C and UTF-8)
BSC="$T/bom-start.lanework"; bom_pipeline "$BSC"; BSID=$(basename "$BC"); "$SK/work/scripts/move-card.sh" "$BSC" "$BSID" Approved --model smoke >/dev/null 2>&1
bomify "$(ls "$BSC"/*/"$BSID"/index.md)"; printf 'START: build it\n' > "$T/bom-start.md"; BST=$(mktemp -d "$T/bom-start-tmp.XXXXXX")
for L in $BOM_LOCALES; do
  s0=$(sum "$BSC"); rc=0
  LC_ALL=$L CLAUDE_CODE_SESSION_ID=S-bom CLAUDE_PID=999999 TMPDIR="$BST" "$SK/work/scripts/start-card.sh" "$BSC" "$BSID" --comment "$T/bom-start.md" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "start-card.sh on a marked card ($L)" "$rc" "$T/bom-err" "$BSID" "$BSC" "$s0"
done
ok "start-card.sh refuses a card that starts with a byte-order mark by name, before the stake, nothing written (C and UTF-8)"

# 17. --comment read once: a pipe or /dev/stdin lands whole (the START byte-identical to what a file lands), card in Active, lease this
# session's; a directory is the unreadable refusal; a piped body that is no START writes nothing; the script's copy of --comment
# (start-card-comment.*) is gone after a success, each refusal, a failed stake and a signal (during the stake and during the record)
scsb() { awk 'NR > 1 && $0 == "---" { c = 1; next } c' "$(grep -l -F -- "$2" "$(dirname "$(scf "$1")")"/comments/*/index.md | head -1)"; }   # the START's body, after its frontmatter
scleft() { ls "$SCT"/start-card-comment.* 2>/dev/null || true; }
{ printf '**START: piped small.**\n'; } > "$T/sc17-small.md"
{ printf '**START: piped large.**\n\n'; awk 'BEGIN { for (i = 0; i < 4000; i++) printf "- line %d of the piped START, with some words in it\n", i }'; } > "$T/sc17-large.md"
for sz in small large; do
  S17="$T/sc17-$sz.md"; K17=$(sed -n '1s/\*//gp' "$S17")
  R17=$(scard Approved "Start 17 ref $sz"); AS S-st "$SCS" "$SB" "$R17" --comment "$S17" --model smoke >/dev/null 2>"$T/sc.err" || scfail "17: a $sz START from a file: exit $?"
  REF="$T/sc17-ref-$sz"; scsb "$R17" "${K17#START}" > "$REF"; [ -s "$REF" ] || scfail "17: the reference START of the $sz source is empty"
  for how in procsub stdin-file stdin-pipe; do
    C17=$(scard Approved "Start 17 $how $sz"); rc=0
    case $how in
      procsub)    O=$(AS S-st "$SCS" "$SB" "$C17" --comment <(cat "$S17") --model smoke 2>"$T/sc.err") || rc=$? ;;
      stdin-file) O=$(AS S-st "$SCS" "$SB" "$C17" --comment /dev/stdin --model smoke <"$S17" 2>"$T/sc.err") || rc=$? ;;
      stdin-pipe) O=$(cat "$S17" | AS S-st "$SCS" "$SB" "$C17" --comment /dev/stdin --model smoke 2>"$T/sc.err") || rc=$? ;;
    esac
    scsb "$C17" "${K17#START}" > "$T/sc17-got"
    [ "$rc" = 0 ] && [ "$(sclane "$C17")" = Active ] && [ "$(scsess "$C17")" = S-st ] && [ "$(scn "$C17" "${K17#START}")" = 1 ] && cmp -s "$REF" "$T/sc17-got" && [ -z "$(scleft)" ] \
      || scfail "17: a $sz START through $how (rc $rc): want it byte-identical to a file's, the card in Active, the lease this session's, no copy left ($(wc -c < "$T/sc17-got") of $(wc -c < "$REF") bytes landed)"
  done
done
# a directory: the unreadable refusal, the caller's path named, nothing written; a piped body that is no START: exit 1, nothing written
C17=$(scard Approved "Start 17 refusals"); H=$(sum "$SB"); rc=0; O=$(AS S-st "$SCS" "$SB" "$C17" --comment "$T" --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 1 ] && [ "$H" = "$(sum "$SB")" ] && grep -q -F "cannot read --comment $T" "$T/sc.err" && ! grep -q 'no START record' "$T/sc.err" && [ -z "$(scleft)" ] \
  || scfail "17: a directory as --comment (rc $rc): want exit 1, the board byte for byte, the unreadable refusal naming the path, no copy left"
rc=0; O=$(printf 'Not a start.\n' | AS S-st "$SCS" "$SB" "$C17" --comment /dev/stdin --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 1 ] && [ "$H" = "$(sum "$SB")" ] && grep -q 'no START record' "$T/sc.err" && [ -z "$(scleft)" ] || scfail "17: a piped body that is no START (rc $rc): want exit 1, the board byte for byte, no copy left"
# a failed stake (another session holds the card): exit 1, the board byte for byte, no copy left
C18=$(scard Approved "Start 17 held"); AS S-other "$SLS" stake "$SB" "$C18" --model smoke >/dev/null; H=$(sum "$SB")
rc=0; O=$(printf '**START: held.**\n' | AS S-st "$SCS" "$SB" "$C18" --comment /dev/stdin --model smoke 2>"$T/sc.err") || rc=$?
[ "$rc" = 1 ] && [ "$H" = "$(sum "$SB")" ] && grep -q 'held by session S-other' "$T/sc.err" && [ -z "$(scleft)" ] || scfail "17: a failed stake (rc $rc): want exit 1, the board byte for byte, no copy left"
# a TERM to start-card.sh alone during the stake (undone, no copy left) and during the record (the record still reads its copy: the START lands, kept)
cat > "$T/sc-lease-wrap" <<'WRAP'
#!/bin/bash
# smoke stand-in for lease.sh: SC_GATE/hold-lease holds a stake until SC_GATE/go (marking SC_GATE/in-lease); else the real script
G="${SC_GATE:-}"
if [ "${1:-}" = stake ] && [ -n "$G" ] && [ -f "$G/hold-lease" ]; then rm -f "$G/hold-lease"; : > "$G/in-lease"; i=0
  while [ ! -f "$G/go" ] && [ "$i" -lt 600 ]; do sleep 0.05; i=$((i + 1)); done; rm -f "$G/go"; fi
exec "$(dirname "$0")/lease.real.sh" "$@"
WRAP
mv "$SLOW/lanework/scripts/lease.sh" "$SLOW/lanework/scripts/lease.real.sh"; cp "$T/sc-lease-wrap" "$SLOW/lanework/scripts/lease.sh"; chmod +x "$SLOW/lanework/scripts/lease.sh"
sccopy() { local i=0; while [ -z "$(scleft)" ] && [ "$i" -lt 400 ]; do sleep 0.05; i=$((i + 1)); done; }   # the copy exists once the script is past its checks
G5=$(scard Approved "Start 17, TERM in the stake"); : > "$SG/hold-lease"; scbg "$SB" "$G5"
scin lease || scfail "17: lease.sh never ran"; [ -n "$(scleft)" ] || scfail "17: no copy of --comment while the stake runs"
kill -TERM "$SCBG"; i=0; while ls "$SCT"/start-card.* >/dev/null 2>&1 && [ "$i" -lt 400 ]; do sleep 0.05; i=$((i + 1)); done; : > "$SG/go"; rc=0; wait "$SCBG" || rc=$?
[ "$rc" = 143 ] && [ "$(sclane "$G5")" = Approved ] && ! grep -q '^claimed:' "$(scf "$G5")" && [ "$(scn "$G5" START)" = 0 ] && [ -z "$(scleft)" ] \
  || scfail "17: TERM during the stake (rc $rc): want exit 143, the card in Approved, no lease, no START, no copy left"
G6=$(scard Approved "Start 17, TERM in the record"); : > "$SG/hold-post-comment"; scbg "$SB" "$G6"
scin post-comment || scfail "17: post-comment.sh never ran"; kill -TERM "$SCBG"; sctrap; : > "$SG/go"; rc=0; wait "$SCBG" || rc=$?
[ "$rc" = 143 ] && [ "$(sclane "$G6")" = Active ] && [ "$(scsess "$G6")" = S-st ] && [ "$(scn "$G6" '**START: build it.**')" = 1 ] && [ -z "$(scleft)" ] \
  || scfail "17: TERM during the record (rc $rc): want exit 143, the START landed whole from the copy (Active, leased), no copy left"
AS S-st "$SLS" release "$SB" "$G6" --model smoke >/dev/null
validate "$SB" >/dev/null || scfail "17: the board does not validate"
ok "start-card.sh reads --comment once: a pipe, /dev/stdin from a file and /dev/stdin from a pipe, under and over 64 KB, land a START byte-identical to a file's (card in Active, lease this session's); a directory is the unreadable refusal naming the path; a piped body that is no START writes nothing; its copy is gone after a success, a refusal, a failed stake and a TERM during the stake or the record (the record still lands whole)"
}

sec_merge() {
# merge: one scratch repo, two clones, every rule row; driver + pass as a merge and as a rebase, and the pass alone
for m in merge rebase nodriver; do "$ROOT/tests/merge-case.sh" "$T" "$m" >/dev/null; ok "merge case: every row resolves with no prompt, as a $m"; done
"$ROOT/tests/merge-case.sh" "$T" clean >/dev/null; ok "merge case: git finishes a lossless merge alone, stops on a loss, and a comment left by a move is re-homed"
"$ROOT/tests/merge-case.sh" "$T" rebasemove >/dev/null; ok "merge case: a rebase with a later move leaves no orphaned folder"
"$ROOT/tests/merge-case.sh" "$T" dirty >/dev/null; ok "merge case: uncommitted edits in a conflicted card are carried as ours, never erased"
"$ROOT/tests/merge-case.sh" "$T" appside >/dev/null; ok "merge case: bytes the app wrote (tests/fixtures/app-writes) collide with scripted edits and resolve with no prompt"
"$ROOT/tests/merge-case.sh" "$T" delete >/dev/null; ok "merge case: a card kept against a whole-card delete keeps the survivor's whole tree, both ways, a bare move included"
"$ROOT/tests/merge-case.sh" "$T" deleteadd >/dev/null; ok "merge case: a comment, attachment or relation added against a whole-card delete brings the whole card back, after a merge, a rebase or a stop elsewhere; one whose lane is gone lands in the trash, restamped"
"$ROOT/tests/merge-case.sh" "$T" lanegone >/dev/null; ok "merge case: a card changed in a lane the other side removed outright lands whole in the trash, restamped and saying why, or in its other live lane, as a merge and as a rebase; no lane folder without an index.md is left"
"$ROOT/tests/merge-case.sh" "$T" laneadd >/dev/null; ok "merge case: a card git finished into a lane the other side deleted (added, moved in, moved in and edited) goes back to its earlier live lane or into the trash, restamped; a lane trashed whole takes its new card; the deleted lane's folder goes, unless an untracked file keeps it, which the report names; a hand-made file where the pass writes is kept beside; a second run changes nothing; as a merge, a stopped merge, a rebase and a cherry-pick"
"$ROOT/tests/merge-case.sh" "$T" blocked >/dev/null; ok "merge case: a plain file or a symlink, live or dead, where the pass needs a folder (.trash/<card>/comments, .trash/<card>, .trash, <lane>/<card>/attachments, in a restore's way, in a stopped merge) is kept as it was, never written through, and named with its card and its board-relative path; no Errno, no traceback, no git error; the card stays whole, or placed with only the named files left; a stopped merge resolves the other cards and doesn't say to commit, nor, rerun with only blocked cards left, that nothing was lost; a second run changes nothing; a repo under a symlinked parent merges as through its real path"
"$ROOT/tests/merge-case.sh" "$T" stamps >/dev/null; ok "merge case: a zone-less or loosely written stamp reads as UTC and never aborts the pass"
"$ROOT/tests/merge-case.sh" "$T" interrupt >/dev/null; ok "merge case: a pass interrupted at its first write loses no uncommitted edit, and a rerun finishes"
"$ROOT/tests/merge-case.sh" "$T" retired >/dev/null; ok "merge case: retired keys already on both sides (an untouched card, a both-sides-edited one, one moved, one moved by hand, as a rebase) and a union of kindless labels leave the board validating, noted and signed, exit 0; a DEPRECATED line on neither side, or more copies than both sides hold, still fails it; a side that cannot be read is named on stderr"
"$ROOT/tests/merge-case.sh" "$T" reactions >/dev/null; ok "merge case: reactions changed on both sides (both add; one removes while the other adds; both add beside two identical no-emoji entries) merge 3-way: every reaction neither side removed is kept, both no-emoji copies too, git finishes alone"

# merge, heal and watch headers card: usage errors exit 2 (64 for the heal scripts), no traceback, no silent exit 0
MP="$SK/merge/scripts/lanework-merge.py"; MBS="$SK/merge/scripts/merge-board.sh"; mkdir -p "$T/mhw"; git init -q "$T/mhw/repo"
for a in "resolve $T/mhw/repo --model" "driver a b" "driver --quiet a b c" "resolve $T/mhw/nope" "install $T/mhw/nope"; do
  rc=0; python3 "$MP" $a >"$T/mhw/out" 2>"$T/mhw/err" </dev/null || rc=$?
  { [ "$rc" = 2 ] && ! grep -q Traceback "$T/mhw/err"; } || { echo "lanework-merge.py $a: rc=$rc"; cat "$T/mhw/err"; exit 1; }
done
uo=$(python3 "$MP" driver a b 2>&1 || true)
{ grep -q 'not a git repo: ' "$T/mhw/err" && grep -q '^usage:' <<<"$uo"; } || { echo "lanework-merge.py usage or not-a-repo message missing"; exit 1; }
ok "lanework-merge.py: driver with fewer than 4 paths, resolve with --model last, and resolve or install on a non-repo exit 2 with no traceback"
rc=0; "$MBS" >/dev/null 2>"$T/mhw/err" || rc=$?; [ "$rc" = 2 ] || { echo "merge-board.sh with no argument: rc=$rc"; exit 1; }
rc=0; "$MBS" --bogus >/dev/null 2>"$T/mhw/err" || rc=$?; [ "$rc" = 2 ] || { echo "merge-board.sh leading unknown argument: rc=$rc"; exit 1; }
rc=0; "$MBS" "$T/mhw/repo" --bogus >/dev/null 2>"$T/mhw/err" || rc=$?; [ "$rc" = 2 ] || { echo "merge-board.sh unknown argument: rc=$rc"; exit 1; }
rc=0; "$MBS" "$T/mhw/repo" --model >/dev/null 2>"$T/mhw/err" || rc=$?; [ "$rc" = 2 ] || { echo "merge-board.sh --model with no value: rc=$rc"; exit 1; }
rc=0; "$MBS" "$T/mhw/nope" >/dev/null 2>"$T/mhw/err" || rc=$?; { [ "$rc" = 1 ] && grep -q 'not a git repo' "$T/mhw/err"; } || { echo "merge-board.sh not a repo: rc=$rc"; exit 1; }
ok "merge-board.sh: no argument, an unknown argument and --model with no value exit 2; a path that is not a repo stays exit 1"
mkdir -p "$T/mhw/wb"; : > "$T/mhw/wb/index.md"; rc=0
env PATH=/usr/bin:/bin perl -e 'alarm 10; exec @ARGV' /bin/zsh "$SK/watch/scripts/watch-boards.sh" "$T/mhw/snap" "$T/mhw/wb" >"$T/mhw/out" 2>"$T/mhw/err" </dev/null || rc=$?
{ [ "$rc" = 2 ] && grep -q 'needs fswatch' "$T/mhw/err"; } || { echo "watch-boards.sh without fswatch on PATH: rc=$rc"; cat "$T/mhw/err"; exit 1; }
[ ! -e "$T/mhw/snap" ] || { echo "watch-boards.sh took a snapshot before checking for fswatch"; exit 1; }
ok "watch-boards.sh: with no fswatch on PATH it prints 'needs fswatch' and exits 2 before the first snapshot"
# watch-boards.sh --check: the start refusals and nothing else. No refusal: exit 0, silent. Every run writes no state file and
# starts no fswatch (the stub leaves a marker if run). Every row runs before the failure is voiced, so one run shows each red row
WC="$T/mhw/check"; mkdir -p "$WC/stub" "$WC/one/Same.lanework" "$WC/two/Same.lanework" "$WC/plain"
: > "$WC/one/Same.lanework/index.md"; : > "$WC/two/Same.lanework/index.md"
printf '#!/bin/sh\n: > "%s"\n' "$WC/stub-ran" > "$WC/stub/fswatch"; chmod +x "$WC/stub/fswatch"
wc_bad=0
# wcheck <row> <PATH> <want rc> <want stderr regex, empty = no stderr> <args after --check...>
wcheck() { local row="$1" p="$2" want="$3" re="$4" r=0; shift 4
  env PATH="$p" perl -e 'alarm 10; exec @ARGV' /bin/zsh "$SK/watch/scripts/watch-boards.sh" --check "$@" >"$WC/out" 2>"$WC/err" </dev/null || r=$?
  if [ "$r" = "$want" ] && [ ! -s "$WC/out" ] && { if [ -n "$re" ]; then grep -qE -- "$re" "$WC/err"; else [ ! -s "$WC/err" ]; fi; } \
    && [ -z "$(find "$WC" -name 'state*')" ] && [ ! -e "$WC/stub-ran" ]; then return 0; fi
  echo "watch-boards.sh --check, $row: want rc $want, got $r; stderr: $(cat "$WC/err")"; wc_bad=1; }
wcheck "no fswatch on PATH" /usr/bin:/bin 2 'needs fswatch' "$WC/state1" "$T/mhw/wb"
wcheck "a stub fswatch, with --skills" "$WC/stub:/usr/bin:/bin" 0 '' --skills "$SK" "$WC/state2" "$T/mhw/wb"
wcheck "not a board" "$WC/stub:/usr/bin:/bin" 2 'not a board: .*/mhw/check/plain$' "$WC/state3" "$WC/plain"
wcheck "two boards with one folder name" "$WC/stub:/usr/bin:/bin" 2 'share a folder name' "$WC/state4" "$WC/one/Same.lanework" "$WC/two/Same.lanework"
[ "$wc_bad" = 0 ] || exit 1
ok "watch-boards.sh --check: no fswatch, a non-board and two boards with one folder name exit 2 with the usual message, otherwise exit 0 and silent; no state or .skills file, fswatch never run"
# lanework-merge.py and a UTF-8 byte-order mark, in both locales. The driver reads a marked base or theirs through the mark (the unmarked
# merge, no mark written); a marked ours is never merged over: exit 1, ours byte for byte, stderr naming the mark. The pass leaves a card
# whose ours is marked unmerged and untouched, and says why
BMR=$(mktemp -d "$T/bom-merge.XXXXXX"); BMP="B.lanework/aaaa0000-0000-4000-8000-0000000000b1/c0000000-0000-4000-8000-0000000000b1/index.md"
bmdoc() { printf -- '---\nschema: 1\nkind: card\ntitle: "X"\norder: %s\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: owner, kind: human}}\nmodified: {at: %s, by: {name: %s, kind: human}}\n---\n%s\n' "$@"; }
bmdoc 1024 2026-01-01T00:00:00Z owner Base. > "$BMR/b"; bmdoc 2048 2026-01-02T00:00:00Z alice Base. > "$BMR/o"; bmdoc 1024 2026-01-03T00:00:00Z bob Theirs. > "$BMR/t"
bmdrive() { cp "$BMR/$2" "$BMR/ours"; (cd "$BMR" && LC_ALL=$1 python3 -B "$MP" driver "$BMR/$3" "$BMR/ours" "$BMR/$4" "$BMP" 2>"$T/bom-err"); }
rc=0; bmdrive C o b t || rc=$?; [ "$rc" = 0 ] || { echo "lanework-merge.py driver, unmarked: want a lossless merge (rc $rc)"; cat "$T/bom-err"; exit 1; }
cp "$BMR/ours" "$BMR/want"
for f in b t o; do cp "$BMR/$f" "$BMR/$f.m"; bomify "$BMR/$f.m"; done
for L in $BOM_LOCALES; do
  rc=0; bmdrive $L o b.m t.m || rc=$?
  { [ "$rc" = 0 ] && cmp -s "$BMR/ours" "$BMR/want"; } || { echo "lanework-merge.py driver, marked base and theirs ($L): want the unmarked merge (rc $rc)"; cat "$T/bom-err"; exit 1; }
  rc=0; bmdrive $L o.m b t || rc=$?
  { [ "$rc" = 1 ] && cmp -s "$BMR/ours" "$BMR/o.m" && grep -q 'byte-order mark' "$T/bom-err" && grep -qF "$BMP" "$T/bom-err" && ! grep -q Traceback "$T/bom-err"; } \
    || { echo "lanework-merge.py driver, marked ours ($L): want exit 1, ours byte for byte, the mark and the path named (rc $rc)"; cat "$T/bom-err"; exit 1; }
done
# the pass: ours (HEAD) marked, both sides changed the modified line, git left the conflict (no driver installed)
BMG="$BMR/repo"; git init -q -b main "$BMG"; git -C "$BMG" config user.email t@t; git -C "$BMG" config user.name t
mkdir -p "$BMG/$(dirname "$BMP")"; printf -- '---\nschema: 1\nkind: board\ntitle: "B"\nid: aaaa0000-0000-4000-8000-0000000000b0\n---\n' > "$BMG/B.lanework/index.md"
printf -- '---\nschema: 1\nkind: lane\ntitle: "Ideas"\norder: 1024\n---\n' > "$BMG/B.lanework/aaaa0000-0000-4000-8000-0000000000b1/index.md"
cp "$BMR/b" "$BMG/$BMP"; git -C "$BMG" add -A; git -C "$BMG" commit -qm base
git -C "$BMG" checkout -qb side; cp "$BMR/t" "$BMG/$BMP"; git -C "$BMG" commit -qam theirs
git -C "$BMG" checkout -q main; cp "$BMR/o.m" "$BMG/$BMP"; git -C "$BMG" commit -qam ours
! git -C "$BMG" merge -q side >/dev/null 2>&1 || { echo "bom merge pass case: git merged without a conflict"; exit 1; }
h0=$(shasum < "$BMG/$BMP"); rc=0; out=$(python3 -B "$MP" resolve "$BMG" 2>&1) || rc=$?
{ [ "$rc" = 1 ] && grep -q 'byte-order mark' <<<"$out" && [ "$(shasum < "$BMG/$BMP")" = "$h0" ] && [ -n "$(git -C "$BMG" ls-files -u -- "$BMP")" ]; } \
  || { echo "lanework-merge.py resolve, marked ours: want exit 1 naming the mark, the card unmerged and untouched (rc $rc): $out"; exit 1; }
ok "lanework-merge.py reads a marked base or theirs through the mark, never merges over a marked ours (driver: exit 1, ours kept; pass: left unmerged, the mark named), C and UTF-8"
# lanework-merge.py and a comment in a value: the merge's own reader takes it as a comment (by the rule of lib.sh uncomment, and a `#`
# straight after {, [ or , inside a flow value), never writes it into a key or an item, never writes an empty item, and keeps the later
# side's bytes for a value it cannot read. Expected readings are written out as YAML gives them; merged files are read back with PyYAML
rm -rf "${T:?}/mcm"; mkdir -p "$T/mcm"
python3 -B - "$MP" "$T/mcm" <<'PY'
import importlib.util, os, sys, yaml
spec = importlib.util.spec_from_file_location("lwm", sys.argv[1]); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
OUT, bad = sys.argv[2], []

def check(name, fn, want):
    try:
        got = fn()
    except Exception as e:
        got = "%s: %s" % (type(e).__name__, e)
    if got != want:
        bad.append(name); print("FAIL %s: got %r, want %r" % (name, got, want))

def read(text):   # one key's text -> its value, by the reader under test
    return m.parse_value(text.split("\n"))

def doc(kind, keys, at="2026-01-01T00:00:00Z"):
    return "---\nschema: 1\nkind: %s\n%s\nmodified: {at: %s, by: {name: o, kind: human}}\n---\nBody.\n" % (kind, keys, at)

def merged(kind, base, ours, theirs, singles=("priority",)):
    docs = [doc(kind, base), doc(kind, ours, "2026-01-02T00:00:00Z"), doc(kind, theirs, "2026-01-03T00:00:00Z")]
    return m.merge_doc(*docs, kind, set(singles))[0]

def value(text, key):   # the merged file's key as PyYAML reads it
    return yaml.safe_load(text.split("---\n")[1]).get(key, "no key")

def add(shape, entry):   # a block or flow list with one more entry
    return shape.replace("]END", ", %s]" % entry) if "]END" in shape else shape + "\n  - " + entry
def sides(kind, key, shape, o, t):
    return value(merged(kind, shape.replace("]END", "]"), add(shape, o), add(shape, t)), key)

A = {"text": "a", "kind": {"type": "text"}}
B, C = {"text": "b"}, {"text": "c"}
# a comment inside a flow value, on its way to a line break: both sides add a label
for name, lab in (("after a blank", "labels: [{text: a, # why\n  kind: {type: text}}]END"),
                  ("straight after a comma", "labels: [{text: a,# why\n  kind: {type: text}}]END"),
                  ("straight after a brace", "labels: [{# why\n  text: a, kind: {type: text}}]END"),
                  ("straight after a bracket", "labels: [# why } ,\n  {text: a, kind: {type: text}}]END"),
                  ("holding a brace and a comma", "labels: [{text: a, # why }, ] x\n  kind: {type: text}}]END")):
    check("labels, comment " + name, lambda: sides("card", "labels", lab, "{text: b}", "{text: c}"), [A, B, C])
for name, sep in (("after a blank", " # the scale"), ("straight after a comma", "# the scale")):
    cfg = "config: {labels: [{type: prio,%s\n  single: true}]END}" % sep
    check("config, comment " + name,
          lambda: value(merged("board", cfg.replace("]END", "]"), add(cfg, "{type: b}"), add(cfg, "{type: c}")), "config"),
          {"labels": [{"type": "prio", "single": True}, {"type": "b"}, {"type": "c"}]})
    os.makedirs(OUT + "/singles/B.lanework", exist_ok=True)
    open(OUT + "/singles/B.lanework/index.md", "w").write(doc("board", cfg.replace("]END", "]")))
    check("board_singles, comment " + name, lambda: sorted(m.board_singles(OUT + "/singles", "B.lanework")), ["prio", "priority"])
rx = "reactions: [{emoji: x, # c\n  by: {name: a}}]END"
check("reactions, comment in an entry", lambda: sides("comment", "reactions", rx, "{emoji: y}", "{emoji: z}"),
      [{"emoji": "x", "by": {"name": "a"}}, {"emoji": "y"}, {"emoji": "z"}])

# a comment on a key line over a block list
over = "labels: # why\n  - {text: a}"
check("labels: # why, both sides add", lambda: sides("card", "labels", over, "{text: b}", "{text: c}"), [{"text": "a"}, B, C])
plain = "labels:\n  - {text: a}\n  - {text: d}"
check("labels: # why on one side only",
      lambda: value(merged("card", plain, "labels: # why\n  - {text: a}\n  - {text: d}\n  - {text: b}",
                           "labels:\n  - {text: a}\n  - {text: c}"), "labels"), [{"text": "a"}, B, C])
check("config: # why over labels: # why",
      lambda: value(merged("board", "config: # why\n  labels: # why\n    - {type: a}",
                           "config: # why\n  labels: # why\n    - {type: a}\n    - {type: b}",
                           "config: # why\n  labels: # why\n    - {type: a}\n    - {type: c}"), "config"),
      {"labels": [{"type": "a"}, {"type": "b"}, {"type": "c"}]})

# a comment on a dash line
check("- # why over a mapping entry", lambda: read("labels:\n  - # why\n    text: a\n    kind: {type: text}\n  - {text: b}"), [A, B])
check("a dash holding only a comment, siblings stay", lambda: read("labels:\n  - # why\n  - {text: a}\n  - {text: b}"),
      [None, {"text": "a"}, B])
check("a dash holding only a comment, at its key's indent", lambda: read("labels:\n- # why\n- {text: a}"), [None, {"text": "a"}])
check("a dash holding only a comment, last", lambda: read("labels:\n  - {text: a}\n  - # why"), [{"text": "a"}, None])
check("a bare dash at its key's indent under config", lambda: read("config:\n  labels:\n  -\n  - {type: a}\n  other: 1"),
      {"labels": [None, {"type": "a"}], "other": 1})

# a merge never writes an empty item
def k(t):   # a kinded entry: the validator names a kindless one as retired
    return "{text: %s, kind: {type: text}}" % t
old = "labels:\n  - # {text: old}\n  - " + k("a")
got = merged("card", old, old + "\n  - " + k("b"), old + "\n  - " + k("c"))
check("- # {text: old}, both sides add: real entries only", lambda: value(got, "labels"),
      [{"text": t, "kind": {"type": "text"}} for t in "abc"])
open(OUT + "/card.md", "w").write(got.replace("kind: card\n",
    'kind: card\ntitle: "X"\norder: 1024\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: o, kind: human}}\n'))
rold = "reactions:\n  - # {emoji: w}\n  - {emoji: x}"
check("a comment's reactions with a commented-out item",
      lambda: value(merged("comment", rold, rold + "\n  - {emoji: y}", rold + "\n  - ~"), "reactions"), [{"emoji": "x"}, {"emoji": "y"}])
def kinds(extra, value_extra):
    return "config:\n  labels:\n    - # {type: old}\n    - type: a\n      values:\n        - # {text: old}\n        - {text: one}%s%s" % (
        "".join("\n        - " + v for v in value_extra), "".join("\n    - " + k for k in extra))
check("config.labels and its values with commented-out items",
      lambda: value(merged("board", kinds([], []), kinds(["{type: b}"], ["{text: two}"]), kinds(["{type: c}"], ["{text: three}"])), "config"),
      {"labels": [{"type": "a", "values": [{"text": "one"}, {"text": "two"}, {"text": "three"}]}, {"type": "b"}, {"type": "c"}]})

# a comment after a quoted scalar, and a quoted scalar over lines whose continuation starts with `#`
check('type: "skill" # c', lambda: read('config:\n  type: "skill" # c'), {"type": "skill"})
check('title: "abc" # note', lambda: read('title: "abc" # note'), "abc")
check("title: 'abc' # note", lambda: read("title: 'abc' # note"), "abc")
check("the loss line quotes the title without its comment",
      lambda: m.merge_doc(doc("card", 'title: "t"'), doc("card", 'title: "abc" # note', "2026-01-02T00:00:00Z"),
                          doc("card", 'title: "z"', "2026-01-03T00:00:00Z"), "card", set())[1][0]["line"],
      'Title: kept "z"; the other side\'s was "abc".')
check("double-quoted scalar, a continuation line starting with #", lambda: read('title: "p\n  # q"'), "p # q")
check("single-quoted scalar, a continuation line starting with #", lambda: read("title: 'p\n  # q' # c"), "p # q")

# values that cannot be read, even with the comments out: the merge keeps the later side's lines byte for byte
for name, text in (("{a: 1 # why / b: 2}", "{a: 1 # why\n  b: 2}"), ("{color: #ff0000, / b: 1}", "{color: #ff0000,\n  b: 1}"),
                   ("{a: b: c}", "{a: b: c}"), ("{glyph: star, # why tint: x}", "{glyph: star, # why tint: x}")):
    def unread():
        try:
            return "read as %r" % (m.parse_value(("labels: [%s]" % text).split("\n")),)
        except ValueError:
            return "unreadable"
    check("unreadable: " + name, unread, "unreadable")
    for kind, key in (("card", "labels"), ("comment", "reactions"), ("board", "config")):
        v = "%s: [%s]" % (key, text) if key != "config" else "config: {labels: [%s]}" % text
        later = v.replace("[", "[{text: late}, ", 1)
        check("unreadable %s keeps the later side's lines: %s" % (key, name),
              lambda: "\n%s\n" % later in merged(kind, "%s: []" % key, v.replace("[", "[{text: early}, ", 1), later), True)

# unchanged, before and after: a `#` inside quotes or without a blank outside a flow value, a comment on its own line or after a
# one-line value, a stamp, and a label entry and config as the app writes them
for name, text, want in (
        ("# inside double quotes", 'title: "a # b, {# c"', "a # b, {# c"),
        ("# inside single quotes", "title: 'it''s # b'", "it's # b"),
        ("# inside quotes in a flow value", 'labels: [{text: "x,#y {#z", color: \'# w\'}]', [{"text": "x,#y {#z", "color": "# w"}]),
        ("a#b and x#c", "labels: [a#b, {text: x#c}]", ["a#b", {"text": "x#c"}]),
        ("a#b outside a flow value", "title: a#b,#c", "a#b,#c"),
        ("quoted over two lines, # mid-line", 'title: "p\n  q # r"', "p q # r"),
        ("a comment on its own line", "labels:\n# one\n  - {text: a}\n    # two\n  - {text: b}", [{"text": "a"}, B]),
        ("a comment after a one-line value", "title: abc # note", "abc"),
        ("a comment after a one-line {…}", "labels: [{text: a}] # note", [{"text": "a"}]),
        ("a stamp", "created:  {at: 2026-01-01T10:00:00Z, by: {name: claude, kind: agent, session: \"s:1\"}}",
         {"at": "2026-01-01T10:00:00Z", "by": {"name": "claude", "kind": "agent", "session": "s:1"}}),
        ("an unquoted colon with no blank", "labels: [{text: a:b, url: http://x/y}]", [{"text": "a:b", "url": "http://x/y"}]),
        ("an app-written label entry", 'labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]',
         [{"text": "merge", "kind": {"type": "skill", "text": "Skill"}}]),
        ("an app-written config", 'config:\n  labels:\n    - type: "priority"\n      text: "Priority"\n      single: true\n      values:\n'
         '        - {text: "High", color: "#ff0000"}\n        - {text: "Low"}',
         {"labels": [{"type": "priority", "text": "Priority", "single": True,
                      "values": [{"text": "High", "color": "#ff0000"}, {"text": "Low"}]}]})):
    check("unchanged: " + name, lambda: read(text), want)
# a comment straight after a closing quote or a closer: libyaml reads a comment there, in and out of {...} or [...]; both sides add a label
T = {"type": "t"}
for name, lab, want in (
        ("after } over lines", "labels: [{text: a}#note\n  , {text: z}]END", [{"text": "a"}, {"text": "z"}, B, C]),
        ("after a closing quote in a mapping", 'labels: [{text: "a"#x: y\n  }]END', [{"text": "a"}, B, C]),
        ("after a closing } of a nested mapping", "labels: [{text: a, kind: {type: t}}#x: y\n  ]END", [{"text": "a", "kind": T}, B, C])):
    check("comment straight after a closer or a quote: " + name,
          lambda: sides("card", "labels", lab, "{text: b}", "{text: c}"), want)
check('title: "abc"#note', lambda: read('title: "abc"#note'), "abc")
check("title: 'abc'#note", lambda: read("title: 'abc'#note"), "abc")
check('- "a"#note', lambda: read('labels:\n  - "a"#note'), ["a"])
check("a nested list closed, then a comment", lambda: read("labels: [[a]#n\n  , b]"), [["a"], "b"])

def refused_text(text):
    try:
        return "read as %r" % (m.parse_value(text.split("\n")),)
    except ValueError:
        return "unreadable"
# a value the reader refuses (it reads none of it): the key keeps the later side's lines, byte for byte. Ours reads, theirs is later
for name, text in (
        ("one line, a comment after a quote in a mapping", 'labels: [{text: "a"#x: y}]'),
        ("one line, a comment after }", "labels: [{text: a}#note]"),
        ("one line, a comment after a quote", 'labels: ["a"#note]'),
        ("a quoted scalar over lines, its continuation past the entry", 'labels:\n  - text: "p\n      q"\n  - text: z'),
        ("the same, the continuation starting with #", 'labels:\n  - text: "p\n      # q"\n  - text: z'),
        ("a line under a list that belongs to nothing", "labels:\n  - a\n  x: 1"),
        ("a dash over a flow mapping on the next line", "labels:\n  -\n    {text: a}\n  - {text: z}"),
        ("a commented dash over a flow mapping", "labels:\n  - # why\n    {text: a}\n  - {text: z}"),
        ("a commented key over a flow list", "labels: # why\n  [{text: a}]")):
    check("unreadable: " + name, lambda: refused_text(text), "unreadable")
    check("unreadable, kept as the later side's lines: " + name,
          lambda: ("\n%s\n" % text) in merged("card", "labels: []", "labels: [{text: early}]", text), True)
check("unreadable: a commented key over a flow mapping", lambda: refused_text("config: # why\n  {labels: []}"), "unreadable")
check("unreadable, kept as the later side's lines: config over a flow mapping",
      lambda: "\nconfig: # why\n  {labels: []}\n" in merged("board", "config: {}", "config: {labels: [{type: e}]}", "config: # why\n  {labels: []}"), True)

# unchanged, before and after: no comment where a quote is not a closed quote, quoted `#`, and shapes that read whole
for name, text, want in (
        ('a"#b, a plain value', 'title: a"#b', 'a"#b'),
        ('a"#b inside a flow value', 'labels: [a"#b, c]', ['a"#b', "c"]),
        ('a"#b inside a flow mapping', 'labels: [{text: a"#b}]', [{"text": 'a"#b'}]),
        ('"a\\"#b"', 'title: "a\\"#b"', 'a"#b'),
        ("'a''#b'", "title: 'a''#b'", "a'#b"),
        ("it's#1 plain", "title: it's#1", "it's#1"),
        ("a block list at its key's indent", "labels:\n- {text: a}\n- {text: b}", [{"text": "a"}, B]),
        ("a nested list under an entry, then a sibling key",
         "config:\n  labels:\n    - type: a\n      values:\n        - {text: x}\n        - {text: y}\n      single: true\n    - type: b",
         {"labels": [{"type": "a", "values": [{"text": "x"}, {"text": "y"}], "single": True}, {"type": "b"}]}),
        ("a {...} value over indented lines under an entry, then a second entry",
         "labels:\n  - text: a\n    kind: {type: t,\n      x: 1}\n  - text: b", [{"text": "a", "kind": {"type": "t", "x": 1}}, B])):
    check("unchanged: " + name, lambda: read(text), want)
# a {...} value on a dash line that runs over lines is unreadable, a comment on its opening line holding a closer included (main read it
# only when it came last, by the comment's own `}`; with an entry after it main wrote `[{e: "b c"}]`): both sides add a label, the later
# side's lines are kept byte for byte
for name, tail in (("last in the list", ""), ("with an entry after it", "\n  - {text: z}")):
    shape = "labels:\n  - {text: a}\n  - {text: c}\n  - {e: b c # {text: old}\n      }" + tail
    check("unreadable: a {...} value over lines on a dash line, " + name, lambda: refused_text(shape), "unreadable")
    check("unreadable, kept as the later side's lines: a {...} value over lines on a dash line, " + name,
          lambda: ("\n%s\n" % shape) in merged("card", "labels:\n  - {text: a}", "labels:\n  - {text: a}\n  - {text: b}", shape), True)
if bad:
    sys.exit("lanework-merge.py and comments in a value: %d cases failed" % len(bad))
PY
mkdir -p "$T/mcm/V.lanework/aaaa0000-0000-4000-8000-0000000000c1/c0000000-0000-4000-8000-0000000000c1"
printf -- '---\nschema: 1\nkind: board\ntitle: "V"\nid: aaaa0000-0000-4000-8000-0000000000c0\n---\n' > "$T/mcm/V.lanework/index.md"
printf -- '---\nschema: 1\nkind: lane\ntitle: "Ideas"\norder: 1024\n---\n' > "$T/mcm/V.lanework/aaaa0000-0000-4000-8000-0000000000c1/index.md"
cp "$T/mcm/card.md" "$T/mcm/V.lanework/aaaa0000-0000-4000-8000-0000000000c1/c0000000-0000-4000-8000-0000000000c1/index.md"
validate "$T/mcm/V.lanework" >/dev/null || { echo "merged card with a commented-out item fails the validator"; exit 1; }
ok "lanework-merge.py reads a comment in a value as a comment: no key or item holds a # or is empty, both sides' labels, reactions and kinds survive, an unreadable value keeps the later side's lines"
# lanework-merge.py and a respelled frontmatter key (`"modified":`, `'modified':`, `modified :`): a key is named by lib.sh's fm_key rule, so
# the later-stamp read, the restamp and the per-key rules see the one key; a repeated key reads from its last entry; lines stay as written
rm -rf "${T:?}/mkq"; mkdir -p "$T/mkq"
python3 -B - "$MP" "$T/mkq" <<'PY'
import importlib.util, re, sys
spec = importlib.util.spec_from_file_location("lwm", sys.argv[1]); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
bad = []

def check(name, fn, want):
    try:
        got = fn()
    except Exception as e:
        got = "%s: %s" % (type(e).__name__, e)
    if got != want:
        bad.append(name); print("FAIL %s: got %r, want %r" % (name, got, want))

HEAD = "---\nschema: 1\nkind: card\n"
def stamp(at):
    return "{at: %s, by: {name: o, kind: human}}" % at
def doc(note, mod, extra=""):   # mod: the whole modified line(s)
    return "%s%snote: %s\n%s\n---\nBody.\n" % (HEAD, extra, note, mod)
def mods(text):   # every line that names `modified`, however spelled
    return [l for l in text.split("\n") if re.match(r"""["']?modified["']?\s*:""", l)]
def merge(b, o, t):
    return m.merge_doc(b, o, t, "card", set())[0]

T1, T2, T3 = "2026-01-01T00:00:00Z", "2026-01-02T00:00:00Z", "2026-01-03T00:00:00Z"
spell = (("a quoted key", '"modified": ' + stamp(T3)), ("a single-quoted key", "'modified': " + stamp(T3)),
         ("a spaced key", "modified : " + stamp(T3)), ("a spaced quoted key", '"modified" : ' + stamp(T3)),
         ("a quoted block key", '"modified":\n  at: %s\n  by: {name: o, kind: human}' % T3))
for name, line in spell:
    # the later side carries the respelled key: it is judged later, its state wins, and the file holds one `modified`
    got = merge(doc("a", "modified: " + stamp(T1)), doc("b", "modified: " + stamp(T2)), doc("c", line))
    check("later side, " + name + ": its state wins", lambda: "note: c\n" in got, True)
    check("later side, " + name + ": one modified key", lambda: len(mods(got)), 1)
    # a restamp (a trash arrival) replaces the key, never writes a second
    r = m.restamp(doc("a", line).encode(), "smoke").decode()
    check("restamp, " + name + ": one modified key", lambda: len(mods(r)), 1)
    check("restamp, " + name + ": the canonical line", lambda: [l[:14] for l in mods(r)], ["modified: {at:"])
    check("restamp, " + name + ": the block lines go with it", lambda: "\n  at: " in r, False)

# one key twice: judged by its last entry, as the validator and the readers read it
old, new = "modified: " + stamp(T1), '"modified": ' + stamp(T3)
check("modified above \"modified\": the last entry is the stamp",
      lambda: m.later(m.split_doc(doc("o", old + "\n" + new))[0], m.split_doc(doc("t", "modified: " + stamp(T2)))[0]), "ours")
check("modified above \"modified\": the later side wins the merge",
      lambda: "note: o\n" in merge(doc("a", "modified: " + stamp(T1)), doc("o", old + "\n" + new), doc("t", "modified: " + stamp(T2))), True)
# green before and after: the reverse order (what a restamp wrote) is judged by the new stamp
rev = '"modified": ' + stamp(T1) + "\nmodified: " + stamp(T3)
check("\"modified\" above modified: judged by the new stamp",
      lambda: m.later(m.split_doc(doc("o", rev))[0], m.split_doc(doc("t", "modified: " + stamp(T2)))[0]), "ours")

# a plain key written twice on every side: the last value on both lines, no collapse
tw = lambda note: doc(note, "modified: " + stamp(T2), "order: 1\norder: 2\n")
got = merge(doc("a", "modified: " + stamp(T1), "order: 1\norder: 2\n"), tw("b"), doc("c", "modified: " + stamp(T3), "order: 1\norder: 2\n"))
check("order twice on every side: the last value on both lines", lambda: [l for l in got.split("\n") if l.startswith("order")], ["order: 2", "order: 2"])

# a quoted `"labels"` with one label added on each side: both kept
lab = lambda *x: '"labels":\n' + "".join("  - {text: %s, kind: {type: text}}\n" % t for t in x)
got = merge(doc("n", "modified: " + stamp(T1), lab("a")), doc("n", "modified: " + stamp(T2), lab("a", "b")), doc("n", "modified: " + stamp(T3), lab("a", "c")))
check("quoted labels, each side adds one", lambda: sorted(re.findall(r"text: \"?(\w)", got)), ["a", "b", "c"])

# guard, green before and after: a leading comment line and a `"#":` key both come through a merge as written
g = lambda note, at: "---\n# lead\n\"#\": x\nschema: 1\nkind: card\nnote: %s\nmodified: %s\n---\nBody.\n" % (note, stamp(at))
got = merge(g("a", T1), g("b", T2), g("c", T3))
check("a leading comment and a \"#\": key survive a merge", lambda: (got.split("\n")[1:3], got.count("# lead"), got.count('"#": x')),
      (["# lead", '"#": x'], 1, 1))
if bad:
    sys.exit("lanework-merge.py and a respelled key: %d cases failed" % len(bad))
PY
# the driver, the later side carrying a quoted modified: its state wins, one modified key, exit 0
kq() { printf -- '---\nschema: 1\nkind: card\ntitle: "X"\norder: 1024\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: owner, kind: human}}\nnote: %s\n%s\n---\nBody.\n' "$@"; }
kq a 'modified: {at: 2026-01-01T00:00:00Z, by: {name: o, kind: human}}' > "$T/mkq/b"; kq b 'modified: {at: 2026-01-02T00:00:00Z, by: {name: o, kind: human}}' > "$T/mkq/o"
kq c '"modified": {at: 2026-01-03T00:00:00Z, by: {name: o, kind: human}}' > "$T/mkq/t"
rc=0; (cd "$T/mkq" && python3 -B "$MP" driver "$T/mkq/b" "$T/mkq/o" "$T/mkq/t" "$BMP" 2>"$T/mkq/err") || rc=$?
{ [ "$rc" = 0 ] && grep -qx 'note: c' "$T/mkq/o" && [ "$(grep -cE "^[\"']?modified[\"']? *:" "$T/mkq/o")" = 1 ]; } \
  || { echo "lanework-merge.py driver, the later side with a quoted modified: want its state and one modified key, exit 0 (rc $rc)"; cat "$T/mkq/err" "$T/mkq/o"; exit 1; }
ok "lanework-merge.py names a key by one rule (quotes and blanks before the colon dropped): a quoted or spaced modified is judged, replaced by a restamp and never written twice, a repeated key reads from its last entry, a quoted labels merges, and a leading comment and a \"#\": key survive"
}

sec_migrate() {
# migrate: migrate-asks.py over scratch boards built from tests/fixtures/migrate/<case>/{before.md,after.md}. A case dir may also hold
# `waiting` (its card's waiting mark points at the comment), `skip` (the script prints a skip line holding that text and leaves the file
# as it is) and `odd` (kept off the validated board: a BOM or no frontmatter fails the validator by design)
MA="$SK/migrate/scripts/migrate-asks.py"; FX="$ROOT/tests/fixtures/migrate"; mkdir -p "$T/mg"
# mg_build <board> <odd board>: the founding templates' board, one card per case, its comment the case's before.md
mg_build() { local b="$1" ob="$2" c n=0 dest lane card com cdir
  for dest in "$b" "$ob"; do "$SK/lanework/scripts/found-board.sh" "$dest" --index "$SK/lanework/templates/pipeline-index.md" \
    --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified='`make check`' --model smoke >/dev/null; done
  for c in "$FX"/*/; do c="${c%/}"; n=$((n + 1)); dest="$b"; [ ! -e "$c/odd" ] || dest="$ob"
    lane=$(dirname "$(lane_of "$dest" Ideas)"); card=$(printf 'bbbbbbbb-0000-4000-8000-%012d' "$n"); com=$(printf 'cccccccc-0000-4000-8000-%012d' "$n")
    [ ! -e "$c/trash" ] || lane="$dest/.trash"   # a trashed card: flat under the board's .trash/
    cdir="$lane/$card"; mkdir -p "$cdir/comments/$com"
    { printf -- '---\nschema: 1\nkind: card\ntitle: "Case %s"\norder: 1024\ncreated:  %s\nmodified: %s\n' "$(basename "$c")" "$STAMP" "$STAMP"
      [ ! -e "$c/waiting" ] || printf 'waiting: {for: kim, since: 2026-10-01T00:00:00Z, comment: %s}\n' "$com"
      [ ! -e "$c/waiting-other" ] || printf 'waiting: {for: kim, since: 2026-10-01T00:00:00Z, comment: dddddddd-0000-4000-8000-000000000001}\n'   # another comment's uuid
      printf -- '---\nBody.\n'; } > "$cdir/index.md"
    cp "$c/before.md" "$cdir/comments/$com/index.md"
  done; }
# mg_path <board> <case>: the case's comment file on a board built by mg_build (the n-th case in glob order)
mg_path() { local c n=0; for c in "$FX"/*/; do n=$((n + 1)); [ "$(basename "$c")" != "$2" ] || { find "$1" -path "*/bbbbbbbb-0000-4000-8000-$(printf '%012d' "$n")/comments/cccccccc-0000-4000-8000-$(printf '%012d' "$n")/index.md" | head -1; return; }; done; }
# mg_digest <dir>: one checksum line per file, .git left out (git status refreshes its index)
mg_digest() { (cd "$1" && find . -name .git -prune -o -type f -print0 | sort -z | xargs -0 cksum); }
# mg_check <board> <odd board>: every case holds exactly its after.md (or its before.md where it has none), every modified line unchanged
mg_check() { local c k dest
  for c in "$FX"/*/; do c="${c%/}"; k=$(basename "$c"); dest="$1"; [ ! -e "$c/odd" ] || dest="$2"
    cmp -s "$c/after.md" "$(mg_path "$dest" "$k")" || { echo "migrate case $k: not its after.md"; diff <(cat -vet "$c/after.md") <(cat -vet "$(mg_path "$dest" "$k")") | head -20; return 1; }
    [ "$(grep -a '^modified:' "$c/before.md")" = "$(grep -a '^modified:' "$(mg_path "$dest" "$k")")" ] || { echo "migrate case $k: modified restamped"; return 1; }
  done; }
mg_build "$T/mg/Migrate.lanework" "$T/mg/Odd.lanework"
# dry run first: the same lines as the real run, nothing written
D0=$(mg_digest "$T/mg/Migrate.lanework"); DO0=$(mg_digest "$T/mg/Odd.lanework")
rc=0; "$MA" "$T/mg/Migrate.lanework" --dry-run >"$T/mg/dry.out" 2>"$T/mg/dry.err" || rc=$?
[ "$rc" = 0 ] && [ "$D0" = "$(mg_digest "$T/mg/Migrate.lanework")" ] && grep -q '^would convert [1-9]' "$T/mg/dry.out" || { echo "migrate --dry-run: rc $rc, or a file changed, or no count"; cat "$T/mg/dry.out" "$T/mg/dry.err"; exit 1; }
ok "migrate-asks.py --dry-run prints its lines and a would-convert count, exits 0 and writes nothing"
rc=0; "$MA" "$T/mg/Migrate.lanework" >"$T/mg/run.out" 2>"$T/mg/run.err" || rc=$?; [ "$rc" = 0 ] || { echo "migrate run: rc $rc"; cat "$T/mg/run.out" "$T/mg/run.err"; exit 1; }
rc=0; "$MA" "$T/mg/Odd.lanework" >"$T/mg/odd.out" 2>"$T/mg/odd.err" || rc=$?; [ "$rc" = 0 ] || { echo "migrate run (odd board): rc $rc"; cat "$T/mg/odd.out" "$T/mg/odd.err"; exit 1; }
diff <(grep -v '^would convert' "$T/mg/dry.out" | sed 's/^/x /') <(grep -v '^converted' "$T/mg/run.out" | sed 's/^/x /') >/dev/null || { echo "migrate: dry-run lines differ from the real run's"; diff "$T/mg/dry.out" "$T/mg/run.out"; exit 1; }
mg_check "$T/mg/Migrate.lanework" "$T/mg/Odd.lanework" || exit 1
ok "migrate-asks.py: every case under tests/fixtures/migrate becomes its after.md byte for byte (CRLF read as the app did, leading blanks, escaping, no-option rows, tails kept, a code span or email is no handle), no modified stamp changes, and the dry run printed the same lines"
n=0; SK1=0; SK2=0
for c in "$FX"/*/; do c="${c%/}"; n=$((n + 1)); k=$(basename "$c"); dest="$T/mg/run.out"; [ ! -e "$c/odd" ] || dest="$T/mg/odd.out"; u=$(printf 'cccccccc-0000-4000-8000-%012d' "$n")
  if [ -f "$c/skip" ]; then
    grep -q "^skip .*/$u/index.md: .*$(head -1 "$c/skip")" "$dest" || { echo "migrate case $k: no skip line holding '$(head -1 "$c/skip")'"; cat "$dest"; exit 1; }
    if [ -e "$c/odd" ]; then SK2=$((SK2 + 1)); else SK1=$((SK1 + 1)); fi
  elif cmp -s "$c/before.md" "$c/after.md"; then
    ! grep -q "$u" "$dest" || { echo "migrate case $k: printed a line for a comment it leaves alone"; cat "$dest"; exit 1; }
  fi
done
[ "$(grep -c '^convert ' "$T/mg/run.out")" = "$(grep -c '^convert ' "$T/mg/dry.out")" ] && grep -qx "converted [1-9][0-9]*, skipped $SK1" "$T/mg/run.out" && grep -qx "converted 0, skipped $SK2" "$T/mg/odd.out" \
  && [ "$(head -1 "$T/mg/run.out")" = "board $T/mg/Migrate.lanework" ] || { echo "migrate: count or board line (want $SK1 and $SK2 skips)"; cat "$T/mg/run.out" "$T/mg/odd.out"; exit 1; }
ok "migrate-asks.py: every skip case prints a skip line naming its comment and the reason, a comment it leaves alone prints nothing, the board is named once first, and the count line counts the skips"
validate "$T/mg/Migrate.lanework" >/dev/null || { echo "migrated board fails the validator"; exit 1; }
ok "migrate-asks.py: the migrated board passes the board validator (block-form ask: for, options as flow maps with quoted text)"
# every comment it converted is a well-formed ask (the one copy of the rule, work/scripts/ask-key.py)
MGN=0; MGBAD=""
while IFS= read -r mgl; do mgp="${mgl#convert }"; mgp="${mgp%%: *}"; MGN=$((MGN + 1))
  python3 -I -B "$SK/work/scripts/ask-key.py" check "$T/mg/Migrate.lanework/$mgp" >/dev/null 2>&1 || MGBAD="$MGBAD $mgp"
done < <(grep '^convert ' "$T/mg/run.out")
[ "$MGN" = "$(grep -c '^convert ' "$T/mg/run.out")" ] && [ "$MGN" -ge 1 ] && [ -z "$MGBAD" ] || { echo "migrate: converted comments failing ask-key.py check (of $MGN):$MGBAD"; exit 1; }
ok "migrate-asks.py: ask-key.py check passes on every one of the $MGN comments it converted"
D1=$(mg_digest "$T/mg/Migrate.lanework"); DO1=$(mg_digest "$T/mg/Odd.lanework")
"$MA" "$T/mg/Migrate.lanework" >"$T/mg/again.out"; "$MA" "$T/mg/Odd.lanework" >"$T/mg/again2.out"
[ "$D1" = "$(mg_digest "$T/mg/Migrate.lanework")" ] && [ "$DO1" = "$(mg_digest "$T/mg/Odd.lanework")" ] && ! grep -q '^convert ' "$T/mg/again.out" "$T/mg/again2.out" \
  && [ -z "$(cat "$T/mg/again.out" "$T/mg/again2.out" | grep -v '^board \|^skip \|^converted 0, skipped ' || true)" ] || { echo "migrate second run changed something or printed a convert line"; cat "$T/mg/again.out" "$T/mg/again2.out"; exit 1; }
ok "migrate-asks.py: a second run changes nothing and prints only the skip lines and the count"
# refusals
mkdir -p "$T/mg/plain"; rc=0; "$MA" "$T/mg/plain" >"$T/mg/o" 2>"$T/mg/e" || rc=$?
[ "$rc" = 1 ] && grep -q 'not a board' "$T/mg/e" || { echo "migrate on a non-board: rc $rc"; cat "$T/mg/e"; exit 1; }
rc=0; "$MA" "$T/mg/nope" >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "migrate on a missing folder: rc $rc"; exit 1; }
rc=0; "$MA" "$T/mg/plain" --bogus >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "migrate unknown flag: rc $rc"; exit 1; }
rc=0; "$MA" a b >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "migrate two boards: rc $rc"; exit 1; }
ok "migrate-asks.py: a folder with no index.md and a missing folder exit 1 (not a board); a bad flag or a second board exits 2"
# symlinks: a link to a folder or an index.md is never followed, whether it points outside the board or inside it; the outside files stay as they were
LB="$T/mg/Links.lanework"; OUT="$T/mg/outside"; mkdir -p "$OUT/c1" "$OUT/card/comments/x" "$OUT/lane/cardz/comments/c" "$OUT/cmts/y"
"$SK/lanework/scripts/found-board.sh" "$LB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified='`make check`' --model smoke >/dev/null; mkguide "$LB" 130
LL=$(dirname "$(lane_of "$LB" Ideas)"); CA="$LL/aaaaaaaa-0000-4000-8000-00000000000a"; CC="$LL/aaaaaaaa-0000-4000-8000-00000000000c"
cardmd() { printf -- '---\nschema: 1\nkind: card\ntitle: "%s"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nBody.\n' "$1" "$STAMP" "$STAMP"; }
mkdir -p "$CA/comments/cccccccc-0000-4000-8000-000000000001" "$CA/comments/cccccccc-0000-4000-8000-000000000004" "$CA/comments/cccccccc-0000-4000-8000-000000000005" "$CC"
cardmd A > "$CA/index.md"; cardmd C > "$CC/index.md"; cardmd Out > "$OUT/card/index.md"; cardmd Z > "$OUT/lane/cardz/index.md"
for f in "$OUT/c1/index.md" "$OUT/card/comments/x/index.md" "$OUT/lane/cardz/comments/c/index.md" "$OUT/cmts/y/index.md" "$OUT/idx.md" "$CA/comments/cccccccc-0000-4000-8000-000000000001/index.md"; do cp "$FX/named_opts/before.md" "$f"; done
ln -s "$OUT/c1" "$CA/comments/cccccccc-0000-4000-8000-000000000002"                        # a comment folder out of the board
ln -s cccccccc-0000-4000-8000-000000000001 "$CA/comments/cccccccc-0000-4000-8000-000000000003"   # a comment folder to another one in the board
ln -s "$OUT/idx.md" "$CA/comments/cccccccc-0000-4000-8000-000000000004/index.md"            # an index.md out of the board
ln -s ../cccccccc-0000-4000-8000-000000000001/index.md "$CA/comments/cccccccc-0000-4000-8000-000000000005/index.md"   # an index.md to another one in the board
ln -s "$OUT/card" "$LL/aaaaaaaa-0000-4000-8000-00000000000b"                                 # a card folder out of the board
ln -s "$OUT/lane" "$LB/aaaaaaaa-0000-4000-8000-0000000000ff"                                 # a lane folder out of the board
ln -s "$OUT/cmts" "$CC/comments"                                                             # a comments folder out of the board
ln -s "$T/mg/no-such-folder" "$LB/aaaaaaaa-0000-4000-8000-0000000000fe"; ln -s "$T/mg/no-such-folder" "$LL/aaaaaaaa-0000-4000-8000-00000000000e"; ln -s "$T/mg/no-such-folder" "$CA/comments/cccccccc-0000-4000-8000-000000000006"   # broken links to a lane, a card, a comment folder
CD="$LL/aaaaaaaa-0000-4000-8000-00000000000d"; mkdir -p "$CD"; cardmd D > "$CD/index.md"; ln -s "$CA/comments" "$CD/comments"   # a comments folder to another card's, in the board
O0=$(mg_digest "$OUT"); rc=0; "$MA" "$LB" >"$T/mg/links.out" 2>"$T/mg/links.err" || rc=$?
[ "$rc" = 0 ] && [ "$O0" = "$(mg_digest "$OUT")" ] && [ "$(grep -c '^skip .*symlink' "$T/mg/links.out")" = 11 ] && [ "$(grep -c '^convert ' "$T/mg/links.out")" = 1 ] \
  && grep -q '^convert .*cccccccc-0000-4000-8000-000000000001/index.md' "$T/mg/links.out" && grep -qx 'converted 1, skipped 11' "$T/mg/links.out" \
  && cmp -s "$FX/named_opts/after.md" "$CA/comments/cccccccc-0000-4000-8000-000000000001/index.md" \
  || { echo "migrate on a board with symlinks (rc $rc): want 11 skip lines, 1 convert, the outside files unchanged"; cat "$T/mg/links.out" "$T/mg/links.err"; exit 1; }
ok "migrate-asks.py: a symlinked lane, card, comments or comment folder, or a symlinked index.md, pointing outside the board or inside it, is never followed: a skip line each (a broken link to a lane, card or comment folder too), the files outside the board byte for byte as they were"
mkdir -p "$T/mg/repo"; git init -q "$T/mg/repo"; mg_build "$T/mg/repo/Migrate.lanework" "$T/mg/repo/Odd.lanework"
GC() { git -C "$T/mg/repo" -c user.name=smoke -c user.email=smoke@example.invalid "$@"; }
GC add -A >/dev/null; GC commit -q -m seed
NP=$(mg_path "$T/mg/repo/Migrate.lanework" named_opts); printf 'edited\n' >> "$NP"
R0=$(mg_digest "$T/mg/repo"); rc=0; "$MA" "$T/mg/repo/Migrate.lanework" >"$T/mg/o" 2>"$T/mg/e" || rc=$?
[ "$rc" = 1 ] && [ "$R0" = "$(mg_digest "$T/mg/repo")" ] && grep -q 'uncommitted' "$T/mg/e" && grep -q 'named_opts\|bbbbbbbb' "$T/mg/e" && [ ! -s "$T/mg/o" ] || { echo "migrate on a dirty board: want exit 1, nothing written, the file named (rc $rc)"; cat "$T/mg/o" "$T/mg/e"; exit 1; }
rc=0; "$MA" "$T/mg/repo/Migrate.lanework" --dry-run >"$T/mg/o" 2>"$T/mg/e" || rc=$?
[ "$rc" = 0 ] && [ "$R0" = "$(mg_digest "$T/mg/repo")" ] && grep -q 'uncommitted' "$T/mg/e" || { echo "migrate --dry-run on a dirty board: want exit 0, a note, nothing written (rc $rc)"; cat "$T/mg/e"; exit 1; }
rc=0; "$MA" "$T/mg/repo/Migrate.lanework" --force >"$T/mg/o" 2>"$T/mg/e" || rc=$?
[ "$rc" = 0 ] && ! cmp -s "$NP" "$FX/named_opts/before.md" && grep -q '^ask:' "$NP" || { echo "migrate --force on a dirty board: rc $rc"; cat "$T/mg/e"; exit 1; }
ok "migrate-asks.py: a board in a git repo with uncommitted changes to a file it would rewrite is refused (exit 1, nothing written, the file named); --dry-run only notes it; --force applies"
mkdir -p "$T/mg/repo2"; git init -q "$T/mg/repo2"; mg_build "$T/mg/repo2/Migrate.lanework" "$T/mg/repo2/Odd.lanework"
git -C "$T/mg/repo2" -c user.name=smoke -c user.email=smoke@example.invalid add -A >/dev/null; git -C "$T/mg/repo2" -c user.name=smoke -c user.email=smoke@example.invalid commit -q -m seed
rc=0; "$MA" "$T/mg/repo2/Migrate.lanework" >/dev/null 2>"$T/mg/e" || rc=$?; [ "$rc" = 0 ]
[ "$rc" = 0 ] && cmp -s "$FX/named_opts/after.md" "$(mg_path "$T/mg/repo2/Migrate.lanework" named_opts)" || { echo "migrate on a clean committed board: rc $rc"; cat "$T/mg/e"; exit 1; }
ok "migrate-asks.py: a clean committed board in a git repo is migrated; the files left behind are one clean diff"
# migrate-asks.py reads a card's `waiting` through a UTF-8 byte-order mark: every case whose card holds the mark (`waiting` cases) still
# becomes its after.md, in both locales; the marked card itself is never written
for L in $BOM_LOCALES; do
  MB="$T/mg/bom-$L"; mkdir -p "$MB"; mg_build "$MB/Migrate.lanework" "$MB/Odd.lanework"
  for c in "$FX"/*/; do [ -e "$c/waiting" ] || continue; cf="$(dirname "$(dirname "$(dirname "$(mg_path "$MB/Migrate.lanework" "$(basename "$c")")")")")/index.md"
    bomify "$cf"; cp "$cf" "$cf.saved"; done
  LC_ALL=$L "$MA" "$MB/Migrate.lanework" >/dev/null 2>&1 && LC_ALL=$L "$MA" "$MB/Odd.lanework" >/dev/null 2>&1 || { echo "migrate-asks.py with marked cards ($L) failed"; exit 1; }
  mg_check "$MB/Migrate.lanework" "$MB/Odd.lanework" || { echo "migrate-asks.py with marked cards ($L): a case is not its after.md"; exit 1; }
  for s in "$MB"/Migrate.lanework/*/*/index.md.saved; do cmp -s "$s" "${s%.saved}" || { echo "migrate-asks.py wrote a marked card ($L): ${s%.saved}"; exit 1; }; done
done
ok "migrate-asks.py reads a card's waiting through a byte-order mark: every waiting case still becomes its after.md, the marked card untouched (C and UTF-8)"
# mg_check's failure line, exercised on a green run: a changed case on a scratch copy prints a diff with `$` line ends, never cat's usage text
MCB="$T/mg/check-copy/Migrate.lanework"; mkdir -p "$T/mg/check-copy"; cp -R "$T/mg/Migrate.lanework" "$MCB"
printf 'changed\there\n' >> "$(mg_path "$MCB" named_opts)"; rc=0; mco=$(mg_check "$MCB" "$T/mg/Odd.lanework" 2>&1) || rc=$?
{ [ "$rc" = 1 ] && grep -q '^migrate case named_opts: not its after.md' <<<"$mco" && grep -qF 'changed^Ihere$' <<<"$mco" && ! grep -q 'illegal option' <<<"$mco"; } \
  || { echo "mg_check on a changed case: want rc 1, the case line, a diff with ^I and \$ line ends, no cat usage text (rc $rc)"; printf '%s\n' "$mco"; exit 1; }
ok "mg_check: a case that is not its after.md prints the case line and a diff with \$ line ends and ^I tabs (cat -vet, BSD and GNU), no cat usage text"
# the guide's ask-key gate (lib.sh GUIDE_FLOOR) is a refusal: below it exit 1 and nothing written, the dry run still prints its plan and notes it; at it, and with no stamp (the cases above), it converts
for g in 129 130; do GM="$T/mg/Gate$g.lanework"; mg_build "$GM" "$T/mg/Gate${g}odd.lanework"; mkguide "$GM" "$g"; G0=$(mg_digest "$GM")
  rc=0; "$MA" "$GM" >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
  if [ "$g" = 129 ]; then
    [ "$rc" = 1 ] && [ "$G0" = "$(mg_digest "$GM")" ] && [ ! -s "$T/mg/g.out" ] && [ "$(grep -c . "$T/mg/g.err")" = 1 ] && grep -q '129' "$T/mg/g.err" || { echo "migrate on a v129 board: want exit 1, nothing written, one stderr line naming 129 (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
    rc=0; "$MA" "$GM" --dry-run >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
    [ "$rc" = 0 ] && [ "$G0" = "$(mg_digest "$GM")" ] && grep -q '^would convert [1-9]' "$T/mg/g.out" && grep -q 'applying would refuse' "$T/mg/g.err" && grep -q '129' "$T/mg/g.err" || { echo "migrate --dry-run on a v129 board: want exit 0, the plan, a note on stderr (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
  else
    [ "$rc" = 0 ] && grep -q '^converted [1-9]' "$T/mg/g.out" && [ "$G0" != "$(mg_digest "$GM")" ] || { echo "migrate on a v130 board: want it converted (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
  fi
done
ok "migrate-asks.py refuses a board whose guide is below GUIDE_FLOOR (v129: exit 1, nothing written, one stderr line naming 129; --dry-run exits 0 with its plan and a note) and converts at the gate (v130)"
# the three gate faults each have their own refusal: a lib.sh that cannot be read (a broken install: no word of the app), a guide with no readable number (no `?`), a board below the gate (above)
LONE="$T/mg/lone"; mkdir -p "$LONE/migrate/scripts" "$LONE/work/scripts"; cp "$MA" "$LONE/migrate/scripts/"; cp "$SK/work/scripts/ask-key.py" "$LONE/work/scripts/"
GL="$T/mg/GateLib.lanework"; mg_build "$GL" "$T/mg/GateLibodd.lanework"; mkguide "$GL" 130; G0=$(mg_digest "$GL")
rc=0; python3 -B "$LONE/migrate/scripts/migrate-asks.py" "$GL" >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
[ "$rc" = 1 ] && [ "$G0" = "$(mg_digest "$GL")" ] && [ ! -s "$T/mg/g.out" ] && grep -q 'lib\.sh' "$T/mg/g.err" && ! grep -qi 'guide line\|Lanework app\|?' "$T/mg/g.err" \
  || { echo "migrate with no lanework/scripts/lib.sh: want exit 1, nothing written, stderr naming lib.sh and not the guide line or the app (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
rc=0; python3 -B "$LONE/migrate/scripts/migrate-asks.py" "$GL" --dry-run >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
[ "$rc" = 0 ] && [ "$G0" = "$(mg_digest "$GL")" ] && grep -q '^would convert [1-9]' "$T/mg/g.out" && grep -q 'lib\.sh' "$T/mg/g.err" && grep -q 'applying would refuse' "$T/mg/g.err" && ! grep -qi 'guide line\|Lanework app\|?' "$T/mg/g.err" \
  || { echo "migrate --dry-run with no lib.sh: want exit 0, the plan, a note naming lib.sh (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
GN="$T/mg/GateNoNum.lanework"; mg_build "$GN" "$T/mg/GateNoNumodd.lanework"; printf 'no version here\n\nBody.\n' > "$GN/CLAUDE.md"; G0=$(mg_digest "$GN")
rc=0; "$MA" "$GN" >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
[ "$rc" = 1 ] && [ "$G0" = "$(mg_digest "$GN")" ] && [ ! -s "$T/mg/g.out" ] && [ "$(grep -c . "$T/mg/g.err")" = 1 ] && grep -q 'no readable version number' "$T/mg/g.err" && ! grep -q '?' "$T/mg/g.err" \
  || { echo "migrate on a guide with no number: want exit 1, nothing written, one stderr line saying no readable version number, no '?' (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
rc=0; "$MA" "$GN" --dry-run >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
[ "$rc" = 0 ] && [ "$G0" = "$(mg_digest "$GN")" ] && grep -q '^would convert [1-9]' "$T/mg/g.out" && grep -q 'no readable version number' "$T/mg/g.err" && grep -q 'applying would refuse' "$T/mg/g.err" && ! grep -q '?' "$T/mg/g.err" \
  || { echo "migrate --dry-run on a guide with no number: want exit 0, the plan, a note (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
# a guide stamped twice on its first line is no broken install (the app remedy), and a lib.sh that sources but lacks guide_absent is no board below the gate (the install remedy)
GD="$T/mg/GateTwice.lanework"; mg_build "$GD" "$T/mg/GateTwiceodd.lanework"; mkguide "$GD" 130; printf '<!-- lanework-agent-guide v129 lanework-agent-guide v129 -->\n\nBody.\n' > "$GD/CLAUDE.md"; G0=$(mg_digest "$GD")
rc=0; "$MA" "$GD" >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
[ "$rc" = 1 ] && [ "$G0" = "$(mg_digest "$GD")" ] && grep -q 'no readable version number' "$T/mg/g.err" && ! grep -q 'cannot read\|?' "$T/mg/g.err" \
  || { echo "migrate on a guide stamped twice: want exit 1, nothing written, no readable version number, not a lib.sh refusal (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
rc=0; "$MA" "$GD" --dry-run >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
[ "$rc" = 0 ] && grep -q '^would convert [1-9]' "$T/mg/g.out" && grep -q 'no readable version number' "$T/mg/g.err" && ! grep -q 'cannot read' "$T/mg/g.err" \
  || { echo "migrate --dry-run on a guide stamped twice: want exit 0, the plan, the no-number note (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
OLD="$T/mg/oldlib"; mkdir -p "$OLD/migrate/scripts" "$OLD/work/scripts" "$OLD/lanework/scripts"; cp "$MA" "$OLD/migrate/scripts/"; cp "$SK/work/scripts/ask-key.py" "$OLD/work/scripts/"
printf 'GUIDE_FLOOR=130\nguide_version() { return 1; }\n' > "$OLD/lanework/scripts/lib.sh"
GO="$T/mg/GateOldLib.lanework"; mg_build "$GO" "$T/mg/GateOldLibodd.lanework"; mkguide "$GO" 130; G0=$(mg_digest "$GO")
rc=0; python3 -B "$OLD/migrate/scripts/migrate-asks.py" "$GO" >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?
[ "$rc" = 1 ] && [ "$G0" = "$(mg_digest "$GO")" ] && grep -q 'lib\.sh' "$T/mg/g.err" && ! grep -qi 'guide line\|Lanework app' "$T/mg/g.err" \
  || { echo "migrate with a lib.sh lacking guide_absent: want exit 1, nothing written, lib.sh named, no gate line or app remedy (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; exit 1; }
# a hand-broken lib.sh, cut from the live one at run time: one that prints when sourced gives the clean one's verdict (below the gate: the same
# line; at it: converts); one lacking a function the gate calls is a broken install. Every failing shape is printed before the exit
MGL="$SK/lanework/scripts/lib.sh"; MGF=""
mg_lib() { mkdir -p "$1/migrate/scripts" "$1/work/scripts" "$1/lanework/scripts"; cp "$MA" "$1/migrate/scripts/"; cp "$SK/work/scripts/ask-key.py" "$1/work/scripts/"; cat > "$1/lanework/scripts/lib.sh"; }
mg_has() { bash -c '. "$1" >/dev/null; type "$2" >/dev/null 2>&1' _ "$1" "$2"; }
mg_try() { rc=0; python3 -B "$1/migrate/scripts/migrate-asks.py" "${@:2}" >"$T/mg/g.out" 2>"$T/mg/g.err" || rc=$?; }
mg_bad() { MGF=1; echo "$1 (rc $rc)"; cat "$T/mg/g.out" "$T/mg/g.err"; }
{ printf 'echo "a line from lib.sh"\n'; cat "$MGL"; } | mg_lib "$T/mg/noisylib"
[ "$(bash -c '. "$1"' _ "$T/mg/noisylib/lanework/scripts/lib.sh")" = "a line from lib.sh" ] || { echo "migrate: the noisy lib.sh copy prints no line when sourced"; exit 1; }
for f in guide_absent guide_version; do
  { cat "$MGL"; printf '\nunset -f %s\n' "$f"; } | mg_lib "$T/mg/no_$f"
  mg_has "$MGL" "$f" && ! mg_has "$T/mg/no_$f/lanework/scripts/lib.sh" "$f" || { echo "migrate: the lib.sh copy without $f was not cut (is $f still in lib.sh?)"; exit 1; }
done
for g in 129 130; do mg_build "$T/mg/Lib$g.lanework" "$T/mg/Lib${g}odd.lanework"; mkguide "$T/mg/Lib$g.lanework" "$g"; done
L9="$T/mg/Lib129.lanework"; L0="$T/mg/Lib130.lanework"; G9=$(mg_digest "$L9"); G0=$(mg_digest "$L0")
for d in "" --dry-run; do
  rc=0; "$MA" "$L9" $d >"$T/mg/c.out" 2>"$T/mg/c.err" || rc=$?; want=$rc
  mg_try "$T/mg/noisylib" "$L9" $d
  [ "$rc" = "$want" ] && [ "$G9" = "$(mg_digest "$L9")" ] && grep -q 'guide line is 129, below 130' "$T/mg/c.err" && cmp -s "$T/mg/c.out" "$T/mg/g.out" && cmp -s "$T/mg/c.err" "$T/mg/g.err" \
    || mg_bad "migrate $d with a noisy lib.sh on a v129 board: want the clean run's exit and output byte for byte, nothing written"
done
LN="$T/mg/LibNoisy130.lanework"; cp -R "$L0" "$LN"
mg_try "$T/mg/noisylib" "$LN" --dry-run
[ "$rc" = 0 ] && [ "$G0" = "$(mg_digest "$LN")" ] && grep -q '^would convert [1-9]' "$T/mg/g.out" && [ ! -s "$T/mg/g.err" ] || mg_bad "migrate --dry-run with a noisy lib.sh on a v130 board: want the plan, no note, nothing written"
mg_try "$T/mg/noisylib" "$LN"
[ "$rc" = 0 ] && [ "$G0" != "$(mg_digest "$LN")" ] && grep -q '^converted [1-9]' "$T/mg/g.out" && [ ! -s "$T/mg/g.err" ] || mg_bad "migrate with a noisy lib.sh on a v130 board: want it converted"
# mg_refused <tree> <board> <digest> <lib|any>: apply and --dry-run leave the board as it was, apply refuses, the dry run keeps its plan and
# notes it; `lib`: the refusal is the lib.sh one, with no gate line and no app remedy
mg_refused() { local d w
  for d in "" --dry-run; do
    mg_try "$1" "$2" $d; w=1; [ -z "$d" ] || w=0
    if [ "$rc" != "$w" ] || [ "$3" != "$(mg_digest "$2")" ]; then mg_bad "migrate $d, ${1##*/} on ${2##*/}: want exit $w, nothing written"
    elif [ -z "$d" ] && [ -s "$T/mg/g.out" ]; then mg_bad "migrate, ${1##*/} on ${2##*/}: want a refusal with no stdout"
    elif [ -n "$d" ] && ! { grep -q '^would convert [1-9]' "$T/mg/g.out" && grep -q 'applying would refuse' "$T/mg/g.err"; }; then mg_bad "migrate $d, ${1##*/} on ${2##*/}: want the plan and a would-refuse note"
    elif [ "$4" = lib ] && { ! grep -q 'cannot read lanework/scripts/lib\.sh' "$T/mg/g.err" || grep -qi 'guide line\|Lanework app' "$T/mg/g.err"; }; then mg_bad "migrate $d, ${1##*/} on ${2##*/}: want the lib.sh refusal, no gate line or app remedy"
    fi
  done; }
mg_refused "$T/mg/no_guide_absent" "$L0" "$G0" lib
mg_refused "$T/mg/no_guide_absent" "$L9" "$G9" lib
mg_refused "$T/mg/no_guide_version" "$L0" "$G0" lib
mg_refused "$T/mg/no_guide_version" "$L9" "$G9" lib
[ -z "$MGF" ] || exit 1
ok "migrate-asks.py tells the gate's faults apart: no lib.sh and a lib.sh lacking a function refuse naming lib.sh and no app remedy; a noisy lib.sh changes no verdict; a guide with no number and a guide stamped twice say no readable number without a '?'; a refusal and --dry-run leave the board untouched"
}

sec_lane_actors() {
# lane actors: every lane body names its actor and trigger; the lane -> actor table lives once; heal-descriptors brings old boards to currency
needs fixture_pipeline
needs fixture_template_boards
needs fixture_discovery
needs fixture_plan
needs fixture_heal_block
for b in "$P" "$T/design-loop.lanework" "$T/datapoint.lanework" "$D" "$PL"; do
  for f in "$b"/*/index.md; do
    lb=$(tail -1 "$f"); { [ -n "$lb" ] && [ "$lb" != --- ] && grep -qE '[.!?] [A-Z`]' <<<"$lb"; } || { echo "lane body missing or one sentence: $f"; exit 1; }
  done
done
ok "every lane of a founded pipeline, design-loop, datapoint, discovery and plan board has a body of two sentences or more"
grep -q 'unasked' <<<"$(lane_body "$P" Approved)" || { echo "the Approved body must say an agent takes the first card unasked"; exit 1; }
for l in Ideas Issues Tasks; do b=$(lane_body "$P" $l)
  ! grep -qiE 'unasked|without waiting|agents? (act|build|shape|fix)|builds? (it|them)|shapes? (it|them)' <<<"$b" || { echo "$l is a holding lane: its body must not have agents act unasked: $b"; exit 1; }
done
grep -q "^- \*\*Agent lanes\*\*: Shaping, Approved and Active: agents act on cards there unasked. Elsewhere they may read, link, research and answer, but move a card out or start its work only when asked" "$P/index.md" || { echo "pipeline board sheet has no Agent lanes line carrying the rule"; exit 1; }
! grep -q 'has passed both' "$P/index.md" || { echo "the sheet still says a Tasks chore has passed both gates"; exit 1; }
ok "Approved takes the top card unasked; Ideas, Issues and Tasks bodies have agents act on nothing; the sheet's Agent lanes line carries the rule"
[ "$(grep -rlE '^\| lane \| who acts \|' "$SK" | sed "s#^$SK/##")" = "lanework/references/board-kinds.md" ] || { echo "the lane -> actor table must live only in lanework/references/board-kinds.md"; exit 1; }
for l in Ideas Issues Tasks Shaping Proposed Approved Active Done; do grep -qE "^\| $l \|" "$SK/lanework/references/board-kinds.md" || { echo "board-kinds.md table has no $l row"; exit 1; }; done
! grep -qE '^\| (Done|Dead ends|Filed|Facts|Settled|Decisions|Parked|Resolved|Out of scope) \| agent ' "$SK/lanework/references/board-kinds.md" || { echo "a lane an agent only files into is marked agent (a work order for the arming pass): use none"; exit 1; }
for l in Rejected Deferred; do grep -qE "^\| $l \| none \|" "$SK/lanework/references/board-kinds.md" || { echo "board-kinds.md Pipeline table has no none row for $l (the arming pass reads none rows)"; exit 1; }; done
ok "the lane -> actor table lives only in board-kinds.md, with a row per pipeline lane, and none rows for Rejected and Deferred"
[ "$(grep -rl --exclude-dir=__pycache__ 'claiming it with a comment' "$SK" | sed "s#^$SK/##")" = "heal/scripts/heal-descriptors.py" ] || { echo "'claiming it with a comment' must appear under skills/ only in heal/scripts/heal-descriptors.py:"; grep -rl --exclude-dir=__pycache__ 'claiming it with a comment' "$SK"; exit 1; }
AB=$(lane_body "$P" Active); { ! grep -q 'claiming it with a comment' <<<"$AB" && grep -qF 'holds it with a lease while it works' <<<"$AB"; } || { echo "a founded pipeline board's Active body: $AB"; exit 1; }
ok "'claiming it with a comment' lives under skills/ only in the heal's old-body table, and a board founded from the template has an Active body that holds the card with a lease"

{ ! grep -q 'a move' <(grep -E '^6\. ' "$SK/watch/references/events.md") && ! grep -qiE 'requested' <(grep '^description:' "$SK/watch/SKILL.md") &&
  grep -q 'Arming pass' "$SK/watch/references/arming.md" && grep -q '^## A move' "$SK/watch/references/responding.md" &&
  grep -q 'no lease (none' "$SK/watch/references/arming.md" && grep -q 'companions.md' "$SK/watch/references/responding.md" && ! grep -q 'Ideas, Proposed' "$SK/watch/references/responding.md"; } || { echo "watch still calls a move context only, says requested, lacks the arming pass or the move case"; exit 1; }
ok "watch: no rule calls a move context only; arming acts on waiting cards; responding covers the move"

EV="$SK/watch/references/events.md"
{ grep -q 'moved:' <(sed -n '/^4\. /,/^5\. /p' "$EV") && grep -q 'moved\.by' <(sed -n '/^5\. /,/^6\. /p' "$EV") && grep -q 'to\.lane' <(sed -n '/^5\. /,/^6\. /p' "$EV") && ! grep -q 'bare move with no comment' "$EV"; } || { echo "events.md item 4 lacks moved: as a receipt, item 5 lacks moved.by or to.lane (which receipt counts), or it still says bare move with no comment"; exit 1; }
ok "watch events: a move receipt is a record and moved.by names the mover"
# 8: watch prose: the lease is the claim; its rules are linked, never restated; a subagent never stakes
WR="$SK/watch/references/responding.md"; WS="$SK/watch/SKILL.md"
{ grep -q '`held`' "$SK/watch/references/arming.md" && grep -q 'no lease (none' "$SK/watch/references/arming.md" \
  && ! { grep -rhw 'START' "$SK/watch" | grep -qv 'no claim\|not a claim'; } && ! grep -rq 'STALE_MINUTES' "$SK/watch" \
  && grep -q 'lanework/references/lease.md`' "$SK/watch/references/arming.md" && grep -q 'lanework/references/lease.md`' "$WR" \
  && grep -q 'lease.sh stake' "$WR" && grep -q 'held by another session' "$WR" && grep -q 'lease.sh release' "$WR" && grep -q 'never to stake' "$WR" && grep -q 'farmed-prompt.md' "$WR" \
  && grep -q 'stake, then act' "$EV" && grep -q 'lease write' <(sed -n '/^6\. /,/^7\. /p' "$EV") \
  && grep -q 'held cards, lapsed leases' "$WS" && ! grep -rqE '35 min|30 min' "$SK/watch/references"; } || { echo "watch prose: a START still reads as a claim, the lease rules are restated or not linked, the work order does not stake first, release at a gate or say a subagent never stakes, or events item 6 / SKILL.md lack the lease"; exit 1; }
ok "watch prose: arming defines no claim by a START and names held; responding stakes before a work order, releases at a gate or when done, and never lets a subagent stake; events item 6 names a lease write as context"

HD="$SK/heal/scripts/heal-descriptors.py"
X="$T/Heal Me.lanework"
"$SK/lanework/scripts/found-board.sh" "$X" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Heal --var verified='`make`' --model smoke >/dev/null; mkguide "$X" 130
cp -R "$X" "$T/Heal Sheet.lanework"
setbody() { local f; f=$(lane_file "$X" "$1"); sed -i '' '$d' "$f"; [ -z "$2" ] || printf '%s\n' "$2" >> "$f"; }
setbody Approved 'The ready-to-build queue, ranked in build order, top is next. The spec is frozen, so a scope change bounces the card back to Shaping.'
setbody Tasks "Owner chores, built through Active. Nothing here needs shaping. Agents never file here."
setbody Shaping ''
setbody Active 'Work in progress. An agent moves a card in as it starts, claiming it with a comment naming the session and branch, and moves it to Done when its done-when is met.'
validate "$X" >/dev/null
Z0=$(sum "$X"); O=$("$HD" "$X")
{ grep -q '^lane Approved: replace-body ' <<<"$O" && grep -q '^lane Tasks: insert-actor ' <<<"$O" && grep -q '^lane Shaping: fill-body ' <<<"$O" && grep -q '^lane Active: replace-body ' <<<"$O" && grep -q '^4 changes in 4 files' <<<"$O"; } || { echo "$O"; exit 1; }
[ "$Z0" = "$(sum "$X")" ]; ok "heal-descriptors dry run lists the old-template, customised and empty lane bodies and writes nothing"
# an owner-edited Approved body that carries the previous actor sentence ("takes the top card into Active unasked") is no repair: no second actor sentence beside it
OA="$T/Heal Old Actor.lanework"
"$SK/lanework/scripts/found-board.sh" "$OA" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=OA --var verified='`make`' --model smoke >/dev/null; mkguide "$OA" 130
OAF=$(lane_file "$OA" Approved); sed -i '' '$d' "$OAF"; printf '%s\n' 'Mine: the queue. Approval is the go-ahead: an agent takes the top card into Active unasked. Extra owner text.' >> "$OAF"
O=$("$HD" "$OA"); { grep -q '^0 changes in 0 files' <<<"$O" && ! grep -q 'insert-actor' <<<"$O"; } || { echo "heal-descriptors on a body with the previous actor sentence:"; echo "$O"; exit 1; }
"$HD" "$OA" --apply --model smoke >/dev/null; [ "$(grep -c 'takes the' "$OAF")" -eq 1 ] || { echo "the Approved body gained a second actor sentence:"; tail -1 "$OAF"; exit 1; }
ok "heal-descriptors leaves an owner-edited Approved body that carries the previous actor sentence alone: 0 changes, no second sentence"
if "$HD" "$X" --apply >/dev/null 2>&1; then echo "--apply ran without --model"; exit 1; else [ $? -eq 2 ]; fi; [ "$Z0" = "$(sum "$X")" ]
ok "heal-descriptors --apply without --model exits 2 and writes nothing"
IDLE=$(lane_file "$X" Ideas); IDLE_SUM=$(shasum "$IDLE")
"$HD" "$X" --apply --name fixer --model test >/dev/null; validate "$X" >/dev/null
TPL() { awk -F'|' -v t="$1" '/^\| *[0-9]/ { gsub(/^ +| +$/, "", $3); gsub(/^ +| +$/, "", $6); if ($3 == t) print $6 }' "$SK/lanework/templates/pipeline-lanes.md"; }
[ "$(lane_body "$X" Approved)" = "$(TPL Approved)" ] && [ "$(lane_body "$X" Shaping)" = "$(TPL Shaping)" ] && [ "$(lane_body "$X" Active)" = "$(TPL Active)" ] || { echo "replace or fill did not give the current template body"; exit 1; }
TB=$(lane_body "$X" Tasks); AS=$(TPL Tasks | sed -E 's/^[^.]*\. //; s/\. .*$/./')
[ "$TB" = "Owner chores, built through Active. $AS Nothing here needs shaping. Agents never file here." ] || { echo "customised body not extended in place: $TB"; exit 1; }
for l in Approved Tasks Shaping Active; do grep -qE '^modified: \{at: [0-9TZ:-]+, by: \{name: fixer, kind: agent, model: test\}\}$' "$(lane_file "$X" "$l")" || { echo "$l not restamped whole"; exit 1; }; done
[ "$IDLE_SUM" = "$(shasum "$IDLE")" ] || { echo "an untouched lane was rewritten"; exit 1; }
ok "heal-descriptors --apply replaces, extends in place and fills; touched lanes restamped with the agent, others untouched, board validates"
Z1=$(sum "$X"); O=$("$HD" "$X" --apply --name fixer --model test); [ "$Z1" = "$(sum "$X")" ] && grep -q '^0 changes' <<<"$O" || { echo "$O"; exit 1; }
ok "a second heal-descriptors --apply changes nothing"
Y="$T/Heal Sheet.lanework"; sed -i '' '/^- \*\*Agent lanes\*\*/d' "$Y/index.md"; validate "$Y" >/dev/null
O=$("$HD" "$Y"); grep -q '^board sheet: insert-permission ' <<<"$O" && grep -q '^1 changes in 1 files' <<<"$O" || { echo "$O"; exit 1; }
"$HD" "$Y" --apply --name fixer --model test >/dev/null; validate "$Y" >/dev/null
grep -q '^- \*\*Agent lanes\*\*' "$Y/index.md" && grep -qE '^modified: \{at: [0-9TZ:-]+, by: \{name: fixer, kind: agent, model: test\}\}$' "$Y/index.md" && grep -q '^0 changes' <<<"$("$HD" "$Y")" || { echo "board sheet not healed"; exit 1; }
ok "heal-descriptors inserts the permission line into a board sheet that lacks it, restamps the board, then finds nothing"
O=$("$HD" "$H3") && grep -q 'no known lane set' <<<"$O" || { echo "$O"; exit 1; }
ok "a board matching no lane set gets no descriptor changes"

# heal-descriptors, round 2: non-prose first paragraphs, wrapped anchor bullets, boards without Tasks, kind-less lanes, --skip, --expect, --name
lane_text() { awk 'n>=2{print} /^---$/{n++}' "$(lane_file "$1" "$2")"; }
AS2() { TPL "$1" | sed -E 's/^[^.]*\. //; s/\. .*$/./'; }
N="$T/Heal Markup.lanework"; "$SK/lanework/scripts/found-board.sh" "$N" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$N" 130
for l in Ideas Issues Tasks; do f=$(lane_file "$N" $l); sed -i '' '$d' "$f"; done
printf '## Policy\n\nOnly the owner triages. Agents file here.\n' >> "$(lane_file "$N" Ideas)"
printf -- '- one rule\n- another rule\n' >> "$(lane_file "$N" Issues)"
printf '> quoted note\n' >> "$(lane_file "$N" Tasks)"
"$HD" "$N" --apply --name fixer --model test >/dev/null; validate "$N" >/dev/null
for l in Ideas Issues Tasks; do t=$(lane_text "$N" $l)
  [ "$(head -1 <<<"$t")" = "$(AS2 $l)" ] && [ -z "$(sed -n 2p <<<"$t")" ] || { echo "$l: the sentence is not its own first paragraph: $t"; exit 1; }; done
lane_text "$N" Ideas | grep -qxF '## Policy' && lane_text "$N" Ideas | grep -qxF 'Only the owner triages. Agents file here.' && lane_text "$N" Issues | grep -qxF -- '- another rule' && lane_text "$N" Tasks | grep -qxF '> quoted note' || { echo "markup was edited"; exit 1; }
[ "$(sum "$N")" = "$(sum "$N")" ] && grep -q '^0 changes' <<<"$("$HD" "$N")" || exit 1
ok "heal-descriptors puts the sentence above a heading, list or quote that opens a body, and leaves the markup as written"
# the dry run says where the sentence goes: above a body that opens with markup, after the first sentence of a prose one
DM="$T/Heal DryMarkup.lanework"; "$SK/lanework/scripts/found-board.sh" "$DM" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$DM" 130
for l in Ideas Issues Tasks; do f=$(lane_file "$DM" $l); sed -i '' '$d' "$f"; done
printf '## Policy\n\nOnly the owner triages.\n' >> "$(lane_file "$DM" Ideas)"
printf -- '- builds happen here\n- one at a time\n' >> "$(lane_file "$DM" Issues)"
printf '> quoted note\n' >> "$(lane_file "$DM" Tasks)"
O=$("$HD" "$DM"); for l in Ideas Issues Tasks; do grep -Eq "^lane $l: insert-actor .* above the body" <<<"$O" || { echo "lane $l: want 'above the body':"; echo "$O"; exit 1; }; done
! grep -q 'after its first sentence' <<<"$O" || { echo "a markup-led body still says 'after its first sentence':"; echo "$O"; exit 1; }
DP="$T/Heal DryProse.lanework"; "$SK/lanework/scripts/found-board.sh" "$DP" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$DP" 130
f=$(lane_file "$DP" Tasks); sed -i '' '$d' "$f"; printf 'Owner chores, built through Active. Nothing here needs shaping.\n' >> "$f"
O=$("$HD" "$DP"); grep -Eq '^lane Tasks: insert-actor .* after its first sentence$' <<<"$O" && ! grep -q 'above the body' <<<"$O" || { echo "prose Tasks line:"; echo "$O"; exit 1; }
ok "heal-descriptors dry run says 'above the body' for a lane body that opens with markup and 'after its first sentence' for a prose one"
# a trailing YAML comment on a lane's title or order line is no part of the value; lanes outside the set are named on one info line
mkcm() { local d="$T/Heal Comment $1.lanework"; "$SK/lanework/scripts/found-board.sh" "$d" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$d" 130; CF=$(lane_file "$d" Proposed); sed -i '' '$d' "$CF"; sed -i '' -E "$2" "$CF"; grep -qE '^(title|order): .* # ' "$CF" || { echo "fixture lacks the comment: $1"; exit 1; }; validate "$d" >/dev/null; }
for c in 'quoted|s/^title: "Proposed"$/title: "Proposed"   # gate/' 'plain|s/^title: "Proposed"$/title: Proposed # gate/' 'order|s/^order: ([0-9]+)$/order: \1 # x/'; do
  mkcm "${c%%|*}" "${c#*|}"; d="$T/Heal Comment ${c%%|*}.lanework"; L0=$(grep -E '^(title|order):' "$CF")
  if [ "${c%%|*}" = order ]; then sed -i '' '$d' "$(lane_file "$d" Done)"; fi      # an unread order only moves Proposed after Done, so Done is emptied too and the order is asserted
  O=$("$HD" "$d"); grep -q '^lane Proposed: fill-body ' <<<"$O" || { echo "${c%%|*}: want 'lane Proposed: fill-body':"; echo "$O"; exit 1; }
  if [ "${c%%|*}" = order ]; then
    LP=$(grep -n '^lane Proposed:' <<<"$O" | head -1 | cut -d: -f1); LD=$(grep -n '^lane Done:' <<<"$O" | head -1 | cut -d: -f1)
    [ -n "$LP" ] && [ -n "$LD" ] && [ "$LP" -lt "$LD" ] || { echo "order: want lane Proposed before lane Done (lines '$LP', '$LD'):"; echo "$O"; exit 1; }
  fi
  "$HD" "$d" --apply --name fixer --model test >/dev/null; validate "$d" >/dev/null
  [ "$L0" = "$(grep -E '^(title|order):' "$CF")" ] || { echo "${c%%|*}: the title or order line changed"; exit 1; }
done
RX="$T/Heal Rejected.lanework"; "$SK/lanework/scripts/found-board.sh" "$RX" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$RX" 130
mkdir "$RX/aaaaaaaa-0000-4000-8000-000000000001"; printf -- '---\nschema: 1\nkind: lane\ntitle: Rejected\norder: 9000\n---\nNot taken.\n' > "$RX/aaaaaaaa-0000-4000-8000-000000000001/index.md"
RXS=$(shasum "$RX/aaaaaaaa-0000-4000-8000-000000000001/index.md"); O=$("$HD" "$RX")
grep -qx 'lanes outside the set, left as written: Rejected' <<<"$O" || { echo "want the outside-the-set line:"; echo "$O"; exit 1; }
O2=$("$HD" "$X"); ! grep -q 'lanes outside the set' <<<"$O2" || { echo "a board with no extra lane got the info line"; exit 1; }
"$HD" "$RX" --apply --name fixer --model test >/dev/null; [ "$RXS" = "$(shasum "$RX/aaaaaaaa-0000-4000-8000-000000000001/index.md")" ] || { echo "the Rejected lane was written"; exit 1; }
ok "heal-descriptors reads a lane title and order through a trailing YAML comment (title kept byte-identical), and names lanes outside the set on one info line"
# a plain title with a space before a # (YAML reads the rest as a comment): one info line says what was read and what quoting would do, the title line stays; a title that is only a comment is null, so its lane drops out
mkcm info 's/^title: "Proposed"$/title: Proposed # gate/'; d="$T/Heal Comment info.lanework"; L0=$(grep -E '^title:' "$CF")
IL='lane Proposed: title carries a # comment: read as "Proposed"; quoting it by hand would make the title "Proposed # gate", outside the lane set'
O=$("$HD" "$d"); [ "$(grep -cxF "$IL" <<<"$O")" = 1 ] && grep -q '^lane Proposed: fill-body ' <<<"$O" || { echo "want the one info line and the fill-body line:"; echo "$O"; exit 1; }
"$HD" "$d" --apply --name fixer --model test >/dev/null; validate "$d" >/dev/null
[ "$L0" = "$(grep -E '^title:' "$CF")" ] || { echo "the plain title line changed"; exit 1; }
mkcm null 's/^title: "Proposed"$/title: "Proposed"   # gate/'; d="$T/Heal Comment null.lanework"
mkdir "$d/aaaaaaaa-0000-4000-8000-000000000002"; printf -- '---\nschema: 1\nkind: lane\ntitle: # only\norder: 9000\n---\nNot taken.\n' > "$d/aaaaaaaa-0000-4000-8000-000000000002/index.md"
O=$("$HD" "$d"); ! grep -q '# only' <<<"$O" && grep -q '^lane Proposed: fill-body ' <<<"$O" || { echo "a title that is only a comment must read as null, not as a lane outside the set:"; echo "$O"; exit 1; }
ok "heal-descriptors says once what it read from a plain title with a # comment (title line kept), and reads a title that is only a comment as null"
# a plain title spelled ~, null, Null or NULL is null, a trailing # comment or not; quoted "null", Nullable and nULL stay text. The board does not validate, so no validate call
NL="$T/Heal NullWords.lanework"; "$SK/lanework/scripts/found-board.sh" "$NL" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$NL" 130; sed -i '' '$d' "$(lane_file "$NL" Proposed)"
n=0; for t in '~' null Null NULL 'null # x' '"null"' Nullable nULL; do n=$((n+1)); L="$NL/aaaaaaaa-0000-4000-8000-00000000001$n"; mkdir "$L"; printf -- '---\nschema: 1\nkind: lane\ntitle: %s\norder: 900%s\n---\nNot taken.\n' "$t" "$n" > "$L/index.md"; done
O=$("$HD" "$NL"); grep -qxF 'lanes outside the set, left as written: null, Nullable, nULL' <<<"$O" && grep -q '^lane Proposed: fill-body ' <<<"$O" || { echo "a plain ~, null, Null or NULL title must read as null; quoted null, Nullable and nULL stay named:"; echo "$O"; exit 1; }
ok "heal-descriptors reads a plain ~, null, Null or NULL title as null (comment or not), and keeps a quoted null, Nullable and nULL as text"
W="$T/Heal Wrap.lanework"; cp -R "$T/Heal Sheet.lanework" "$W"; sed -i '' '/^- \*\*Agent lanes\*\*/d' "$W/index.md"
perl -0pi -e 's/(\*\*Two human gates\*\*: triage out of Ideas,) and/$1\n  and/' "$W/index.md"
"$HD" "$W" --apply --name fixer --model test >/dev/null; validate "$W" >/dev/null
[ "$(grep -A2 '^- \*\*Two human gates' "$W/index.md" | sed -n 2p | cut -c1-9)" = "  and rev" ] && grep -A2 '^- \*\*Two human gates' "$W/index.md" | sed -n 3p | grep -q '^- \*\*Agent lanes\*\*' || { echo "the Agent lanes bullet split a wrapped gates bullet"; exit 1; }
ok "heal-descriptors inserts the Agent lanes bullet after a wrapped Two human gates bullet's continuation lines"
grep -v '^| 1792 |' "$SK/lanework/templates/pipeline-lanes.md" > "$T/nt-lanes.md"
NT="$T/Heal NoTasks.lanework"; "$SK/lanework/scripts/found-board.sh" "$NT" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$T/nt-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$NT" 130
sed -i '' '/^- \*\*Agent lanes\*\*/d' "$NT/index.md"; "$HD" "$NT" --apply --name fixer --model test >/dev/null; validate "$NT" >/dev/null
grep -q "^- \*\*Agent lanes\*\*: Shaping, Approved and Active: " "$NT/index.md" || { echo "no-Tasks sheet"; exit 1; }
sed -i '' '/^- \*\*Agent lanes\*\*/d' "$NT/index.md"; sed -i '' '/^| 2048 |/d' "$T/nt-lanes.md"
NT2="$T/Heal NoTasks2.lanework"; "$SK/lanework/scripts/found-board.sh" "$NT2" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$T/nt-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$NT2" 130
sed -i '' '/^- \*\*Agent lanes\*\*/d' "$NT2/index.md"; "$HD" "$NT2" --apply --name fixer --model test >/dev/null
grep -q "^- \*\*Agent lanes\*\*: Approved and Active: " "$NT2/index.md" || { grep Agent "$NT2/index.md"; exit 1; }
ok "the Agent lanes line names only the agent lanes the board has (no Tasks, or no Shaping either: the lane is left out)"
K="$T/Heal Kindless.lanework"; cp -R "$T/Heal Current.lanework" "$K" 2>/dev/null || { cp -R "$T/Heal Sheet.lanework" "$K"; }
f=$(lane_file "$K" Shaping); sed -i '' '$d' "$f"; sed -i '' '/^kind: lane$/d' "$f"
grep -q '^lane Shaping: fill-body ' <<<"$("$HD" "$K")" || { echo "a lane without kind: lane was ignored"; exit 1; }
ok "a depth-1 folder with no kind: lane is still a lane"
Q="$T/Heal Opts.lanework"; "$SK/lanework/scripts/found-board.sh" "$Q" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Heal --var verified=make --model smoke >/dev/null; mkguide "$Q" 130
for l in Approved Tasks; do f=$(lane_file "$Q" $l); sed -i '' '$d' "$f"; done
printf 'The ready-to-build queue, ranked in build order, top is next. The spec is frozen, so a scope change bounces the card back to Shaping.\n' >> "$(lane_file "$Q" Approved)"
printf 'Owner chores, built through Active. Agents never file here.\n' >> "$(lane_file "$Q" Tasks)"
TF=$(lane_file "$Q" Tasks); T0=$(shasum "$TF")
O=$("$HD" "$Q" --skip tasks); grep -q '^lane Approved: replace-body ' <<<"$O" && ! grep -q '^lane Tasks: ' <<<"$O" && grep -q '^skip lane Tasks: left alone by --skip' <<<"$O" || { echo "$O"; exit 1; }
DG=$("$HD" "$Q" | sed -n 's/^digest //p'); DS=$(sed -n 's/^digest //p' <<<"$O"); [ -n "$DG" ] && [ "$DG" != "$DS" ] || { echo "digest does not follow --skip"; exit 1; }
"$HD" "$Q" --skip Tasks --apply --model test --expect "$DS" >/dev/null; [ "$T0" = "$(shasum "$TF")" ] && [ "$(lane_body "$Q" Approved)" = "$(TPL Approved)" ] || { echo "--skip applied or missed a change"; exit 1; }
ok "--skip leaves a lane out of the list, the digest and the apply"
DG=$("$HD" "$Q" | sed -n 's/^digest //p'); f=$(lane_file "$Q" Ideas); sed -i '' '$d' "$f"; printf 'Notes only. Nothing else.\n' >> "$f"; S2=$(sum "$Q")
rc=0; "$HD" "$Q" --apply --model test --expect "$DG" >/dev/null 2>"$T/exp.err" || rc=$?; [ "$rc" -eq 3 ] && [ "$S2" = "$(sum "$Q")" ] && grep -q 'not the one shown' "$T/exp.err" || { echo "expect mismatch: rc=$rc"; exit 1; }
DG=$("$HD" "$Q" | sed -n 's/^digest //p'); "$HD" "$Q" --apply --model test --expect "$DG" >/dev/null; grep -q '^0 changes' <<<"$("$HD" "$Q")"
ok "--apply --expect refuses with exit 3 and writes nothing when the change list drifted; the fresh digest applies"
rc=0; "$HD" "$Q" --apply --model test --name "" >/dev/null 2>"$T/name.err" || rc=$?; [ "$rc" -ne 0 ] && grep -q -- '--name needs a non-empty name' "$T/name.err" || { echo "empty --name"; cat "$T/name.err"; exit 1; }
ok "an empty --name is refused with a plain message"

# a pre-ruling sheet: the released "passed both" sentence and Flow clause are template text; the heal removes them
OLDFLOW="- **Flow**: Ideas to Shaping to Proposed to Approved to Active to Done, with Issues as the side entrance for things broken in the running system, and Tasks as the owner's side entrance for chores that need no shaping."
R="$T/Heal Pre.lanework"; cp -R "$T/Heal Current.lanework" "$R" 2>/dev/null || cp -R "$T/Heal Sheet.lanework" "$R"
sed -i '' '/^- \*\*Agent lanes\*\*/d' "$R/index.md"
OLDFLOW="$OLDFLOW" perl -pi -e 'BEGIN{$o=$ENV{OLDFLOW}} $_="$o\n" if /^- \*\*Flow\*\*/; s/(is the agent.s job, not the owner.s\.)/$1 A chore the owner files in Tasks has passed both./' "$R/index.md"
grep -q 'passed both' "$R/index.md" || { echo "fixture lacks the released sentence"; exit 1; }
cp -R "$R" "$T/Heal Pre2.lanework"; perl -pi -e 's/^- \*\*Flow\*\*: .*$/- **Flow**: Ideas to Done, with Issues as the side entrance for something broken, and Tasks as the owner\x27s side entrance for chores that need no shaping./' "$T/Heal Pre2.lanework/index.md"
O=$("$HD" "$R"); { grep -q '^board sheet: drop-stale ' <<<"$O" && grep -q '^board sheet: replace-flow ' <<<"$O" && grep -q '^board sheet: insert-permission ' <<<"$O" && grep -q '^3 changes in 1 files' <<<"$O"; } || { echo "$O"; exit 1; }
"$HD" "$R" --apply --name fixer --model test >/dev/null; validate "$R" >/dev/null
! grep -q 'passed both' "$R/index.md" && [ "$(grep '^- \*\*Flow\*\*' "$R/index.md")" = "$(grep '^- \*\*Flow\*\*' "$SK/lanework/templates/pipeline-index.md")" ] && grep -q '^0 changes' <<<"$("$HD" "$R")" || { echo "pre-ruling sheet not healed"; exit 1; }
"$HD" "$T/Heal Pre2.lanework" --apply --name fixer --model test >/dev/null; grep -q '^- \*\*Flow\*\*: Ideas to Done, with Issues as the side entrance for something broken, and Tasks as a side entrance\.$' "$T/Heal Pre2.lanework/index.md" || { grep Flow "$T/Heal Pre2.lanework/index.md"; exit 1; }
ok "heal-descriptors removes the released Tasks-passed-both sentence, swaps the released Flow bullet (a customised Flow keeps its prose), validates, and finds nothing the second time"

# drop-stale goes line by line: an own bullet leaves no bare "-", an inline hit leaves its bullet whole, a fence or a quote is never edited
export STALE="A chore the owner files in Tasks has passed both."
sbody() { awk 'n>=2{print} /^---$/{n++}' "$1/index.md"; }
mkstale() { local d="$T/Heal Stale $1.lanework"; cp -R "$R" "$d"; echo "$d"; }       # $R is healed by now: the sheet is the only thing left to drop
D1=$(mkstale own);  printf -- '- %s\n' "$STALE" >> "$D1/index.md"
D2=$(mkstale inline); perl -pi -e 's/(not the owner.s\.)$/$1 $ENV{STALE}/ if /^- \*\*Two human gates\*\*/' "$D2/index.md"
D3=$(mkstale fence); printf '\n```\n- %s\n```\n' "$STALE" >> "$D3/index.md"
D4=$(mkstale quote); printf '\n> %s\n' "$STALE" >> "$D4/index.md"
D5=$(mkstale mixed); printf '\n~~~\n%s\n~~~\n\n> %s\n\n- Kept. %s\n' "$STALE" "$STALE" "$STALE" >> "$D5/index.md"
D6=$(mkstale nested); printf '\n````\n```\n%s\n```\n````\n' "$STALE" >> "$D6/index.md"
D7=$(mkstale tilde); printf '\n```\n~~~\n%s\n```\n' "$STALE" >> "$D7/index.md"
D8=$(mkstale listquote); printf '\n- > %s\n' "$STALE" >> "$D8/index.md"
D9=$(mkstale numbered); printf '1. %s\n' "$STALE" >> "$D9/index.md"
D10=$(mkstale task); printf -- '- [ ] %s\n' "$STALE" >> "$D10/index.md"
for d in "$D1" "$D2" "$D3" "$D4" "$D5" "$D6" "$D7" "$D8" "$D9" "$D10"; do grep -qF "$STALE" "$d/index.md" || { echo "fixture lacks the sentence: $d"; exit 1; }; done
grep -q 'not the owner.s\. A chore' "$D2/index.md" || { echo "inline fixture not inline"; exit 1; }
for d in "$D1" "$D2" "$D9" "$D10"; do
  O=$("$HD" "$d"); grep -q '^board sheet: drop-stale ' <<<"$O" || { echo "$d"; echo "$O"; exit 1; }
  "$HD" "$d" --apply --name fixer --model test >/dev/null; validate "$d" >/dev/null
  [ "$(sbody "$d")" = "$(sbody "$R")" ] && ! grep -qF "$STALE" "$d/index.md" && grep -q '^0 changes' <<<"$("$HD" "$d")" || { echo "drop-stale left a bare bullet or touched a neighbour: $d"; diff <(sbody "$d") <(sbody "$R"); exit 1; }
done
for d in "$D3" "$D4" "$D6" "$D7" "$D8"; do
  Z=$(sum "$d"); O=$("$HD" "$d")
  { ! grep -q 'drop-stale' <<<"$O" && grep -q '^0 changes' <<<"$O"; } || { echo "$d"; echo "$O"; exit 1; }
  "$HD" "$d" --apply --name fixer --model test >/dev/null; [ "$Z" = "$(sum "$d")" ] || { echo "a fenced or quoted sentence was edited: $d"; exit 1; }
done
"$HD" "$D5" --apply --name fixer --model test >/dev/null; validate "$D5" >/dev/null
{ [ "$(grep -cF "$STALE" "$D5/index.md")" = 2 ] && grep -q '^- Kept\.$' "$D5/index.md" && grep -q '^0 changes' <<<"$("$HD" "$D5")"; } || { echo "mixed fixture: the fence and quote hits must stay, the bullet hit must go"; tail -12 "$D5/index.md"; exit 1; }
ok "heal-descriptors drop-stale: removes an own bullet whole and an inline hit alone, never edits a fence or a quote, and a later real hit still goes"
# heal-descriptors.py and a UTF-8 byte-order mark, in both locales: a marked lane with an empty body is still read for the lane set, and is a
# skip line naming the mark, never written by --apply; unmarked, the same lane is a fill-body
BHD="$T/bom-desc.lanework"; bom_pipeline "$BHD"; BHL=$(lane_of "$BHD" Ideas); awk '{ print } /^---$/ && ++n == 2 { exit }' "$BHL" > "$BHL.new" && mv "$BHL.new" "$BHL"
python3 "$SK/heal/scripts/heal-descriptors.py" "$BHD" | grep -q '^lane Ideas: fill-body' || { echo "heal-descriptors.py on the unmarked empty lane: want a fill-body"; exit 1; }
bomify "$BHL"
for L in $BOM_LOCALES; do
  out=$(LC_ALL=$L python3 "$SK/heal/scripts/heal-descriptors.py" "$BHD") || { echo "heal-descriptors.py dry run on a marked lane ($L) failed"; exit 1; }
  { grep -q 'lane set: pipeline' <<<"$out" && grep -q '^skip lane Ideas: starts with a UTF-8 byte-order mark.*heal the board' <<<"$out" && ! grep -q '^lane Ideas: ' <<<"$out"; } \
    || { echo "heal-descriptors.py on a marked lane ($L): want the pipeline set, one skip naming the mark and heal the board, no change:"; echo "$out"; exit 1; }
  s0=$(sum "$BHD"); LC_ALL=$L python3 "$SK/heal/scripts/heal-descriptors.py" "$BHD" --apply --model smoke >/dev/null || { echo "heal-descriptors.py --apply ($L) failed"; exit 1; }
  [ "$(sum "$BHD")" = "$s0" ] || { echo "heal-descriptors.py --apply wrote a marked lane ($L)"; exit 1; }
done
ok "heal-descriptors.py reads a lane through a byte-order mark for the lane set, skips it with a line naming the mark, and --apply writes nothing (C and UTF-8)"
}

sec_label_kinds() {
# label kinds: found-board.sh --labels splices catalog rows into config.labels; heal-board.py reads its suggested kinds from the same file
HD="$SK/heal/scripts/heal-descriptors.py"   # as the lane-actors section sets it
LK="$SK/lanework/templates/label-kinds.md"; LD="$T/label-kinds"; mkdir -p "$LD"; FB="$SK/lanework/scripts/found-board.sh"
sed 's/<SF Symbol>/square.grid.2x2/; s/^<.*>$/Test board./; s/^- <.*>$/- Test rule./' "$SK/lanework/templates/index.md" > "$LD/idx.md"
norm_index() { sed -E 's/^id: .*/id: ID/; s/^(created|modified): .*/\1: STAMP/' "$1"; }
"$FB" "$LD/P.lanework" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified='`make check`' --model smoke >/dev/null
"$FB" "$LD/G.lanework" --index "$LD/idx.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" --model smoke >/dev/null
[ "$(norm_index "$LD/P.lanework/index.md")" = "$(cat "$ROOT/tests/fixtures/founded-pipeline-index.md")" ] && [ "$(norm_index "$LD/G.lanework/index.md")" = "$(cat "$ROOT/tests/fixtures/founded-plain-index.md")" ] || { echo "founding without --labels drifted from the pre-catalog golden"; exit 1; }
ok "found-board.sh without --labels founds an index byte-identical to the pre-catalog founding (pipeline and plain templates)"
ALLK=priority,component,type,size,platform,round,release,epic
"$FB" "$LD/All.lanework" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified=x --labels "$ALLK" --model smoke >/dev/null
validate "$LD/All.lanework" >/dev/null
python3 - "$LD/All.lanework/index.md" "$ALLK" <<'PY' || { echo "config.labels is not exactly the seven kinds"; exit 1; }
import sys, yaml
fm = open(sys.argv[1]).read().split("---\n")[1]
cfg = yaml.safe_load(fm)["config"]
got = [e["type"] for e in cfg["labels"]]
assert got == sys.argv[2].split(","), got
assert cfg["show-card-body"] == 3
by = {e["type"]: e for e in cfg["labels"]}
assert by["priority"]["single"] is True and [v["rank"] for v in by["priority"]["values"]] == [0, 1, 2, 3]
assert "values" not in by["component"] and "values" not in by["platform"] and "icon" not in by["round"] and by["round"]["single"] is True
assert all("rank" in v for k in ("type", "size") for v in by[k]["values"])
PY
ok "found-board.sh --labels naming all eight kinds founds a board whose config.labels holds exactly those eight, in order, and it validates"
"$FB" "$LD/Two.lanework" --index "$LD/idx.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" --labels size,priority --model smoke >/dev/null
validate "$LD/Two.lanework" >/dev/null
[ "$(python3 -c 'import sys,yaml; print(",".join(e["type"] for e in yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1])["config"]["labels"]))' "$LD/Two.lanework/index.md")" = size,priority ] || exit 1
ok "found-board.sh --labels takes any subset, in the order given, on the plain index template too"
"$FB" "$LD/Type.lanework" --index "$LD/idx.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" --labels type --model smoke >/dev/null
validate "$LD/Type.lanework" >/dev/null
python3 - "$LD/Type.lanework/index.md" <<'PY' || { echo "the type kind does not carry icon: {glyph: cube}"; exit 1; }
import sys, yaml
by = {e["type"]: e for e in yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1])["config"]["labels"]}
t = by["type"]
assert t["icon"] == {"glyph": "cube"}, t.get("icon")
assert {v["text"]: v["icon"]["glyph"] for v in t["values"]} == {"Bug": "ladybug", "Feature": "sparkles", "Chore": "wrench", "Docs": "doc.text", "Spike": "magnifyingglass"}
PY
ok "found-board.sh --labels type stamps icon: {glyph: cube} on the type kind, leaves its five values' glyphs alone, and the board validates"
for bad in "type,nonsense" "nonsense" "type,,size" ""; do
  rm -rf "$LD/Bad.lanework"; rc=0
  "$FB" "$LD/Bad.lanework" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --labels "$bad" --model smoke >/dev/null 2>"$LD/err" || rc=$?
  [ "$rc" -eq 2 ] && [ ! -e "$LD/Bad.lanework" ] && [ -s "$LD/err" ] || { echo "--labels '$bad': exit $rc, board $( [ -e "$LD/Bad.lanework" ] && echo written || echo absent)"; exit 1; }
done
ok "found-board.sh --labels with an unknown, empty or blank kind exits 2 with a message and writes nothing"
# a card carrying one flattened entry of each kind validates with no DEPRECATED line
CD="$LD/All.lanework/$(ls "$LD/All.lanework" | grep -v -E '^(index.md|\.)' | head -1)"; CID=$(uuidgen | tr A-Z a-z); mkdir -p "$CD/$CID"
cat > "$CD/$CID/index.md" <<'CARD'
---
schema: 1
kind: card
title: "One of each kind"
order: 1024
labels:
  - {text: Urgent, rank: 0, color: "#C8283C", icon: {glyph: exclamationmark.2}, kind: {type: priority, text: Priority, icon: {glyph: flag}}}
  - {text: core, color: aluminum, kind: {type: component, text: Component, color: aluminum, icon: {glyph: puzzlepiece}}}
  - {text: Bug, rank: 1, icon: {glyph: ladybug}, kind: {type: type, text: Type, icon: {glyph: cube}}}
  - {text: M, rank: 2, kind: {type: size, text: Size, icon: {glyph: ruler}}}
  - {text: '1', kind: {type: round, text: Round}}
  - {text: macOS, kind: {type: platform, text: Platform, icon: {glyph: laptopcomputer.and.iphone}}}
  - {text: 0.3.0, kind: {type: release, text: Release, icon: {glyph: shippingbox}}}
  - {text: Search, kind: {type: epic, text: Epic, icon: {glyph: mountain.2}}}
created:  {at: 2026-10-10T00:00:00Z}
modified: {at: 2026-10-10T00:00:00Z}
---
Body.
CARD
validate "$LD/All.lanework" >/dev/null; ok "a card carrying one flattened entry of each of the eight kinds validates with no DEPRECATED line"
# discovery: the round kind comes from the catalog; the founded config is today's except round gains single: true
"$SK/discovery/scripts/found-discovery-board.sh" "$LD/D Discovery.lanework" --model smoke >/dev/null; mkguide "$LD/D Discovery.lanework" 130
sed 's/{type: round, text: Round}/{type: round, text: Round, single: true}/' "$ROOT/tests/fixtures/founded-discovery-index.md" > "$LD/want-discovery.md"
same_doc "$LD/D Discovery.lanework/index.md" "$LD/want-discovery.md" || { cat "$LD/D Discovery.lanework/index.md"; exit 1; }
validate "$LD/D Discovery.lanework" >/dev/null
ok "a founded discovery board takes round from the catalog: config the same as the pre-catalog founding except round gains single: true (compact layout aside), and it validates"
# discovery keeps round whatever the caller passes; slot and var guards in found-board.sh
for lb in priority priority,round,type round; do
  rm -rf "$LD/DL.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$LD/DL.lanework" --model smoke --labels "$lb" >/dev/null
  validate "$LD/DL.lanework" >/dev/null
  want=round,$(tr ',' '\n' <<<"$lb" | { grep -v '^round$' || true; } | paste -sd, - )
  got=$(python3 -c 'import sys,yaml; print(",".join(e["type"] for e in yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1])["config"]["labels"]))' "$LD/DL.lanework/index.md")
  [ "$got" = "${want%,},record,status" ] || { echo "--labels $lb: got $got"; exit 1; }
done
ok "found-discovery-board.sh --labels adds kinds to round (round first, deduped) and never loses it"
# --labels: repeats accumulate (a kind repeated across flags is written once), an empty list is an error, through both founding scripts
lbl_types() { python3 -c 'import sys,yaml; print(",".join(e["type"] for e in yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1])["config"]["labels"]))' "$1"; }
FD="$SK/discovery/scripts/found-discovery-board.sh"
for args in "--labels type --labels size:type,size" "--labels type,size --labels priority:type,size,priority" "--labels type --labels type:type" "--labels type --labels size --labels type:type,size"; do
  rm -rf "$LD/Rep.lanework" "$LD/RepD.lanework"
  # shellcheck disable=SC2086
  "$FB" "$LD/Rep.lanework" --index "$LD/idx.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" ${args%%:*} --model smoke >/dev/null
  [ "$(lbl_types "$LD/Rep.lanework/index.md")" = "${args#*:}" ] || { echo "found-board.sh ${args%%:*}: got $(lbl_types "$LD/Rep.lanework/index.md")"; exit 1; }
  "$FD" "$LD/RepD.lanework" --model smoke ${args%%:*} >/dev/null
  [ "$(lbl_types "$LD/RepD.lanework/index.md")" = "round,${args#*:},record,status" ] || { echo "found-discovery-board.sh ${args%%:*}: got $(lbl_types "$LD/RepD.lanework/index.md")"; exit 1; }
  validate "$LD/RepD.lanework" >/dev/null
done
ok "found-board.sh and found-discovery-board.sh: repeated --labels accumulate in order, and a kind repeated across flags is written once"
for bad in '--labels ""' '--labels type --labels ""' '--labels "" --labels type'; do
  rm -rf "$LD/Emp.lanework" "$LD/EmpD.lanework"; rc=0; rd=0
  eval "\"\$FB\" \"\$LD/Emp.lanework\" --index \"\$LD/idx.md\" --lanes \"\$SK/lanework/templates/datapoint-lanes.md\" $bad --model smoke" >/dev/null 2>&1 || rc=$?
  eval "\"\$FD\" \"\$LD/EmpD.lanework\" --model smoke $bad" >/dev/null 2>&1 || rd=$?
  [ "$rc" -eq 2 ] && [ "$rd" -eq 2 ] && [ ! -e "$LD/Emp.lanework" ] && [ ! -e "$LD/EmpD.lanework" ] || { echo "$bad: found-board.sh rc=$rc, found-discovery-board.sh rc=$rd, boards $(ls -d "$LD"/Emp*.lanework 2>/dev/null | wc -l | tr -d ' ') written"; exit 1; }
done
ok "found-board.sh and found-discovery-board.sh: an empty --labels list, alone or among others, exits 2 and writes nothing"
rm -rf "$LD/NoRound.lanework"; rc=0; "$FB" "$LD/NoRound.lanework" --index "$SK/discovery/templates/board.md" --lanes "$SK/discovery/templates/lanes.md" --var topic=x --model smoke >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] && [ ! -e "$LD/NoRound.lanework" ] || { echo "board.md without --labels: rc=$rc"; exit 1; }
ok "found-board.sh with the discovery template and no --labels exits 2 and writes nothing (round cannot be lost)"
printf '%s\n' '---' 'schema: 1' 'kind: board' 'title: {{title_yaml}}' 'id: {{id}}' 'icon: {glyph: square.grid.2x2}' 'config: {show-card-body: 3}' 'created:  {{stamp}}' 'modified: {{stamp}}' '---' '# {{title}}' > "$LD/slotless.md"
rm -rf "$LD/Slotless.lanework"; rc=0; "$FB" "$LD/Slotless.lanework" --index "$LD/slotless.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" --labels priority --model smoke >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] && [ ! -e "$LD/Slotless.lanework" ] || { echo "slotless index with --labels: rc=$rc"; exit 1; }
"$FB" "$LD/Slotless.lanework" --index "$LD/slotless.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" --model smoke >/dev/null
ok "found-board.sh --labels with an index that has neither {{labels}} nor {{label_entries}} exits 2 and writes nothing; without --labels such an index still founds"
for bad in "type,type" "priority,size,priority"; do
  rm -rf "$LD/Dup.lanework"; rc=0; "$FB" "$LD/Dup.lanework" --index "$LD/idx.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" --labels "$bad" --model smoke >/dev/null 2>&1 || rc=$?
  [ "$rc" -eq 2 ] && [ ! -e "$LD/Dup.lanework" ] || { echo "--labels $bad: rc=$rc"; exit 1; }
done
ok "found-board.sh --labels naming a kind twice exits 2 and writes nothing"
for rv in labels label_entries title title_yaml id stamp; do
  rm -rf "$LD/Rv.lanework"; rc=0; "$FB" "$LD/Rv.lanework" --index "$LD/idx.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" --var "$rv=, foo: 1" --model smoke >/dev/null 2>&1 || rc=$?
  [ "$rc" -eq 2 ] && [ ! -e "$LD/Rv.lanework" ] || { echo "--var $rv: rc=$rc"; exit 1; }
done
ok "found-board.sh --var naming a slot or built-in key (labels, label_entries, title, title_yaml, id, stamp) exits 2 and writes nothing"
# heal-board.py: embedded SUGGESTED priority equals the catalog row (component is a catalog kind only, guide v114); a copy with no catalog beside it still heals
python3 - "$SK/lanework/scripts/heal-board.py" "$LK" <<'PY' || { echo "heal's embedded SUGGESTED differs from the catalog rows"; exit 1; }
import importlib.util, sys; sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("hb", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
rows = {}
for line in open(sys.argv[2]):
    if line.startswith("| ") and line.count("|") >= 3:
        cells = [c.strip() for c in line.strip().strip("|").split("|", 1)]
        if cells[0] in ("priority", "component"): rows[cells[0]] = hb.inline(cells[1])
assert sorted(rows) == ["component", "priority"], rows
assert [s["type"] for s in hb.EMBEDDED_SUGGESTED] == ["priority"]
assert all(s == rows[s["type"]] for s in hb.EMBEDDED_SUGGESTED), (hb.EMBEDDED_SUGGESTED, rows)
assert hb.SUGGESTED == hb.EMBEDDED_SUGGESTED
PY
ok "heal-board.py's embedded SUGGESTED priority equals the label-kinds.md row"
mkdir -p "$LD/solo"; cp "$SK/lanework/scripts/heal-board.py" "$LD/solo/lanework-heal.py"
"$FB" "$LD/Solo.lanework" --index "$LD/idx.md" --lanes "$SK/lanework/templates/datapoint-lanes.md" --model smoke >/dev/null
SC="$LD/Solo.lanework/$(ls "$LD/Solo.lanework" | grep -v -E '^(index.md|\.)' | head -1)"; SCD="$SC/$(uuidgen | tr A-Z a-z)"; mkdir -p "$SCD"
printf '%s\n' '---' 'schema: 1' 'kind: card' 'title: "Old"' 'order: 1024' 'priority: High' 'created:  {at: 2026-10-10T00:00:00Z}' 'modified: {at: 2026-10-10T00:00:00Z}' '---' 'Body.' > "$SCD/index.md"
grep -q " added-definition config.labels gains \`priority\`" <<<"$("$HEAL" "$LD/Solo.lanework")" || { echo "the skill heal did not list the missing priority definition"; exit 1; }
python3 "$LD/solo/lanework-heal.py" "$LD/Solo.lanework" --apply --name fixer --model smoke >/dev/null
grep -q 'type: "\?priority"\?' "$LD/Solo.lanework/index.md" && grep -q 'Urgent' "$LD/Solo.lanework/index.md" && ! grep -q '^priority:' "$SCD/index.md" || { cat "$LD/Solo.lanework/index.md"; exit 1; }
validate "$LD/Solo.lanework" >/dev/null
ok "heal-board.py run from a copy outside the skill tree (no catalog beside it) uses the embedded copy and heals a missing priority definition"

# guide v114: several people on one ask, a root component: left alone, relations walked, the board name reserved
printf -- '---\nschema: 1\nkind: comment\nask:\n  for: [owner, bob]\n---\nShould we ship it?\n\nIf no answer: blocked.\nContext: the comment above.\n' > "$T/two-handles.md"
O=$("$SK/work/scripts/lint-ask.sh" "$T/two-handles.md") && [ -z "$O" ] || { echo "lint-ask, a question for two people: $O"; exit 1; }
printf -- '---\nschema: 1\nkind: comment\nask:\n  for: anyone\n  options:\n    - {label: A, text: "Pin `@types/node` to 20"}\n    - {label: B, text: "Leave it"}\n    - {label: Recap, text: "Explain this in plain terms first"}\n---\nWhich pin for `@types/node`?\n\nIf no answer: B.\nContext: [the post](https://mastodon.social/@someone/123), https://mastodon.social/@other/9.\n' > "$T/at-code.md"
O=$("$SK/work/scripts/lint-ask.sh" "$T/at-code.md") && [ -z "$O" ] || { echo "lint-ask, an @ inside a code span, a link target or option text: $O"; exit 1; }
ok "lint-ask passes a question for two people (for: [owner, bob]) and one with an @ inside a code span, a link target or option text"
HV="$T/V114.lanework"; HVL="$HV/aaaa0000-0000-4000-8000-0000000000b1"; HVC="$HVL/c0000000-0000-4000-8000-0000000000b1"
HVR="aaaa0000-0000-4000-8000-0000000000b2"; HVT="aaaa0000-0000-4000-8000-0000000000b3"; mkdir -p "$HVC/relations/$HVR" "$HVC/relations/.trash/$HVT"
printf -- '---\nschema: 1\nkind: board\ntitle: "V114"\nid: aaaa0000-0000-4000-8000-0000000000b0\ncreated:  %s\nmodified: %s\n---\nBody.\n' "$STAMP" "$STAMP" > "$HV/index.md"
printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nLane.\n' "$STAMP" "$STAMP" > "$HVL/index.md"
printf -- '---\nschema: 1\nkind: card\ntitle: "Root component"\norder: 1024\ncomponent: {text: Sync}\nlabels: [{text: "core", kind: {type: "component", text: "Component"}}]\ncreated:  %s\nmodified: %s\n---\nBody.\n' "$STAMP" "$STAMP" > "$HVC/index.md"
for r in "$HVR" ".trash/$HVT"; do
  printf -- '---\nschema: 1\nkind: relation\nrel: "depends-on"\nto: "lanework://aaaa0000-0000-4000-8000-0000000000b0/aaaa0000-0000-4000-8000-0000000000b1"\ncreated:  %s\nmodified: 2026-10-01T00:00:00Z\n---\nWhy.\n' "$STAMP" > "$HVC/relations/$r/index.md"
done
cp "$HVC/index.md" "$T/v114-card.md"; cp "$HVC/relations/.trash/$HVT/index.md" "$T/v114-trashed.md"
O=$("$HEAL" "$HV")
{ grep -q "^aaaa0000-0000-4000-8000-0000000000b1/c0000000-0000-4000-8000-0000000000b1/relations/$HVR/index.md: H02 bare-stamp modified" <<<"$O" \
  && ! grep -q '\.trash' <<<"$O" && ! grep -q 'c0000000-0000-4000-8000-0000000000b1/index.md' <<<"$O" && grep -q '^1 repairs in 1 files' <<<"$O"; } \
  || { echo "heal on the v114 board:"; echo "$O"; exit 1; }
"$HEAL" "$HV" --apply --name fixer --model test >/dev/null
cmp -s "$HVC/index.md" "$T/v114-card.md" && cmp -s "$HVC/relations/.trash/$HVT/index.md" "$T/v114-trashed.md" && ! grep -q component "$HV/index.md" \
  && grep -qx 'modified: {at: 2026-10-01T00:00:00Z}' "$HVC/relations/$HVR/index.md" || { echo "heal touched the root component:, the trashed relation or the config, or missed the live one"; exit 1; }
ok "heal-board leaves a root component: as written and adds no component definition, repairs a live relation, never walks relations/.trash"
for s in "$HEAL" "$HD"; do
  S0=$(sum "$HV"); rc=0; "$s" "$HV" --apply --name board --model test >/dev/null 2>"$T/board.err" || rc=$?
  [ "$rc" -eq 64 ] && grep -q 'board is reserved for the app' "$T/board.err" && [ "$S0" = "$(sum "$HV")" ] || { echo "$s --name board: rc=$rc"; cat "$T/board.err"; exit 1; }
done
ok "heal-board and heal-descriptors refuse --name board (app-reserved, move receipts), writing nothing"
for n in ' board' 'board ' ' claude'; do
  S0=$(sum "$HV"); rc=0; "$HD" "$HV" --apply --name "$n" --model test >/dev/null 2>"$T/padname.err" || rc=$?
  [ "$rc" -eq 64 ] && grep -q 'has leading or trailing whitespace' "$T/padname.err" && [ "$S0" = "$(sum "$HV")" ] || { echo "heal-descriptors --apply --name '$n': rc=$rc"; cat "$T/padname.err"; exit 1; }
done
rc=0; "$HD" "$HV" > "$T/padname-plain.out" 2>&1 || rc=$?
rp=0; "$HD" "$HV" --name ' claude' --model test > "$T/padname-dry.out" 2>&1 || rp=$?
[ "$rc" -eq "$rp" ] && cmp -s "$T/padname-plain.out" "$T/padname-dry.out" || { echo "heal-descriptors dry run with a padded name differs: rc=$rc/$rp"; diff "$T/padname-plain.out" "$T/padname-dry.out"; exit 1; }
ok "heal-descriptors --apply refuses a padded --name (' board', 'board ', ' claude'), writing nothing; a dry run ignores the padding"
mkdir -p "$T/singles/one.lanework" "$T/singles/two.lanework"
printf -- '---\nschema: 1\nkind: board\nconfig: {labels: [{type: "component", text: "Component"}]}\n---\n' > "$T/singles/one.lanework/index.md"
printf -- '---\nschema: 1\nkind: board\nconfig: {labels: [{type: "component", text: "Component", single: true}]}\n---\n' > "$T/singles/two.lanework/index.md"
python3 - "$SK/merge/scripts/lanework-merge.py" "$T/singles" <<'PY' || { echo "lanework-merge.py: component single where the board does not say so"; exit 1; }
import importlib.util, sys; sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("lm", sys.argv[1]); lm = importlib.util.module_from_spec(spec); spec.loader.exec_module(lm)
one, two = lm.board_singles(sys.argv[2], "one.lanework"), lm.board_singles(sys.argv[2], "two.lanework")
assert "priority" in one and "component" not in one, one
assert "component" in two, two
PY
ok "lanework-merge.py treats component as single only where the board marks it single; priority always"
"$ROOT/tests/check-refs.sh" >/dev/null; ok "every cited skill file exists"
"$ROOT/tests/check-sizes.sh" || { echo "README § Sizes is out of date: fix the rows named above"; exit 1; }; ok "README sizes match wc -w, rows, totals and summary"
# check-sizes walks the folders, so a § Sizes row or table left behind for a removed skill must be caught from the README side:
# a clean scratch copy passes (control), a leftover summary row and a leftover #### table each fail naming the skill
mkdir -p "$T/sizes-ok" "$T/sizes-row" "$T/sizes-tbl"
for d in sizes-ok sizes-row sizes-tbl; do ln -s "$SK" "$T/$d/skills"; cp "$ROOT/README.md" "$T/$d/README.md"; done
sed -i '' 's/^| `watch` | \([0-9]\)/| `ghost` | 1 | 1 | 1 |\
&/' "$T/sizes-row/README.md"
sed -i '' 's/^#### `watch`$/#### `ghost`\
\
| file | words |\
|---|---|\
| `SKILL.md` | 1 |\
| **total** | **1** |\
\
&/' "$T/sizes-tbl/README.md"
! cmp -s "$T/sizes-row/README.md" "$ROOT/README.md" && ! cmp -s "$T/sizes-tbl/README.md" "$ROOT/README.md" || { echo "the scratch READMEs were not edited"; exit 1; }
"$ROOT/tests/check-sizes.sh" "$T/sizes-ok" >/dev/null || { echo "check-sizes failed a clean copy"; exit 1; }
for d in sizes-row sizes-tbl; do
  rc=0; out=$("$ROOT/tests/check-sizes.sh" "$T/$d") || rc=$?
  { [ "$rc" -ne 0 ] && grep -q 'ghost' <<<"$out"; } || { echo "check-sizes passed a leftover § Sizes entry for a skill with no folder ($d, rc=$rc): $out"; exit 1; }
done
ok "check-sizes: a § Sizes row or table for a skill with no folder fails, naming it; a clean copy passes"
# watch carries the arming sweep and the compaction rule that dispatch's retirement moved into it
WA="$SK/watch/references/arming.md"
{ [ -x "$SK/watch/scripts/arm-pass.sh" ] && grep -q '^## Arming pass$' "$WA" && grep -q 'scripts/arm-pass.sh' "$WA" && grep -q 'scripts/arm-pass.sh' "$SK/watch/SKILL.md" \
  && grep -qi 'compact' "$WA" && grep -q 'from `ls`, never from memory' "$WA" \
  && grep -q 'Either way, then carry on as `arm`' "$WA" && grep -q 'every agent lane title' "$WA" && grep -q 'arming message' "$WA"; } || { echo "watch arming lacks the arm-pass section, its script, the compaction rule, the answer-then-arm clause, the full lane-title list or the stale report place"; exit 1; }
ok "watch arming runs scripts/arm-pass.sh (its own section, a row in SKILL.md) and carries the compaction rule, the answer-then-arm clause, the full lane-title list and where a stale report goes"
}

sec_versions() {
# format rules: skills point at the guide, never prescribe priority/component as card keys (retired, guide v82)
# (read-board.sh's printed `priority: <text> (<rank>)` suffix is a display line, not a key)
H=$({ grep -rn -i -E '\b(priority|component):|(priority|component)[^.]*(root|top-level)|(root|top-level)[^.]*(priority|component)' "$SK" || true; } | grep -v -i 'reserved' | grep -v -E 'priority: (<text>|%s) \(' || true)
[ -z "$H" ] || { echo "a skill prescribes priority/component as a card key (they are labels entries, see the guide): $H"; exit 1; }
ok "no skill prescribes priority: or component: as a card key"

# versions: no skill names a guide version; the one stamp lives in the repo's CLAUDE.md
# names_guide_version <dir>: every file under <dir>, of any type, that names a guide version: the stamp, or a floor ("guide ... v105+", a bare v plus 2+ digits; $v10 is a shell variable)
names_guide_version() { grep -r -l -i -E 'lanework-(agent-guide|schema) +v[0-9]+|guide[^.]*[^[:alnum:]_$-]v[0-9]+|(^|[^[:alnum:]_$-])v[0-9]{2,}([^[:alnum:].]|$)' "$1" 2>/dev/null | sort -u || true; }
H=$(names_guide_version "$SK")
[ -z "$H" ] || { echo "a skill names a guide version (the stamp lives only in CLAUDE.md): $H"; exit 1; }
S=$({ grep -o -E 'lanework-agent-guide v[0-9]+' "$ROOT/CLAUDE.md" || true; })
[ "$(printf '%s\n' "$S" | grep -c .)" -eq 1 ] || { echo "CLAUDE.md must carry exactly one guide stamp, found: ${S:-none}"; exit 1; }
SV=$({ grep -o -E 'lanework-schema v[0-9]+' "$ROOT/CLAUDE.md" || true; })
[ "$(printf '%s\n' "$SV" | grep -c .)" -eq 1 ] || { echo "CLAUDE.md must carry exactly one schema stamp, found: ${SV:-none}"; exit 1; }
ok "no skill names a guide version; one stamp ($S, $SV), in CLAUDE.md"
# controls: the check flags what it names, in every file type, and only that
mkdir -p "$T/gv-pos" "$T/gv-neg" "$T/gv-lib"
printf 'Needs guide v105+ on the board.\n' > "$T/gv-pos/a.md"
printf '# on a guide v117+ board, ask anyone\n' > "$T/gv-pos/b.sh"
printf '# needs guide v105 or later\n' > "$T/gv-pos/c.py"
printf '{"note": "lanework-agent-guide v114"}\n' > "$T/gv-pos/d.json"
printf '# floor: v117 or later\n' > "$T/gv-pos/e.sh"
got=$(names_guide_version "$T/gv-pos" | sed "s#^$T/gv-pos/##" | tr '\n' ' ')
[ "$got" = "a.md b.sh c.py d.json e.sh " ] || { echo "guide-version positive control: flagged '$got', want 'a.md b.sh c.py d.json e.sh '"; exit 1; }
ok "the guide-version check flags a stamp or a version floor in .md, .sh, .py and .json files"
printf 'schema v1, v0.8.0, v10.2.1, v2→v5\n' > "$T/gv-neg/a.md"
printf 'echo $v10 and x=$v12\n' > "$T/gv-neg/b.sh"
printf '  if [ -n "$v" ] && [ "$v" -ge 117 ]; then printf anyone; else owner_handle "$1"; fi\n' > "$T/gv-neg/c.sh"
printf "grep -o -E 'lanework-agent-guide v[0-9]+'\n" > "$T/gv-neg/d.sh"
got=$(names_guide_version "$T/gv-neg")
[ -z "$got" ] || { echo "guide-version negative control: flagged: $got"; exit 1; }
ok "the guide-version check does not flag schema v1, semvers, a one-digit range, a shell variable, or a numeric comparison such as -ge 117"
sed -E 's/^[[:space:]]*#.*$//' "$SK/lanework/scripts/lib.sh" > "$T/gv-lib/lib.sh"
[ -s "$T/gv-lib/lib.sh" ] || { echo "guide-version lib.sh control: empty copy"; exit 1; }
got=$(names_guide_version "$T/gv-lib")
[ -z "$got" ] || { echo "guide-version lib.sh control: flagged: $got"; exit 1; }
ok "the guide-version check does not flag the code of lib.sh, comments aside"
}

sec_guide_floor() {
# the guide floor (lib.sh GUIDE_FLOOR): a board whose guide line is below it, or that has no guide, is refused by the board scripts
# (a writer: exit 1, one stderr line naming the guide's version or `missing` and heal then migrate as the way up, nothing written);
# heal and migrate still read it, since they are the way up
GF="$T/gfloor"; mkdir -p "$GF"; printf 'Body.\n' > "$T/gf-body.md"
for g in 129 none 130 131; do
  "$SK/lanework/scripts/found-board.sh" "$GF/G$g.lanework" --index "$SK/lanework/templates/pipeline-index.md" \
    --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified=x --model smoke >/dev/null
  [ "$g" = none ] || mkguide "$GF/G$g.lanework" "$g"
done
for g in 129 none; do
  b="$GF/G$g.lanework"; s0=$(sum "$b"); rc=0
  "$SK/work/scripts/file-card.sh" "$b" Ideas "Floor" --body "$T/gf-body.md" --model smoke >"$T/gf-out.txt" 2>"$T/gf-err.txt" || rc=$?
  if [ "$g" = none ]; then want='guide is missing'; else want='guide line is 129'; fi
  [ "$rc" = 1 ] && [ ! -s "$T/gf-out.txt" ] && [ "$(grep -c . "$T/gf-err.txt")" = 1 ] && grep -qF "$want" "$T/gf-err.txt" && grep -q 130 "$T/gf-err.txt" \
    && grep -q heal "$T/gf-err.txt" && grep -q migrate "$T/gf-err.txt" && [ "$s0" = "$(sum "$b")" ] \
    || { echo "file-card.sh on a guide-$g board: want exit 1, one line naming '$want', 130, heal and migrate, nothing written (rc $rc):"; cat "$T/gf-out.txt" "$T/gf-err.txt"; exit 1; }
  rc=0; "$SK/lanework/scripts/read-board.sh" "$b" >"$T/gf-out.txt" 2>"$T/gf-err.txt" || rc=$?
  [ "$rc" = 1 ] && [ ! -s "$T/gf-out.txt" ] && grep -qF "$want" "$T/gf-err.txt" || { echo "read-board.sh on a guide-$g board: want exit 1 naming '$want' (rc $rc):"; cat "$T/gf-out.txt" "$T/gf-err.txt"; exit 1; }
done
ok "the guide floor: file-card.sh and read-board.sh refuse a board whose guide line is 129, or that has no guide (exit 1, one line naming it, 130, heal and migrate; nothing written)"
for g in 130 131; do
  b="$GF/G$g.lanework"
  o=$("$SK/work/scripts/file-card.sh" "$b" Ideas "Floor" --body "$T/gf-body.md" --model smoke 2>/dev/null) && [ -f "$o/index.md" ] && grep -qx 'title: "Floor"' "$o/index.md" \
    || { echo "file-card.sh on a guide-$g board: want the card filed, got: $o"; exit 1; }
  grep -q 'Floor' <<<"$("$SK/lanework/scripts/read-board.sh" "$b")" || { echo "read-board.sh on a guide-$g board: want the card listed"; exit 1; }
done
ok "the guide floor: file-card.sh files and read-board.sh reads on a board whose guide line is 130 or 131"
b="$GF/G129.lanework"
python3 -B "$SK/lanework/scripts/heal-board.py" "$b" >/dev/null && python3 -B "$SK/lanework/scripts/heal-board.py" "$b" --apply --model smoke >/dev/null \
  && python3 -B "$SK/heal/scripts/heal-descriptors.py" "$b" >/dev/null && python3 -B "$SK/migrate/scripts/migrate-asks.py" "$b" --dry-run >/dev/null 2>&1 \
  || { echo "heal or migrate refused the guide-129 board"; exit 1; }
ok "the guide floor: heal-board.py, heal-descriptors.py and migrate-asks.py --dry-run still run on a board whose guide line is 129"
}

sec_compact_form() {
# compact form: what the skill scripts write is no repair for the board's own heal (H17), on boards founded
# with catalog kinds and filed by the plan and discovery scripts; the layout seed is the positive control
needs fixture_pipeline
needs fixture_discovery
needs fixture_plan
needs fixture_compact_boards
h17() { python3 "$VAL/bin/lanework-heal.py" "$1" | grep ' H17 ' || true; }
[ -n "$(h17 "$T/layout-seed")" ] || { echo "compact-form control: the board's heal found nothing on the layout seed"; exit 1; }
for b in "$T/Acme Pipeline.lanework" "$T/PL2.lanework" "$T/Sync: v2 Plan.lanework" "$T/Sync: v2 Discovery.lanework" "$T/label-kinds/D Discovery.lanework"; do
  hits=$(h17 "$b"); [ -z "$hits" ] || { echo "${b##*/}: not in the compact form:"; echo "$hits"; exit 1; }
done
hits=$(h17 "$T/label-kinds/All.lanework" | grep '^index.md:' || true); [ -z "$hits" ] || { echo "All.lanework: $hits"; exit 1; }
[ -z "$(find "$SK" -name __pycache__)" ] || { echo "a script left __pycache__ in the skill tree"; exit 1; }
ok "founded boards, tickets and records are written in the compact form: the board's heal finds no H17 (control: the layout seed), and no __pycache__ in skills/"
}

sec_filing_defaults() {
# filing scripts: the destination lane's card-defaults.labels are unioned into a card at birth (lib.sh union_lane_defaults)
needs fixture_bodies t.md
printf 'Sync is free.\n' > "$T/dadr.md"; printf 'Is it free?\n\n## Options\n\n- A: yes\n- B: no\n\n## Recommended\n\nA. Simple.\n' > "$T/dq.md"
DD="$T/Defaults Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$DD" --model smoke >/dev/null; mkguide "$DD" 130

# 1. file-record: a free label and a kinded entry; the card's own single-kind value wins
setdef "$DD" Decisions '{labels: [needs-review, {text: Proposed, kind: {type: status, text: Status}}]}'
DQ=$(bfirst "$SK/discovery/scripts/file-question.sh" "$DD" "Free" --round 1 --body "$T/dq.md" --model smoke)
DR=$(bfirst "$SK/discovery/scripts/file-record.sh" "$DD" "$DQ" --record ADR --title "Free sync" --body "$T/dadr.md" --model smoke)
[ "$(labels_of "$DD" "$DR")" = "labels: [{text: ADR, rank: 1, kind: {type: record, text: Record}}, {text: accepted, rank: 1, kind: {type: status, text: Status}}, {text: needs-review, $TXT}]" ] \
  || { echo "file-record: lane defaults not unioned:"; labels_of "$DD" "$DR"; exit 1; }
nothing_to_heal "$DD" || { echo "file-record: board not clean"; exit 1; }
ok "file-record.sh: the Decisions lane's free label is added, its Proposed status is left out for the card's own accepted; validates, heal finds nothing"

# 2. file-question: a default matching the card's own label (case-insensitive, same kind) is not added twice
setdef "$DD" Asked '{labels: [urgent, {text: ROUND 1, kind: {type: round, text: Round}}]}'
DO=$("$SK/discovery/scripts/file-question.sh" "$DD" "Two" --round 1 --body "$T/dq.md" --model smoke 2>&1); DQ2=$(head -1 <<<"$DO" | sed 's#.*/##')
! grep -q 'lint-ask warning' <<<"$DO" || { echo "$DO"; exit 1; }
[ "$(labels_of "$DD" "$DQ2")" = "labels: [{text: Round 1, kind: {type: round, text: Round}}, {text: urgent, $TXT}]" ] || { echo "file-question: lane defaults not unioned:"; labels_of "$DD" "$DQ2"; exit 1; }
grep -q '^waiting: {for: ' "$(ls "$DD"/*/"$DQ2"/index.md)" || { echo "file-question: waiting lost"; exit 1; }
nothing_to_heal "$DD" || { echo "file-question: board not clean"; exit 1; }
ok "file-question.sh: 'urgent' is added, 'ROUND 1' of the same kind is not repeated; the ask lints clean and waiting stays; validates, heal finds nothing"

# 3. file-ticket: kinded entries stamped from config.labels; Blocked has no defaults
DP="$T/Defaults Plan.lanework"; "$SK/plan/scripts/found-plan-board.sh" "$DP" --labels priority --model smoke >/dev/null; mkguide "$DP" 130; mkguide "$DP" 130   # --depends needs a guide with relations
setdef "$DP" Frontier '{labels: [{text: Grilling, kind: {type: ticket}}, {text: urgent, kind: {type: priority}}, extra]}'
DT1=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "Rates" --type research --body "$T/t.md" --model smoke)
DT2=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "After rates" --type task --body "$T/t.md" --depends "lanework://$(sed -n 's/^id: //p' "$DP/index.md")/$DT1" --model smoke)
[ "$(labels_of "$DP" "$DT1")" = "labels: [{text: Research, rank: 2, icon: {glyph: magnifyingglass}, kind: {type: ticket, text: Ticket}}, {text: Urgent, rank: 0, color: \"#C8283C\", icon: {glyph: exclamationmark.2}, kind: {type: priority, text: Priority, icon: {glyph: flag}}}, {text: extra, $TXT}]" ] \
  || { echo "file-ticket: lane defaults not unioned:"; labels_of "$DP" "$DT1"; exit 1; }
[ "$(labels_of "$DP" "$DT2")" = "labels: [{text: Task, rank: 4, icon: {glyph: checklist}, kind: {type: ticket, text: Ticket}}]" ] || { echo "file-ticket: Blocked got defaults:"; labels_of "$DP" "$DT2"; exit 1; }
nothing_to_heal "$DP" || { echo "file-ticket: board not clean"; exit 1; }
ok "file-ticket.sh: Frontier's 'urgent' is stamped from the board's priority kind (rank, colour, glyph), 'extra' is a free label, the single-kind ticket default yields to the card's own; Blocked adds nothing"

# 4. a single kind with several lane values: the lowest rank is kept, and the card's own value beats them all
setdef "$DP" Frontier '{labels: [{text: High, kind: {type: priority}}, {text: Urgent, kind: {type: priority}}, {text: Task, kind: {type: ticket}}, {text: Grilling, kind: {type: ticket}}]}'
DT3=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "Hammer" --type prototype --body "$T/t.md" --model smoke)
[ "$(labels_of "$DP" "$DT3")" = "labels: [{text: Prototype, rank: 3, icon: {glyph: hammer}, kind: {type: ticket, text: Ticket}}, {text: Urgent, rank: 0, color: \"#C8283C\", icon: {glyph: exclamationmark.2}, kind: {type: priority, text: Priority, icon: {glyph: flag}}}]" ] \
  || { echo "single kind: wrong pick:"; labels_of "$DP" "$DT3"; exit 1; }
setdef "$DD" Decisions '{labels: [{text: superseded, kind: {type: status}}, {text: deprecated, kind: {type: status}}]}'
DR2=$(bfirst "$SK/discovery/scripts/file-record.sh" "$DD" "$DQ2" --record PDR --title "Also free" --body "$T/dadr.md" --model smoke)
[ "$(labels_of "$DD" "$DR2")" = "labels: [{text: PDR, rank: 2, kind: {type: record, text: Record}}, {text: accepted, rank: 1, kind: {type: status, text: Status}}]" ] || { echo "single kind: own value did not win:"; labels_of "$DD" "$DR2"; exit 1; }
nothing_to_heal "$DP" && nothing_to_heal "$DD" || { echo "single kind: board not clean"; exit 1; }
ok "single kind: of High and Urgent the lower rank (Urgent) is kept; the card's own accepted beats superseded and deprecated; heal finds nothing"

# 5. no defaults (or none with labels) change nothing; a malformed card-defaults refuses and writes nothing
for v in - '{note: 1}' '{labels: []}'; do
  setdef "$DP" Frontier "$v"; DT4=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "Plain" --type grilling --body "$T/t.md" --model smoke)
  [ "$(labels_of "$DP" "$DT4")" = "labels: [{text: Grilling, rank: 1, icon: {glyph: bubble.left.and.bubble.right}, kind: {type: ticket, text: Ticket}}]" ] || { echo "no-op ($v) changed the labels:"; labels_of "$DP" "$DT4"; exit 1; }
done
for v in nope '[x]' '{labels: {a: 1}}'; do
  setdef "$DP" Frontier "$v"; setdef "$DD" Asked "$v"; setdef "$DD" Decisions "$v"; S5=$(sum "$DP")$(sum "$DD")
  ! "$SK/plan/scripts/file-ticket.sh" "$DP" "Bad" --type grilling --body "$T/t.md" --model smoke >/dev/null 2>"$T/err.txt" || { echo "file-ticket accepted card-defaults $v"; exit 1; }
  ! "$SK/discovery/scripts/file-question.sh" "$DD" "Bad" --round 1 --body "$T/dq.md" --model smoke >/dev/null 2>>"$T/err.txt" || { echo "file-question accepted card-defaults $v"; exit 1; }
  ! "$SK/discovery/scripts/file-record.sh" "$DD" "$DQ2" --record ADR --title Bad --body "$T/dadr.md" --model smoke >/dev/null 2>>"$T/err.txt" || { echo "file-record accepted card-defaults $v"; exit 1; }
  [ "$S5" = "$(sum "$DP")$(sum "$DD")" ] || { echo "a refused filing wrote something ($v)"; exit 1; }
done
grep -q 'card-defaults' "$T/err.txt" || { echo "the refusal does not name card-defaults:"; cat "$T/err.txt"; exit 1; }
setdef "$DP" Frontier '{labels: solo}'; DT5=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "Solo" --type task --body "$T/t.md" --model smoke)
[ "$(labels_of "$DP" "$DT5")" = "labels: [{text: Task, rank: 4, icon: {glyph: checklist}, kind: {type: ticket, text: Ticket}}, {text: solo, $TXT}]" ] || { echo "a bare-name labels: is one free label:"; labels_of "$DP" "$DT5"; exit 1; }
ok "no card-defaults, none with labels, or an empty list; labels: <name> is one free label: the card is the template's own; a card-defaults that is a scalar or a list, or labels that is a mapping, exits non-zero naming card-defaults, in all three scripts, and writes nothing"

# 6. a bare number or boolean is the text as typed (1.10 stays 1.10), in the list and as the one-name scalar
setdef "$DP" Frontier '={labels: [v1, 2026, 1.10, true, "2027"]}'
DT6=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "Typed" --type task --body "$T/t.md" --model smoke)
[ "$(labels_of "$DP" "$DT6")" = "labels: [{text: Task, rank: 4, icon: {glyph: checklist}, kind: {type: ticket, text: Ticket}}, {text: v1, $TXT}, {text: 2026, $TXT}, {text: 1.10, $TXT}, {text: true, $TXT}, {text: 2027, $TXT}]" ] \
  || { echo "typed scalars in card-defaults.labels not read as typed:"; labels_of "$DP" "$DT6"; exit 1; }
nothing_to_heal "$DP" || { echo "typed scalars: board not clean"; exit 1; }
for v in 2026 1.10 true; do
  setdef "$DP" Frontier "={labels: $v}"
  DT7=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "One $v" --type task --body "$T/t.md" --model smoke)
  [ "$(labels_of "$DP" "$DT7")" = "labels: [{text: Task, rank: 4, icon: {glyph: checklist}, kind: {type: ticket, text: Ticket}}, {text: $v, $TXT}]" ] || { echo "labels: $v is not one free label:"; labels_of "$DP" "$DT7"; exit 1; }
done
nothing_to_heal "$DP" || { echo "scalar labels: board not clean"; exit 1; }
ok "card-defaults.labels: a bare 2026, 1.10 or true is the label as typed, in a list and as the lone name; each validates and heal finds nothing"

# 7. the union is case-insensitive: a repeat within the lane's list, and a default equal to the card's own free label
setdef "$DP" Frontier '={labels: [extra, EXTRA, Extra]}'
DT8=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "Cased" --type task --body "$T/t.md" --model smoke)
[ "$(labels_of "$DP" "$DT8")" = "labels: [{text: Task, rank: 4, icon: {glyph: checklist}, kind: {type: ticket, text: Ticket}}, {text: extra, $TXT}]" ] || { echo "case-variants not merged:"; labels_of "$DP" "$DT8"; exit 1; }
setdef "$DP" Frontier -; setdef "$DP" Blocked -
mkdir -p "$T/ulu"; printf -- '---\nschema: 1\nkind: card\ntitle: "x"\norder: 1024\nlabels: [{text: Mixed, %s}]\ncreated:  {at: 2026-10-01T00:00:00Z, by: {name: claude}}\n---\n' "$TXT" > "$T/ulu/fm.md"
setdef "$DP" Blocked '={labels: [mixed, MIXED, other]}'
( . "$SK/lanework/scripts/lib.sh"; union_lane_defaults "$(lane_of "$DP" Blocked | sed 's#/index.md$##')" "$DP" "$T/ulu/fm.md" )
[ "$(flowed "$T/ulu/fm.md" | grep '^labels:')" = "labels: [{text: Mixed, $TXT}, {text: other, $TXT}]" ] || { echo "a default equal to the card's own free label (case aside) was added:"; flowed "$T/ulu/fm.md"; exit 1; }
setdef "$DP" Blocked -
ok "union_lane_defaults: 'extra', 'EXTRA' and 'Extra' in the lane make one label; a default equal to the card's own free label, case aside, is not added"

# 8. typed text applies to names only: a kinded default's numeric rank stays a number on the card
setdef "$DP" Frontier '={labels: [{text: Critical, rank: 5, kind: {type: priority}}, {text: Odd, rank: 2, kind: {type: epic}}, 2026, {text: 1.10, kind: {type: text}}]}'
DT9=$(bfirst "$SK/plan/scripts/file-ticket.sh" "$DP" "Ranked" --type task --body "$T/t.md" --model smoke)
python3 - "$(ls "$DP"/*/"$DT9"/index.md)" <<'PYEND' || { echo "a kinded default's rank or a typed name came out wrong:"; labels_of "$DP" "$DT9"; exit 1; }
import sys, yaml
L = yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1])["labels"]
by = {l["text"]: l for l in L}
assert [l["text"] for l in L] == ["Task", "Critical", "Odd", "2026", "1.10"], [l["text"] for l in L]
assert by["Critical"]["rank"] == 5 and type(by["Critical"]["rank"]) is int, by["Critical"]
assert by["Odd"]["rank"] == 2 and type(by["Odd"]["rank"]) is int, by["Odd"]
assert by["Critical"]["kind"]["type"] == "priority" and by["Odd"]["kind"]["type"] == "epic"
PYEND
setdef "$DP" Frontier -
ok "card-defaults: a kinded entry's rank stays an integer on the card (listed-kind and undefined-kind alike), while bare 2026 and {text: 1.10} still read as typed names"

# 9. a comment in a lane's card-defaults or the board's config (card 796fa76d): read out, never a label or a key it is not; a value a comment cuts short is refused
FCW="$SK/work/scripts/file-card.sh"; CDF=""
cd_ok() {   # cd_ok <name> <card-defaults text, after "card-defaults: ">: the card gets exactly real and b
  setdef "$DP" Frontier "=$2"; local rc=0 o; o=$("$FCW" "$DP" Frontier "CD $1" --body "$T/t.md" --model smoke 2>"$T/cd-err") || rc=$?
  [ "$rc" = 0 ] && [ "$(labels_of "$DP" "$(basename "$o")")" = "labels: [{text: real, $TXT}, {text: b, $TXT}]" ] \
    || CDF="${CDF}$1 (rc $rc): $(labels_of "$DP" "$(basename "${o:-x}")" 2>&1 | head -1) $(cat "$T/cd-err")"$'\n'; }
cd_refused() {   # cd_refused <name> <text>: file-card.sh and file-ticket.sh exit 1 and write nothing
  setdef "$DP" Frontier "=$2"; local s rc=0 rc2=0; s=$(sum "$DP")
  "$FCW" "$DP" Frontier "CD $1" --body "$T/t.md" --model smoke >/dev/null 2>"$T/cd-err" || rc=$?
  "$SK/plan/scripts/file-ticket.sh" "$DP" "CD $1" --type task --body "$T/t.md" --model smoke >/dev/null 2>>"$T/cd-err" || rc2=$?
  [ "$rc$rc2" = 11 ] && [ "$s" = "$(sum "$DP")" ] || CDF="${CDF}$1: want exit 1 twice and nothing written (rc $rc, $rc2)"$'\n'; }
cd_ok "a comment after a comma, value on the next line" $'{labels: [real, # why\n    b]}'
cd_ok "a comment right after a comma" $'{labels: [real,#c\n    b]}'
cd_ok "a comment inside the mapping ahead of labels" $'{a: 1, # why\n  labels: [real, b]}'
cd_ok "a comment after the brace" $'{#c\n  labels: [real, b]}'
cd_ok "comments on lines of a block list (passes before and after)" $'# note\n  labels:\n    # a line\n    - real # trailing\n    - b'
cd_ok "labels: # note above a block list (passes before and after)" $'\n  labels: # note\n    - real\n    - b'
for h in '|#c' '|-#c' '>+#c' '|2#c' '| # x'; do   # a block scalar whose header carries a comment with no blank before it: its text lines are text
  cd_ok "a block scalar header '$h' holding # and a later line" $'\n  note: '"$h"$'\n    a # x\n    b\n  labels: [real, b]'
done
cd_refused "a flow item cut by a comment" $'{labels: [a # why\n    b]}'
cd_refused "a block item cut by a comment" $'\n  labels:\n    - a # why\n        b'
setdef "$DP" Frontier -
# the board's config: filing reads the kinds through the same rule
CFB="$T/Cfg.lanework"; "$SK/lanework/scripts/found-board.sh" "$CFB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" \
  --var project=Acme --var verified=x --labels priority --model smoke >/dev/null; mkguide "$CFB" 130
cfg_set() { python3 -B - "$CFB/index.md" "$1" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read(); a = s.index("config:\n"); b = s.index("created:")
open(p, "w").write(s[:a] + "config:\n  labels:\n" + sys.argv[2] + s[b:])
PY
}
cfg_card() { "$FCW" "$CFB" Ideas "Cfg $1" --body "$T/t.md" --model smoke --label "$2" 2>/dev/null; }   # prints the card's path
cfg_set $'    - {type: sk, # why\n      text: Skill}\n'
o=$(cfg_card one foo:sk) && grep '^labels:' "$o/index.md" | grep -qF 'Skill' || CDF="${CDF}config: a comment inside a kind's flow lost its text: $(grep '^labels:' "${o:-/dev/null}/index.md" 2>&1)"$'\n'
cfg_set $'    - {type: cl, text: Closed, closed: true, # why\n      values: [{text: a}, {text: b}]}\n'
s=$(sum "$CFB"); rc=0; cfg_card two zzz:cl >/dev/null || rc=$?
[ "$rc" = 1 ] && [ "$s" = "$(sum "$CFB")" ] || CDF="${CDF}config: a value outside a closed kind with a comment before its values: want exit 1, nothing written (rc $rc)"$'\n'
cfg_set $'    - {type: sk, text: Skill #c\n      more}\n'
s=$(sum "$CFB"); rc=0; cfg_card three foo:sk >/dev/null || rc=$?
[ "$rc" = 1 ] && [ "$s" = "$(sum "$CFB")" ] || CDF="${CDF}config: a kind cut short by a comment: want exit 1, nothing written (rc $rc)"$'\n'
cfg_set $'    - type: tg # why\n      text: Tag\n      note: |\n        has # inside\n        more\n    - type: u2\n      text: U2 # note\n'
o=$(cfg_card four x:tg) && grep '^labels:' "$o/index.md" | grep -qF 'Tag' || CDF="${CDF}config: a | value holding # and a commented key line (passes before and after): $(grep '^labels:' "${o:-/dev/null}/index.md" 2>&1)"$'\n'
for h in '|#c' '>+#c'; do
  cfg_set $'    - type: tg\n      text: Tag\n      note: '"$h"$'\n        has # inside\n        more\n'
  o=$(cfg_card five x:tg) && grep '^labels:' "$o/index.md" | grep -qF 'Tag' || CDF="${CDF}config: a block scalar header '$h' holding # and a later line: $(grep '^labels:' "${o:-/dev/null}/index.md" 2>&1)"$'\n'
done
[ -z "$CDF" ] || { echo "a comment in card-defaults or config:"; printf '%s' "$CDF"; exit 1; }
ok "a lane's card-defaults and the board's config are read with their comments out: a comment after { [ or , or inside the mapping adds no label and loses no key (a closed kind still closes, a kind keeps its text); a value a comment cuts short exits 1 and writes nothing, in file-card.sh and file-ticket.sh; comments on block lines, labels: # note and a | value holding # still file"
}

sec_board_writes() {
# work: the board-write helpers. file-card, move-card and post-ask on a copy of the pipeline board with a v118 guide line and the
# borrowed .schema copied in (each script validates through the board's own validator); commit-board in a temp repo with a bare origin
needs fixture_pipeline
needs fixture_defaults_plan
needs fixture_bodies pc.md
FC="$SK/work/scripts/file-card.sh"; MC="$SK/work/scripts/move-card.sh"; PA="$SK/work/scripts/post-ask.sh"; LST="$SK/work/scripts/lint-stamps.sh"
WB="$T/Helpers.lanework"; cp -R "$P" "$WB"; cp -R "$VAL" "$WB/.schema"
printf '<!-- lanework-agent-guide v130 -->\n\nThis machine'"'"'s human answers to `@owner`.\n' > "$WB/CLAUDE.md"
lanedir() { dirname "$(lane_of "$1" "$2")"; }
cardf() { ls "$WB"/*/"$1"/index.md; }
# others <board> <rel path>...: one hash over every file of the board outside the named paths
others() { local b=$1 f x skip; shift; (cd "$b" && find . -type f | sed 's#^\./##' | LC_ALL=C sort | while IFS= read -r f; do
  skip=; for x in "$@"; do case "$f" in "$x"|"$x"/*) skip=1 ;; esac; done; [ -n "$skip" ] || shasum "$f"; done) | shasum; }
rel() { printf '%s' "${1#"$WB"/}"; }
fmline() { grep -m1 "^$2:" "$1"; }
atof() { sed -n "s/^$2: *{at: \([^,}]*\).*/\1/p" "$1" | head -1; }
BYF='{name: fixer, kind: agent, model: smoke, session: "smoke"}'

# file-card: an empty lane, a timed call (the hand-rolled glob read stdin and hung there); 1024, the caller's stamp, nothing else touched
printf 'Ship the thing.\n\n## Done when\n\n- it ships\n' > "$T/fc.md"; AP=$(lanedir "$WB" Approved)
[ "$(ls "$AP")" = index.md ] || { echo "Approved is not empty"; exit 1; }
S8=$(others "$WB"); t0=$(date -u +%FT%TZ)
# stdin is a pipe that stays open past the alarm: a stdin read hangs until the alarm kills it
F1=$(perl -e 'alarm 10; exec @ARGV' "$FC" "$WB" Approved "Fix: the thing" --body "$T/fc.md" --model smoke --name fixer --session smoke < <(sleep 12)) || { echo "file-card into an empty lane failed or hung"; exit 1; }
t1=$(date -u +%FT%TZ); C1F=$(basename "$F1"); CF="$AP/$C1F/index.md"
[ "$F1" = "$AP/$C1F" ] && [[ "$C1F" =~ ^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$ ]] || { echo "file-card printed $F1"; exit 1; }
[ "$(fmline "$CF" order)" = "order: 1024" ] && [ "$(fmline "$CF" kind)" = "kind: card" ] && [ "$(fmline "$CF" title)" = 'title: "Fix: the thing"' ] \
  && grep -qxF "created:  {at: $(atof "$CF" created), by: $BYF}" "$CF" && grep -qxF "modified: {at: $(atof "$CF" created), by: $BYF}" "$CF" \
  && [[ ! "$(atof "$CF" created)" < "$t0" && ! "$(atof "$CF" created)" > "$t1" ]] && ! grep -q '^labels:' "$CF" || { echo "file-card wrote:"; cat "$CF"; exit 1; }
[ "$(cd "$AP" && find . -type f | LC_ALL=C sort | tr '\n' ' ')" = "./$C1F/index.md ./index.md " ] && tail -n +2 "$CF" | sed '1,/^---$/d' | cmp -s - "$T/fc.md" || { echo "file-card left a stray file, or changed the body"; exit 1; }
[ "$S8" = "$(others "$WB" "$(rel "$AP/$C1F")")" ] && validate "$WB" >/dev/null && "$LST" "$WB" || { echo "file-card touched another file, or the board fails"; exit 1; }
F2=$("$FC" "$WB" Approved "Second" --body "$T/fc.md" --model smoke); C2F=$(basename "$F2")
[ "$(fmline "$F2/index.md" order)" = "order: 2048" ] && grep -q '^created:  {at: [^,]*, by: {name: claude, kind: agent, model: smoke}}$' "$F2/index.md" || { echo "file-card: second card:"; cat "$F2/index.md"; exit 1; }
ok "file-card.sh into an empty lane: order 1024 within 10 s with stdin held open, caller's by on created and modified from the clock, no temp file beside it, no other file changed; the next lands at max + 1024"
setdef "$DP" Frontier '{labels: [{text: High, kind: {type: priority}}, {text: Urgent, kind: {type: priority}}, extra]}'
F3=$("$FC" "$DP" Frontier "Defaulted" --body "$T/fc.md" --model smoke); C3F=$(basename "$F3")
[ "$(labels_of "$DP" "$C3F")" = "labels: [{text: Urgent, rank: 0, color: \"#C8283C\", icon: {glyph: exclamationmark.2}, kind: {type: priority, text: Priority, icon: {glyph: flag}}}, {text: extra, $TXT}]" ] \
  || { echo "file-card: lane defaults not unioned:"; labels_of "$DP" "$C3F"; exit 1; }
nothing_to_heal "$DP" || { echo "file-card: plan board not clean"; exit 1; }
setdef "$DP" Frontier -
ok "file-card.sh unions the lane's card-defaults (a single kind's lowest rank kept, a free label stamped as text), in the compact form; heal finds nothing"
S9=$(sum "$WB"); S9D=$(sum "$DP")
rc=0; "$FC" "$WB" "No such lane" "x" --body "$T/fc.md" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "file-card, missing lane: want exit 1, got $rc"; exit 1; }
rc=0; "$FC" "$WB" Approved "x" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "file-card, no --body: want exit 2, got $rc"; exit 1; }
printf -- '---\nkind: card\n---\nx\n' > "$T/fcfm.md"; rc=0; "$FC" "$WB" Approved "x" --body "$T/fcfm.md" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "file-card, body with frontmatter: want exit 1, got $rc"; exit 1; }
refused file-card "$FC" "$WB" Approved "x" --body "$T/fc.md"
setdef "$DP" Frontier nope; rc=0; "$FC" "$DP" Frontier "x" --body "$T/fc.md" --model smoke >/dev/null 2>&1 || rc=$?; setdef "$DP" Frontier -
[ "$rc" -eq 1 ] && [ "$S9" = "$(sum "$WB")" ] && [ "$S9D" = "$(sum "$DP")" ] || { echo "a refused file-card wrote something (rc $rc)"; exit 1; }
ok "file-card.sh: a missing lane and a malformed card-defaults exit 1, no --body and no --model exit 2, a body with frontmatter exits 1; nothing written"
rc=0; "$FC" "$WB" Approved "x" --body "$T/no-such-body.md" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] && [ "$S9" = "$(sum "$WB")" ] || { echo "file-card, unreadable --body: want exit 2 and nothing written, got $rc"; exit 1; }
ok "file-card.sh: an unreadable --body exits 2 (as in the other scripts that read one), nothing written"
# file-card: --body from a pipe or /dev/stdin is read once and lands whole, under and over 64 KB; a directory is an unreadable body
printf 'one\ntwo\n' > "$T/pipe-small.md"
{ printf 'one\ntwo\n'; awk 'BEGIN { for (i = 1; i <= 1000; i++) printf "row %04d %090d\n", i, i }'; } > "$T/pipe-big.md"
[ "$(wc -c < "$T/pipe-big.md")" -gt 65536 ] || { echo "the big body is not over 64 KB"; exit 1; }
PW="$T/PipeCard.lanework"; cp -R "$WB" "$PW"; PT="$T/pipe-card-tmp"; mkdir -p "$PT" "$T/pipe-dir"
for n in small big; do for how in pipe stdin; do
  src="$T/pipe-$n.md"; rc=0
  if [ $how = pipe ]; then got=$(TMPDIR="$PT" "$FC" "$PW" Approved "Pipe $n $how" --body <(cat "$src") --model smoke) || rc=$?
  else got=$(TMPDIR="$PT" "$FC" "$PW" Approved "Pipe $n $how" --body /dev/stdin --model smoke < "$src") || rc=$?; fi
  [ "$rc" = 0 ] && sed '1,/^---$/d' "$got/index.md" | cmp -s - "$src" \
    || { echo "file-card --body from $how ($n): rc $rc, body $(sed '1,/^---$/d' "$got/index.md" | wc -c | tr -d ' ') bytes, source $(wc -c < "$src" | tr -d ' ')"; exit 1; }
done; done
S0=$(sum "$PW"); rc=0; TMPDIR="$PT" "$FC" "$PW" Approved x --body <(printf -- '---\nkind: card\n---\nx\n') --model smoke >/dev/null 2>"$T/pipe-err" || rc=$?
[ "$rc" = 1 ] && grep -q 'bare body: no frontmatter' "$T/pipe-err" && [ "$S0" = "$(sum "$PW")" ] || { echo "file-card, piped body with frontmatter: want exit 1, nothing written (rc $rc)"; cat "$T/pipe-err"; exit 1; }
rc=0; TMPDIR="$PT" "$FC" "$PW" Approved x --body "$T/pipe-dir" --model smoke >"$T/pipe-out" 2>"$T/pipe-err" || rc=$?
[ "$rc" = 2 ] && [ ! -s "$T/pipe-out" ] && [ "$(cat "$T/pipe-err")" = "file-card.sh: cannot read --body $T/pipe-dir" ] && [ "$S0" = "$(sum "$PW")" ] \
  || { echo "file-card, a directory as --body: want exit 2, the one unreadable line, nothing written (rc $rc)"; cat "$T/pipe-err"; exit 1; }
[ -z "$(ls -A "$PT")" ] || { echo "file-card left a stage folder:"; ls -A "$PT"; exit 1; }
ok "file-card.sh: --body from a pipe and from /dev/stdin, under and over 64 KB, lands byte for byte; piped frontmatter is refused; a directory exits 2 with the unreadable line; no stage folder left"

# label-card: a hand-written label would land as a block list the heal flags (H17); the script writes the compact form
LC="$SK/work/scripts/label-card.sh"
# fmlines <file> <key>: how many physical frontmatter lines the key takes (1 = compact one-liner)
fmlines() { awk -v k="$2" 'NR > 1 && /^---$/ {exit} $0 ~ ("^" k ":") {f=1; n=1; next} f && /^[^ \t]/ {f=0} f {n++} END {print n+0}' "$1"; }
L1=$("$FC" "$DP" Frontier "Unlabelled" --body "$T/fc.md" --model smoke); L1ID=$(basename "$L1")
S10=$(others "$DP" "$(basename "$(dirname "$L1")")/$L1ID"); t0=$(date -u +%FT%TZ)
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L1" "Needs review" --model smoke --name fixer --session smoke >/dev/null || rc=$?
t1=$(date -u +%FT%TZ)
[ "$rc" -eq 0 ] && [ "$(labels_of "$DP" "$L1ID")" = "labels: [{text: Needs review, $TXT}]" ] && [ "$(fmlines "$L1/index.md" labels)" = 1 ] \
  && grep -qxF "modified: {at: $(atof "$L1/index.md" modified), by: $BYF}" "$L1/index.md" && [[ ! "$(atof "$L1/index.md" modified)" < "$t0" && ! "$(atof "$L1/index.md" modified)" > "$t1" ]] \
  && [ "$S10" = "$(others "$DP" "$(basename "$(dirname "$L1")")/$L1ID")" ] && nothing_to_heal "$DP" || { echo "label-card: rc $rc:"; cat "$L1/index.md"; exit 1; }
ok "label-card.sh: a card with no labels gets one stamped label on one compact line, modified from the clock with the caller's by, no other file changed, validates, heal finds nothing"
RAW1=$(sed -n 's/^labels: \[\(.*\)\]$/\1/p' "$L1/index.md"); [ -n "$RAW1" ] || { echo "fixture: the first label is not one compact line"; exit 1; }
env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L1/index.md" "second" --model smoke >/dev/null
# two entries pass 120 characters: the block form, key line then one line per entry, the first entry byte for byte
[ "$(fmlines "$L1/index.md" labels)" = 3 ] && [ "$(grep -A1 '^labels:$' "$L1/index.md" | tail -1)" = "  - $RAW1" ] && nothing_to_heal "$DP" \
  || { echo "label-card, existing label: $(fmlines "$L1/index.md" labels) lines:"; sed -n 1,12p "$L1/index.md"; exit 1; }
env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L1/index.md" "Urgent:priority" --model smoke >/dev/null
[ "$(labels_of "$DP" "$L1ID")" = "labels: [{text: Needs review, $TXT}, {text: second, $TXT}, {text: Urgent, rank: 0, color: \"#C8283C\", icon: {glyph: exclamationmark.2}, kind: {type: priority, text: Priority, icon: {glyph: flag}}}]" ] \
  && nothing_to_heal "$DP" || { echo "label-card, kinded label:"; sed -n 1,16p "$L1/index.md"; exit 1; }
ok "label-card.sh: a second label makes the block form (past 120 characters, measured: key line and one line per entry) with the first entry byte for byte; a kinded label is stamped from the board; heal finds nothing"
S11=$(sum "$DP")
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L1" "High:priority" --model smoke >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 1 ] && [ "$S11" = "$(sum "$DP")" ] || { echo "label-card, a different value of a single kind: want exit 1, nothing written, got $rc"; exit 1; }
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L1" "urgent:Priority" "NEEDS REVIEW" --model smoke >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 0 ] && [ "$S11" = "$(sum "$DP")" ] || { echo "label-card, labels the card has: want exit 0, nothing written, got $rc"; exit 1; }
ok "label-card.sh: a different value of a single kind the card holds exits 1; the same labels, case aside, are a no-op (exit 0); nothing written either way"
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L1" "x:nokind" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "label-card, undefined kind: want exit 1, got $rc"; exit 1; }
L2=$("$FC" "$DP" Frontier "No priority yet" --body "$T/fc.md" --model smoke); S12=$(sum "$DP"); S11=$S12   # no priority on it: only the closed-kind rule can refuse
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L2" "Nope:priority" --model smoke >/dev/null 2>"$T/err.txt" || rc=$?
[ "$rc" -eq 1 ] && grep -q "not a value of the closed kind priority" "$T/err.txt" && [ "$S12" = "$(sum "$DP")" ] || { echo "label-card, unlisted priority value on a card with none: want exit 1, got $rc:"; cat "$T/err.txt"; exit 1; }
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$(dirname "$L1")" "x" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "label-card, a lane: want exit 1, got $rc"; exit 1; }
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L1" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "label-card, no label: want exit 2, got $rc"; exit 1; }
refused label-card "$LC" "$DP" "$L1" x
[ "$S11" = "$(sum "$DP")" ] || { echo "a refused label-card wrote something"; exit 1; }
cp "$L2/index.md" "$T/lf.md"; sed 's/$/\r/' "$T/lf.md" > "$L2/index.md"; S12=$(sum "$DP")
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L2" "x" --model smoke >/dev/null 2>"$T/err.txt" || rc=$?
[ "$rc" -eq 1 ] && grep -q "CRLF line endings" "$T/err.txt" && [ "$S12" = "$(sum "$DP")" ] || { echo "label-card, a CRLF card: want exit 1 naming CRLF, got $rc:"; cat "$T/err.txt"; exit 1; }
cp "$T/lf.md" "$L2/index.md"
ok "label-card.sh: an undefined kind, a value a closed kind does not list and a path that is not a card exit 1, no label and no model exit 2; nothing written"
# an index.md at card depth under attachments/ or a dot folder is no card (board_index_files prunes the same): refused, while a real card on the same board is labelled
GB="$T/Guard.lanework"; rm -rf "$GB"; cp -R "$DP" "$GB"; GL=$(dirname "$(dirname "$GB/${L2#"$DP"/}")"); GREAL="$GB/${L2#"$DP"/}"
mkdir -p "$GB/attachments/x" "$GL/attachments" "$GB/.hidden/x"; for g in "$GB/attachments/x" "$GL/attachments" "$GB/.hidden/x"; do printf -- '---\ntitle: "x"\n---\nb\n' > "$g/index.md"; done
S15=$(sum "$GB")
for g in "$GB/attachments/x/index.md" "$GL/attachments/index.md" "$GB/.hidden/x/index.md"; do
  rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$GB" "$g" "x" --model smoke >/dev/null 2>"$T/err.txt" || rc=$?
  [ "$rc" -eq 1 ] && [ "$S15" = "$(sum "$GB")" ] || { echo "label-card on $g: want exit 1, nothing written, got $rc:"; cat "$T/err.txt"; exit 1; }
done
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$GB" "$GREAL" "real" --model smoke >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 0 ] && grep -q '^labels: \[{text: "real"' "$GREAL/index.md" && [ "$S15" != "$(sum "$GB")" ] || { echo "label-card on a real card of the same board: rc $rc"; exit 1; }
ok "label-card.sh refuses an index.md under attachments/ at the board or lane level and under a dot folder (exit 1, nothing written), while a real card on the same board is labelled"
setdef "$DP" Frontier '{labels: [extra]}'
F4=$("$FC" "$DP" Frontier "Both" --body "$T/fc.md" --model smoke --label "High:priority" --label "hand: written:text"); F4ID=$(basename "$F4")
[ "$(labels_of "$DP" "$F4ID")" = "labels: [{text: High, rank: 1, color: \"#E07A1F\", icon: {glyph: exclamationmark}, kind: {type: priority, text: Priority, icon: {glyph: flag}}}, {text: hand: written, $TXT}, {text: extra, $TXT}]" ] \
  && nothing_to_heal "$DP" || { echo "file-card --label:"; labels_of "$DP" "$F4ID"; exit 1; }
rc=0; "$FC" "$DP" Frontier "Clash" --body "$T/fc.md" --model smoke --label "High:priority" --label "Low:priority" >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 1 ] || { echo "file-card, two values of a single kind: want exit 1, got $rc"; exit 1; }
setdef "$DP" Frontier -
ok "file-card.sh --label: the labels, then the lane's default, on one compact line; heal finds nothing; two values of one single kind exit 1"

# a labels write re-stamps and folds the card's list (card ba9b6ce7): a board with the catalog `type` kind and the borrowed validator
ULB="$T/union-labels.lanework"; "$SK/lanework/scripts/found-board.sh" "$ULB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" \
  --var project=Acme --var verified=x --labels type --model smoke >/dev/null; mkguide "$ULB" 130; cp -R "$VAL" "$ULB/.schema"; ULI=$(lanedir "$ULB" Ideas)
# ul_card <id> <labels flow>: a card in Ideas with the labels and a block-form waiting
ul_card() { mkdir -p "$ULI/$1"; printf -- '---\nschema: 1\nkind: card\ntitle: "Repro"\norder: 1024\nlabels: %s\nwaiting:\n  for: anyone\n  since: 2026-10-01T00:00:00Z\n  comment: abcd0000-0000-4000-8000-0000000000ff\ncreated: {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' "$2" > "$ULI/$1/index.md"; }
ul_wait() { sed -n '/^waiting:$/,/^  comment:/p' "$1"; }
UL1=abcd0000-0000-4000-8000-0000000000c1; UL2=abcd0000-0000-4000-8000-0000000000c2; UL3=abcd0000-0000-4000-8000-0000000000c3
ULREPRO='[{text: bug, rank: 9, color: red, kind: {type: type, text: Type, color: red}}, {text: Bug, kind: {type: type}}]'
ul_card $UL1 "$ULREPRO"; ul_card $UL2 "$ULREPRO"; W1=$(ul_wait "$ULI/$UL1/index.md"); [ -n "$W1" ] || { echo "fixture: no block waiting"; exit 1; }
rc=0; "$LC" "$ULB" "$ULI/$UL1" newone --model smoke >/dev/null 2>"$T/ul-err" || rc=$?
[ "$rc" -eq 0 ] && [ "$(labels_of "$ULB" $UL1)" = "labels: [{text: Bug, rank: 1, color: red, icon: {glyph: ladybug}, kind: {type: type, text: Type, icon: {glyph: cube}}}, {text: newone, $TXT}]" ] \
  && [ "$(ul_wait "$ULI/$UL1/index.md")" = "$W1" ] && validate "$ULB" >/dev/null || { echo "label-card on the repro card (rc $rc):"; cat "$T/ul-err" "$ULI/$UL1/index.md"; exit 1; }
ok "label-card.sh re-stamps the card's list: the stale bug and Bug fold into one Bug at the definition's rank 1 with its ladybug icon and kind (own colour kept), then the new label; block waiting byte for byte; the board validates"
cp "$ULI/$UL1/index.md" "$T/ul1.md"; cp "$ULI/$UL2/index.md" "$T/ul2.md"
rc=0; "$LC" "$ULB" "$ULI/$UL1" NEWONE --model smoke >/dev/null 2>&1 || rc=$?; rc2=0; "$LC" "$ULB" "$ULI/$UL2" "BUG:type" --model smoke >/dev/null 2>&1 || rc2=$?
[ "$rc" -eq 0 ] && [ "$rc2" -eq 0 ] && cmp -s "$T/ul1.md" "$ULI/$UL1/index.md" && cmp -s "$T/ul2.md" "$ULI/$UL2/index.md" \
  || { echo "label-card, a label the card has: want exit 0 and the file byte-identical, stale entries included (rc $rc, $rc2)"; exit 1; }
ok "label-card.sh: a label already on the card is a no-op (exit 0, byte-identical), and a no-op re-stamps nothing, even on stale entries"
# position shift (review note 3 on card 487cca07): the kindless entry at index 0 goes to the tail, as written; its DEPRECATED line's
# pointer moves from labels/0 to labels/2 and deprecated_new still finds it old: exit 0, the note
ul_card $UL3 '[{text: "Old"}, {text: work, kind: {type: text}}]'
ulv() { python3 -I "$ULB/.schema/bin/lanework-validate.py" --schema "$ULB/.schema" "$ULI/$UL3/index.md" | grep '^DEPRECATED ' | grep -o 'instance #/labels/[0-9]*'; }
[ "$(ulv)" = "instance #/labels/0" ] || { echo "fixture: want the kindless entry's DEPRECATED line at labels/0, got '$(ulv)'"; exit 1; }
rc=0; "$LC" "$ULB" "$ULI/$UL3" newer --model smoke >/dev/null 2>"$T/ul-err" || rc=$?
[ "$rc" -eq 0 ] && grep -q 'heal-board.py' "$T/ul-err" && [ "$(labels_of "$ULB" $UL3)" = "labels: [{text: work, $TXT}, {text: newer, $TXT}, {text: Old}]" ] \
  && grep -qxF '  - {text: "Old"}' "$ULI/$UL3/index.md" && [ "$(ulv)" = "instance #/labels/2" ] && [ "$(ul_wait "$ULI/$UL3/index.md")" = "$W1" ] \
  || { echo "label-card, kindless entry: want exit 0, the note, the entry as written at the tail (rc $rc):"; cat "$T/ul-err" "$ULI/$UL3/index.md"; exit 1; }
ok "label-card.sh keeps an entry with no kind as written, at the tail: its DEPRECATED line moves from labels/0 to labels/2 and is still the card's own (exit 0, the note)"
# label-card relays out no key but labels and modified (card ba9b6ce7): a block `icon:` it did not touch stays as written
L3=$("$FC" "$DP" Frontier "Block icon" --body "$T/fc.md" --model smoke); perl -pi -e 's/^(order: .*)$/$1\nicon:\n  glyph: hammer.fill\n  color: fern/' "$L3/index.md"
[ "$(fmlines "$L3/index.md" icon)" = 3 ] || { echo "fixture: block icon"; exit 1; }
env -u CLAUDE_CODE_SESSION_ID "$LC" "$DP" "$L3" "tidy" --model smoke >/dev/null
[ "$(grep -A2 '^icon:$' "$L3/index.md")" = "$(printf 'icon:\n  glyph: hammer.fill\n  color: fern')" ] && [ "$(fmlines "$L3/index.md" labels)" = 1 ] || { echo "label-card relaid out a block icon it did not touch:"; sed -n 1,12p "$L3/index.md"; exit 1; }
ok "label-card.sh leaves a block icon it did not touch as written; labels on one compact line"

# the validator step, on a board that ships one (VB: a copy of WB with the borrowed .schema re-copied in place; the label-card cases above ran on DP, the plan board, which has no .schema, so they skipped validation)
VB="$T/Validated.lanework"; cp -R "$WB" "$VB"; rm -rf "$VB/.schema"; cp -R "$VAL" "$VB/.schema"; [ -f "$VB/.schema/bin/lanework-validate.py" ] || { echo "fixture: VB has no validator"; exit 1; }
V1=$("$FC" "$VB" Approved "Valid" --body "$T/fc.md" --model smoke 2>/dev/null)
env -u CLAUDE_CODE_SESSION_ID "$LC" "$VB" "$V1" "checked" --model smoke >/dev/null 2>"$T/err.txt" && grep -q '^labels: \[{text: "checked"' "$V1/index.md" && ! grep -q 'not validated' "$T/err.txt" && validate "$VB" >/dev/null \
  || { echo "label-card on a board with a validator:"; cat "$T/err.txt" "$V1/index.md"; exit 1; }
V2=$("$FC" "$VB" Approved "Invalid" --body "$T/fc.md" --model smoke 2>/dev/null); perl -pi -e 's/^title: .*$/title: [a, b]/' "$V2/index.md"
if python3 "$VAL/bin/lanework-validate.py" --schema "$VAL" "$V2/index.md" >/dev/null 2>&1; then echo "fixture: the validator accepts a list for title"; exit 1; fi
S13=$(sum "$VB"); rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$VB" "$V2" "x" --model smoke >/dev/null 2>"$T/err.txt" || rc=$?
[ "$rc" -eq 1 ] && grep -q "fails the board's validator" "$T/err.txt" && [ "$S13" = "$(sum "$VB")" ] || { echo "label-card, validator: want exit 1, nothing written, got $rc:"; cat "$T/err.txt"; exit 1; }
perl -pi -e 's/^title: .*$/title: "Invalid"/' "$V2/index.md"
ok "label-card.sh validates the staged card with the board's validator: a valid result lands (no 'not validated' note), an invalid one exits 1 and writes nothing"

# a card changed between the read and the rename is not overwritten (LABEL_CARD_TEST_HOLD holds the script just before the compare)
V3=$("$FC" "$VB" Approved "Raced" --body "$T/fc.md" --model smoke 2>/dev/null); HD="$T/hold"; rm -rf "$HD"; mkdir "$HD"
env -u CLAUDE_CODE_SESSION_ID LABEL_CARD_TEST_HOLD="$HD" "$LC" "$VB" "$V3" "late" --model smoke >/dev/null 2>"$T/err.txt" & LCPID=$!
n=0; while [ ! -e "$HD/held" ] && [ $n -lt 400 ]; do sleep 0.05; n=$((n+1)); done; [ -e "$HD/held" ] || { kill "$LCPID"; echo "label-card never reached the hold"; exit 1; }
printf 'A late edit by someone else.\n' >> "$V3/index.md"; S14=$(sum "$VB"); : > "$HD/release"
rc=0; wait "$LCPID" || rc=$?
[ "$rc" -eq 1 ] && grep -q "changed while it was staged" "$T/err.txt" && [ "$S14" = "$(sum "$VB")" ] && grep -q "A late edit" "$V3/index.md" && ! grep -q '^labels:' "$V3/index.md" \
  || { echo "label-card, a card changed meanwhile: rc $rc:"; cat "$T/err.txt"; exit 1; }
ok "label-card.sh: a card changed between the read and the rename is not overwritten: exit 1, the other writer's edit kept, no label added"

# move-card: owner-filed cards (no by on any stamp) seeded by hand, two sharing a prefix, one waiting
IDEAS=$(lanedir "$WB" Ideas); OW1=abcd0000-0000-4000-8000-000000000001; OW2=abcd0000-0000-4000-8000-000000000002; AQ=abcd0000-0000-4000-8000-0000000000aa
for c in $OW1 $OW2; do mkdir -p "$IDEAS/$c"; printf -- '---\nschema: 1\nkind: card\ntitle: "Owner %s"\norder: %s\ncreated: {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nFiled in the app.\n' "${c: -1}" "${c: -1}024" > "$IDEAS/$c/index.md"; done
perl -pi -e "s/^modified:/waiting: {for: anyone, since: 2026-10-01T00:00:00Z, comment: $AQ}\nmodified:/" "$IDEAS/$OW2/index.md"
ISS=$(basename "$("$FC" "$WB" Issues "Broken" --body "$T/fc.md" --model smoke)")
ACT=$(lanedir "$WB" Active); validate "$WB" >/dev/null
S10=$(others "$WB" "$(rel "$AP/$C1F")" "$(rel "$ACT/$C1F")"); cp "$AP/$C1F/index.md" "$T/mv1.md"; t0=$(date -u +%FT%TZ)
M1=$("$MC" "$WB" "${C1F:0:8}" Active --model smoke --name fixer --session smoke) || { echo "move-card from Approved failed"; exit 1; }
t1=$(date -u +%FT%TZ); MF="$ACT/$C1F/index.md"
[ "$M1" = "$ACT/$C1F" ] && [ ! -e "$AP/$C1F" ] && [ "$(fmline "$MF" order)" = "order: 1024" ] && grep -qxF "modified: {at: $(atof "$MF" modified), by: $BYF}" "$MF" \
  && [[ ! "$(atof "$MF" modified)" < "$t0" && ! "$(atof "$MF" modified)" > "$t1" ]] && moved "$C1F" "$ACT" "$T/mv1.md" || { echo "move-card from Approved wrote:"; cat "$MF"; exit 1; }
[ "$S10" = "$(others "$WB" "$(rel "$AP/$C1F")" "$(rel "$ACT/$C1F")")" ] && validate "$WB" >/dev/null && "$LST" "$WB" || { echo "move-card touched another file, or the board fails"; exit 1; }
"$MC" "$WB" "$ISS" Active --model smoke >/dev/null; [ "$(fmline "$ACT/$ISS/index.md" order)" = "order: 2048" ] && [ ! -e "$(lanedir "$WB" Issues)/$ISS" ] || { echo "move-card from Issues: not at max + 1024"; exit 1; }
"$MC" "$WB" "$C2F" Active --top --model smoke >/dev/null; [ "$(fmline "$ACT/$C2F/index.md" order)" = "order: 512" ] || { echo "move-card --top: want 512 (half of 1024)"; fmline "$ACT/$C2F/index.md" order; exit 1; }
ok "move-card.sh from Approved (by prefix) and from Issues: order max + 1024 (1024 into an empty lane), --top half the lowest, modified rewritten whole with the caller's by and the clock; nothing else changed; validates, lint-stamps clean"
S11=$(sum "$WB")
for p in ffffffff abcd0000 ABCD0000 '' 'abcd*'; do rc=0; "$MC" "$WB" "$p" Shaping --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "move-card '$p': want exit 2, got $rc"; exit 1; }; done
rc=0; "$MC" "$WB" "$OW1" "No such lane" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "move-card, missing lane: want exit 1, got $rc"; exit 1; }
rc=0; "$MC" "$WB" "$ISS" Active --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "move-card into its own lane: want exit 1, got $rc"; exit 1; }
rc=0; "$MC" "$WB" "$OW1" Shaping --top --bottom --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "move-card --top --bottom: want exit 2, got $rc"; exit 1; }
for oa in "--top --order 5" "--order 5 --bottom" "--order x" "--order 1.5.2" "--order"; do
  rc=0; "$MC" "$WB" "$OW1" Shaping $oa --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "move-card $oa: want exit 2, got $rc"; exit 1; }
done
refused move-card "$MC" "$WB" "$OW1" Shaping
[ "$S11" = "$(sum "$WB")" ] || { echo "a refused move-card wrote something"; exit 1; }
ok "move-card.sh: no match, two prefix matches, an uppercase, empty or glob prefix exit 2; a missing lane or its own lane exit 1; --top with --bottom, --order with either or with no number, and no model exit 2; nothing written"
SH=$(lanedir "$WB" Shaping); PR=$(lanedir "$WB" Proposed); cp "$IDEAS/$OW2/index.md" "$T/mv2.md"
"$MC" "$WB" "$OW1" Shaping --model smoke --name fixer --session smoke >/dev/null
grep -qxF "modified: {at: $(atof "$SH/$OW1/index.md" modified), by: $BYF}" "$SH/$OW1/index.md" && grep -qxF 'created: {at: 2026-10-01T00:00:00Z}' "$SH/$OW1/index.md" || { echo "owner-filed card not stamped by the caller:"; cat "$SH/$OW1/index.md"; exit 1; }
"$MC" "$WB" "$OW2" Shaping --model smoke >/dev/null; grep -qxF "waiting: {for: anyone, since: 2026-10-01T00:00:00Z, comment: $AQ}" "$SH/$OW2/index.md" && moved "$OW2" "$SH" "$T/mv2.md" || { echo "move-card dropped waiting by default"; exit 1; }
printf 'Shaped: scope settled.\n\n**Evidence**: none needed.\n' > "$T/mvc.md"
SCW=$(sum "$WB"); rc=0; "$MC" "$WB" "$OW2" Proposed --clear-waiting --comment "$T/mvc.md" --model smoke --name fixer --session smoke >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] && [ "$SCW" = "$(sum "$WB")" ] || { echo "--clear-waiting: want exit 2 and nothing written, got $rc"; exit 1; }
"$MC" "$WB" "$OW2" Proposed --comment "$T/mvc.md" --model smoke --name fixer --session smoke >/dev/null
grep -qxF "waiting: {for: anyone, since: 2026-10-01T00:00:00Z, comment: $AQ}" "$PR/$OW2/index.md" && moved "$OW2" "$PR" "$T/mv2.md" || { echo "a plain move changed waiting, or another line"; cat "$PR/$OW2/index.md"; exit 1; }
MCF=$(ls "$PR/$OW2"/comments/*/index.md); [ "$(echo "$MCF" | wc -l | tr -d ' ')" -eq 1 ] && grep -q "^created:  {at: [^,]*, by: $BYF}\$" "$MCF" && grep -q 'Shaped: scope settled' "$MCF" || { echo "--comment did not carry the caller's by"; cat "$MCF"; exit 1; }
validate "$WB" >/dev/null && "$LST" "$WB" || exit 1
ok "move-card.sh: an owner-filed card (no by) comes out stamped by the caller, created untouched; waiting kept byte for byte, --clear-waiting refused (exit 2, nothing written); --comment posts with the same by; validates, lint-stamps clean"
# move-card: --comment only passes the path on, so a pipe lands whole through post-comment.sh
printf 'one\ntwo\n' > "$T/pipe-small.md"
{ printf 'one\ntwo\n'; awk 'BEGIN { for (i = 1; i <= 1000; i++) printf "row %04d %090d\n", i, i }'; } > "$T/pipe-big.md"
[ "$(wc -c < "$T/pipe-big.md")" -gt 65536 ] || { echo "the big body is not over 64 KB"; exit 1; }
PM="$T/PipeMove.lanework"; cp -R "$WB" "$PM"
for n in small big; do
  src="$T/pipe-$n.md"; mc=$("$FC" "$PM" Approved "Pipe move $n" --body "$T/pipe-small.md" --model smoke); mc=${mc##*/}
  "$MC" "$PM" "$mc" Shaping --comment <(cat "$src") --model smoke >/dev/null 2>"$T/pipe-err" || { echo "move-card --comment from a pipe ($n) failed"; cat "$T/pipe-err"; exit 1; }
  got=$(ls "$PM"/*/"$mc"/comments/*/index.md)
  sed '1,/^---$/d' "$got" | cmp -s - "$src" || { echo "move-card --comment from a pipe ($n): comment $(sed '1,/^---$/d' "$got" | wc -c | tr -d ' ') bytes, source $(wc -c < "$src" | tr -d ' ')"; exit 1; }
done
ok "move-card.sh: --comment from a pipe, under and over 64 KB, posts the comment byte for byte"
WG="$T/helpers-git"; mkdir -p "$WG"; cp -R "$WB" "$WG/Helpers.lanework"; gw() { GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git -C "$WG" "$@"; }
gw init -q -b main && gw config user.name smoke && gw config user.email smoke@example.com && gw add -A && gw commit -q -m seed; h0=$(gw rev-parse HEAD)
"$MC" "$WG/Helpers.lanework" "$OW1" Proposed --model smoke >/dev/null
[ "$(gw rev-parse HEAD)" = "$h0" ] && gw diff --cached --quiet && [ -n "$(gw status --porcelain)" ] || { echo "move-card staged or committed in git"; gw status --short; exit 1; }
ok "move-card.sh in a git repo: the move is on disk only, nothing staged, nothing committed"

# post-ask: a record then the ask straight after; the ask waits for the next second, sets waiting to itself and restamps the card
printf 'Ship the thing today?\n\nWhy now: it is ready.\nIf no answer: blocked.\nContext: the comment above.\n' > "$T/ask1.md"
cp "$T/ask1.md" "$T/ask2.md"; printf '@kim Ship the thing today?\n' > "$T/ask1old.md"
# the record goes --ahead 1: an ask posted without the wait would land a second before it, every time
cp "$MF" "$T/pa1.md"; R1=$("$SK/work/scripts/post-comment.sh" "$WB" "$C1F" --body "$T/pc.md" --model smoke --ahead 1)
A1=$("$PA" "$WB" "$C1F" --body "$T/ask1.md" --for anyone --model smoke --name fixer --session smoke --in-reply-to "$R1") || { echo "post-ask failed"; exit 1; }
AF="$ACT/$C1F/comments/$A1/index.md"; RA=$(atof "$ACT/$C1F/comments/$R1/index.md" created); AA=$(atof "$AF" created)
[[ "$AA" > "$RA" ]] || { echo "the ask ($AA) is not after the record ($RA)"; exit 1; }
grep -qxF "waiting: {for: anyone, since: $AA, comment: $A1}" "$MF" && grep -qxF "modified: {at: $(atof "$MF" modified), by: $BYF}" "$MF" && [[ ! "$(atof "$MF" modified)" < "$AA" ]] \
  && grep -qxF "in-reply-to: $R1" "$AF" && moved "$C1F" "$ACT" "$T/pa1.md" || { echo "post-ask: waiting or modified wrong:"; cat "$MF"; exit 1; }
"$SK/work/scripts/lint-ask.sh" "$AF" "$WB" && validate "$WB" >/dev/null && "$LST" "$WB" || { echo "post-ask: the landed ask fails lint, or the board fails"; exit 1; }
A2=$("$PA" "$WB" "$ISS" --body "$T/ask2.md" --for kim --model smoke) && grep -qxF "waiting: {for: kim, since: $(atof "$ACT/$ISS/comments/$A2/index.md" created), comment: $A2}" "$ACT/$ISS/index.md" \
  && "$SK/work/scripts/lint-ask.sh" "$ACT/$ISS/comments/$A2/index.md" "$WB" || { echo "post-ask --for kim:"; cat "$ACT/$ISS/index.md"; exit 1; }
ok "post-ask.sh: the ask lands after a record stamped a second ahead, waiting.comment is its uuid and since its created.at, modified restamped by the caller; --for anyone and --for kim both lint clean"
S12=$(sum "$WB")
printf 'Maybe ship it; worth a try? and also this?\n' > "$T/ask3.md"
rc=0; "$PA" "$WB" "$C2F" --body "$T/ask3.md" --for kim --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "post-ask, a failing ask for a person: want exit 1, got $rc"; exit 1; }
cp "$T/ask3.md" "$T/ask4.md"; rc=0; "$PA" "$WB" "$C2F" --body "$T/ask4.md" --for anyone --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "post-ask, a failing ask: want exit 1, got $rc"; exit 1; }
rc=0; "$PA" "$WB" "$C2F" --body "$T/ask1old.md" --for kim --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "post-ask, a body opening with a handle: want exit 1, got $rc"; exit 1; }
rc=0; "$PA" "$WB" "$C2F" --body "$T/ask1.md" --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "post-ask, no --for: want exit 2, got $rc"; exit 1; }
rc=0; "$PA" "$WB" "${C2F:0:8}" --body "$T/ask1.md" --for anyone --model smoke >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] || { echo "post-ask, a prefix: want exit 1, got $rc"; exit 1; }
refused post-ask "$PA" "$WB" "$C2F" --body "$T/ask1.md" --for anyone
[ "$S12" = "$(sum "$WB")" ] && ! grep -q '^waiting:' "$ACT/$C2F/index.md" || { echo "a refused post-ask wrote something"; exit 1; }
ok "post-ask.sh: a body failing lint-ask (for a person, and for anyone), a body opening with a handle, a prefix uuid exit 1; no --for and no model exit 2; nothing written, waiting unset"

# post-ask writes the ask key
WG="$T/HelpersKey.lanework"; cp -R "$WB" "$WG"; mkguide "$WG" 130; GCF=$(ls "$WG"/*/"$C2F"/index.md)
printf 'Ship the thing today?\n\nWhy now: it is ready.\nIf no answer: blocked.\nContext: the comment above.\n' > "$T/kq.md"
SG=$(sum "$WG")
pa_refuses() { local want="$1" rc=0 o; shift; o=$("$PA" "$WG" "$C2F" --body "$T/kq.md" --model smoke "$@" 2>/dev/null) || rc=$?
  [ "$rc" = 1 ] && [ "$(grep -o '^ask-[a-z-]*' <<<"$o" | sort -u | paste -sd, -)" = "$want" ] || { echo "post-ask $*: want exit 1 and $want, got $rc: $o"; exit 1; }; }
pa_refuses ask-options-one --for anyone --option "A: Ship it"
pa_refuses ask-label-invalid --for anyone --option "1st: Ship it" --option "B: Hold"
pa_refuses ask-label-invalid --for anyone --option " A: Ship it" --option "B: Hold"
pa_refuses ask-label-invalid --for anyone --option "Abcdefghijklmnopqrstuvwxy: Ship it" --option "B: Hold"
pa_refuses ask-label-invalid --for anyone --option "Éa: Ship it" --option "B: Hold"
pa_refuses ask-label-invalid --for anyone --option ": Ship it" --option "B: Hold"
pa_refuses ask-label-duplicate --for anyone --option "Keep: Ship it" --option "KEEP: Hold"
pa_refuses ask-label-duplicate --for anyone --option "Recap: Ship it" --option "B: Hold"
pa_refuses ask-text-missing --for anyone --option "A" --option "B: Hold"
pa_refuses ask-text-invalid --for anyone --option "A:" --option "B: Hold"
pa_refuses ask-text-invalid --for anyone --option "A:    " --option "B: Hold"
pa_refuses ask-text-invalid --for anyone --option $'A: One\nTwo' --option "B: Hold"
for fl in "--for anyone --for kim" "--for @kim" "--for a,b"; do rc=0; "$PA" "$WG" "$C2F" --body "$T/kq.md" --model smoke $fl --option "A: x" --option "B: y" >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "post-ask $fl: want exit 2, got $rc"; exit 1; }; done
[ "$SG" = "$(sum "$WG")" ] && ! grep -q '^waiting:' "$GCF" || { echo "a refused post-ask wrote something"; exit 1; }
ok "post-ask.sh at the gate refuses, before writing anything, every reject case it can be fed, with the spec's reason code: one option, a label with a digit first, padding, 25 characters, a non-ASCII first letter, empty, a duplicate ignoring case (Recap included), no text, an empty, blank or two-line text; and anyone beside a handle, an @ or a comma in --for (exit 2)"
HA=$("$PA" "$WG" "$C2F" --body "$T/kq.md" --for anyone --model smoke --name fixer --session smoke \
  --option 'A: Colon: here, hash # here, "quotes", back\slash' --option 'Yes: @kim leads, café' 2>"$T/pa.err") || { echo "post-ask with awkward option text refused"; cat "$T/pa.err"; exit 1; }
HAF="$(dirname "$GCF")/comments/$HA/index.md"
grep -qxF "waiting: {for: anyone, since: $(atof "$HAF" created), comment: $HA}" "$GCF" \
  && grep -qxF '    - {label: A, text: "Colon: here, hash # here, \"quotes\", back\\slash"}' "$HAF" && grep -qxF '    - {label: "Yes", text: "@kim leads, café"}' "$HAF" \
  && grep -qxF '    - {label: Recap, text: "Explain this in plain terms first"}' "$HAF" && grep -qxF 'Ship the thing today?' "$HAF" \
  && o=$("$SK/work/scripts/lint-ask.sh" "$HAF" "$WG") && [ -z "$o" ] && python3 -I -B "$SK/work/scripts/ask-key.py" check "$HAF" && validate "$WG" >/dev/null \
  || { echo "post-ask at the gate: the key, waiting or the board is wrong"; cat "$HAF"; cat "$GCF"; exit 1; }
APPV="$(dirname "$(git -C "$ROOT" rev-parse --path-format=absolute --git-common-dir)")/../lanework-app/Schema/1"   # the app's own validator, when its checkout sits beside this repo
if [ -f "$APPV/bin/lanework-validate.py" ] && sed -n 2p "$APPV/bin/lanework-validate.py" | grep -q 'v[6-9]'; then
  o=$(python3 "$APPV/bin/lanework-validate.py" --schema "$APPV" "$HAF") || { echo "the app validator fails the written key: $o"; exit 1; }
  ok "post-ask.sh at the gate: option text with a colon, a hash, quotes, a backslash and a leading @, and a quoted Yes label, written as the key: the app's validator (v6+) passes the comment"
fi
HM=$("$PA" "$WG" "$C1F" --body "$T/kq.md" --for kim --for bob --model smoke) && grep -q "^waiting: {for: \[kim, bob\], .*comment: $HM}" "$(ls "$WG"/*/"$C1F"/index.md)" \
  && grep -qxF '  for: [kim, bob]' "$(dirname "$(ls "$WG"/*/"$C1F"/index.md)")/comments/$HM/index.md" || { echo "post-ask --for kim --for bob"; exit 1; }
ok "post-ask.sh at the gate writes the ask key (awkward text double-quoted, a Yes label quoted, Recap last), a prose body, and waiting for anyone; several --for give a list in both; the comment lints clean and the board validates"
# a card that starts with a UTF-8 byte-order mark (lanework/scripts/lib.sh bom_free): move-card.sh and label-card.sh refuse it by name in
# both locales, nothing written; the same card without the mark moves and takes the label
BW="$T/bom-writes.lanework"; bom_pipeline "$BW"; BID=$(basename "$BC"); bomify "$BC/index.md"
for L in $BOM_LOCALES; do
  s0=$(sum "$BW")
  rc=0; LC_ALL=$L "$SK/work/scripts/move-card.sh" "$BW" "$BID" Shaping --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "move-card.sh on a marked card ($L)" "$rc" "$T/bom-err" "$BID" "$BW" "$s0"
  rc=0; LC_ALL=$L "$SK/work/scripts/label-card.sh" "$BW" "$BC" Extra --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "label-card.sh on a marked card ($L)" "$rc" "$T/bom-err" "$BID" "$BW" "$s0"
  BWP="$(mktemp -d "$T/bom-writes-plain.XXXXXX")/B.lanework"; cp -R "$BW" "$BWP"; PF=$(ls "$BWP"/*/"$BID"/index.md)
  tail -c +4 "$PF" > "$PF.new" && mv "$PF.new" "$PF"
  LC_ALL=$L "$SK/work/scripts/label-card.sh" "$BWP" "$(dirname "$PF")" Extra --model smoke >/dev/null 2>&1 \
    && LC_ALL=$L "$SK/work/scripts/move-card.sh" "$BWP" "$BID" Shaping --model smoke >/dev/null 2>&1 \
    || { echo "label-card.sh then move-card.sh on the unmarked card ($L): want both to land"; exit 1; }
done
ok "move-card.sh and label-card.sh refuse a card that starts with a byte-order mark, naming the mark, nothing written (C and UTF-8; no traceback); unmarked, both land"
# the refusal's remedy works: a writer refuses a marked card and names the heal, heal-board.py --apply removes the mark, the same call then lands
for L in $BOM_LOCALES; do
  BHW="$(mktemp -d "$T/bom-heal-write.XXXXXX")/B.lanework"; bom_pipeline "$BHW"; BHI=$(basename "$BC"); bomify "$BC/index.md"
  s0=$(sum "$BHW"); rc=0; LC_ALL=$L "$SK/work/scripts/move-card.sh" "$BHW" "$BHI" Shaping --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "move-card.sh before the heal ($L)" "$rc" "$T/bom-err" "$BHI" "$BHW" "$s0"
  LC_ALL=$L python3 -B "$HEAL" "$BHW" --apply --name smoke --model smoke >/dev/null || { echo "heal-board.py --apply on a marked card ($L) failed"; exit 1; }
  has_bom "$(ls "$BHW"/*/"$BHI"/index.md)" && { echo "heal-board.py --apply left the mark on the card ($L)"; exit 1; }
  LC_ALL=$L "$SK/work/scripts/move-card.sh" "$BHW" "$BHI" Shaping --model smoke >/dev/null 2>"$T/bom-err" || { echo "move-card.sh after the heal ($L): want it to land"; cat "$T/bom-err"; exit 1; }
done
ok "a marked card is refused with the heal as the remedy, heal-board.py --apply removes the mark, and the same move-card.sh call then lands (C and UTF-8)"
# retired keys the card already carried (card 487cca07): move-card.sh and label-card.sh fail only on a DEPRECATED line their own write
# introduced; one on a key they did not write is a note on stderr, the key left byte for byte. A card invalid as read is refused.
RKB="$T/retired-keys.lanework"; bom_pipeline "$RKB"; cp -R "$VAL" "$RKB/.schema"
RKI=$(lanedir "$RKB" Ideas); RKA=$(lanedir "$RKB" Active)
# rk_card <id> [extra frontmatter line]: a card in Ideas carrying author, iconColor, a bare icon and a label entry with no kind
rk_card() { mkdir -p "$RKI/$1"; printf -- '---\nschema: 1\nkind: card\ntitle: "Old keys"\norder: 1024\nauthor: someone\niconColor: red\nicon: hammer.fill\nlabels: [{text: "Old"}]\n%screated: {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' "${2:+$2
}" > "$RKI/$1/index.md"; }
rk_kept() { local l; for l in 'author: someone' 'iconColor: red' 'icon: hammer.fill'; do grep -qxF "$l" "$1" || { echo "retired key line '$l' missing or changed in $1:"; cat "$1"; exit 1; }; done; grep -qF '{text: "Old"}' "$1" || { echo "the kindless label entry changed in $1"; cat "$1"; exit 1; }; }
RK1=abcd0000-0000-4000-8000-0000000000b1; RK2=abcd0000-0000-4000-8000-0000000000b2
rk_card $RK1; rk_card $RK2
rkv=$(python3 -I "$RKB/.schema/bin/lanework-validate.py" "$RKI/$RK1/index.md") || { echo "the seeded retired-key card fails the validator as written:"; echo "$rkv"; exit 1; }
[ "$(grep -c '^DEPRECATED ' <<<"$rkv")" -eq 4 ] || { echo "want four DEPRECATED lines on the seeded card (author, iconColor, icon, label entry):"; echo "$rkv"; exit 1; }
rc=0; "$SK/work/scripts/label-card.sh" "$RKB" "$RKI/$RK1" newlabel --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
[ "$rc" -eq 0 ] && grep -q 'note' "$T/rk-err" && grep -q 'heal-board.py' "$T/rk-err" && grep -qF 'newlabel' "$RKI/$RK1/index.md" && rk_kept "$RKI/$RK1/index.md" \
  || { echo "label-card.sh on a card with retired keys: want exit 0, a note naming heal-board.py, the label landed and every retired key as written (rc $rc):"; cat "$T/rk-err"; cat "$RKI/$RK1/index.md"; exit 1; }
rc=0; "$SK/work/scripts/move-card.sh" "$RKB" "$RK2" Active --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
[ "$rc" -eq 0 ] && grep -q 'note' "$T/rk-err" && grep -q 'heal-board.py' "$T/rk-err" && [ ! -e "$RKI/$RK2" ] && [ -f "$RKA/$RK2/index.md" ] && rk_kept "$RKA/$RK2/index.md" \
  || { echo "move-card.sh on a card with retired keys: want exit 0, a note naming heal-board.py, the card in Active and every retired key as written (rc $rc):"; cat "$T/rk-err"; ls "$RKI" "$RKA"; exit 1; }
rc=0; "$SK/work/scripts/move-card.sh" "$RKB" "$RK1" Active --model smoke >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 0 ] && [ -f "$RKA/$RK1/index.md" ] && rk_kept "$RKA/$RK1/index.md" && grep -qF 'newlabel' "$RKA/$RK1/index.md" || { echo "the labelled retired-key card did not move (rc $rc)"; exit 1; }
ok "move-card.sh and label-card.sh on a card carrying author, iconColor, a bare icon and a kindless label entry: exit 0, one note naming heal-board.py, the move and the label landed, every retired key byte for byte"
# a card that fails the validator as read: move-card.sh refuses before moving, label-card.sh before writing; nothing changes
RK3=abcd0000-0000-4000-8000-0000000000b3; rk_card $RK3 'background: blue'
rc=0; python3 -I "$RKB/.schema/bin/lanework-validate.py" "$RKI/$RK3/index.md" >/dev/null 2>&1 || rc=$?; [ "$rc" -ne 0 ] || { echo "the invalid seed card validates"; exit 1; }
s0=$(sum "$RKB"); cp "$RKI/$RK3/index.md" "$T/rk3.md"
rc1=0; "$SK/work/scripts/move-card.sh" "$RKB" "$RK3" Active --model smoke >/dev/null 2>"$T/rk-err1" || rc1=$?
rc2=0; "$SK/work/scripts/label-card.sh" "$RKB" "$RKI/$RK3" newlabel --model smoke >/dev/null 2>"$T/rk-err2" || rc2=$?
[ "$rc1" -eq 1 ] && [ "$rc2" -eq 1 ] && [ -f "$RKI/$RK3/index.md" ] && [ ! -e "$RKA/$RK3" ] && cmp -s "$T/rk3.md" "$RKI/$RK3/index.md" && [ "$s0" = "$(sum "$RKB")" ] \
  || { echo "a card invalid as read: want exit 1 from both, nothing moved or written (move $rc1, label $rc2):"; cat "$T/rk-err1" "$T/rk-err2"; exit 1; }
ok "move-card.sh exits 1 with the card left in its lane, and label-card.sh exits 1 with it unchanged, for a card that fails the validator as read; the board is byte-identical"
# a write that introduces a DEPRECATED line still fails: a stand-in validator that prints one extra line for the after-run only
RKS="$T/retired-keys-standin.lanework"; cp -R "$RKB" "$RKS"; mv "$RKS/.schema/bin/lanework-validate.py" "$RKS/.schema/bin/real-validate.py"
cat > "$RKS/.schema/bin/lanework-validate.py" <<'PY'
import os, subprocess, sys
r = subprocess.run([sys.executable, "-I", os.path.join(os.path.dirname(os.path.abspath(__file__)), "real-validate.py")] + sys.argv[1:], capture_output=True, text=True)
sys.stdout.write(r.stdout); sys.stderr.write(r.stderr)
f = sys.argv[-1]
d = os.environ.get("RK_STANDIN_DIR")
if os.path.isfile(f) and ("tripwire" in open(f).read() or (d and d in f)):
    print("DEPRECATED %s: deprecated at #/properties/extra (instance #/extra) - stand-in: a spelling the write introduced" % f)
sys.exit(r.returncode)
PY
RKSI=$(lanedir "$RKS" Ideas); RKSA=$(lanedir "$RKS" Active); RK4=abcd0000-0000-4000-8000-0000000000b4; RK5=abcd0000-0000-4000-8000-0000000000b5
mkdir -p "$RKSI/$RK4" "$RKSI/$RK5"; for c in $RK4 $RK5; do printf -- '---\nschema: 1\nkind: card\ntitle: "Plain"\norder: 1024\ncreated: {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' > "$RKSI/$c/index.md"; done
cp "$RKSI/$RK4/index.md" "$T/rk4.md"
rc=0; "$SK/work/scripts/label-card.sh" "$RKS" "$RKSI/$RK4" tripwire --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
[ "$rc" -eq 1 ] && grep -q 'stand-in: a spelling the write introduced' "$T/rk-err" && cmp -s "$T/rk4.md" "$RKSI/$RK4/index.md" || { echo "label-card.sh whose write introduces a DEPRECATED line: want exit 1, the line shown, nothing written (rc $rc):"; cat "$T/rk-err"; exit 1; }
rc=0; RK_STANDIN_DIR="$(basename "$RKSA")" "$SK/work/scripts/move-card.sh" "$RKS" "$RK5" Active --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
[ "$rc" -eq 1 ] && grep -q 'stand-in: a spelling the write introduced' "$T/rk-err" || { echo "move-card.sh whose write introduces a DEPRECATED line: want exit 1 and the line shown (rc $rc):"; cat "$T/rk-err"; exit 1; }
ok "a write that introduces a DEPRECATED line still exits 1 from label-card.sh (nothing written) and move-card.sh, the new line shown (stand-in validator, after-run only)"
# the retired-key note never changes the exit: with stderr closed (2>&-) both scripts still land the write and exit 0, stdout the new path
RK6=abcd0000-0000-4000-8000-0000000000b6; RK7=abcd0000-0000-4000-8000-0000000000b7; rk_card $RK6; rk_card $RK7
rc=0; rko=$("$SK/work/scripts/label-card.sh" "$RKB" "$RKI/$RK6" closed --model smoke 2>&-) || rc=$?
[ "$rc" -eq 0 ] && [ "$rko" = "$RKI/$RK6" ] && grep -qF 'closed' "$RKI/$RK6/index.md" || { echo "label-card.sh on a retired-key card with stderr closed: want exit 0, the path, the label landed (rc $rc, out '$rko')"; exit 1; }
rc=0; rko=$("$SK/work/scripts/move-card.sh" "$RKB" "$RK7" Active --model smoke 2>&-) || rc=$?
[ "$rc" -eq 0 ] && [ "$rko" = "$RKA/$RK7" ] && [ -f "$RKA/$RK7/index.md" ] && [ ! -e "$RKI/$RK7" ] || { echo "move-card.sh on a retired-key card with stderr closed: want exit 0, the new path, the card in Active (rc $rc, out '$rko')"; exit 1; }
ok "move-card.sh and label-card.sh on a retired-key card with stderr closed: exit 0, the new path on stdout, the move and the label landed (the note never changes the exit)"
# a note that cannot be written (lib.sh side_note): stderr a pipe whose reader has gone (fd 9: a FIFO, its read end closed), or closed:
# stdout the card path alone, exit 0, the write landed. Every failing run is listed before the section stops
rm -f "$T/sn-fifo"; mkfifo "$T/sn-fifo"; exec 8<>"$T/sn-fifo" 9>"$T/sn-fifo" 8>&-
SNF=""; SNS="$T/sn-skills"; rm -rf "$SNS"; cp -R "$SK" "$SNS"; rm "$SNS/lanework/scripts/lease.sh"
SNB="$T/sn-noval.lanework"; bom_pipeline "$SNB"; [ ! -e "$SNB/.schema" ] || { echo "fixture: sn-noval has a .schema"; exit 1; }
sncard() { bfirst "$SK/work/scripts/file-card.sh" "$1" Ideas "$2" --body "$T/bom-body.md" --model smoke 2>/dev/null; }
# sn_run <dead|closed|open> <move|label> <skills> <board> <card uuid>: the script (move: into Shaping; label: adds "noted") with that stderr
# and a session id only on the copy without lease.sh; SNRC its exit, SNO its stdout, SNL 1 when the write landed
sn_run() { local m=$1 w=$2 k=$3 b=$4 c=$5 d cmd sess=()
  d=$(dirname "$(ls "$b"/*/"$c"/index.md)"); [ "$k" = "$SK" ] || sess=(CLAUDE_CODE_SESSION_ID=S-sn)
  if [ "$w" = move ]; then cmd=("$k/work/scripts/move-card.sh" "$b" "$c" Shaping); else cmd=("$k/work/scripts/label-card.sh" "$b" "$d" noted); fi
  SNRC=0
  case $m in
    dead)   SNO=$(env ${sess[@]+"${sess[@]}"} "${cmd[@]}" --model smoke 2>&9) || SNRC=$? ;;
    closed) SNO=$(env ${sess[@]+"${sess[@]}"} "${cmd[@]}" --model smoke 2>&-) || SNRC=$? ;;
    open)   SNO=$(env ${sess[@]+"${sess[@]}"} "${cmd[@]}" --model smoke 2>"$T/sn-err") || SNRC=$? ;;
  esac
  SNL=0; SNP=$(dirname "$(ls "$b"/*/"$c"/index.md)")
  if [ "$w" = move ]; then [ "$SNP" != "$(lanedir "$b" Shaping)/$c" ] || SNL=1; else ! grep -q noted "$SNP/index.md" || SNL=1; fi; }
sn_want() { { [ "$SNRC" = 0 ] && [ "$SNO" = "$SNP" ] && [ "$SNL" = 1 ]; } || SNF="$SNF$1: exit $SNRC, landed $SNL, stdout: $SNO"$'\n'; }
n=0
for w in move label; do
  n=$((n+1)); c=abcd0000-0000-4000-8000-0000000000d$n; rk_card $c; sn_run dead $w "$SK" "$RKB" $c; sn_want "$w, retired-key note, dead pipe"
  for m in dead closed; do
    sn_run $m $w "$SK" "$SNB" "$(sncard "$SNB" "noval $w $m")"; sn_want "$w, no-validator note, $m"
    sn_run $m $w "$SNS" "$RKB" "$(sncard "$RKB" "nolease $w $m")"; sn_want "$w, no-lease.sh note, $m"
  done
done
exec 9>&-
[ -z "$SNF" ] || { echo "a note that could not be written changed stdout, the exit or the write:"; printf '%s' "$SNF"; exit 1; }
ok "move-card.sh and label-card.sh with stderr a pipe with no reader (retired-key, no-validator and no-lease.sh notes) or closed (no-validator, no-lease.sh): stdout the path alone, exit 0, the write landed"
for w in move label; do
  sn_run open $w "$SK" "$SNB" "$(sncard "$SNB" "noval $w open")"; sn_want "$w, no-validator note, open"
  [ "$(cat "$T/sn-err")" = "$w-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated" ] || SNF="$SNF$w, no-validator note not on stderr: $(cat "$T/sn-err")"$'\n'
  sn_run open $w "$SNS" "$RKB" "$(sncard "$RKB" "nolease $w open")"; sn_want "$w, no-lease.sh note, open"
  [ "$(cat "$T/sn-err")" = "$w-card.sh: note: no lanework/scripts/lease.sh beside work; the lease is not checked" ] || SNF="$SNF$w, no-lease.sh note not on stderr: $(cat "$T/sn-err")"$'\n'
done
[ -z "$SNF" ] || { echo "the notes with stderr open:"; printf '%s' "$SNF"; exit 1; }
ok "move-card.sh and label-card.sh with stderr open: the no-validator and no-lease.sh notes on stderr, text unchanged"
# the other carry-on lines (post-comment, file-card, resolve-ticket, file-question, commit-board; lib.sh side_note), each reached with
# stderr closed (a plain 2>&-) and a reader-less pipe, SIGPIPE default and ignored (set through perl): the documented exit, stdout as
# with stderr open, the write landed; with stderr open the line byte for byte. Every failing run is listed before the section stops
SX="${TR:?}/sx"; mkdir -p "${SX:?}"; SXF=""; SXM='open closed dfl ign'; SXU='^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$'
rm -f "$SX/fifo"; mkfifo "$SX/fifo"; exec 8<>"$SX/fifo" 9>"$SX/fifo" 8>&-
# sx_run <open|closed|dfl|ign> <dir> <cmd>...: the command run from dir with that stderr; SXRC its exit, SXO its stdout, $SX/err when open
sx_run() { local m=$1 d=$2; shift 2; SXRC=0
  case $m in
    open)   SXO=$(cd "${d:?}" || exit 99; "$@" 2>"$SX/err") || SXRC=$? ;;
    closed) SXO=$(cd "${d:?}" || exit 99; "$@" 2>&-) || SXRC=$? ;;
    dfl)    SXO=$(cd "${d:?}" || exit 99; perl -e '$SIG{PIPE} = "DEFAULT"; exec @ARGV or exit 98' "$@" 2>&9) || SXRC=$? ;;
    ign)    SXO=$(cd "${d:?}" || exit 99; perl -e '$SIG{PIPE} = "IGNORE"; exec @ARGV or exit 98' "$@" 2>&9) || SXRC=$? ;;
  esac; }
sx_fail() { SXF="$SXF$1: exit $SXRC, stdout: $SXO"$'\n'; }
# sx_err <name> <text>: the open run's whole stderr is text; sx_line <name> <line>: it holds the line (saved-file suffix and the
# un-committed sha masked)
sx_err() { printf '%s\n' "$2" | cmp -s - "$SX/err" || SXF="$SXF$1, stderr open: want '$2', got: $(cat "$SX/err")"$'\n'; }
sx_mask() { sed -E -e 's/(lanework-commit-board\.saved)\.[0-9]+\.[A-Za-z0-9]+/\1.S/g' -e 's/un-committing [0-9a-f]{8}/un-committing X/' "$SX/err"; }
sx_line() { sx_mask | grep -qxF -- "$2" || SXF="$SXF$1, stderr open: no line '$2' in: $(cat "$SX/err")"$'\n'; }
# post-comment.sh (lint output, no lease.sh, --release with nothing held) and file-card.sh (no validator), on a board with no .schema
SXB="$SX/pc.lanework"; bom_pipeline "$SXB"; printf 'Which one?\n' > "$SX/q.md"; printf 'Looked at it.\n' > "$SX/rec.md"
python3 -I -B "$SK/work/scripts/ask-key.py" emit --for anyone --option "A: one" --option "B: two" > "$SX/ask.yml"
PC="$SK/work/scripts/post-comment.sh"
for w in lint nolease norelease; do for m in $SXM; do
  c=$(sncard "$SXB" "pc $w $m"); d=$(dirname "$(ls "$SXB"/*/"$c"/index.md)")
  case $w in
    lint)      cmd=("$PC" "$SXB" "$c" --body "$SX/q.md" --ask "$SX/ask.yml" --model smoke) ;;
    nolease)   cmd=(env CLAUDE_CODE_SESSION_ID=S-sn "$SNS/work/scripts/post-comment.sh" "$SXB" "$c" --body "$SX/rec.md" --model smoke) ;;
    norelease) cmd=("$PC" "$SXB" "$c" --body "$SX/rec.md" --model smoke --release) ;;
  esac
  sx_run $m "$SX" "${cmd[@]}"
  { [ "$SXRC" = 0 ] && [[ "$SXO" =~ $SXU ]] && [ -f "$d/comments/$SXO/index.md" ]; } || sx_fail "post-comment $w, $m (comments on the card: $(ls "$d/comments" 2>/dev/null | grep -c . || true))"
  [ $m = open ] || continue
  case $w in
    lint)      want=$("$SK/work/scripts/lint-ask.sh" --writing "$d/comments/$SXO/index.md" "$SXB"); [ -n "$want" ] || { echo "fixture: the ask draws no lint output"; exit 1; } ;;
    nolease)   want="post-comment.sh: note: no lanework/scripts/lease.sh beside work; the lease is not checked" ;;
    norelease) want="post-comment.sh: --release: this session holds no lease on ${c:0:8}; nothing released" ;;
  esac
  sx_err "post-comment $w" "$want"
done; done
for m in $SXM; do
  sx_run $m "$SX" "$SK/work/scripts/file-card.sh" "$SXB" Ideas "fc $m" --body "$SX/rec.md" --model smoke
  { [ "$SXRC" = 0 ] && [ -f "$SXO/index.md" ] && grep -qx "title: \"fc $m\"" "$SXO/index.md"; } || sx_fail "file-card no validator, $m"
  [ $m != open ] || sx_err "file-card" "file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated"
done
# resolve-ticket.sh (no lease.sh; a stand-in lease.sh whose check passes and release fails): a copy of one plan board per run, so the
# stdout is the open run's byte for byte; the ticket in Working, a second one Blocked on it
SXP="$SX/plan.lanework"; "$PS/found-plan-board.sh" "$SXP" --model smoke >/dev/null; mkguide "$SXP" 130; mkguide "$SXP" 130
printf 'Where?\n' > "$SX/t.md"; printf 'Here.\n' > "$SX/res.md"
t1=$(bfirst "$PS/file-ticket.sh" "$SXP" "First" --type grilling --body "$SX/t.md" --model smoke)
t2=$(bfirst "$PS/file-ticket.sh" "$SXP" "Second" --type task --body "$SX/t.md" --depends "lanework://$(sed -n 's/^id: //p' "$SXP/index.md")/$t1" --model smoke)
mv "$(dirname "$(ls "$SXP"/*/"$t1"/index.md)")" "$(lanedir "$SXP" Working)/"
SXL="$SX/skills-relfail"; cp -R "$SK" "$SXL"
printf '#!/bin/bash\n[ "$1" = check ]\n' > "$SXL/lanework/scripts/lease.sh"; chmod +x "$SXL/lanework/scripts/lease.sh"
for w in nolease relfail; do for m in $SXM; do
  b="$SX/plan-$w-$m.lanework"; cp -R "$SXP" "$b"
  if [ $w = nolease ]; then rcw=0; cmd=("$SNS/plan/scripts/resolve-ticket.sh")
  else rcw=1; cmd=(env CLAUDE_CODE_SESSION_ID=S-sn "$SXL/plan/scripts/resolve-ticket.sh"); fi
  sx_run $m "$SX" "${cmd[@]}" "$b" "$t1" --resolution "$SX/res.md" --model smoke
  [ $m != open ] || { SXW=$SXO; [ "$(grep -c . <<<"$SXO")" = 3 ] || { echo "fixture: resolve $w printed: $SXO"; exit 1; }
    if [ $w = nolease ]; then sx_err "resolve $w" "resolve-ticket.sh: note: no lanework/scripts/lease.sh beside plan; the lease is not checked"
    else sx_err "resolve $w" "resolve-ticket.sh: ${t1:0:8} resolved, but lease.sh release failed: release by hand"; fi; }
  { [ "$SXRC" = $rcw ] && [ "$SXO" = "$SXW" ] && [ -f "$(lanedir "$b" Resolved)/$t1/index.md" ] && [ -f "$(lanedir "$b" Frontier)/$t2/index.md" ]; } \
    || sx_fail "resolve-ticket $w, $m (blocked ticket moved: $([ -f "$(lanedir "$b" Frontier)/$t2/index.md" ] && echo yes || echo no))"
done; done
# file-question.sh (a stand-in lint-ask.sh that warns; no lint-ask.sh): stdout the open run's, uuids masked
SXD="$SX/disc.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$SXD" --model smoke >/dev/null; mkguide "$SXD" 130
printf 'Is it?\n\n## Options\n\n- A: yes\n- B: no\n\n## Recommended\n\nA. Simple.\n' > "$SX/fq.md"
SXW1="$SX/skills-lintwarn"; cp -R "$SK" "$SXW1"; printf '#!/bin/bash\necho "warning: stand-in"\n' > "$SXW1/work/scripts/lint-ask.sh"; chmod +x "$SXW1/work/scripts/lint-ask.sh"
SXW2="$SX/skills-nolint"; cp -R "$SK" "$SXW2"; rm "${SXW2:?}/work/scripts/lint-ask.sh"
sx_ids() { sed -E -e 's/[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}/U/g' -e 's/^short id [0-9a-f]{8}$/short id S/' <<<"$1"; }
for w in warns nolint; do for m in $SXM; do
  b="$SX/disc-$w-$m.lanework"; cp -R "$SXD" "$b"
  if [ $w = warns ]; then k=$SXW1; else k=$SXW2; fi
  sx_run $m "$SX" "$k/discovery/scripts/file-question.sh" "$b" "Asked $w" --round 1 --body "$SX/fq.md" --model smoke
  [ $m != open ] || { SXW=$(sx_ids "$SXO")
    if [ $w = warns ]; then sx_err "file-question $w" "file-question.sh: lint-ask warning:"$'\n'"warning: stand-in"
    else sx_err "file-question $w" "file-question.sh: warning: no lint-ask.sh at $( . "$k/lanework/scripts/lib.sh"; printf '%s' "$LIB_DIR")/../../work/scripts/lint-ask.sh"; fi; }
  { [ "$SXRC" = 0 ] && [ "$(sx_ids "$SXO")" = "$SXW" ] && [ "$(ls "$(lanedir "$b" Asked)" | grep -v -c '^index\.md$' || true)" = 1 ]; } || sx_fail "file-question $w, $m"
done; done
[ -z "$SXF" ] || { echo "a carry-on stderr line changed the exit, stdout or the write, or its text:"; printf '%s' "$SXF"; }
# commit-board.sh: one throwaway repo per run, each with its own bare origin (cloned, nothing pushed to set it up), git shut in: no
# global or system config, no discovery above the scratch dir, local-path remotes only. No lock and no save file may be left behind
SXC=$SXF; SXF=""; CB="$SK/work/scripts/commit-board.sh"
SXE=(GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_CEILING_DIRECTORIES="${TR:?}" GIT_ALLOW_PROTOCOL=file)
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
sxg() { env "${SXE[@]}" git "$@"; }
sx_repo() { local d=${1:?} r; r="$d/work"; mkdir -p "$r/B" "$d/tmp"
  sxg -C "$d" init -q -b main work; sxg -C "$r" config user.name smoke; sxg -C "$r" config user.email smoke@example.com
  echo a > "$r/B/card.md"; echo n > "$r/notes.txt"; sxg -C "$r" add -- B/card.md notes.txt; sxg -C "$r" commit -q -m seed
  sxg -C "$d" clone -q --bare work origin.git; sxg -C "$r" remote add origin "$d/origin.git"; sxg -C "$r" fetch -q origin; }
# sx_hook <dir> <hook>: that hook of the dir's origin, its body from stdin; w the work tree, d the dir
sx_hook() { local f="${1:?}/origin.git/hooks/$2"
  { printf '#!/bin/bash\nset -euo pipefail\nunset $(git rev-parse --local-env-vars)\nw=%q; d=%q\n' "$1/work" "$1"; cat; } > "$f"; chmod +x "$f"; }
sx_once() { sx_hook "$1" pre-receive <<<'if [ -e "${d:?}/once" ]; then exit 0; fi; : > "$d/once"; '"${2:-:}"'; exit 1'; }
for w in reset moved reclaim fetch gone garble skip ahead uncommit stash; do for m in $SXM; do
  d="$SX/cb-$w-$m"; r="$d/work"; sx_repo "$d"; echo "$w" > "$r/B/card.md"; args=(--push "B: $w" B/card.md); ref=origin
  case $w in
    reset)    sx_hook "$d" post-receive <<<'git -C "${w:?}" reset -q --soft HEAD^' ;;
    moved)    sx_hook "$d" post-receive <<<'git -C "${w:?}" commit -q --amend -m amended' ;;
    reclaim)  mkdir "$r/.git/lanework-commit-board.lock"; echo 999999 > "$r/.git/lanework-commit-board.lock/pid"; args=("B: $w" B/card.md); ref=work ;;
    fetch)    sxg -C "$r" remote set-url origin "$d/nowhere.git"; args=("B: $w" B/card.md); ref=work ;;
    gone)     sx_once "$d" 'rm -f "${w:?}"/.git/lanework-commit-board.saved.*' ;;
    garble)   sx_once "$d" 'for f in "${w:?}"/.git/lanework-commit-board.saved.*; do echo garbage > "$f"; done'
              echo i > "$r/B/new file.md"; sxg -C "$r" add -N -- "B/new file.md"; args=(--push "B: $w" B) ;;
    skip)     args=("B: $w" B/gone.md B/card.md); ref=work ;;
    ahead)    sxg -C "$r" commit -q -m "B: $w" -- B/card.md; sx_once "$d" ;;
    uncommit) sx_once "$d" ;;
    stash)    sx_hook "$d" post-receive <<<'echo s >> "${w:?}/notes.txt"; git -C "$w" stash push -q -- notes.txt' ;;
  esac
  [ "$(sxg -C "$r" rev-parse --show-toplevel)" = "$r" ] && [[ "$(sxg -C "$r" remote get-url origin)" = "$d"/* ]] || { echo "fixture: $r is not a throwaway repo with its own origin"; exit 1; }
  sx_run $m "$r" env "${SXE[@]}" TMPDIR="$d/tmp" "$CB" "${args[@]}"
  if [ $ref = origin ]; then at=(--git-dir="$d/origin.git"); else at=(-C "$r"); fi
  left=$(ls "$r/.git" | grep '^lanework-commit-board' | tr '\n' ' ' || true)
  { [ "$SXRC" = 0 ] && [ "$SXO" = "$(sxg "${at[@]}" log --oneline -1 main)" ] && [ -z "$left" ] \
    && [ "$(sxg "${at[@]}" log -1 --format=%s main)" = "B: $w" ]; } || sx_fail "commit-board $w, $m (left: ${left:-nothing}; origin: $(sxg --git-dir="$d/origin.git" log -1 --format=%s main); local: $(sxg -C "$r" log -1 --format=%s))"
  [ $m = open ] || continue
  new=$(sxg "${at[@]}" rev-parse main); p="commit-board.sh:"; saved="$r/.git/lanework-commit-board.saved.S"
  case $w in
    reset)    old=$(sxg "${at[@]}" rev-parse main^); sx_line "$w" "$p HEAD reset to ${old:0:8} during the run, after ${new:0:8} was pushed; the index restored to what was staged before the run" ;;
    moved)    h=$(sxg -C "$r" rev-parse HEAD); sx_line "$w" "$p HEAD moved to ${h:0:8} during the run, off ${new:0:8}; the index left as it is" ;;
    reclaim)  sx_line "$w" "$p reclaimed the lock of pid 999999, no longer running" ;;
    fetch)    sx_line "$w" "$p fetch from origin failed; committing locally" ;;
    gone)     sx_line "$w" "$p the saved entries ($saved) are gone"; sx_line "$w" "$p warning: could not restore the index for the named paths" ;;
    garble)   sx_line "$w" "$p warning: could not restore the index for the named paths"
              want=$(printf '%s\n' "$p the saved entries are kept in $saved; to put them back:" '  git reset -q -- B' "  git update-index -z --index-info < $saved" '  git add -N -- B/new\ file.md')
              [ "$(sx_mask | sed -n '/the saved entries are kept in/,$p'; echo end)" = "$want"$'\nend' ] || SXF="$SXF$w, stderr open: the saved-entries block: $(cat "$SX/err")"$'\n' ;;
    skip)     sx_line "$w" "$p note: B/gone.md is neither on disk nor in HEAD; skipped" ;;
    ahead)    sx_line "$w" "$p push of ${new:0:8} rejected (try 1 of 5); retrying" ;;
    uncommit) sx_line "$w" "$p push rejected (try 1 of 5); un-committing X (ref only, files stay) and retrying" ;;
    stash)    sx_line "$w" "$p WARNING: the stash count changed while committing; tell the coordinator" ;;
  esac
done; done
exec 9>&-
[ -z "$SXF" ] || { echo "commit-board.sh: a carry-on stderr line changed the exit, stdout, the commit or the cleanup, or its text:"; printf '%s' "$SXF"; }
[ -z "$SXC$SXF" ] || exit 1
ok "post-comment.sh, file-card.sh, resolve-ticket.sh and file-question.sh: each carry-on line with stderr closed or a reader-less pipe keeps the exit, stdout and the write; with stderr open the text is unchanged"
ok "commit-board.sh on throwaway repos: each carry-on line (the EXIT trap's too) with stderr closed or a reader-less pipe keeps the exit, stdout and the commit and leaves no lock or save file; with stderr open the text is unchanged"
# labels comments and the hidden match (lib.sh union_labels). LB: no .schema, so heal-board.py itself runs on it (nothing_to_heal)
LB="$T/label-comments.lanework"; "$SK/lanework/scripts/found-board.sh" "$LB" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" \
  --var project=Acme --var verified=x --labels type --model smoke >/dev/null; mkguide "$LB" 130; LBI=$(lanedir "$LB" Ideas)
# lb_card <lane dir> <card uuid> <labels lines>: a card holding the lines as written
lb_card() { mkdir -p "$1/$2"; printf -- '---\nschema: 1\nkind: card\ntitle: "Repro"\norder: 1024\n%s\ncreated: {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody # not a label comment.\n' "$3" > "$1/$2/index.md"; }
lbid() { echo "abcd0000-0000-4000-8000-0000000000$1"; }
LBF=""
# lb_kept <name> <card uuid> <key line> <comment>...: after an add of "newone": the key line as given, the comments the lines under it in
# order, each once in the file, quoted " #" text still the label's, the board valid, nothing to heal
lb_kept() { local what=$1 c=$2 key=$3 f="$LBI/$2/index.md" rc=0 x want="" got; shift 3
  "$LC" "$LB" "$LBI/$c" newone --model smoke >/dev/null 2>&1 || rc=$?
  for x in "$@"; do want="$want  $x"$'\n'; [ "$(grep -o -F -- "$x" "$f" | grep -c .)" = 1 ] || LBF="$LBF$what: '$x' not in the file once"$'\n'; done
  got=$(awk '/^labels:/ { on = 1; next } on && /^  #/ { print; next } { on = 0 }' "$f")
  { [ "$rc" = 0 ] && [ "$got" = "${want%$'\n'}" ] && grep -qxF -- "$key" "$f" && grep -qF newone "$f" && grep -qF 'issue #4' "$f" && nothing_to_heal "$LB"; } \
    || LBF="$LBF$what: exit $rc, key line or comment lines wrong:"$'\n'"$(cat "$f")"$'\n'; }
lb_card "$LBI" "$(lbid e1)" "labels:  # on the key
  # between one
  - {text: \"issue #4\", $TXT}  # trailing two
# column zero three
  - {text: it's, $TXT} # trailing four
  # last five"
lb_kept "block list" "$(lbid e1)" "labels:  # on the key" "# between one" "# trailing two" "# column zero three" "# trailing four" "# last five"
lb_card "$LBI" "$(lbid e2)" "labels: [{text: \"issue #4\", $TXT},  # first line
  # inside
  {text: b, $TXT}]  # closing"
lb_kept "flow list over lines" "$(lbid e2)" "labels:  # first line" "# inside" "# closing"
lb_card "$LBI" "$(lbid e3)" "labels: [{text: \"issue #4\", $TXT}]  # on the line"
rc=0; "$LC" "$LB" "$LBI/$(lbid e3)" newone --model smoke >/dev/null 2>&1 || rc=$?
{ [ "$rc" = 0 ] && grep -qxF 'labels:  # on the line' "$LBI/$(lbid e3)/index.md" && [ "$(grep -c '#' "$LBI/$(lbid e3)/index.md")" = 3 ] && nothing_to_heal "$LB"; } \
  || LBF="${LBF}flow list with a comment on the line: exit $rc:"$'\n'"$(cat "$LBI/$(lbid e3)/index.md")"$'\n'
# lb_refused <name> <card uuid> <labels lines> <entry as written> <label>...: on the board with a validator: exit 1, byte for byte, the
# message naming the entry and heal-board.py
lb_refused() { local what=$1 c=$2 held=$4 rc=0; lb_card "$ULI" "$c" "$3"; cp "$ULI/$c/index.md" "$T/lb-was.md"; shift 4
  "$LC" "$ULB" "$ULI/$c" "$@" --model smoke >/dev/null 2>"$T/lb-err" || rc=$?
  { [ "$rc" = 1 ] && cmp -s "$T/lb-was.md" "$ULI/$c/index.md" && [ "$(grep -c -F "\"$held\"" "$T/lb-err")" = 1 ] && grep -F "\"$held\"" "$T/lb-err" | grep -qF 'lanework/scripts/heal-board.py'; } \
    || LBF="$LBF$what: want exit 1, nothing written, '$held' and heal-board.py named; got $rc: $(cat "$T/lb-err")"$'\n'; }
lb_refused "kindless entry, by case" "$(lbid f1)" 'labels: [{text: "Old"}]' Old old
lb_refused "kindless entry, exact" "$(lbid f2)" 'labels: [{text: "Old"}]' Old Old
lb_refused "bare string" "$(lbid f3)" 'labels: ["Old"]' Old old
lb_refused "string kind" "$(lbid f4)" 'labels: [{text: "Old", kind: "text"}]' Old old
lb_refused "value: for text:" "$(lbid f5)" 'labels: [{value: "Old"}]' Old old
lb_refused "one new, one hidden" "$(lbid f6)" 'labels: [{text: "Old"}]' Old fresh old
# a readable entry of the same text and kind beside the hidden one: still a no-op
lb_card "$ULI" "$(lbid f7)" "labels: [{text: old, $TXT}, {text: \"Old\"}]"; cp "$ULI/$(lbid f7)/index.md" "$T/lb-was.md"
rc=0; "$LC" "$ULB" "$ULI/$(lbid f7)" OLD --model smoke >/dev/null 2>&1 || rc=$?
{ [ "$rc" = 0 ] && cmp -s "$T/lb-was.md" "$ULI/$(lbid f7)/index.md"; } || LBF="${LBF}readable beside hidden: want a no-op, got $rc"$'\n'
# a lane-defaults union meeting a hidden match skips it silently
lb_card "$LBI" "$(lbid f8)" 'labels: [{text: "Old"}]'; cp "$LBI/$(lbid f8)/index.md" "$T/lb-was.md"; setdef "$LB" Ideas '{labels: [old]}'
rc=0; o=$( . "$SK/lanework/scripts/lib.sh"; union_lane_defaults "$LBI" "$LB" "$LBI/$(lbid f8)/index.md" 2>&1 ) || rc=$?; setdef "$LB" Ideas -
{ [ "$rc" = 0 ] && [ -z "$o" ] && cmp -s "$T/lb-was.md" "$LBI/$(lbid f8)/index.md"; } || LBF="${LBF}lane defaults on a hidden match: want a silent skip, got $rc: $o"$'\n'
# after the heal the same add is a no-op
python3 -B "$SK/lanework/scripts/heal-board.py" "$LB" --apply --name smoke --model smoke >/dev/null || LBF="${LBF}heal --apply failed"$'\n'
cp "$LBI/$(lbid f8)/index.md" "$T/lb-was.md"; rc=0; "$LC" "$LB" "$LBI/$(lbid f8)" old --model smoke >/dev/null 2>&1 || rc=$?
{ [ "$rc" = 0 ] && cmp -s "$T/lb-was.md" "$LBI/$(lbid f8)/index.md" && [ "$(labels_of "$LB" "$(lbid f8)")" = "labels: [{text: Old, $TXT}]" ]; } \
  || LBF="${LBF}after the heal: want a no-op, got $rc: $(cat "$LBI/$(lbid f8)/index.md")"$'\n'
[ -z "$LBF" ] || { echo "label-card.sh on commented lists and unreadable matches:"; printf '%s' "$LBF"; exit 1; }
ok "label-card.sh keeps every comment of a labels list (the key line's on that line, the rest in order under it, a block however short; quoted # text untouched): the board validates, heal finds nothing"
ok "label-card.sh refuses an add matching only an entry the app cannot read (kindless, bare string, string kind, value:), the whole call, naming it and heal-board.py; a readable match, a lane default and the healed card stay silent no-ops"
# label-card on a card it cannot read or write (card 87be3b6d): one line naming the card and the reason, then "nothing written";
# no traceback, no staged temp path, the card byte for byte as before. UR: a copy of ULB, which ships the validator
UR="$T/Unreadable.lanework"; rm -rf "${UR:?}"; cp -R "$ULB" "$UR"; URI=$(lanedir "$UR" Ideas); URF=""; URN=0
# ur_run <name> <card uuid> <what> <reason>: label the card as written; <what> and <reason> are fixed strings the one line holds
ur_run() { local f="$URI/$2/index.md" rc=0 line; URN=$((URN + 1)); cp "$f" "$T/ur-was.md"
  env -u CLAUDE_CODE_SESSION_ID "$LC" "$UR" "$f" newone --model smoke >"$T/ur-out" 2>"$T/ur-err" || rc=$?
  line=$(LC_ALL=C grep -F -- "$f" "$T/ur-err" || true)
  { [ "$rc" = 1 ] && cmp -s "$T/ur-was.md" "$f" && [ ! -s "$T/ur-out" ] && [ "$(LC_ALL=C grep -c '' "$T/ur-err")" = 2 ] \
      && [ "$(LC_ALL=C grep -c . <<<"$line")" = 1 ] && LC_ALL=C grep -qF -- "union_labels: $f: $3" <<<"$line" && LC_ALL=C grep -qF -- "$4" <<<"$line" \
      && [ "$(tail -n 1 "$T/ur-err")" = "label-card.sh: nothing written" ] && ! LC_ALL=C grep -qE 'Traceback|work-label\.' "$T/ur-err"; } \
    || URF="$URF$1: want exit 1, the card as before and one line '$3 ... $4'; got $rc:"$'\n'"$(tail -n 4 "$T/ur-err")"$'\n'; }
# ur_labels <name> <id suffix> <labels lines> <what> <reason>
ur_labels() { lb_card "$URI" "$(lbid "$2")" "$3"; ur_run "$1" "$(lbid "$2")" "$4" "$5"; }
# ur_raw <name> <id suffix> <printf format of the whole file> <reason>
ur_raw() { mkdir -p "$URI/$(lbid "$2")"; printf -- "$3" > "$URI/$(lbid "$2")/index.md"; ur_run "$1" "$(lbid "$2")" "unreadable card: " "$4"; }
ur_labels "hash in a flow list" a1 'labels: [{text: a #b, kind: {type: text}}]' "unreadable card: " "flow mapping: expected"
ur_labels "hash in a block list" a2 $'labels:\n  - {text: a #b, kind: {type: text}}' "unreadable card: " "flow mapping: expected"
ur_labels "unclosed flow entry" a3 'labels: [{text: a, kind: {type: text}' "unreadable card: " "flow mapping: expected"
ur_labels "text after a quoted value" a4 'labels: [{text: "a" b, kind: {type: text}}]' "unreadable card: " "flow mapping: expected"
ur_labels "text after the list" a5 'labels: [] x' "unreadable card: " "trailing text after value"
ur_labels "bad block line" a6 $'labels:\n  - text: a\n    nonsense\n    kind: {type: text}' "unreadable card: " "expected key: nonsense"
ur_labels "unknown escape" a7 'labels: [{text: "\q", kind: {type: text}}]' "unreadable card: " "bad escape"
ur_labels "short u escape" a8 'labels: [{text: "\u12", kind: {type: text}}]' "unreadable card: " "invalid literal for int()"
ur_raw "no frontmatter" a9 'Body only.\n' "no frontmatter"
ur_raw "empty file" b1 '' "no frontmatter"
ur_raw "frontmatter never closed" b2 '---\ntitle: "x"\n' "frontmatter never closes"
ur_raw "non-UTF-8 byte in the frontmatter" b3 '---\ntitle: "\377"\n---\nBody.\n' "can't decode byte 0xff"
ur_raw "non-UTF-8 byte in the body" b4 '---\ntitle: "x"\n---\n\377\n' "can't decode byte 0xff"
ur_labels "labels not a list" b5 'labels: nope' "labels is not a list" "labels is not a list"
ur_labels "lone surrogate" b6 'labels: [{text: "\ud800", kind: {type: text}}]' "cannot write the card: " "surrogates not allowed"
[ "$URN" = 15 ] && [ -z "$URF" ] || { echo "label-card.sh on cards it cannot read or write ($URN run):"; printf '%s' "$URF"; exit 1; }
ok "label-card.sh on 15 cards it cannot read or write (13 unreadable shapes, labels not a list, a lone surrogate): exit 1, one line naming the card and the reason then nothing written, no traceback, no staged path, the card byte for byte"
lb_card "$URI" "$(lbid b7)" "labels: [{text: kept, $TXT}]"
rc=0; env -u CLAUDE_CODE_SESSION_ID "$LC" "$UR" "$URI/$(lbid b7)" newone --model smoke >/dev/null 2>"$T/ur-err" || rc=$?
[ "$rc" = 0 ] && [ "$(labels_of "$UR" "$(lbid b7)")" = "labels: [{text: kept, $TXT}, {text: newone, $TXT}]" ] || { echo "label-card.sh on a readable card beside them: rc $rc:"; cat "$T/ur-err" "$URI/$(lbid b7)/index.md"; exit 1; }
ok "label-card.sh still labels a readable card on the same board"
# a CRLF lane is a lane: move-card.sh moves an LF card into it and rewrites the card only
CRM="$T/CrlfLane.lanework"; cp -R "$P" "$CRM"; rm -rf "${CRM:?}/.schema"; cp -R "$VAL" "$CRM/.schema"; mkguide "$CRM" 130
CRMC=$(basename "$("$FC" "$CRM" Ideas "Into CRLF" --body "$T/fc.md" --model smoke)"); CRML=$(lane_of "$CRM" Approved); CRMD=$(dirname "$CRML")
perl -pi -e 's/\n/\r\n/' "$CRML"; cp "$CRML" "$T/cr-lane.before"
rc=0; "$MC" "$CRM" "$CRMC" Approved --model smoke >/dev/null 2>"$T/cr-err" || rc=$?
{ [ "$rc" = 0 ] && [ -f "$CRMD/$CRMC/index.md" ] && ! grep -q $'\r' "$CRMD/$CRMC/index.md" && cmp -s "$CRML" "$T/cr-lane.before"; } \
  || { echo "move-card.sh into a CRLF lane: want the card moved with no CR and the lane byte-identical (rc $rc)"; cat "$T/cr-err"; exit 1; }
ok "move-card.sh into a CRLF lane moves the card, writes no CR into it and leaves the lane file byte-identical"
# move-card.sh, label-card.sh and post-ask.sh on spelled order and modified keys
RKW="$T/Restamp Work.lanework"; cp -R "$P" "$RKW"; rm -rf "${RKW:?}/.schema"; cp -R "$VAL" "$RKW/.schema"; mkguide "$RKW" 130
printf 'Restamp me.\n' > "$T/rk-c.md"; printf 'Ship the thing today?\n\nWhy now: it is ready.\n' > "$T/rk-ask.md"
rkc() { basename "$("$FC" "$RKW" Ideas "$1" --body "$T/rk-c.md" --model smoke)"; }
rkf() { ls "$RKW"/*/"$1"/index.md; }
rkrun() { # rkrun <move|label|ask> <card uuid>
  case "$1" in
    move) "$MC" "$RKW" "$2" Approved --model smoke >/dev/null 2>"$T/rk-err" ;;
    label) "$SK/work/scripts/label-card.sh" "$RKW" "$(dirname "$(rkf "$2")")" extra --model smoke >/dev/null 2>"$T/rk-err" ;;
    ask) "$PA" "$RKW" "$2" --body "$T/rk-ask.md" --model smoke --for anyone >/dev/null 2>"$T/rk-err" ;;
  esac; }
for w in move label ask; do
  c=$(rkc "CRLF $w"); perl -pi -e 's/\n/\r\n/' "$(rkf "$c")"; s0=$(sum "$RKW"); rc=0; rkrun $w "$c" || rc=$?
  { [ "$rc" = 1 ] && [ "$(sum "$RKW")" = "$s0" ]; } || { echo "$w on a CRLF card: want exit 1, the board byte-identical (rc $rc)"; cat "$T/rk-err"; exit 1; }
  rm -rf "$(dirname "$(rkf "$c")")"
done
ok "move-card.sh, label-card.sh and post-ask.sh on a CRLF card: refused, every file byte-identical"
RKF=""
for form in $RK_FORMS; do
  for w in move label ask; do
    c=$(rkc "$w $form"); rk_spell "$(rkf "$c")" "$form"; keys=modified; [ $w != move ] || keys='order modified'
    rc=0; rkrun $w "$c" || rc=$?
    { [ "$rc" = 0 ] && o=$(rk_ok "$(rkf "$c")" $keys); } || RKF="${RKF}$w, $form (rc $rc): ${o:-$(cat "$T/rk-err")}"$'\n'
    [ $w != ask ] || [ "$(rk_keys "$(rkf "$c")" waiting | grep -c .)" = 1 ] || RKF="${RKF}post-ask.sh, $form: want one waiting line"$'\n'
    o=""
  done
done
{ vo=$(validate "$RKW"); } || RKF="${RKF}the board after move, label and ask: $vo"$'\n'
# two order lines both take the new value
c=$(rkc "two orders"); perl -pi -e 's/^(order: .*)$/order: 2048\norder : 77/' "$(rkf "$c")"; rkrun move "$c" || RKF="${RKF}move-card.sh on two order lines: $(cat "$T/rk-err")"$'\n'
l=$(rk_keys "$(rkf "$c")" order)
{ [ "$(grep -c . <<<"$l")" = 2 ] && [ "$(sort -u <<<"$l" | grep -c -E '^order: [0-9]+$')" = 1 ] && [ "$(sort -u <<<"$l" | grep -c .)" = 1 ] && ! grep -qxE 'order: (2048|77)' <<<"$l"; } \
  || RKF="${RKF}move-card.sh on a plain and a spaced order: want both lines new and equal, got: $l"$'\n'
# a plain plus a second modified line, spaced or plain: both replaced, waiting written once
for second in 'modified :' 'modified:'; do
  c=$(rkc "two modified"); RK_S="$second" perl -pi -e 's/^(modified: .*)$/$1\n$ENV{RK_S} {at: 2026-01-01T00:00:00Z}/' "$(rkf "$c")"
  rkrun ask "$c" || RKF="${RKF}post-ask.sh on two modified lines: $(cat "$T/rk-err")"$'\n'
  l=$(rk_keys "$(rkf "$c")" modified); n=$(rk_keys "$(rkf "$c")" waiting | grep -c . || true)
  { [ "$n" = 1 ] && [ "$(grep -c . <<<"$l")" = 2 ] && [ "$(sort -u <<<"$l" | grep -c .)" = 1 ] && ! grep -q '2026-01-01' <<<"$l"; } \
    || RKF="${RKF}post-ask.sh, modified: then $second: want one waiting line (got $n) and both modified lines new: $l"$'\n'
  rm -rf "$(dirname "$(rkf "$c")")"
done
[ -z "$RKF" ] || { echo "restamps of spelled order and modified keys:"; printf '%s' "$RKF"; exit 1; }
ok "move-card.sh, label-card.sh and post-ask.sh replace a spaced, quoted or block key, each written once; two lines of a key both take the new value and post-ask.sh writes waiting once"

# label-card.sh and a comment in the card's labels (card 796fa76d): one rule for where a comment opens, a value it cuts short is refused, the carried comment stays a comment
ULN="$T/ul-noschema.lanework"; rm -rf "$ULN"; cp -R "$ULB" "$ULN"; rm -rf "$ULN/.schema"; ULNI=$(lanedir "$ULN" Ideas)
UC1=abcd0000-0000-4000-8000-0000000000d1; UC2=abcd0000-0000-4000-8000-0000000000d2; UC3=abcd0000-0000-4000-8000-0000000000d3; UC4=abcd0000-0000-4000-8000-0000000000d4
LCF=""; vfile() { local o; o=$(python3 "$VAL/bin/lanework-validate.py" --schema "$VAL" "$1") && ! grep -q DEPRECATED <<<"$o"; }   # one card: clean
ul_card $UC1 $'[a # why\n    b]'; cp -R "$ULI/$UC1" "$ULNI/$UC1"
for b in "$ULB" "$ULN"; do   # with a validator the app's refusal already stops it (passes before and after); with none the read has to
  d=$([ "$b" = "$ULB" ] && echo "$ULI" || echo "$ULNI"); s=$(sum "$b"); rc=0; "$LC" "$b" "$d/$UC1" newone --model smoke >/dev/null 2>"$T/lc-err" || rc=$?
  [ "$rc" = 1 ] && [ "$s" = "$(sum "$b")" ] || LCF="${LCF}[a # why / b] on ${b##*/}: want exit 1, nothing written (rc $rc)"$'\n'
done
grep -q 'unreadable card' "$T/lc-err" || LCF="${LCF}the refusal does not say the card is unreadable: $(cat "$T/lc-err")"$'\n'
ul_card $UC2 '[{text: a, kind: {type: text}}]#why'
rc=0; "$LC" "$ULB" "$ULI/$UC2" newone --model smoke >/dev/null 2>"$T/lc-err" || rc=$?
{ [ "$rc" = 0 ] && grep -q '^labels:.* #why$' "$ULI/$UC2/index.md" && vfile "$ULI/$UC2/index.md" >/dev/null; } || LCF="${LCF}a comment after the closing bracket: want it kept after a blank, the board valid (rc $rc): $(grep '^labels' "$ULI/$UC2/index.md")"$'\n'
ULI0=$ULI; ULI=$ULNI; ul_card $UC3 $'[{text: a, kind: {type: text}},#why\n    {text: b, kind: {type: text}}, {text: c, kind: {type: text}}]'; ULI=$ULI0   # the validator reads `,#why` as text: a board with none
rc=0; "$LC" "$ULN" "$ULNI/$UC3" newone --model smoke >/dev/null 2>"$T/lc-err" || rc=$?
{ [ "$rc" = 0 ] && grep -qx 'labels: #why' "$ULNI/$UC3/index.md" && vfile "$ULNI/$UC3/index.md"; } || LCF="${LCF}a comment after a comma on the key line: want 'labels: #why', the card valid (rc $rc): $(sed -n '/^labels/p;/^waiting/q' "$ULNI/$UC3/index.md" | head -3)"$'\n'
ul_card $UC4 $'# top\n  # owner note\n  - {text: a, kind: {type: text}} # trailing'
rc=0; "$LC" "$ULB" "$ULI/$UC4" newone --model smoke >/dev/null 2>"$T/lc-err" || rc=$?
{ [ "$rc" = 0 ] && grep -q 'owner note' "$ULI/$UC4/index.md" && grep -q 'trailing' "$ULI/$UC4/index.md" && grep -q '# top' "$ULI/$UC4/index.md" && vfile "$ULI/$UC4/index.md" >/dev/null \
  && lv=$(labels_of "$ULB" $UC4) && grep -q 'text: a,.*text: newone' <<<"$lv"; } || LCF="${LCF}a commented block list (passes before and after): rc $rc: $(cat "$T/lc-err") $(sed -n 1,12p "$ULI/$UC4/index.md")"$'\n'
[ -z "$LCF" ] || { echo "label-card.sh and a comment in labels:"; printf '%s' "$LCF"; exit 1; }
ok "label-card.sh: a labels value a comment cuts short is refused, exit 1 and nothing written (the line says the card is unreadable), also on a board with no validator; a comment after the closing bracket or after a comma on the key line is kept as a comment, after a blank, and the board validates; a commented block list ends right"
}

sec_commit_board() {
# commit-board: a temp repo with a bare origin and a second clone; global and system git config shut out, identity set in each repo
FC="$SK/work/scripts/file-card.sh"; MC="$SK/work/scripts/move-card.sh"; PA="$SK/work/scripts/post-ask.sh"   # as the board-write section sets them
CB="$SK/work/scripts/commit-board.sh"; G="$T/cb"; mkdir -p "$G"
gx() { GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git "$@"; }; g() { gx -C "$G/work" "$@"; }; go() { gx -C "$G/other" "$@"; }
cb() { (cd "$G/work" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 "$CB" "$@"); }
gx init -q --bare -b main "$G/origin.git"; gx init -q -b main "$G/work"; g config user.name smoke; g config user.email smoke@example.com
CP="B.lanework/lane/card/index.md"; mkdir -p "$G/work/B.lanework/lane/card"; echo a > "$G/work/$CP"; echo x > "$G/work/notes.txt"
g add -A; g commit -q -m seed; g remote add origin "$G/origin.git"; g push -q -u origin main 2>/dev/null
gx clone -q "$G/origin.git" "$G/other"; go config user.name other; go config user.email other@example.com
echo y > "$G/work/notes.txt"; g stash -q; echo z > "$G/work/notes.txt"; g add notes.txt; echo junk > "$G/work/junk.txt"; echo b > "$G/work/$CP"
st0=$(g stash list | wc -l | tr -d ' '); o0=$(gx --git-dir="$G/origin.git" rev-parse main)
O=$(cb "B: card edited" "$CP") || { echo "commit-board failed: $O"; exit 1; }
[ "$(g show --name-only --format= HEAD)" = "$CP" ] && [ "$(g log -1 --format=%B | sed '/^$/d')" = "B: card edited" ] && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$o0" ] \
  && [ "$(g diff --cached --name-only)" = notes.txt ] && [ "$(g status --porcelain -- "$CP")" = "" ] && [ "$(g status --porcelain -- junk.txt)" = "?? junk.txt" ] \
  && [ "$(g stash list | wc -l | tr -d ' ')" = "$st0" ] || { echo "commit-board: wrong commit or touched the rest:"; g log -1 --stat; g status --short; exit 1; }
ok "commit-board.sh commits only the named path: the owner's staged and untracked files stay as they were, no trailer, no push without --push, stash count unchanged"
echo c > "$G/work/$CP"; cb --push --trailer "Claude-Session: smoke" --trailer "Reviewed-by: smoke" "B: pushed" "$CP" >/dev/null || { echo "commit-board --push failed"; exit 1; }
[ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] && [ "$(g log -1 --format=%B | sed '/^$/d' | tr '\n' '|')" = "B: pushed|Claude-Session: smoke|Reviewed-by: smoke|" ] || { echo "commit-board --push --trailer:"; g log -1; exit 1; }
# a rejected push: the pre-push hook lands another clone's commit first, once; the script un-commits, fast-forwards and retries
cat > "$G/work/.git/hooks/pre-push" <<HOOK
#!/bin/bash
[ -e "$G/hooked" ] && exit 0; touch "$G/hooked"; unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
cd "$G/other" && GIT_CONFIG_GLOBAL=/dev/null git pull -q && echo o > other.txt && GIT_CONFIG_GLOBAL=/dev/null git add other.txt && GIT_CONFIG_GLOBAL=/dev/null git commit -q -m other && GIT_CONFIG_GLOBAL=/dev/null git push -q 2>/dev/null
HOOK
chmod +x "$G/work/.git/hooks/pre-push"; echo d > "$G/work/$CP"
O=$(cb --push "B: retried" "$CP" 2>&1) || { echo "commit-board did not recover from a rejected push: $O"; exit 1; }
[ -e "$G/hooked" ] && grep -q 'rejected' <<<"$O" && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] && [ "$(g log -1 --format=%s HEAD^)" = other ] \
  && [ "$(g show --name-only --format= HEAD)" = "$CP" ] && [ -f "$G/work/other.txt" ] && [ "$(g log --format=%s | grep -c '^B: retried$')" -eq 1 ] || { echo "rejected push, retry: $O"; g log --oneline -4; exit 1; }
rm -f "$G/work/.git/hooks/pre-push"
ok "commit-board.sh --push lands on origin, trailers only from --trailer, each once, two kept in order; a rejected push un-commits, fast-forwards over the other commit and retries once"
# a kill while the push hangs (a pre-push hook that sleeps, then refuses): HEAD has the commit and the index already matches it,
# so the owner's next plain commit cannot revert the board write; SIGKILL, then SIGTERM
printf '#!/bin/bash\ntouch "%s/inpush"; sleep 3; touch "%s/pushdone"; exit 1\n' "$G" "$G" > "$G/work/.git/hooks/pre-push"; chmod +x "$G/work/.git/hooks/pre-push"
mkdir -p "$G/tmp"   # the SIGKILL leg skips the trap: its stage folder stays here, inside the folder smoke removes
for sig in KILL TERM; do
  rm -f "$G/inpush" "$G/pushdone"; echo "k$sig" > "$G/work/$CP"
  (cd "$G/work" && TMPDIR="$G/tmp" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 exec "$CB" --push "B: killed $sig" "$CP") >/dev/null 2>&1 & KP=$!
  perl -e 'alarm 10; exec @ARGV' bash -c "until [ -e '$G/inpush' ]; do sleep 0.1; done" || { kill -KILL "$KP"; echo "the push never reached the hook"; exit 1; }
  kill -"$sig" "$KP"; wait "$KP" 2>/dev/null || true
  perl -e 'alarm 10; exec @ARGV' bash -c "until [ -e '$G/pushdone' ]; do sleep 0.1; done"; sleep 0.5
  [ "$(g log -1 --format=%s)" = "B: killed $sig" ] && g diff --cached --quiet -- "$CP" && g diff --quiet -- "$CP" || { echo "killed ($sig) mid-push: the index does not match HEAD on $CP"; g status --short; g diff --cached --stat; exit 1; }
done
rm -f "$G/work/.git/hooks/pre-push"
ok "commit-board.sh killed mid-push (SIGKILL, SIGTERM): HEAD holds the commit and the index already matches it on the named path"
ls "$G/tmp" | grep -q '^work-commit\.' || { echo "the kill loop left no stage folder in \$G/tmp: TMPDIR is not reaching commit-board.sh"; exit 1; }
ok "commit-board.sh smoke: the killed run's stage folder lands in the throwaway folder, not the real TMPDIR"
# diverged: the other clone and a local commit both change the card file
go pull -q; echo e > "$G/other/$CP"; go commit -q -am theirs; go push -q 2>/dev/null; echo f > "$G/work/$CP"; g commit -q -am ours; h1=$(g rev-parse HEAD)
echo g > "$G/work/$CP"; rc=0; O=$(cb --push "B: diverged" "$CP" 2>&1) || rc=$?
[ "$rc" -eq 1 ] && grep -qxF "  $CP" <<<"$O" && [ "$(g rev-parse HEAD)" = "$h1" ] && [ "$(g stash list | wc -l | tr -d ' ')" = "$st0" ] || { echo "diverged: want exit 1 naming $CP, HEAD kept (rc $rc): $O"; exit 1; }
g reset -q --hard origin/main; g stash list >/dev/null
# dirty overlap: origin changed a file the owner has uncommitted edits to
go pull -q; echo h > "$G/other/notes.txt"; go commit -q -am notes; go push -q 2>/dev/null; echo mine > "$G/work/notes.txt"; echo i > "$G/work/$CP"; h2=$(g rev-parse HEAD)
rc=0; O=$(cb "B: overlap" "$CP" 2>&1) || rc=$?
[ "$rc" -eq 1 ] && grep -qx '  notes.txt' <<<"$O" && [ "$(g rev-parse HEAD)" = "$h2" ] && [ "$(cat "$G/work/notes.txt")" = mine ] || { echo "dirty overlap: want exit 1 naming notes.txt (rc $rc): $O"; exit 1; }
g checkout -q -- notes.txt; cb "B: caught up" "$CP" >/dev/null && [ "$(g log -1 --format=%s HEAD^)" = notes ] || { echo "commit-board did not fast-forward first"; exit 1; }
[ "$(g stash list | wc -l | tr -d ' ')" = "$st0" ] || { echo "stash count changed"; exit 1; }
ok "commit-board.sh stops (exit 1, HEAD kept) on a diverged branch and on a dirty overlap, naming the file each time; otherwise fast-forwards first; stash count unchanged throughout"
# refusals: outside the work tree, the root, .DS_Store named or inside a named folder, a glob pathspec, no paths
h3=$(g rev-parse HEAD); echo j > "$G/work/$CP"; echo k > "$T/outside.md"; touch "$G/work/B.lanework/lane/card/.DS_Store"
for a in "$T/outside.md" ../outside.md . "$G/work" B.lanework/lane/card/.DS_Store B.lanework/lane/card; do
  rc=0; cb "B: refused" "$a" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] && [ "$(g rev-parse HEAD)" = "$h3" ] || { echo "commit-board '$a': want exit 1 and no commit, got $rc"; exit 1; }
done
rc=0; cb "B: no paths" >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "commit-board with no paths: want exit 2, got $rc"; exit 1; }
rc=0; cb --trailer >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "commit-board --trailer with no value: want exit 2, got $rc"; exit 1; }
rm -f "$G/work/B.lanework/lane/card/.DS_Store"; mkdir -p "$G/work/B.lanework/lane/card/comments/.draft"; echo draft > "$G/work/B.lanework/lane/card/comments/.draft/index.md"
rc=0; cb "B: draft" B.lanework/lane/card >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 1 ] && [ "$(g rev-parse HEAD)" = "$h3" ] || { echo "commit-board: a folder holding an owner's draft: want exit 1, got $rc"; exit 1; }
rm -rf "$G/work/B.lanework/lane/card/comments"
ok "commit-board.sh refuses a path outside the work tree, the root, .DS_Store named or inside a named folder, and an owner's comments/.draft (exit 1, no commit); no paths exits 2"
O=$(cb "B: one gone" B.lanework/old/card/index.md "$CP" 2>&1) && grep -q 'B.lanework/old/card/index.md is neither on disk nor in HEAD' <<<"$O" && [ "$(g show --name-only --format= HEAD)" = "$CP" ] \
  || { echo "commit-board: a never-committed old path beside a real one: $O"; exit 1; }
BR="B.lanework/lane [x]/i?.md"; mkdir -p "$G/work/B.lanework/lane [x]"; echo q > "$G/work/$BR"
cb "B: brackets" "$BR" >/dev/null && [ "$(g show --name-only --format= HEAD)" = "$BR" ] || { echo "commit-board: a real path with [ and ? was not committed"; exit 1; }
h4=$(g rev-parse HEAD); rc=0; O=$(cb "B: glob" '*.md' 2>&1) || rc=$?; [ "$rc" -eq 1 ] && grep -q 'none of the named paths is on disk or in HEAD' <<<"$O" && [ "$(g rev-parse HEAD)" = "$h4" ] || { echo "commit-board: a glob matching no path: $O"; exit 1; }
ok "commit-board.sh skips a named path neither on disk nor in HEAD (a card's old lane path, filed since; a glob, read literally) and commits the rest; a real path with [ and ? commits"
# a failing pre-commit hook: nothing committed, the owner's staged version of the named path stays staged
h5=$(g rev-parse HEAD); printf '#!/bin/bash\nexit 1\n' > "$G/work/.git/hooks/pre-commit"; chmod +x "$G/work/.git/hooks/pre-commit"
echo v2 > "$G/work/$CP"; g add -- "$CP"; echo v3 > "$G/work/$CP"
rc=0; O=$(cb "B: hooked" "$CP" 2>&1) || rc=$?
[ "$rc" -eq 1 ] && [ "$(g rev-parse HEAD)" = "$h5" ] && [ "$(g show ":$CP")" = v2 ] && [ "$(g status --porcelain -- "$CP")" = "MM $CP" ] && grep -q 'git commit failed' <<<"$O" \
  || { echo "commit-board: a failing pre-commit hook (rc $rc): $O"; g status --short; exit 1; }
grep -q 'nothing committed, the index untouched' <<<"$O" || { echo "commit-board: a first-try hook failure should say the index is untouched: $O"; exit 1; }
rm -f "$G/work/.git/hooks/pre-commit"
cb "B: unhooked" "$CP" >/dev/null && [ "$(g show "HEAD:$CP")" = v3 ] && g diff --cached --quiet -- "$CP" && g diff --quiet -- "$CP" || { echo "commit-board: after the hook was removed it did not commit and sync"; g status --short; exit 1; }
ok "commit-board.sh: a failed pre-commit hook commits nothing and leaves the owner's staged version in the index"
# a rejected push, then nothing of the run left on HEAD: the index for the named folder is what the owner staged before
# the run (CP staged v2 with v3 on disk, a staged new file); then a rejected push followed by a good one syncs it to HEAD
CD="B.lanework/lane/card"; PP="$G/work/.git/hooks/pre-push"
owner_state() { echo r2 > "$G/work/$CP"; g add -- "$CP"; echo r3 > "$G/work/$CP"; echo n > "$G/work/$CD/n.md"; g add -- "$CD/n.md"; echo i > "$G/work/$CD/i.md"; g add -N -- "$CD/i.md"; }
snap() { g rev-parse HEAD; g ls-files -s; g status --porcelain; }
owner_state; s7=$(snap)
printf '#!/bin/bash\nprintf "#!/bin/bash\\nexit 1\\n" > "%s/work/.git/hooks/pre-commit"; chmod +x "%s/work/.git/hooks/pre-commit"; rm -f "$0"; exit 1\n' "$G" "$G" > "$PP"; chmod +x "$PP"
rc=0; O=$(cb --push "B: rejected, hooked" "$CD" 2>&1) || rc=$?
[ "$rc" -eq 1 ] && [ "$(snap)" = "$s7" ] && grep -q 'push rejected (try 1 of 5)' <<<"$O" && grep -q 'nothing committed, the index restored to what was staged before the run' <<<"$O" && ! grep -q 'index untouched' <<<"$O" \
  || { echo "commit-board: a rejected push then a failed hook (rc $rc): $O"; g status --short; exit 1; }
rm -f "$G/work/.git/hooks/pre-commit" "$PP"
ok "commit-board.sh: a rejected push, then a failed hook on the retry: HEAD, index and status as before the run, and it says restored, not untouched"
printf '#!/bin/bash\nexit 1\n' > "$PP"; chmod +x "$PP"
rc=0; O=$(cb --push "B: never pushed" "$CD" 2>&1) || rc=$?
[ "$rc" -eq 1 ] && [ "$(snap)" = "$s7" ] && [ "$(grep -c 'push rejected' <<<"$O")" -eq 5 ] && grep -q 'push failed 5 times; nothing committed, files on disk, the index restored' <<<"$O" \
  || { echo "commit-board: five failed pushes (rc $rc): $O"; g status --short; exit 1; }
ok "commit-board.sh: five failed pushes: HEAD, index and status as before the run (the staged version, the staged new file and the intent-to-add one kept)"
printf '#!/bin/bash\nrm -f "$0"; exit 1\n' > "$PP"; chmod +x "$PP"
O=$(cb --push "B: second push" "$CD" 2>&1) || { echo "commit-board: a rejected push then a good one: $O"; exit 1; }
[ "$(g show "HEAD:$CP")" = r3 ] && [ "$(g show "HEAD:$CD/n.md")" = n ] && g diff --cached --quiet -- "$CD" && g diff --quiet -- "$CD" && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] \
  || { echo "commit-board: a rejected push then a good one, the index does not match HEAD: $O"; g status --short; exit 1; }
ok "commit-board.sh: a rejected push, then a good one: the disk versions committed and pushed, the index matches HEAD on the named folder"
# owner_at <tag>: under the card folder, the card staged at <tag>2 with <tag>3 on disk, a staged new file and an intent-to-add one
owner_at() { echo "${1}2" > "$G/work/$CP"; g add -- "$CP"; echo "${1}3" > "$G/work/$CP"; echo "$1" > "$G/work/$CD/$1.md"; g add -- "$CD/$1.md"; echo i > "$G/work/$CD/$1-i.md"; g add -N -- "$CD/$1-i.md"; }
saved() { ls "$G/work/.git" | grep '^lanework-commit-board\.saved\.' || true; }
rm -f "$G/work/.git"/lanework-commit-board.saved.*   # the SIGKILL leg above leaves its saved file, as the header says
# a good push while HEAD moves past our commit (a pre-push hook commits): the index on the named folder stays HEAD's
owner_at s; printf '#!/bin/bash\nunset GIT_DIR GIT_INDEX_FILE; git -C "%s/work" commit -q --allow-empty -m "owner: past it"; rm -f "$0"; exit 0\n' "$G" > "$PP"; chmod +x "$PP"
O=$(cb --push "B: moved past" "$CD" 2>&1) || { echo "commit-board: a good push while HEAD moved past it: $O"; exit 1; }
[ "$(g log -1 --format=%s)" = "owner: past it" ] && [ "$(g log -1 --format=%s HEAD^)" = "B: moved past" ] && [ "$(g show "HEAD:$CP")" = s3 ] && g diff --cached --quiet HEAD -- "$CD" && [ -z "$(saved)" ] \
  || { echo "commit-board: HEAD moved past the pushed commit, and the owner's pre-run entries came back: $O"; g status --short; exit 1; }
ok "commit-board.sh: a good push while HEAD moves past its commit (a hook commits): exit 0, the index on the named folder matches HEAD"
# a good push while the owner amends our commit (pre-push): HEAD is neither ours nor where we started, the index is left as it is, and it says so
owner_at a; printf '#!/bin/bash\nunset GIT_DIR GIT_INDEX_FILE; git -C "%s/work" commit -q --amend -m "owner: amended"; rm -f "$0"; exit 0\n' "$G" > "$PP"; chmod +x "$PP"
O=$(cb --push "B: amended" "$CD" 2>&1) || { echo "commit-board: a good push while the owner amended: $O"; exit 1; }
[ "$(g log -1 --format=%s)" = "owner: amended" ] && [ "$(g show "HEAD:$CP")" = a3 ] && [ "$(g show ":$CP")" = a3 ] && g diff --cached --quiet HEAD -- "$CD" && grep -q 'HEAD moved to .* the index left as it is' <<<"$O" && ! grep -q 'interrupted' <<<"$O" \
  || { echo "commit-board: the owner amended the pushed commit, and the index changed: $O"; g status --short; exit 1; }
g push -q -f origin main 2>/dev/null
ok "commit-board.sh: a good push while the owner amends its commit: exit 0, the index left matching the amended HEAD, and it says HEAD moved"
# SIGTERM while a git child runs: held until it returns, then the cleanup. (1) during the un-commit's reset (a git
# wrapper pauses it until go exists), and a second one during the cleanup's update-index (paused until go2):
# HEAD, index and status as before the run, exit 143
WB="$G/wbin"; mkdir -p "$WB"; RG=$(command -v git)
cat > "$WB/git" <<WRAP
#!/bin/bash
if [ "\$1" = reset ] && [ -e "$G/p1" ] && [ ! -e "$G/inreset" ]; then touch "$G/inreset"; n=0; until [ -e "$G/go" ] || [ \$n -ge 100 ]; do sleep 0.1; n=\$((n+1)); done; fi
if [ "\$1" = update-index ] && [ -e "$G/p1" ] && [ ! -e "$G/inupd" ]; then touch "$G/inupd"; n=0; until [ -e "$G/go2" ] || [ \$n -ge 100 ]; do sleep 0.1; n=\$((n+1)); done; fi
"$RG" "\$@"; rc=\$?; [ "\$1" != reset ] || [ ! -e "$G/go" ] || touch "$G/resetdone"; exit \$rc
WRAP
chmod +x "$WB/git"; rm -f "$G/p1" "$G/inreset" "$G/go" "$G/resetdone" "$G/inupd" "$G/go2"
owner_at t; s8=$(snap); printf '#!/bin/bash\ntouch "%s/p1"; exit 1\n' "$G" > "$PP"; chmod +x "$PP"
(cd "$G/work" && PATH="$WB:$PATH" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 exec "$CB" --push "B: termed in reset" "$CD") > "$G/term.out" 2>&1 & KP=$!
perl -e 'alarm 20; exec @ARGV' bash -c "until [ -e '$G/inreset' ]; do sleep 0.1; done" || { kill -KILL "$KP"; echo "the un-commit never reached its reset"; cat "$G/term.out"; exit 1; }
kill -TERM "$KP"; sleep 0.3; touch "$G/go"
perl -e 'alarm 20; exec @ARGV' bash -c "until [ -e '$G/inupd' ]; do sleep 0.1; done" || { echo "the cleanup never reached its update-index"; exit 1; }
kill -TERM "$KP" 2>/dev/null || true; sleep 0.3; touch "$G/go2"; rc=0; wait "$KP" || rc=$?
perl -e 'alarm 20; exec @ARGV' bash -c "until [ -e '$G/resetdone' ]; do sleep 0.1; done" || { echo "the paused reset never finished"; exit 1; }
[ "$rc" -eq 143 ] && [ "$(snap)" = "$s8" ] && [ ! -e "$G/work/.git/lanework-commit-board.lock" ] && [ -z "$(saved)" ] || { echo "commit-board: SIGTERM during the un-commit's reset (rc $rc):"; cat "$G/term.out"; g status --short; exit 1; }
ok "commit-board.sh: SIGTERM during the un-commit's git reset waits for it, then restores, and a second SIGTERM does not cut the restore short: exit 143, HEAD, index and status as before the run, the lock gone"
# (2) during a commit-msg hook: the commit lands, then the cleanup syncs the index to it; nothing pushed
rm -f "$PP" "$G/inmsg" "$G/go" "$G/landed"; owner_at u; o9=$(gx --git-dir="$G/origin.git" rev-parse main)
printf '#!/bin/bash\ntouch "%s/inmsg"; n=0; until [ -e "%s/go" ] || [ $n -ge 100 ]; do sleep 0.1; n=$((n+1)); done\n' "$G" "$G" > "$G/work/.git/hooks/commit-msg"
printf '#!/bin/bash\ntouch "%s/landed"\n' "$G" > "$G/work/.git/hooks/post-commit"; chmod +x "$G/work/.git/hooks/commit-msg" "$G/work/.git/hooks/post-commit"
(cd "$G/work" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 exec "$CB" --push "B: termed in hook" "$CD") > "$G/term.out" 2>&1 & KP=$!
perl -e 'alarm 20; exec @ARGV' bash -c "until [ -e '$G/inmsg' ]; do sleep 0.1; done" || { kill -KILL "$KP"; echo "the commit never reached its commit-msg hook"; cat "$G/term.out"; exit 1; }
kill -TERM "$KP"; sleep 0.3; touch "$G/go"; rc=0; wait "$KP" || rc=$?
perl -e 'alarm 20; exec @ARGV' bash -c "until [ -e '$G/landed' ]; do sleep 0.1; done" || { echo "the commit never landed"; exit 1; }
rm -f "$G/work/.git/hooks/commit-msg" "$G/work/.git/hooks/post-commit"
[ "$rc" -eq 143 ] && [ "$(g log -1 --format=%s)" = "B: termed in hook" ] && [ "$(g show "HEAD:$CP")" = u3 ] && g diff --cached --quiet HEAD -- "$CD" \
  && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$o9" ] && [ ! -e "$G/work/.git/lanework-commit-board.lock" ] && grep -q "interrupted: $(g rev-parse --short=8 HEAD) committed, not confirmed pushed (origin/main does not hold it)" "$G/term.out" || { echo "commit-board: SIGTERM during a commit-msg hook (rc $rc):"; cat "$G/term.out"; g status --short; exit 1; }
g push -q origin main 2>/dev/null
ok "commit-board.sh: SIGTERM during a commit-msg hook waits for the commit, then syncs the index to it and says it is not pushed: exit 143, the lock gone"
# (3) during a push that succeeds (pre-push paused until go3): the commit is on origin, and the line says pushed, not "not pushed"
rm -f "$G/inpush3" "$G/go3"; owner_at x
printf '#!/bin/bash\ntouch "%s/inpush3"; n=0; until [ -e "%s/go3" ] || [ $n -ge 100 ]; do sleep 0.1; n=$((n+1)); done; rm -f "$0"; exit 0\n' "$G" "$G" > "$PP"; chmod +x "$PP"
(cd "$G/work" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 exec "$CB" --push "B: termed in a good push" "$CD") > "$G/term.out" 2>&1 & KP=$!
perl -e 'alarm 20; exec @ARGV' bash -c "until [ -e '$G/inpush3' ]; do sleep 0.1; done" || { kill -KILL "$KP"; echo "the push never reached its hook"; cat "$G/term.out"; exit 1; }
kill -TERM "$KP"; sleep 0.3; touch "$G/go3"; rc=0; wait "$KP" || rc=$?
[ "$rc" -eq 143 ] && [ "$(g log -1 --format=%s)" = "B: termed in a good push" ] && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] && g diff --cached --quiet HEAD -- "$CD" \
  && grep -q "interrupted: $(g rev-parse --short=8 HEAD) committed and pushed" "$G/term.out" && ! grep -q 'not pushed' "$G/term.out" || { echo "commit-board: SIGTERM during a good push (rc $rc):"; cat "$G/term.out"; exit 1; }
ok "commit-board.sh: SIGTERM during a push that succeeds: exit 143, the commit on origin, the index synced, and it says committed and pushed"
# a failed restore: the saved file gone says NOT restored; an index.lock keeps the saved file and prints how to put it back
owner_at v; s10=$(snap)
printf '#!/bin/bash\nrm -f "%s/work/.git"/lanework-commit-board.saved.*; printf "#!/bin/bash\\nexit 1\\n" > "%s/work/.git/hooks/pre-commit"; chmod +x "%s/work/.git/hooks/pre-commit"; rm -f "$0"; exit 1\n' "$G" "$G" "$G" > "$PP"; chmod +x "$PP"
rc=0; O=$(cb --push "B: save gone" "$CD" 2>&1) || rc=$?; rm -f "$G/work/.git/hooks/pre-commit"
[ "$rc" -eq 1 ] && grep -q 'the saved entries (.*) are gone' <<<"$O" && grep -q 'nothing committed, the index for the named paths NOT restored to what was staged before the run' <<<"$O" && ! grep -q 'index restored' <<<"$O" \
  || { echo "commit-board: the saved file removed mid-run (rc $rc): $O"; exit 1; }
g reset -q -- "$CD"; owner_at v; s10=$(snap)
printf '#!/bin/bash\ntouch "%s/work/.git/index.lock"; printf "#!/bin/bash\\nexit 1\\n" > "%s/work/.git/hooks/pre-commit"; chmod +x "%s/work/.git/hooks/pre-commit"; rm -f "$0"; exit 1\n' "$G" "$G" "$G" > "$PP"; chmod +x "$PP"
rc=0; O=$(cb --push "B: index locked" "$CD" 2>&1) || rc=$?; rm -f "$G/work/.git/index.lock" "$G/work/.git/hooks/pre-commit"
KS=$(saved); [ "$rc" -eq 1 ] && [ -n "$KS" ] && grep -q "saved entries are kept in .*$KS" <<<"$O" && grep -q 'NOT restored' <<<"$O" || { echo "commit-board: a restore failing on index.lock (rc $rc): $O"; exit 1; }
grep -E '^  git (reset|update-index|add) ' <<<"$O" | (cd "$G/work" && bash -e) && [ "$(snap)" = "$s10" ] || { echo "commit-board: the printed recovery did not put the owner's entries back: $O"; g status --short; exit 1; }
rm -f "$G/work/.git/$KS"; g reset -q -- "$CD"; g checkout -q -- "$CD"; rm -f "$G/work/$CD/v.md" "$G/work/$CD/v-i.md"   # the card folder as HEAD has it, for the cases below
ok "commit-board.sh: a failed restore says NOT restored (saved file gone, index.lock); with index.lock the saved file is kept and the printed commands put the owner's entries back"
# a failed restore on try 1 (a git wrapper fails the first update-index), then a good push: exit 0, the saved file removed (its entries obsolete)
WB2="$G/wbin2"; mkdir -p "$WB2"; rm -f "$G/p1" "$G/updfail"
printf '#!/bin/bash\nif [ "$1" = update-index ] && [ -e "%s/p1" ] && [ ! -e "%s/updfail" ]; then touch "%s/updfail"; exit 1; fi\nexec "%s" "$@"\n' "$G" "$G" "$G" "$RG" > "$WB2/git"; chmod +x "$WB2/git"
printf '#!/bin/bash\n[ -e "%s/p1" ] && { rm -f "$0"; exit 0; }; touch "%s/p1"; exit 1\n' "$G" "$G" > "$PP"; chmod +x "$PP"; owner_at w
rc=0; O=$(cd "$G/work" && PATH="$WB2:$PATH" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 "$CB" --push "B: restore failed, then pushed" "$CD" 2>&1) || rc=$?
[ "$rc" -eq 0 ] && [ -e "$G/updfail" ] && grep -q 'could not restore' <<<"$O" && [ -z "$(saved)" ] && [ "$(g show "HEAD:$CP")" = w3 ] && g diff --cached --quiet HEAD -- "$CD" \
  && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] || { echo "commit-board: a failed restore, then a good push (rc $rc): $O"; saved; exit 1; }
ok "commit-board.sh: a restore that failed on try 1, then a good push: exit 0, pushed, the saved file removed"
# every named path skipped: exit 1; a real path with no changes: nothing to commit, exit 0
h6=$(g rev-parse HEAD); rc=0; O=$(cb "B: none" B.lanework/typo/index.md 2>&1) || rc=$?
[ "$rc" -eq 1 ] && grep -q 'none of the named paths is on disk or in HEAD; nothing committed' <<<"$O" && [ "$(g rev-parse HEAD)" = "$h6" ] || { echo "commit-board: every path skipped: want exit 1, got $rc: $O"; exit 1; }
rc=0; O=$(cb "B: same" "$CP" 2>&1) || rc=$?; [ "$rc" -eq 0 ] && [ "$O" = "nothing to commit" ] || { echo "commit-board: an unchanged real path: want exit 0, got $rc: $O"; exit 1; }
ok "commit-board.sh: every named path skipped exits 1 naming it; an existing unchanged path still prints nothing to commit, exit 0"
# a value-taking flag with no value, and post-comment.sh with no arguments: exit 2
PCM="$SK/work/scripts/post-comment.sh"
for c in "$FC b L t --body" "$MC b c L --model" "$PA b c --for" "$PCM b c --body" "$PCM"; do
  rc=0; O=$($c 2>&1) || rc=$?; [ "$rc" -eq 2 ] || { echo "'$c' with no value: want exit 2, got $rc: $O"; exit 1; }
done
ok "file-card.sh, move-card.sh, post-ask.sh and post-comment.sh exit 2 on a flag with no value; post-comment.sh with no arguments exits 2"
# a symlink in the tree is committed as the link, not its target
echo t1 > "$G/work/target.md"; g add target.md; g commit -q -m target; ln -s target.md "$G/work/link.md"
cb "B: link" link.md >/dev/null && [ "$(g ls-files -s link.md | cut -c1-6)" = 120000 ] && [ "$(g show --name-only --format= HEAD)" = link.md ] || { echo "commit-board: a symlink was not committed as a link"; g show --stat HEAD; exit 1; }
ok "commit-board.sh commits a symlink as the link (mode 120000), not its target"
h3=$(g rev-parse HEAD); echo j2 > "$G/work/$CP"
# the lock: held by a live pid, the second invocation waits; held by a dead pid, it is reclaimed
LK="$(cd "$G/work" && cd "$(gx rev-parse --git-common-dir)" && pwd -P)/lanework-commit-board.lock"
sleep 60 & HP=$!; mkdir "$LK"; echo "$HP" > "$LK/pid"
( cb "B: after the lock" "$CP" > "$T/cb-wait.txt" 2>&1; echo "exit $?" >> "$T/cb-wait.txt" ) & WP=$!
# poll for the wait line (load only delays it), then settle: the window in which a wrong commit would show before the negative checks
t0=$SECONDS
cbw_fail() { kill "$HP" "$WP" 2>/dev/null; echo "commit-board did not wait on a live lock ($1, after $((SECONDS - t0)) s):"; cat "$T/cb-wait.txt"; exit 1; }
waitfor 'grep -qF "held by pid $HP (" "$T/cb-wait.txt" 2>/dev/null' || cbw_fail "no wait line"
sleep 1; [ "$(g rev-parse HEAD)" = "$h3" ] && kill -0 "$WP" 2>/dev/null && ! grep -q '^exit ' "$T/cb-wait.txt" || cbw_fail "it went on past the wait line"
kill "$HP"; wait "$HP" 2>/dev/null || true; perl -e 'alarm 20; exec @ARGV' bash -c "while kill -0 $WP 2>/dev/null; do sleep 0.2; done" || { echo "commit-board hung after the holder died"; exit 1; }
grep -q '^exit 0$' "$T/cb-wait.txt" && [ "$(g log -1 --format=%s)" = "B: after the lock" ] && [ ! -e "$LK" ] || { echo "commit-board after a lock:"; cat "$T/cb-wait.txt"; exit 1; }
sh -c 'exit 0' & DPID=$!; wait "$DPID"; mkdir "$LK"; echo "$DPID" > "$LK/pid"; echo l > "$G/work/$CP"
perl -e 'alarm 20; exec @ARGV' bash -c "cd '$G/work' && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 '$CB' 'B: reclaimed' '$CP'" >/dev/null 2>&1 && [ "$(g log -1 --format=%s)" = "B: reclaimed" ] && [ ! -e "$LK" ] || { echo "commit-board did not reclaim a dead pid's lock"; exit 1; }
ok "commit-board.sh waits while the lock's pid is alive, then commits; a dead pid's lock is reclaimed; the lock is gone after"
# --push with nothing to commit but HEAD ahead of origin (a run SIGKILLed while its pre-push hook slept): pushes it
g reset -q --hard HEAD; g push -q origin main 2>/dev/null; rm -f "$PP" "$G/inpush4" "$G/hookpid"; echo r4 > "$G/work/$CP"
printf '#!/bin/bash\necho $$ > "%s/hookpid"; touch "%s/inpush4"; exec sleep 30\n' "$G" "$G" > "$PP"; chmod +x "$PP"
(cd "$G/work" && TMPDIR="$G/tmp" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 exec "$CB" --push "B: killed, then retried" "$CP") >/dev/null 2>&1 & KP=$!
perl -e 'alarm 60; exec @ARGV' bash -c "until [ -e '$G/inpush4' ]; do sleep 0.1; done" || { kill -KILL "$KP"; echo "the push never reached the hook"; exit 1; }
kill -KILL "$KP"; wait "$KP" 2>/dev/null || true; HK=$(cat "$G/hookpid"); kill -KILL "$HK" 2>/dev/null || true; rm -f "$PP"
perl -e 'alarm 60; exec @ARGV' bash -c "while kill -0 $HK 2>/dev/null; do sleep 0.1; done"; sleep 0.5
hk=$(g rev-parse HEAD); [ "$(g log -1 --format=%s)" = "B: killed, then retried" ] && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" != "$hk" ] || { echo "the killed run did not leave its commit unpushed"; exit 1; }
rc=0; O=$(cb --push "B: retry" "$CP" 2>&1) || rc=$?
[ "$rc" -eq 0 ] && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$hk" ] && [ "$(g rev-parse HEAD)" = "$hk" ] && ! grep -q 'nothing to commit' <<<"$O" \
  || { echo "commit-board --push after a killed push left its commit unpushed (rc $rc): $O"; exit 1; }
ok "commit-board.sh --push with nothing to commit but HEAD ahead of origin (an earlier run SIGKILLed mid-push): pushes it, exit 0"
# the same with origin refusing every push: exit 1 after 5 tries, naming the unpushed commit
echo r5 > "$G/work/$CP"; cb "B: unpushed" "$CP" >/dev/null; hu=$(g rev-parse HEAD)
printf '#!/bin/bash\nexit 1\n' > "$G/origin.git/hooks/pre-receive"; chmod +x "$G/origin.git/hooks/pre-receive"
rc=0; O=$(cb --push "B: refused retry" "$CP" 2>&1) || rc=$?; rm -f "$G/origin.git/hooks/pre-receive"
[ "$rc" -eq 1 ] && grep -q "push failed 5 times; ${hu:0:8}" <<<"$O" && [ "$(g rev-parse HEAD)" = "$hu" ] && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" != "$hu" ] \
  || { echo "commit-board --push of an earlier commit to an origin that refuses (rc $rc): $O"; exit 1; }
g push -q origin main 2>/dev/null
ok "commit-board.sh --push of an earlier unpushed commit that origin refuses: exit 1 after 5 tries, naming it, HEAD kept"
# the push bound: LANEWORK_PUSH_TIMEOUT=2, a pre-push hook that sleeps 30 in a child; the run ends at the bound, the hook's
# child gone, the commit kept and the cleanup run; a later --push lands it
mkdir -p "$G/tmp3"; rm -f "$G/sleeppid"; echo r6 > "$G/work/$CP"
printf '#!/bin/bash\nsleep 30 & echo $! > "%s/sleeppid"; wait\n' "$G" > "$PP"; chmod +x "$PP"
t0=$(date +%s); rc=0; O=$(cd "$G/work" && TMPDIR="$G/tmp3" LANEWORK_PUSH_TIMEOUT=2 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 perl -e 'alarm 45; exec @ARGV' "$CB" --push "B: bounded" "$CP" 2>&1) || rc=$?; t1=$(date +%s)
SP=$(cat "$G/sleeppid" 2>/dev/null || true); rm -f "$PP"; sleep 0.3
if [ -n "$SP" ] && kill -0 "$SP" 2>/dev/null; then kill "$SP"; echo "commit-board: the pre-push hook's child outlived the bound"; exit 1; fi
[ "$rc" -eq 1 ] && [ $((t1 - t0)) -lt 15 ] && [ -n "$SP" ] && grep -q "push timed out after 2 s; $(g rev-parse --short=8 HEAD) committed, not confirmed pushed" <<<"$O" && ! grep -q interrupted <<<"$O" \
  && [ "$(g log -1 --format=%s)" = "B: bounded" ] && [ -z "$(g status --porcelain -- "$CP")" ] && [ ! -e "$LK" ] && [ -z "$(ls "$G/tmp3")" ] \
  || { echo "commit-board: a push past LANEWORK_PUSH_TIMEOUT (rc $rc, $((t1 - t0)) s): $O"; g status --short; ls "$G/tmp3"; exit 1; }
hb=$(g rev-parse HEAD); cb --push "B: after the bound" "$CP" >/dev/null && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$hb" ] || { echo "commit-board: --push after a timed-out push did not land it"; exit 1; }
rc=0; (cd "$G/work" && LANEWORK_PUSH_TIMEOUT=x GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 "$CB" --push "B: bad bound" "$CP") >/dev/null 2>&1 || rc=$?; [ "$rc" -eq 2 ] || { echo "commit-board: a bad LANEWORK_PUSH_TIMEOUT: want exit 2, got $rc"; exit 1; }
ok "commit-board.sh: a push past LANEWORK_PUSH_TIMEOUT ends at the bound (exit 1, timed out, not confirmed pushed), the hook's child killed, the commit on HEAD, the index synced, lock and stage folder gone; the next --push lands it; a bad value exits 2"
# push.err unwritable (a pre-commit hook makes the stage folder read-only): a failed push, the commit taken back, no "interrupted"
mkdir -p "$G/tmp4"; echo r7 > "$G/work/$CP"; h7=$(g rev-parse HEAD)
printf '#!/bin/bash\nchmod a-w "%s/tmp4"/work-commit.*\n' "$G" > "$G/work/.git/hooks/pre-commit"; chmod +x "$G/work/.git/hooks/pre-commit"
rc=0; O=$(cd "$G/work" && TMPDIR="$G/tmp4" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 "$CB" --push "B: unwritable" "$CP" 2>&1) || rc=$?
rm -f "$G/work/.git/hooks/pre-commit"; chmod -R u+w "$G/tmp4"
[ "$rc" -eq 1 ] && [ "$(g rev-parse HEAD)" = "$h7" ] && ! grep -q interrupted <<<"$O" && grep -q 'git push output unavailable' <<<"$O" && [ ! -e "$LK" ] \
  || { echo "commit-board: an unwritable push.err (rc $rc): $O"; g log --oneline -2; exit 1; }
ok "commit-board.sh: push.err unwritable: a failed push (git push output unavailable), the commit taken back, HEAD as before, no interrupted line, the lock gone"
# the saved-file sweep: a dead pid's saved file from 2020 goes; one an hour old, and a live pid's from 2020, stay
sh -c 'exit 0' & DPID=$!; wait "$DPID"; SO="$G/work/.git/lanework-commit-board.saved.$DPID.oldold"; SN="$G/work/.git/lanework-commit-board.saved.$DPID.newnew"
sleep 60 & LPID=$!; SL="$G/work/.git/lanework-commit-board.saved.$LPID.livold"
: > "$SO"; : > "$SN"; : > "$SL"; touch -t 202001010000 "$SO" "$SL"; touch -t "$(date -v-1H +%Y%m%d%H%M.%S)" "$SN"
echo r8 > "$G/work/$CP"; rc=0; cb "B: swept" "$CP" >/dev/null || rc=$?; kill "$LPID"; wait "$LPID" 2>/dev/null || true
[ "$rc" -eq 0 ] && [ ! -e "$SO" ] && [ -e "$SN" ] && [ -e "$SL" ] || { echo "commit-board: the saved-file sweep (rc $rc): want only the dead pid's old one gone"; ls "$G/work/.git"; exit 1; }
rm -f "$SN" "$SL"
ok "commit-board.sh sweeps a dead pid's saved file over a day old and keeps one an hour old and a live pid's old one"
# the closing line after an owner's reset during a good push names the run's commit, not the owner's
echo r9 > "$G/work/$CP"; g push -q origin main 2>/dev/null
printf '#!/bin/bash\nunset GIT_DIR GIT_INDEX_FILE; git -C "%s/work" update-ref refs/heads/main HEAD^; rm -f "$0"; exit 0\n' "$G" > "$PP"; chmod +x "$PP"
O=$(cb --push "B: owner reset" "$CP" 2>/dev/null) || { echo "commit-board: a good push with an owner reset failed"; exit 1; }
hn=$(gx --git-dir="$G/origin.git" rev-parse main)
[ "$(tail -1 <<<"$O")" = "$(g log --oneline -1 "$hn")" ] && [ "$(gx --git-dir="$G/origin.git" log -1 --format=%s main)" = "B: owner reset" ] || { echo "commit-board: the closing line after an owner reset: $O"; exit 1; }
g reset -q --hard origin/main
ok "commit-board.sh: an owner's reset during a good push: the closing line names the run's commit, not the owner's"
# a push mapped to another branch (remote.origin.push), SIGTERM during it: "not confirmed pushed", never "not pushed"
g config remote.origin.push refs/heads/main:refs/heads/other; rm -f "$G/inpush7" "$G/go7"; echo r10 > "$G/work/$CP"
printf '#!/bin/bash\ntouch "%s/inpush7"; n=0; until [ -e "%s/go7" ] || [ $n -ge 100 ]; do sleep 0.1; n=$((n+1)); done; rm -f "$0"; exit 0\n' "$G" "$G" > "$PP"; chmod +x "$PP"
(cd "$G/work" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 exec "$CB" --push "B: mapped" "$CP") > "$G/term.out" 2>&1 & KP=$!
perl -e 'alarm 20; exec @ARGV' bash -c "until [ -e '$G/inpush7' ]; do sleep 0.1; done" || { kill -KILL "$KP"; echo "the mapped push never reached its hook"; cat "$G/term.out"; exit 1; }
kill -TERM "$KP"; sleep 0.3; touch "$G/go7"; rc=0; wait "$KP" || rc=$?; g config --unset remote.origin.push
[ "$rc" -eq 143 ] && [ "$(gx --git-dir="$G/origin.git" rev-parse other)" = "$(g rev-parse HEAD)" ] && grep -q "interrupted: $(g rev-parse --short=8 HEAD) committed, not confirmed pushed (origin/main does not hold it)" "$G/term.out" \
  && ! grep -q 'not pushed' "$G/term.out" || { echo "commit-board: SIGTERM during a push mapped to another branch (rc $rc):"; cat "$G/term.out"; exit 1; }
ok "commit-board.sh: SIGTERM during a push mapped to another branch: exit 143, it says not confirmed pushed, never not pushed"
# the owner's staged entries across a push-only first try: HEAD ahead of origin, the card staged at pown with HEAD's p1 on
# disk; the pre-push hook rejects every push and writes p2 to disk on its first call, so try 2 commits; after 5 the index is pown
g push -q origin main 2>/dev/null; rm -f "$PP" "$G/rw1"; echo p1 > "$G/work/$CP"; g commit -q -am "B: ahead"; hp=$(g rev-parse HEAD)
echo pown > "$G/work/$CP"; g add -- "$CP"; echo p1 > "$G/work/$CP"; sv0=$(saved)   # an earlier SIGKILL leg's saved file stays
printf '#!/bin/bash\n[ -e "%s/rw1" ] || { touch "%s/rw1"; echo p2 > "%s/work/%s"; }; exit 1\n' "$G" "$G" "$G" "$CP" > "$PP"; chmod +x "$PP"
rc=0; O=$(cb --push "B: push-only first" "$CP" 2>&1) || rc=$?; rm -f "$PP"
[ "$rc" -eq 1 ] && grep -q "push of ${hp:0:8} rejected (try 1 of 5)" <<<"$O" && grep -q 'push rejected (try 2 of 5)' <<<"$O" && grep -q 'the index restored to what was staged before the run' <<<"$O" \
  && [ "$(g show ":$CP")" = pown ] && ! g diff --quiet -- "$CP" && [ "$(cat "$G/work/$CP")" = p2 ] && [ "$(g rev-parse HEAD)" = "$hp" ] && [ "$(saved)" = "$sv0" ] \
  || { echo "commit-board: staged entries across a push-only first try (rc $rc, index $(g show ":$CP")): $O"; g status --short; exit 1; }
g reset -q -- "$CP"; g checkout -q -- "$CP"; g push -q origin main 2>/dev/null
ok "commit-board.sh: a push-only first try, then commits on the retries: the owner's staged entry is saved and put back, the message true"
# the bound's ceiling: above 86400 (alarm sets nothing from 1000000000 up) exits 2, no commit, no lock, the hook never run; 86400 pushes
printf '#!/bin/bash\ntouch "%s/ranhook"; exit 0\n' "$G" > "$PP"; chmod +x "$PP"; rm -f "$G/ranhook"; echo c1 > "$G/work/$CP"; hc=$(g rev-parse HEAD)
for v in 86401 100000000 99999999999; do
  rc=0; O=$(cd "$G/work" && LANEWORK_PUSH_TIMEOUT=$v GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 perl -e 'alarm 30; exec @ARGV' "$CB" --push "B: ceiling $v" "$CP" 2>&1) || rc=$?
  [ "$rc" -eq 2 ] && grep -q 'a whole number of seconds from 1 to 86400' <<<"$O" && [ "$(g rev-parse HEAD)" = "$hc" ] && [ ! -e "$G/ranhook" ] && [ ! -e "$LK" ] \
    || { echo "commit-board: LANEWORK_PUSH_TIMEOUT=$v: want exit 2, nothing run (rc $rc): $O"; exit 1; }
done
rc=0; O=$(cd "$G/work" && LANEWORK_PUSH_TIMEOUT=86400 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 perl -e 'alarm 30; exec @ARGV' "$CB" --push "B: ceiling 86400" "$CP" 2>&1) || rc=$?; rm -f "$PP"
[ "$rc" -eq 0 ] && [ -e "$G/ranhook" ] && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] || { echo "commit-board: LANEWORK_PUSH_TIMEOUT=86400 (rc $rc): $O"; exit 1; }
ok "commit-board.sh: LANEWORK_PUSH_TIMEOUT above 86400 (86401, 100000000, 99999999999) exits 2, nothing committed or run, no lock; 86400 pushes"
# signals to the push wrapper (the hook's grandparent, found by pid; never a group): TERM, HUP, INT each end the push and the
# hook's foreground sleep at once, and the retry pushes. Launched with INT at its default (a background job ignores it)
for sig in TERM HUP INT; do
  rm -f "$G/fw1" "$G/hookppid" "$G/sleeppid"; echo "f$sig" > "$G/work/$CP"
  printf '#!/bin/bash\n[ -e "%s/fw1" ] && exit 0; touch "%s/fw1"; echo $PPID > "%s/hookppid"; bash -c '\''echo $$ > "$1"; exec sleep 30'\'' _ "%s/sleeppid"\n' "$G" "$G" "$G" "$G" > "$PP"; chmod +x "$PP"
  (cd "$G/work" && LANEWORK_PUSH_TIMEOUT=60 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 exec perl -e '$SIG{INT} = "DEFAULT"; exec @ARGV' "$CB" --push "B: forwarded $sig" "$CP") > "$G/fw.out" 2>&1 & KP=$!
  perl -e 'alarm 20; exec @ARGV' bash -c "until [ -s '$G/sleeppid' ]; do sleep 0.1; done" || { kill -KILL "$KP"; echo "the forwarded push never reached its sleep"; cat "$G/fw.out"; exit 1; }
  SP=$(cat "$G/sleeppid"); WP=$(ps -o ppid= -p "$(cat "$G/hookppid")" | tr -d ' ')
  case "$(ps -o comm= -p "$WP")" in *perl*) ;; *) kill -KILL "$KP" "$SP"; echo "the hook's grandparent $WP is not the perl wrapper"; exit 1 ;; esac
  t0=$(date +%s); kill -"$sig" "$WP"
  perl -e 'alarm 30; exec @ARGV' bash -c "while kill -0 $KP 2>/dev/null; do sleep 0.1; done" || true; t1=$(date +%s)
  if kill -0 "$KP" 2>/dev/null; then kill -KILL "$KP" "$SP" 2>/dev/null; echo "commit-board: $sig to the push wrapper did not end the run"; cat "$G/fw.out"; exit 1; fi
  rc=0; wait "$KP" || rc=$?
  if kill -0 "$SP" 2>/dev/null; then kill -KILL "$SP"; echo "commit-board: $sig to the push wrapper left the hook's sleep running"; exit 1; fi
  [ "$rc" -eq 0 ] && [ $((t1 - t0)) -lt 15 ] && ! grep -q 'timed out' "$G/fw.out" && grep -q 'push rejected (try 1 of 5)' "$G/fw.out" && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] \
    || { echo "commit-board: $sig to the push wrapper (rc $rc, $((t1 - t0)) s):"; cat "$G/fw.out"; exit 1; }
done
rm -f "$PP"
ok "commit-board.sh: TERM, HUP and INT to the push wrapper end the push and the hook's sleep at once (no timeout), and the retry pushes"
# a git that itself exits 124 on its first push reads as a rejected push, never a timeout
WB3="$G/wbin3"; mkdir -p "$WB3"; rm -f "$G/g124"; echo g124 > "$G/work/$CP"
printf '#!/bin/bash\nif [ "$1" = push ] && [ ! -e "%s/g124" ]; then touch "%s/g124"; exit 124; fi\nexec "%s" "$@"\n' "$G" "$G" "$RG" > "$WB3/git"; chmod +x "$WB3/git"
rc=0; O=$(cd "$G/work" && PATH="$WB3:$PATH" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 "$CB" --push "B: git 124" "$CP" 2>&1) || rc=$?
[ "$rc" -eq 0 ] && [ -e "$G/g124" ] && grep -q 'push rejected (try 1 of 5)' <<<"$O" && ! grep -q 'timed out' <<<"$O" && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] \
  || { echo "commit-board: a git push exiting 124 (rc $rc): $O"; exit 1; }
ok "commit-board.sh: a git push that itself exits 124 is a rejected push (retried, pushed), not a timeout"
# the cleanup's rm is not fatal: a pre-push hook makes the git dir read-only, so the lock and saved file cannot go; exit 0, pushed
echo ro > "$G/work/$CP"; printf '#!/bin/bash\nchmod a-w "%s/work/.git"\n' "$G" > "$PP"; chmod +x "$PP"
rc=0; O=$(cb --push "B: read-only git dir" "$CP" 2>&1) || rc=$?
chmod u+w "$G/work/.git"; rm -f "$PP"; ro=$([ -e "$LK" ] && echo lock; saved); rm -rf "$LK"; rm -f "$G/work/.git"/lanework-commit-board.saved.*
[ "$rc" -eq 0 ] && [ -n "$ro" ] && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] && [ "$(g log -1 --format=%s)" = "B: read-only git dir" ] \
  || { echo "commit-board: a cleanup rm that fails (rc $rc, left: $ro): $O"; exit 1; }
ok "commit-board.sh: a cleanup whose rm fails (the git dir read-only) still exits 0 with the commit on origin"
# no terminal for the push: under a pty (script), a pre-push hook cannot open /dev/tty, and the push lands
rm -f "$G/ttyres" "$G/ttyrc"; echo tty > "$G/work/$CP"
printf '#!/bin/bash\nif ( exec 3<>/dev/tty ) 2>/dev/null; then echo tty-open; else echo tty-closed; fi > "%s/ttyres"\n' "$G" > "$PP"; chmod +x "$PP"
(cd "$G/work" && GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 perl -e 'alarm 60; exec @ARGV' script -q /dev/null bash -c '"$1" --push "B: no tty" "$2"; echo $? > "$3"' _ "$CB" "$CP" "$G/ttyrc") < /dev/null > "$G/tty.out" 2>&1 || true
rm -f "$PP"
[ "$(cat "$G/ttyres" 2>/dev/null)" = tty-closed ] && [ "$(cat "$G/ttyrc" 2>/dev/null)" = 0 ] && [ "$(gx --git-dir="$G/origin.git" rev-parse main)" = "$(g rev-parse HEAD)" ] && [ "$(g log -1 --format=%s)" = "B: no tty" ] \
  || { echo "commit-board: the push under a pty (hook: $(cat "$G/ttyres" 2>/dev/null), rc $(cat "$G/ttyrc" 2>/dev/null)):"; cat "$G/tty.out"; exit 1; }
ok "commit-board.sh: under a pty the push has no terminal (a pre-push hook cannot open /dev/tty), and it lands"
}

sec_headers() {
# work: headers card. move-card.sh posts --comment only after every refusal, and passes a lost lease from post-comment.sh through as exit 3;
# lint-ask.sh sends its unreadable-file message to stderr and fails an ask of exactly 80 words
needs fixture_pipeline
MC="$SK/work/scripts/move-card.sh"   # as the board-write section sets it
HM="$T/HdrWork.lanework"; cp -R "$P" "$HM"; cp -R "$VAL" "$HM/.schema"
HMI=$(dirname "$(lane_of "$HM" Ideas)"); HMA=$(dirname "$(lane_of "$HM" Active)")
HC1=feed0000-0000-4000-8000-000000000001; mkdir -p "$HMI/$HC1"
printf 'no frontmatter here\n' > "$HMI/$HC1/index.md"; printf 'A note.\n' > "$T/hm-c.md"
rc=0; O=$(env -u CLAUDE_CODE_SESSION_ID "$MC" "$HM" "${HC1:0:8}" Active --model smoke --comment "$T/hm-c.md" 2>&1) || rc=$?
[ "$rc" -eq 1 ] && grep -q 'no frontmatter; nothing written' <<<"$O" && [ ! -e "$HMI/$HC1/comments" ] && [ -f "$HMI/$HC1/index.md" ] && [ ! -e "$HMA/$HC1" ] \
  || { echo "move-card --comment on a card with no frontmatter (rc $rc): want exit 1 and no comment left: $O"; ls -R "$HMI/$HC1"; exit 1; }
ok "move-card.sh --comment: a card with no frontmatter is refused with the comment not posted (before the fix, one comment was left)"
HMS="$T/hm-skills"; cp -R "$SK" "$HMS"; HC2=beef0000-0000-4000-8000-000000000002; mkdir -p "$HMI/$HC2"
printf -- '---\nschema: 1\nkind: card\ntitle: "Lease race"\norder: 2048\ncreated: {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' > "$HMI/$HC2/index.md"
printf '#!/bin/bash\nn="$0.calls"; c=$(cat "$n" 2>/dev/null || echo 0); echo $((c+1)) > "$n"; [ "$c" -eq 0 ] && exit 4; exit 3\n' > "$HMS/lanework/scripts/lease.sh"; chmod +x "$HMS/lanework/scripts/lease.sh"
rc=0; O=$(CLAUDE_CODE_SESSION_ID=s-hm-test "$HMS/work/scripts/move-card.sh" "$HM" "${HC2:0:8}" Active --model smoke --comment "$T/hm-c.md" 2>&1) || rc=$?
[ "$rc" -eq 3 ] && grep -q 'move-card.sh: this session.s lease on beef0000 is lost' <<<"$O" && [ -d "$HMI/$HC2" ] && [ ! -e "$HMI/$HC2/comments" ] \
  || { echo "move-card --comment, lease lost at the comment (rc $rc): want exit 3 and the card not moved: $O"; exit 1; }
ok "move-card.sh --comment: a lease lost between the move's check and the comment's exits 3 with its own line, the card unmoved (before the fix, exit 1 'the comment was refused')"
rc=0; O=$("$SK/work/scripts/lint-ask.sh" "$T/no-such-ask.md" 2>/dev/null) || rc=$?
[ "$rc" -eq 2 ] && [ -z "$O" ] || { echo "lint-ask, an unreadable file: want exit 2 and nothing on stdout (rc $rc): $O"; exit 1; }
rc=0; O=$("$SK/work/scripts/lint-ask.sh" "$T/no-such-ask.md" 2>&1 >/dev/null) || rc=$?
[ "$rc" -eq 2 ] && [ "$O" = "lint-ask.sh: no such file: $T/no-such-ask.md" ] || { echo "lint-ask, an unreadable file: want the message on stderr (rc $rc): $O"; exit 1; }
{ printf 'Which engine?'; for _ in $(seq 1 78); do printf ' word'; done; printf '\n'; } > "$T/ask-80.body"
{ printf 'Which engine?'; for _ in $(seq 1 77); do printf ' word'; done; printf '\n'; } > "$T/ask-79.body"
[ "$(wc -w < "$T/ask-80.body" | tr -d ' ')" -eq 80 ] || { echo "ask-80 fixture is not 80 words"; exit 1; }
for n in 80 79; do { printf -- '---\nschema: 1\nkind: comment\nask: {for: anyone}\n---\n'; cat "$T/ask-$n.body"; } > "$T/ask-$n.md"; done
HG130="$T/Hdr130.lanework"; mkguide "$HG130" 130
rc=0; O=$("$SK/work/scripts/lint-ask.sh" "$T/ask-80.md" "$HG130") || rc=$?
[ "$rc" -eq 1 ] && grep -q '^80 words; a question.s body stays under 80' <<<"$O" || { echo "lint-ask, an 80-word ask: want exit 1 (rc $rc): $O"; exit 1; }
O=$("$SK/work/scripts/lint-ask.sh" "$T/ask-79.md" "$HG130") && [ -z "$O" ] || { echo "lint-ask, a 79-word ask failed: $O"; exit 1; }
ok "lint-ask.sh: an unreadable file prints 'lint-ask.sh: no such file: <f>' on stderr only, exit 2; an ask of exactly 80 words fails, 79 passes (before the fix: stdout message, 80 passed)"
}

sec_release_gate() {
# release gate (advisory): the Skills Pipeline board's guide and schema newer than the stamp is a note, never a failure
S=$({ grep -o -E 'lanework-agent-guide v[0-9]+' "$ROOT/CLAUDE.md" || true; }); SV=$({ grep -o -E 'lanework-schema v[0-9]+' "$ROOT/CLAUDE.md" || true; })   # the stamp, as the versions section reads it
BG=$(head -1 "$VAL/../CLAUDE.md" | grep -o -E 'lanework-agent-guide v[0-9]+' | grep -o -E '[0-9]+$' || true)
BS=$(head -1 "$VAL/VERSION" | tr -d '\r' | grep -o -E 'lanework-schema v[0-9]+ *$' | grep -o -E '[0-9]+' || true)
if [ -z "$BG" ] || [ -z "$BS" ]; then
  echo "note: can't read the board's guide or schema version; check the stamp ($S, $SV) against the board by hand"
  ok "the board's guide and schema version are unreadable: advisory note, not a failure"
elif [ "$BG" -gt "${S##*v}" ] || [ "$BS" -gt "${SV##*v}" ]; then
  echo "note: the board is ahead of the stamp (guide v$BG, schema v$BS; stamp guide v${S##*v}, schema v${SV##*v}): read every skill against it, fix the drift, then bump the stamp in CLAUDE.md"
  ok "the board (guide v$BG, schema v$BS) is ahead of the stamp ($S, $SV): advisory note, not a failure"
else
  ok "the stamp ($S, $SV) is not behind the board's guide v$BG and schema v$BS"
fi

# release.sh warns, never stops, when the board's guide or schema is ahead of the stamp: a scratch repo on a branch
# other than main, so the run ends at its first hard check ("not on main") whether or not it warned
R="$T/release-warn"; mkdir -p "$R/scripts" "$R/Boards/Skills Pipeline.lanework/.schema"; cp "$ROOT/scripts/release.sh" "$R/scripts/"
printf 'stamp: lanework-agent-guide v10, lanework-schema v1\n' > "$R/CLAUDE.md"
printf '<!-- lanework-agent-guide v11 - app guide -->\n' > "$R/Boards/Skills Pipeline.lanework/CLAUDE.md"; printf 'lanework-schema v1\n' > "$R/Boards/Skills Pipeline.lanework/.schema/VERSION"
git -C "$R" init -q -b scratch && git -C "$R" add -A && git -C "$R" -c user.name=smoke -c user.email=smoke@example.com commit -q -m seed
rw() { (cd "$R" && scripts/release.sh 9.9.9 --dry-run 2>&1 >/dev/null; echo "exit $?"); }
W=$(rw); WC=$(grep -c 'warning: the board in' <<<"$W" || true)
[ "$WC" -eq 2 ] && grep -q 'guide v11, schema v1; stamp guide v10, schema v1' <<<"$W" && grep -q 'not on main' <<<"$W" && grep -q '^exit 1$' <<<"$W" || { echo "release.sh should warn for the working tree and HEAD, then stop at its own check: $W"; exit 1; }
printf 'stamp: lanework-agent-guide v11, lanework-schema v1\n' > "$R/CLAUDE.md"
W=$(rw); { ! grep -q warning <<<"$W" && grep -q 'not on main' <<<"$W" && grep -q '^exit 1$' <<<"$W"; } || { echo "release.sh should not warn when the stamp is current: $W"; exit 1; }
# the board's healer ahead of heal-board.py's HEAL_VERSION: the same warning, its own line; at the same version, none
RH="$R/Boards/Skills Pipeline.lanework/.schema/bin/lanework-heal.py"; mkdir -p "$R/skills/lanework/scripts" "$(dirname "$RH")"; printf 'HEAL_VERSION = 6\n' > "$R/skills/lanework/scripts/heal-board.py"
rcommit() { git -C "$R" add -A && git -C "$R" -c user.name=smoke -c user.email=smoke@example.com commit -q -m "$1"; }
printf '#!/usr/bin/env python3\n# lanework-heal v7\n' > "$RH"; rcommit heal7
W=$(rw); [ "$(grep -c "warning: the board's healer in" <<<"$W" || true)" -eq 2 ] && grep -q "at heal v7, ahead of heal-board.py's v6" <<<"$W" && grep -q 'not on main' <<<"$W" && grep -q '^exit 1$' <<<"$W" \
  || { echo "release.sh should warn for a board healer ahead of HEAL_VERSION (working tree and HEAD), then stop at its own check: $W"; exit 1; }
printf '#!/usr/bin/env python3\n# lanework-heal v6\n' > "$RH"; rcommit heal6
W=$(rw); { ! grep -q warning <<<"$W" && grep -q 'not on main' <<<"$W" && grep -q '^exit 1$' <<<"$W"; } || { echo "release.sh should not warn when the board's healer is at HEAL_VERSION: $W"; exit 1; }
printf '#!/usr/bin/env python3\r\n# lanework-heal v7\r\n' > "$RH"; rcommit heal7crlf
W=$(rw); [ "$(grep -c "warning: the board's healer in" <<<"$W" || true)" -eq 2 ] && grep -q "at heal v7, ahead of heal-board.py's v6" <<<"$W" || { echo "release.sh should read a CRLF line 2 and warn for v7: $W"; exit 1; }
# a missing board folder, or a board CLAUDE.md missing from HEAD, is no reason for the advisory block to stop the script
git -C "$R" rm -q -r --cached "Boards" >/dev/null && git -C "$R" -c user.name=smoke -c user.email=smoke@example.com commit -q -m unboard && rm -rf "${R:?}/Boards"
W=$(rw); { ! grep -q -i 'warning\|line [0-9]' <<<"$W" && grep -q 'not on main' <<<"$W" && grep -q '^exit 1$' <<<"$W"; } || { echo "release.sh should reach its own check with no board folder: $W"; exit 1; }
rm -f "$R/CLAUDE.md"; W=$(rw); { ! grep -q -i 'warning\|line [0-9]\|No such' <<<"$W" && grep -q 'not on main' <<<"$W" && grep -q '^exit 1$' <<<"$W"; } || { echo "release.sh should reach its own check with no CLAUDE.md: $W"; exit 1; }
ok "release.sh warns (working tree and HEAD) when the board is ahead of the stamp or its healer ahead of HEAL_VERSION, stays quiet when not, and exits the same either way"
}

sec_cite_as() {
# cite-as: the filing scripts mint a citation and write a bare title; the throwaway boards state their stamp
needs fixture_plan_session
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/cq.md"; printf 'Sync is free.\n' > "$T/cr.md"; printf 'Where does the engine run?\n' > "$T/ct.md"
cq() { "$SK/discovery/scripts/file-question.sh" "$1" "$2" --round 1 --body "$T/cq.md" --model smoke 2>&1; }
cc() { head -1 <<<"$1" | sed 's#.*/##'; }
CA="$T/CiteA Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$CA" --model smoke >/dev/null; mkguide "$CA" 130; mkguide "$CA" 130
CO1=$(cq "$CA" "Pricing"); CO2=$(cq "$CA" "Engine: placement"); CQ1=$(cc "$CO1"); CQ2=$(cc "$CO2")
CF1=$(ls "$CA"/*/"$CQ1"/index.md); CF2=$(ls "$CA"/*/"$CQ2"/index.md)
{ grep -qx 'cite-as: Q1' "$CF1" && grep -qx 'title: "Pricing"' "$CF1" && grep -qx 'cite-as: Q2' "$CF2" && grep -qxF 'title: "Engine: placement"' "$CF2" \
  && grep -qx 'cite Q1' <<<"$CO1" && grep -qx 'cite Q2' <<<"$CO2" && ! grep -q 'lint-ask warning' <<<"$CO1$CO2"; } || { echo "questions not minted Q1, Q2 with bare titles:"; echo "$CO1"; head -8 "$CF1" "$CF2"; exit 1; }
CR1=$("$SK/discovery/scripts/file-record.sh" "$CA" "$CQ1" --record ADR --title "Sync engine" --body "$T/cr.md" --model smoke)
CR2=$("$SK/discovery/scripts/file-record.sh" "$CA" "$CQ1" --record ADR --title "Sync cache" --body "$T/cr.md" --supersedes "$(cc "$CR1")" --model smoke)
CR3=$("$SK/discovery/scripts/file-record.sh" "$CA" "$CQ1" --record PDR --title "Sync is free" --body "$T/cr.md" --model smoke)
RF1=$(ls "$CA"/*/"$(cc "$CR1")"/index.md); RF2=$(ls "$CA"/*/"$(cc "$CR2")"/index.md); RF3=$(ls "$CA"/*/"$(cc "$CR3")"/index.md)
{ grep -qx 'cite-as: ADR1' "$RF1" && grep -qx 'title: "Sync engine"' "$RF1" && grep -qx 'cite-as: ADR2' "$RF2" && grep -qx 'cite-as: PDR1' "$RF3" && grep -qx 'title: "Sync is free"' "$RF3" \
  && grep -qx 'cite ADR1' <<<"$CR1" && grep -qx 'cite PDR1' <<<"$CR3" && [ "$(ls "$(dirname "$RF2")"/relations/*/index.md | wc -l | tr -d ' ')" -eq 1 ]; } || { echo "records not minted ADR1, ADR2, PDR1:"; head -9 "$RF1" "$RF2" "$RF3"; exit 1; }
[ "$(grep -h '^cite-as:' "$CA"/*/*/index.md | wc -l | tr -d ' ')" -eq 5 ] && [ -z "$(grep -h '^cite-as:' "$CA"/*/*/index.md | sort | uniq -d)" ] || { echo "citations not five and distinct"; exit 1; }
CP="$T/CiteA Plan.lanework"; "$PS/found-plan-board.sh" "$CP" --model smoke >/dev/null; mkguide "$CP" 130; mkguide "$CP" 130
CT1=$("$PS/file-ticket.sh" "$CP" "Engine: placement" --type grilling --body "$T/ct.md" --model smoke); CT2=$("$PS/file-ticket.sh" "$CP" "Rate limits" --type research --body "$T/ct.md" --model smoke)
TF1=$(ls "$CP"/*/"$(cc "$CT1")"/index.md); TF2=$(ls "$CP"/*/"$(cc "$CT2")"/index.md)
{ grep -qx 'cite-as: T1' "$TF1" && grep -qxF 'title: "Engine: placement"' "$TF1" && grep -qx 'cite-as: T2' "$TF2" && grep -qx 'title: "Rate limits"' "$TF2" && grep -qx 'T1 -> Frontier' <<<"$CT1"; } || { echo "tickets not minted T1, T2 with bare titles:"; echo "$CT1"; head -8 "$TF1"; exit 1; }
validate "$CA" >/dev/null; validate "$CP" >/dev/null; ok "cite mint: file-question, file-record and file-ticket write cite-as (Q1 Q2, ADR1 ADR2 PDR1, T1 T2) with a bare title and print it; --supersedes still works; both boards validate with five distinct citations"
# cite-as: a number is never reissued: a trashed card's, a trashed lane's, or a legacy title prefix's
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/cq.md"
cq() { "$SK/discovery/scripts/file-question.sh" "$1" "$2" --round 1 --body "$T/cq.md" --model smoke 2>&1; }
cc() { head -1 <<<"$1" | sed 's#.*/##'; }
cite_of_card() { sed -n 's/^cite-as: //p' "$(ls "$1"/*/"$2"/index.md "$1"/.trash/"$2"/index.md "$1"/.trash/*/"$2"/index.md 2>/dev/null | head -1)"; }
CB="$T/CiteB Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$CB" --model smoke >/dev/null; mkguide "$CB" 130; mkguide "$CB" 130
BQ1=$(cc "$(cq "$CB" one)"); BQ2=$(cc "$(cq "$CB" two)")
mkdir -p "$CB/.trash"; mv "$(ls -d "$CB"/*/"$BQ2")" "$CB/.trash/"
BO3=$(cq "$CB" three); BQ3=$(cc "$BO3")
[ "$(cite_of_card "$CB" "$BQ3")" = Q3 ] && grep -qx 'cite Q3' <<<"$BO3" || { echo "a flat-trashed Q2 was reissued:"; echo "$BO3"; exit 1; }
BL=$(uuidgen | tr A-Z a-z); mkdir -p "$CB/.trash/$BL"
printf -- '---\nschema: 1\nkind: lane\ntitle: "Gone"\norder: 9000\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n---\n' > "$CB/.trash/$BL/index.md"
mv "$(ls -d "$CB"/*/"$BQ3")" "$CB/.trash/$BL/"
BO4=$(cq "$CB" four); [ "$(cite_of_card "$CB" "$(cc "$BO4")")" = Q4 ] || { echo "a card in a trashed lane was reissued:"; echo "$BO4"; exit 1; }
BL2=$(uuidgen | tr A-Z a-z); ASKED=$(dirname "$(ls -d "$CB"/*/"$BQ1")"); mkdir -p "$ASKED/$BL2"
printf -- '---\nschema: 1\nkind: card\ntitle: "Q7: old"\norder: 9000\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n---\nlegacy\n' > "$ASKED/$BL2/index.md"
BL3=$(uuidgen | tr A-Z a-z); mkdir -p "$ASKED/$BL3"   # a title with no cite-as whose Q40: does not open it: must not count
printf -- '---\nschema: 1\nkind: card\ntitle: "See Q40: not a prefix"\norder: 9100\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n---\nnot a legacy prefix\n' > "$ASKED/$BL3/index.md"
BO8=$(cq "$CB" eight); [ "$(cite_of_card "$CB" "$(cc "$BO8")")" = Q8 ] || { echo "a legacy Q7: title did not count:"; echo "$BO8"; exit 1; }
( . "$SK/lanework/scripts/lib.sh"
  [ "$(next_cite "$CB" Q)" = Q9 ] && [ "$(next_cite "$CB" ADR)" = ADR1 ] && [ "$(next_cite "$CB" T)" = T1 ] || { echo "next_cite: Q=$(next_cite "$CB" Q) ADR=$(next_cite "$CB" ADR) T=$(next_cite "$CB" T)"; exit 1; }
  [ "$(cite_of "$ASKED/$BL2/index.md")" = "" ] && [ "$(card_ref "$ASKED/$BL2/index.md")" = "Q7: old" ] && [ "$(cite_of "$(ls "$CB"/*/"$BQ1"/index.md)")" = Q1 ] && [ "$(card_ref "$(ls "$CB"/*/"$BQ1"/index.md)")" = Q1 ] \
    || { echo "cite_of/card_ref wrong"; exit 1; }
  printf -- '---\nschema: 1\nkind: card\ntitle: "A [x] \\\\ b"\n---\n' > "$T/ref.md"; [ "$(card_ref "$T/ref.md")" = 'A \[x\] \\ b' ] || { echo "card_ref did not escape: $(card_ref "$T/ref.md")"; exit 1; } )
validate "$CB" >/dev/null; ok "cite trash and legacy scan: a flat-trashed Q2 and a Q3 in a trashed lane are not reissued, a legacy Q7: title makes the next Q8 while a See Q40: title is not counted; next_cite counts per prefix, cite_of and card_ref read the key, else the escaped title"
# cite-as: links and listings use the citation
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/cq.md"; printf 'Sync is free.\n' > "$T/cr.md"; printf 'Where does the engine run?\n' > "$T/ct.md"
cc() { head -1 <<<"$1" | sed 's#.*/##'; }
CL="$T/CiteD Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$CL" --model smoke >/dev/null; mkguide "$CL" 130; mkguide "$CL" 130; LBID=$(sed -n 's/^id: //p' "$CL/index.md")
LQ=$(cc "$("$SK/discovery/scripts/file-question.sh" "$CL" "Pricing" --round 1 --body "$T/cq.md" --model smoke 2>&1)")
LR=$(cc "$("$SK/discovery/scripts/file-record.sh" "$CL" "$LQ" --record ADR --title "Sync engine" --body "$T/cr.md" --model smoke)")
[ "$(awk '/^---$/ { n++; next } n == 2 && NF { print; exit }' "$CL"/*/"$LR"/index.md)" = "Question: [Q1](lanework://$LBID/$LQ)" ] || { echo "record line 1 does not link [Q1]"; exit 1; }
RB=$("$SK/lanework/scripts/read-board.sh" "$CL"); grep -qE "^   [0-9.]+ +Q1: Pricing  \[${LQ:0:8}\]$" <<<"$RB" || { echo "read-board.sh does not print Q1 before the title:"; echo "$RB"; exit 1; }
CP="$T/CiteD Plan.lanework"; "$PS/found-plan-board.sh" "$CP" --model smoke >/dev/null; mkguide "$CP" 130; mkguide "$CP" 130; PBID=$(sed -n 's/^id: //p' "$CP/index.md")
LT1=$(cc "$("$PS/file-ticket.sh" "$CP" "Engine: placement" --type grilling --body "$T/ct.md" --model smoke)"); LT2=$(cc "$("$PS/file-ticket.sh" "$CP" "Rate limits" --type research --body "$T/ct.md" --model smoke)")
LT3=$(cc "$("$PS/file-ticket.sh" "$CP" "Both" --type task --body "$T/ct.md" --depends "lanework://$PBID/$LT1" --depends "lanework://$PBID/$LT2" --model smoke)")
{ grep -qxF "to: lanework://$PBID/$LT1" "$CP"/*/"$LT3"/relations/*/index.md && grep -qxF "to: lanework://$PBID/$LT2" "$CP"/*/"$LT3"/relations/*/index.md; } || { echo "dependencies are not two depends-on relations:"; cat "$CP"/*/"$LT3"/relations/*/index.md; exit 1; }
FO=$("$PS/frontier.sh" "$CP" 2>"$T/cdrift.txt")
{ grep -qxF "T1: Engine: placement  [${LT1:0:8}](lanework://$PBID/$LT1)" <<<"$FO" && grep -qxF "T3: Both  [${LT3:0:8}](lanework://$PBID/$LT3)" <<<"$FO" && grep -qxF '    waits on T1 (Frontier)' <<<"$FO" && [ ! -s "$T/cdrift.txt" ]; } || { echo "frontier.sh does not show the citation:"; echo "$FO"; cat "$T/cdrift.txt"; exit 1; }
# a Blocked ticket moved to Frontier by hand while its dependencies are open: the drift warning names the citation
mv "$(ls -d "$CP"/*/"$LT3")" "$(dirname "$(ls -d "$CP"/*/"$LT1")")/"; "$PS/frontier.sh" "$CP" >/dev/null 2>"$T/cdrift.txt"
grep -qxF 'frontier.sh: drift: T3 is on the Frontier with a dependency open: T1 (Frontier) T2 (Frontier)' "$T/cdrift.txt" || { echo "frontier.sh warning does not name the citations:"; cat "$T/cdrift.txt"; exit 1; }
# the order is the tickets' numbers, never the relation folders': T3's two relation folders renamed so either one sorts first, the same line
CRD="$(ls -d "$CP"/*/"$LT3")/relations"
for flip in 0 1; do
  for f in "$CRD"/*/index.md; do case "$(grep '^to: ' "$f")" in *"/$LT1") n=1 ;; *) n=2 ;; esac; [ "$flip" = 0 ] || n=$((3 - n)); mv "$(dirname "$f")" "$CRD/tmp-$n"; done
  mv "$CRD/tmp-1" "$CRD/00000000-0000-4000-8000-00000000000a"; mv "$CRD/tmp-2" "$CRD/ffffffff-0000-4000-8000-00000000000b"
  [ "$(grep -l "^to: .*/$LT1\$" "$CRD"/*/index.md)" = "$CRD/$([ "$flip" = 0 ] && echo 00000000-0000-4000-8000-00000000000a || echo ffffffff-0000-4000-8000-00000000000b)/index.md" ] || { echo "cite order: folder rename $flip did not land"; exit 1; }
  "$PS/frontier.sh" "$CP" >/dev/null 2>"$T/cdrift.txt"
  grep -qxF 'frontier.sh: drift: T3 is on the Frontier with a dependency open: T1 (Frontier) T2 (Frontier)' "$T/cdrift.txt" || { echo "frontier.sh dependency order follows the relation folders (flip $flip):"; cat "$T/cdrift.txt"; exit 1; }
done
ok "cite links: dependencies are depends-on relations to the full links, a record's first line is [Q1](…); frontier.sh and read-board.sh print the citation before the title, and its listing and drift warning name the citation"
# cite-as: resolving a ticket with a bare title names the citation, not the title
printf 'Where does the engine run?\n' > "$T/ct.md"; printf '**2026-11-17**: Done.\n' > "$T/cres.md"
cc() { head -1 <<<"$1" | sed 's#.*/##'; }
CP="$T/CiteE Plan.lanework"; "$PS/found-plan-board.sh" "$CP" --model smoke >/dev/null; mkguide "$CP" 130; mkguide "$CP" 130; PBID=$(sed -n 's/^id: //p' "$CP/index.md")
ET1=$(cc "$("$PS/file-ticket.sh" "$CP" "Engine: placement" --type grilling --body "$T/ct.md" --model smoke)")
ET2=$(cc "$("$PS/file-ticket.sh" "$CP" "Wire: both" --type task --body "$T/ct.md" --depends "lanework://$PBID/$ET1" --model smoke)")
ET3=$(cc "$("$PS/file-ticket.sh" "$CP" "Third, no colon" --type task --body "$T/ct.md" --depends "lanework://$PBID/$ET1" --model smoke)")
# T2 and T3 are written as a v117 board holds them: a bare title and the key (this case is resolve-ticket.sh's, not file-ticket.sh's)
for e in "$ET2|T2|Wire: both" "$ET3|T3|Third, no colon"; do
  IFS='|' read -r id ci ti <<<"$e"; perl -pi -e 's/^title: ".*"$/title: "'"$ti"'"\ncite-as: '"$ci"'/' "$(ls "$CP"/*/"$id"/index.md)"
done
grep -qx 'cite-as: T2' "$(ls "$CP"/*/"$ET2"/index.md)" && grep -qx 'title: "Wire: both"' "$(ls "$CP"/*/"$ET2"/index.md)" || { echo "fixture not written"; exit 1; }
PE "$PS/claim-ticket.sh" "$CP" "$ET1" --model smoke >/dev/null
RO=$(PE "$PS/resolve-ticket.sh" "$CP" "$ET1" --resolution "$T/cres.md" --model smoke)
{ grep -qx 'unblocked T2' <<<"$RO" && grep -qx 'unblocked T3' <<<"$RO" && ! grep -q -e 'Wire' -e 'Third' <<<"$RO"; } || { echo "resolve-ticket.sh did not name the citations:"; echo "$RO"; exit 1; }
validate "$CP" >/dev/null; ok "cite resolve unblocked: resolving T1 prints unblocked T2 and unblocked T3 for bare titles (one with a colon), never the title"
# cite-as: a zero-padded number is decimal, and a prefix counts only its own cards
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/cq.md"
cc() { head -1 <<<"$1" | sed 's#.*/##'; }
cardwith() {  # cardwith <board> <lane card path> <title> [cite-as]: a hand-written card
  mkdir -p "$2"; { printf -- '---\nschema: 1\nkind: card\ntitle: "%s"\n' "$3"; [ -z "${4:-}" ] || printf 'cite-as: %s\n' "$4"
    printf 'order: 9000\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n---\nx\n'; } > "$2/index.md"; }
CZ="$T/CiteZ Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$CZ" --model smoke >/dev/null; mkguide "$CZ" 130; mkguide "$CZ" 130
ZL=$(dirname "$(ls -d "$CZ"/*/ | sed -n 3p | sed 's#/$##')")/$(basename "$(ls -d "$CZ"/*/ | sed -n 3p | sed 's#/$##')")
cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "nine" ADR9; cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "padded" ADR010
cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "Topic tail" Topic; cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "frodo" FR12; cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "pdr" PDR4
cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "tail of Q" DQ50; cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "tail of ADR" XADR40
cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "Q08" Q08; cardwith "$CZ" "$ZL/$(uuidgen | tr A-Z a-z)" "Q09: legacy"
( . "$SK/lanework/scripts/lib.sh"
  got="ADR=$(next_cite "$CZ" ADR) Q=$(next_cite "$CZ" Q) T=$(next_cite "$CZ" T) F=$(next_cite "$CZ" F) PDR=$(next_cite "$CZ" PDR)"
  [ "$got" = "ADR=ADR11 Q=Q10 T=T1 F=F1 PDR=PDR5" ] || { echo "next_cite miscounted: $got"; exit 1; } )
ZO=$("$SK/discovery/scripts/file-question.sh" "$CZ" "after padding" --round 1 --body "$T/cq.md" --model smoke 2>&1); grep -qx 'cite Q10' <<<"$ZO" || { echo "file-question.sh on a padded board:"; echo "$ZO"; exit 1; }
validate "$CZ" >/dev/null; ok "cite padded and prefix: ADR9 beside ADR010 mints ADR11, Q08 and a Q09: title mint Q10, and a prefix ignores the numbers of Topic, FR12, DQ50, XADR40 and the other prefixes; file-question.sh files Q10 on that board"

# cite-as leftovers: stamp_cite checks it stamped; a padded legacy title number reads as decimal; next_cite ignores case and a trailing comment
( . "$SK/lanework/scripts/lib.sh"
  printf -- 'cite-as: CITEPENDING\ntitle: "x"\n' > "$T/sc-ok.md"; printf -- 'title: "x"\n' > "$T/sc-none.md"
  rc=0; out=$(stamp_cite "$T/sc-ok.md" "$CZ" Q 2>/dev/null) || rc=$?
  [ "$rc" -eq 0 ] && [ "$out" = Q11 ] && grep -qx "cite-as: Q11" "$T/sc-ok.md" || { echo "stamp_cite on a staged file: rc=$rc out=$out"; exit 1; }
  rc=0; out=$(stamp_cite "$T/sc-none.md" "$CZ" Q 2>/dev/null) || rc=$?
  [ "$rc" -ne 0 ] && [ -z "$out" ] || { echo "stamp_cite on a file without the placeholder: rc=$rc out=$out"; exit 1; }
  printf -- 'cite-as: CITEPENDING\ntitle: "x"\n' > "$T/sc-ok2.md"
  rc=0; out=$(stamp_cite "$T/sc-ok2.md" "$CZ" "" 2>/dev/null) || rc=$?
  [ "$rc" -ne 0 ] && [ -z "$out" ] || { echo "stamp_cite with an empty prefix: rc=$rc out=$out"; exit 1; } )
ok "stamp_cite fails with no output on a file without the placeholder and on an empty prefix, and stamps a file that has it"
cardw() {  # cardw <lane card path> <title> [cite-as]: a hand-written card
  mkdir -p "$1"; { printf -- '---\nschema: 1\nkind: card\ntitle: "%s"\n' "$2"; [ -z "${3:-}" ] || printf 'cite-as: %s\n' "$3"
    printf 'order: 9000\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n---\nx\n'; } > "$1/index.md"; }
firstlane() { ls -d "$1"/*/ | sed -n 1p | sed 's#/$##'; }
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/cq.md"; printf 'Where does the engine run?\n' > "$T/ct.md"
for pair in "9|Q9: nine|Q010: padded|Q11" "8|Q08: padded||Q9"; do
  IFS='|' read -r tag t1 t2 want <<<"$pair"
  PQ="$T/Pad$tag Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$PQ" --model smoke >/dev/null; mkguide "$PQ" 130; mkguide "$PQ" 130
  PT="$T/Pad$tag Plan.lanework"; "$PS/found-plan-board.sh" "$PT" --model smoke >/dev/null; mkguide "$PT" 130; mkguide "$PT" 130
  for b in "$PQ" "$PT"; do cardw "$(firstlane "$b")/$(uuidgen | tr A-Z a-z)" "$t1"; [ -z "$t2" ] || cardw "$(firstlane "$b")/$(uuidgen | tr A-Z a-z)" "$t2"; done
  # tickets are T-numbered
  for f in "$PT"/*/*/index.md; do sed -i '' 's/^title: "Q/title: "T/' "$f"; done
  QO=$("$SK/discovery/scripts/file-question.sh" "$PQ" "next" --round 1 --body "$T/cq.md" --model smoke 2>&1) || { echo "file-question.sh failed on a board holding $t1 $t2: $QO"; exit 1; }
  TO=$("$PS/file-ticket.sh" "$PT" "next" --type grilling --body "$T/ct.md" --model smoke 2>&1) || { echo "file-ticket.sh failed on a board holding $t1 $t2: $TO"; exit 1; }
  grep -qx "cite-as: Q${want#Q}" "$PQ"/*/"$(cc "$QO")"/index.md && grep -qx "cite-as: T${want#Q}" "$PT"/*/"$(cc "$TO")"/index.md \
    && grep -qx 'title: "next"' "$PQ"/*/"$(cc "$QO")"/index.md && grep -qx 'title: "next"' "$PT"/*/"$(cc "$TO")"/index.md \
    || { echo "a board holding legacy titles $t1 $t2 did not cite number ${want#Q}:"; echo "$QO"; echo "$TO"; exit 1; }
done
ok "cite padding on legacy titles: Q9: and Q010: titles mint Q11 (not a second Q9), a Q08: title mints Q9, and tickets the same with T"
NQ="$T/Case Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$NQ" --model smoke >/dev/null; mkguide "$NQ" 130; mkguide "$NQ" 130
NC="$T/Comment Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$NC" --model smoke >/dev/null; mkguide "$NC" 130; mkguide "$NC" 130
cardw "$(firstlane "$NQ")/$(uuidgen | tr A-Z a-z)" "lower" q7; cardw "$(firstlane "$NC")/$(uuidgen | tr A-Z a-z)" "commented" "Q15 # x"
NK="$T/Quoted Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$NK" --model smoke >/dev/null; mkguide "$NK" 130; mkguide "$NK" 130
cardw "$(firstlane "$NK")/$(uuidgen | tr A-Z a-z)" "quoted" '"q9" # c'
( . "$SK/lanework/scripts/lib.sh"
  [ "$(next_cite "$NQ" Q)" = Q8 ] && [ "$(next_cite "$NC" Q)" = Q16 ] && [ "$(next_cite "$NK" Q)" = Q10 ] || { echo "next_cite: lower-case q7 gives $(next_cite "$NQ" Q), 'Q15 # x' gives $(next_cite "$NC" Q), quoted "q9" # c gives $(next_cite "$NK" Q)"; exit 1; } )
ok "next_cite counts a hand-typed cite-as: q7, a cite-as: Q15 # x and a quoted \"q9\" # c with the trailing comment"
# a title holding the word CITEPENDING files fine on a gated board
printf 'Is sync free?\n\n## Options\n\n- A: free\n- B: paid\n\n## Recommended\n\nA. Simple.\n' > "$T/cq.md"; printf 'Where does the engine run?\n' > "$T/ct.md"
NP="$T/Pending Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$NP" --model smoke >/dev/null; mkguide "$NP" 130; mkguide "$NP" 130
NPP="$T/Pending Plan.lanework"; "$PS/found-plan-board.sh" "$NPP" --model smoke >/dev/null; mkguide "$NPP" 130; mkguide "$NPP" 130
PQO=$("$SK/discovery/scripts/file-question.sh" "$NP" "Why is CITEPENDING left in a title" --round 1 --body "$T/cq.md" --model smoke 2>&1) || { echo "file-question.sh refused a CITEPENDING title: $PQO"; exit 1; }
PTO=$("$PS/file-ticket.sh" "$NPP" "CITEPENDING in a title" --type grilling --body "$T/ct.md" --model smoke 2>&1) || { echo "file-ticket.sh refused a CITEPENDING title: $PTO"; exit 1; }
grep -qx 'cite-as: Q1' "$NP"/*/"$(cc "$PQO")"/index.md && grep -qx 'cite-as: T1' "$NPP"/*/"$(cc "$PTO")"/index.md || { echo "CITEPENDING-titled cards not stamped Q1 and T1"; exit 1; }
ok "a question and a ticket whose title holds CITEPENDING are filed and stamped Q1 and T1 on a gated board"
# cite-as read as read-board.sh reads it: a CRLF card, two cite-as lines (the last), a spaced and quoted key
CR="$T/CiteR Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$CR" --model smoke >/dev/null; mkguide "$CR" 130; mkguide "$CR" 130
crl() { bash -c 'source "$1"; "$2" "$3" ${4:+"$4"}' _ "$SK/lanework/scripts/lib.sh" "$@"; }
# crc <uuid> <cite lines>: a card in the first lane; crcheck <uuid> <citation> <next>: cite_of, card_ref, read-board.sh and next_cite
CRL=$(dirname "$(lane_of "$CR" Asked)")
crc() { mkdir -p "$CRL/$1"; printf -- '---\nschema: 1\nkind: card\n%s\ntitle: "Cited"\norder: 1024\ncreated:  {at: 2026-10-01T00:00:00Z}\nmodified: {at: 2026-10-01T00:00:00Z}\n---\nBody.\n' "$2" > "$CRL/$1/index.md"; }
crcheck() { local f="$CRL/$1/index.md" rb
  rb=$("$SK/lanework/scripts/read-board.sh" "$CR" | grep -E "  \[${1:0:8}\]\$" | sed -E 's/^ +[0-9.]+ +//; s/  \[[0-9a-f]{8}\]$//')
  [ "$rb" = "$2: Cited" ] && [ "$(crl cite_of "$f")" = "$2" ] && [ "$(crl card_ref "$f")" = "$2" ] && [ "$(crl next_cite "$CR" Q)" = "$3" ] \
    || { echo "card ${1:0:8}: want citation $2, next $3; read-board.sh [$rb], cite_of [$(crl cite_of "$f")], card_ref [$(crl card_ref "$f")], next_cite [$(crl next_cite "$CR" Q)]"; exit 1; }; }
crc c3000001-0000-4000-8000-000000000001 'cite-as: Q1'; perl -pi -e 's/\n/\r\n/' "$CRL/c3000001-0000-4000-8000-000000000001/index.md"
crcheck c3000001-0000-4000-8000-000000000001 Q1 Q2; ok "a CRLF card's cite-as reads through cite_of and card_ref as read-board.sh reads it, and next_cite does not mint it again"
crc c3000002-0000-4000-8000-000000000002 $'cite-as: Q2\ncite-as: Q7'
crcheck c3000002-0000-4000-8000-000000000002 Q7 Q8; ok "two cite-as lines: cite_of, card_ref and read-board.sh read the last, next_cite returns one past it"
crc c3000003-0000-4000-8000-000000000003 'cite-as : Q9'
crcheck c3000003-0000-4000-8000-000000000003 Q9 Q10
crc c3000004-0000-4000-8000-000000000004 '"cite-as": Q11'
crcheck c3000004-0000-4000-8000-000000000004 Q11 Q12; ok "a spaced cite-as key and a quoted one read as cite-as in cite_of, card_ref, read-board.sh and next_cite"
validate "$CR" >/dev/null || { echo "the cite-as readers fixture board does not validate"; exit 1; }
}

sec_heal_descriptors() {
# heal-descriptors: the v0.8.0 discovery Brief and Decisions bodies are replaced; an edited body is not
HB='The two standing references: the Topic card (scope) and the Discovery map card (every decision, by corner of the space). The agent rewrites the map at the close of each round, and a resuming session reads it first.'
HDN="One card per ADR or PDR, titled \`ADR:\` or \`PDR:\`, with \`Record\` and \`Status\` labels and line 1 linking its question. The agent files it from a question's ruling, before the question settles. Cards never leave; an overturned decision gets the \`superseded\` status and a dated comment linking its replacement."
setb() { local f; f=$(lane_file "$1" "$2"); sed -i '' '$d' "$f"; printf '%s\n' "$3" >> "$f"; }
HO="$T/HealOld Discovery.lanework"; "$SK/discovery/scripts/found-discovery-board.sh" "$HO" --model smoke >/dev/null; mkguide "$HO" 130; HE="$T/HealEdited Discovery.lanework"; cp -R "$HO" "$HE"
CURB=$(lane_body "$HO" Brief); CURD=$(lane_body "$HO" Decisions)
setb "$HO" Brief "$HB"; setb "$HO" Decisions "$HDN"; setb "$HE" Brief "${HB/rewrites/rewrites quietly}"; setb "$HE" Decisions "${HDN/Cards never leave/Cards stay}"
O=$("$SK/heal/scripts/heal-descriptors.py" "$HO"); { grep -q '^lane Brief: replace-body ' <<<"$O" && grep -q '^lane Decisions: replace-body ' <<<"$O"; } || { echo "old Brief and Decisions not replace-body:"; echo "$O"; exit 1; }
"$SK/heal/scripts/heal-descriptors.py" "$HO" --apply --model smoke >/dev/null
{ [ "$(lane_body "$HO" Brief)" = "$CURB" ] && [ "$(lane_body "$HO" Decisions)" = "$CURD" ]; } || { echo "old bodies not replaced by the current template"; exit 1; }
O=$("$SK/heal/scripts/heal-descriptors.py" "$HE"); if grep -q 'replace-body' <<<"$O"; then echo "an edited body was replaced:"; echo "$O"; exit 1; fi
"$SK/heal/scripts/heal-descriptors.py" "$HE" --apply --model smoke >/dev/null
{ grep -q 'rewrites quietly' "$(lane_file "$HE" Brief)" && grep -q 'Cards stay' "$(lane_file "$HE" Decisions)"; } || { echo "an edited body lost its own text"; exit 1; }
ok "heal-descriptors replaces the v0.8.0 discovery Brief and Decisions bodies word for word and keeps an edited body's own text"
# never through a link: an empty-bodied Ideas lane (a fill-body unlinked) and the board sheet moved outside and linked back: each a skip,
# nothing outside written by --apply
HDL="$T/hd-links"; mkdir -p "$HDL/out"; bom_pipeline "$HDL/b.lanework"; HDI=$(lane_of "$HDL/b.lanework" Ideas); HDN=$(basename "$(dirname "$HDI")")
awk '{ print } /^---$/ && ++n == 2 { exit }' "$HDI" > "$HDI.new" && mv "$HDI.new" "$HDI"
python3 "$SK/heal/scripts/heal-descriptors.py" "$HDL/b.lanework" | grep -q '^lane Ideas: fill-body' || { echo "heal-descriptors on the unlinked empty lane: want a fill-body"; exit 1; }
mv "$HDL/b.lanework/$HDN" "$HDL/out/lane"; ln -s "$HDL/out/lane" "$HDL/b.lanework/$HDN"
mv "$HDL/b.lanework/index.md" "$HDL/out/index.md"; ln -s "$HDL/out/index.md" "$HDL/b.lanework/index.md"; HD0=$(sum "$HDL/out")
O=$(python3 "$SK/heal/scripts/heal-descriptors.py" "$HDL/b.lanework" --apply --model smoke)
grep -qx "skip lane $HDN: a symbolic link, never followed: left as written" <<<"$O" && grep -qx 'skip board sheet: a symbolic link, never followed: left as written' <<<"$O" \
  && ! grep -q 'lane Ideas:' <<<"$O" && [ "$HD0" = "$(sum "$HDL/out")" ] || { echo "heal-descriptors over a linked lane and board sheet:"; echo "$O"; exit 1; }
ok "heal-descriptors never goes through a link: a linked lane and a linked board sheet are skips, nothing outside written"
# heal-descriptors --apply and a respelled `modified` key (`modified :`, `"modified":`, `'modified':`, one line or block): the stamp is
# replaced, never written beside it; exactly one `modified` key, canonical, and the validator passes
for hq in "spaced|modified : {at: 2026-01-01T00:00:00Z, by: {name: x, kind: human}}" "quoted|\"modified\": {at: 2026-01-01T00:00:00Z, by: {name: x, kind: human}}" \
          "single|'modified': {at: 2026-01-01T00:00:00Z, by: {name: x, kind: human}}" \
          "block|\"modified\":@  at: 2026-01-01T00:00:00Z@  by: {name: x, kind: human}"; do
  HQD="$T/hd-key-${hq%%|*}"; bom_pipeline "$HQD.lanework"; HQI=$(lane_of "$HQD.lanework" Ideas)
  awk -v mod="${hq#*|}" 'BEGIN { gsub(/@/, "\n", mod) } /^---$/ && ++n == 2 { exit } /^modified:/ { print mod; next } { print }' "$HQI" > "$HQI.new" && mv "$HQI.new" "$HQI"
  printf -- '---\n' >> "$HQI"
  python3 -B "$SK/heal/scripts/heal-descriptors.py" "$HQD.lanework" | grep -q '^lane Ideas: fill-body' || { echo "heal-descriptors, $hq: want a fill-body on the respelled lane"; exit 1; }
  python3 -B "$SK/heal/scripts/heal-descriptors.py" "$HQD.lanework" --apply --model smoke >/dev/null
  n=$(grep -cE "^[\"']?modified[\"']? *:" "$HQI"); c=$(grep -c '^modified: {at: ' "$HQI")
  { [ "$n" = 1 ] && [ "$c" = 1 ] && ! grep -q '^  at: 2026-01-01' "$HQI" && validate "$HQD.lanework" >/dev/null; } \
    || { echo "heal-descriptors --apply over a ${hq%%|*} modified key: want one canonical modified key and a passing validator (keys $n, canonical $c)"; cat "$HQI"; exit 1; }
done
ok "heal-descriptors --apply replaces a modified key however it is spelled (spaced, quoted, single-quoted, block): one canonical key, the validator passes"
}

sec_lease() {
# lanework: lease.sh. A copy of the pipeline board with the borrowed .schema; fake session ids; stand-in CLAUDE_PIDs (sleeps this
# smoke starts and kills); per-session memory under a TMPDIR of its own, never the real one; the test knobs keep it to seconds.
# Every timer this run logged is killed on exit, by pid, and case 13 checks none outlives the cases.
needs fixture_pipeline
needs fixture_bodies pc.md fm.md ask1.md t.md res1.md
LS="$SK/lanework/scripts/lease.sh"; LT=$(mktemp -d "$T/lease-tmp.XXXXXX"); LSP=()
# lease_cleanup: this section's stand-ins and this run's live logged timers, nothing else
lease_cleanup() {
  local p; for p in ${LSP[@]+"${LSP[@]}"}; do stop_standin "$p"; done
  for p in $(timers_left); do kill "$p" 2>/dev/null || true; done
  [ -z "${LB:-}" ] || chmod -R u+w "$LB" 2>/dev/null || true   # a case makes a comments folder read-only
}
trap lease_cleanup EXIT
standin() { sleep "$STANDIN_SECS" </dev/null >/dev/null 2>&1 & SP=$!; disown "$SP"; LSP+=("$SP"); echo "$SP" >> "$STANDINS"; }
standin; LPID=$SP
# RE and NW are L's per-call knobs (RE=5 L ...): an earlier section's RE (a card uuid) left set would end every timer at its first poll
unset RE NW
# L <session> <args...>: lease.sh as that session, under the stand-in CLAUDE_PID (LPID) and the test knobs
L() { case "${RE:-1000}" in *[!0-9]*) echo "L: RE=$RE is no poll count" >&2; return 2 ;; esac
  local s="$1"; shift; CLAUDE_CODE_SESSION_ID="$s" CLAUDE_PID="$LPID" TMPDIR="$LT" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_NOTICE_WAIT="${NW:-1.5}" \
  LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY="${RE:-1000}" "$LS" "$@"; }
LB="$T/Lease.lanework"; cp -R "$P" "$LB"; rm -rf "$LB/.schema"; cp -R "$VAL" "$LB/.schema"
printf '<!-- lanework-agent-guide v130 -->\n\nThis machine'"'"'s human answers to `@owner`.\n' > "$LB/CLAUDE.md"
LL=$(dirname "$(lane_of "$LB" Active)")
lcard() { local id; id=$(uuidgen | tr A-Z a-z); mkdir -p "$LL/$id"
  printf -- '---\nschema: 1\nkind: card\ntitle: "%s"\norder: 1024\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n---\nBody line one.\n\nBody: two, with "quotes" and a trailing space. \n' "$1" > "$LL/$id/index.md"; echo "$id"; }
lcf() { ls "$LB"/*/"$1"/index.md; }
# cget <file> s|n|u: claimed's by.session, by.name or until, in whichever layout the compact form gave it (flow when it fits 120)
cget() { python3 - "$1" "$2" <<'PY'
import sys, yaml, datetime
d = yaml.safe_load(open(sys.argv[1]).read().split("---\n")[1]); c = d.get("claimed") or {}; b = c.get("by") or {}
v = {"s": b.get("session"), "n": b.get("name"), "u": c.get("until")}[sys.argv[2]]
if isinstance(v, datetime.datetime): v = v.strftime("%Y-%m-%dT%H:%M:%SZ")
print("" if v is None else v)
PY
}
csess() { cget "$1" s; }; cname() { cget "$1" n; }; cuntil() { cget "$1" u; }
epoch() { date -j -u -f %Y-%m-%dT%H:%M:%SZ "$1" +%s; }
iso() { date -u -r "$1" +%FT%TZ; }
setclaim() {  # setclaim <file> <session> <until> [name]: a claimed block as another session (or this one) left it
  local f="$1" s="$2" u="$3" n="${4:-claude}"
  perl -0pi -e 's/^claimed:.*\n(?:[ \t].*\n)*//m; s/\A(---\n.*?\n)(---\n)/$1claimed:\n  by: {name: '"$n"', kind: agent, model: smoke, session: "'"$s"'"}\n  until: '"$u"'\n$2/s' "$f"; }
bodyof() { awk 'f{print} /^---$/{n++; if(n==2) f=1}' "$1"; }
mem() { printf '%s' "$LT/lanework-lease/$1/$(printf '%s' "$(cd "$LB" && pwd -P)" | shasum | cut -c1-16)/$2"; }   # <session>/<board key>/<card>
mpid() { sed -n 's/^pid=//p' "$(mem "$1" "$2")"; }
alive() { kill -0 "$1" 2>/dev/null; }
records() { { grep -l -F -- "$2" "$(dirname "$(lcf "$1")")"/comments/*/index.md 2>/dev/null || true; } | grep -c . || true; }
# SID1: a session id of real length (a uuid): its by passes 120 characters, so claimed keeps the 3-line block form
SID1=$(uuidgen | tr A-Z a-z)
# a git repo to stake from: the loss record names its branch, directory and touched files
GR="$T/lease-repo"; mkdir -p "$GR"; git -C "$GR" init -q -b lease-br; printf 'wip\n' > "$GR/wip.txt"; GR=$(cd "$GR" && pwd -P)

# 1. stake
C1=$(lcard "One"); F1=$(lcf "$C1")
O=$(cd "$GR" && L "$SID1" stake "$LB" "$C1" --model smoke) || { echo "stake failed: $O"; exit 1; }
U=$(cuntil "$F1"); D=$(( $(epoch "$U") - $(date -u +%s) ))
[ "$(csess "$F1")" = $SID1 ] && [ "$D" -ge 1790 ] && [ "$D" -le 1801 ] || { echo "stake: session $(csess "$F1"), until $U ($D s ahead)"; cat "$F1"; exit 1; }
[ "$(grep -A2 '^claimed:$' "$F1" | sed -n '2p;3p' | grep -c -E '^  (by: \{name: claude, kind: agent, model: smoke, session: "'"$SID1"'"\}|until: [0-9TZ:-]+)$')" = 2 ] || { echo "claimed is not the 3-line block form:"; cat "$F1"; exit 1; }
grep -q '^modified: {at: [0-9TZ:-]*, by: {name: claude, kind: agent, model: smoke, session: "'"$SID1"'"}}$' "$F1" || { echo "stake did not restamp modified"; cat "$F1"; exit 1; }
validate "$LB" >/dev/null; HO=$(python3 "$LB/.schema/bin/lanework-heal.py" "$LB"); grep -q '^0 repairs' <<<"$HO" || { echo "heal dry run after stake: $HO"; exit 1; }
[ -f "$(mem $SID1 "$C1")" ] && alive "$(mpid $SID1 "$C1")" || { echo "stake: no memory file or no live timer"; exit 1; }
sleep 0.7; alive "$(mpid $SID1 "$C1")" || { echo "stake: the timer died within its first polls"; exit 1; }   # a bad knob ends it at poll 1
ok "lease: stake writes claimed with by.session and until 30 minutes ahead; the board validates and the heal dry run lists nothing"

# 2. no session id, no CLAUDE_PID, no model: exit 2, nothing written
C2=$(lcard "Two"); F2=$(lcf "$C2"); S2=$(shasum < "$F2")
RC=0; env -u CLAUDE_CODE_SESSION_ID CLAUDE_PID="$LPID" TMPDIR="$LT" "$LS" stake "$LB" "$C2" --model smoke 2>/dev/null || RC=$?; [ $RC = 2 ] || { echo "no session id: rc $RC"; exit 1; }
RC=0; env -u CLAUDE_PID CLAUDE_CODE_SESSION_ID=S-two TMPDIR="$LT" "$LS" stake "$LB" "$C2" --model smoke 2>/dev/null || RC=$?; [ $RC = 2 ] || { echo "no CLAUDE_PID: rc $RC"; exit 1; }
RC=0; env -u CLAUDE_MODEL CLAUDE_CODE_SESSION_ID=S-two CLAUDE_PID="$LPID" TMPDIR="$LT" "$LS" stake "$LB" "$C2" 2>/dev/null || RC=$?; [ $RC = 2 ] || { echo "no model: rc $RC"; exit 1; }
RC=0; L S-two stake "$LB" 00000000-0000-4000-8000-000000000000 --model smoke 2>/dev/null || RC=$?; [ $RC = 2 ] || { echo "no such card: rc $RC"; exit 1; }
[ "$S2" = "$(shasum < "$F2")" ] && [ ! -e "$LT/lanework-lease/S-two" ] || { echo "a refused stake wrote something"; exit 1; }
ok "lease: no session id or no CLAUDE_PID is exit 2 and writes nothing"

# 3. two racing stakes
C3=$(lcard "Three"); F3=$(lcf "$C3")
( RC=0; L S-race-a stake "$LB" "$C3" --model smoke >/dev/null 2>&1 || RC=$?; echo "$RC" > "$T/race-a" ) & RPA=$!
( RC=0; L S-race-b stake "$LB" "$C3" --model smoke >/dev/null 2>&1 || RC=$?; echo "$RC" > "$T/race-b" ) & RPB=$!
wait "$RPA" "$RPB"
RA=$(cat "$T/race-a"); RB=$(cat "$T/race-b"); WIN=$(csess "$F3")
{ [ "$RA$RB" = 01 ] && [ "$WIN" = S-race-a ]; } || { [ "$RA$RB" = 10 ] && [ "$WIN" = S-race-b ]; } || { echo "race: a=$RA b=$RB holder=$WIN"; exit 1; }
LOSER=S-race-a; [ "$WIN" = S-race-a ] && LOSER=S-race-b; [ ! -e "$(mem "$LOSER" "$C3")" ] || { echo "race: the loser kept a memory file"; exit 1; }
ok "lease: two racing stakes leave one holder"

# 3b. a stake held between its read and its write (LEASE_TEST_WRITE_PAUSE, a TMPDIR of its own) while another session's stake lands:
# the held stake writes only over the claimed it read, so it backs off: exit 1, nothing written, no memory, no timer
C3b=$(lcard "Three b"); F3b=$(lcf "$C3b"); LSA=$(mktemp -d "$T/lease-stake-a.XXXXXX"); M3b=$(timers_logged)
( RC=0; CLAUDE_CODE_SESSION_ID=S-held CLAUDE_PID="$LPID" TMPDIR="$LSA" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 \
  LEASE_TEST_WRITE_PAUSE=1.5 "$LS" stake "$LB" "$C3b" --model smoke >/dev/null 2>"$T/s3b.err" || RC=$?; echo "$RC" > "$T/s3b.rc" ) & S3P=$!
waitfor '[ -n "$(ls "$LSA"/lease-write.*/read 2>/dev/null)" ]' || { echo "3b: the held stake never read the card"; exit 1; }
L S-first stake "$LB" "$C3b" --model smoke >/dev/null || { echo "3b: the stake landing during the pause failed"; exit 1; }
H3b=$(shasum < "$F3b"); wait "$S3P"
[ "$(cat "$T/s3b.rc")" = 1 ] && [ "$(csess "$F3b")" = S-first ] && [ "$H3b" = "$(shasum < "$F3b")" ] && grep -q 'staked by S-first meanwhile; backing off' "$T/s3b.err" \
  && [ ! -e "$LSA/lanework-lease/S-held" ] && [ -z "$(timers_left "$M3b" " $C3b S-held ")" ] \
  || { echo "3b: held stake rc $(cat "$T/s3b.rc"), holder $(csess "$F3b"), err: $(cat "$T/s3b.err")"; cat "$F3b"; timers_show $(timers_left "$M3b"); exit 1; }
L S-first release "$LB" "$C3b" --model smoke >/dev/null
ok "lease: a stake held through another session's stake backs off (exit 1), writes nothing over it, and keeps no memory or timer"

# 3c. a release held between its read and its write while claimed changes: it clears only its holder's claim.
# LRP <tmpdir> <session> <args...>: lease.sh in the background under the pause, rc to $T/lrp.rc, stdout and stderr to lrp.out/lrp.err
LRP() { local d="$1" s="$2"; shift 2; ( RC=0; CLAUDE_CODE_SESSION_ID="$s" CLAUDE_PID="$LPID" TMPDIR="$d" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_POLL=0.2 \
  LEASE_TEST_RENEW_EVERY=1000 LEASE_TEST_WRITE_PAUSE=1.5 "$LS" "$@" --model smoke >"$T/lrp.out" 2>"$T/lrp.err" || RC=$?; echo "$RC" > "$T/lrp.rc" ) & LRPP=$!
  PD="$d"; waitfor '[ -n "$(ls "$PD"/lease-write.*/read 2>/dev/null)" ]'; }
# own release, another session's claim set during the pause: exit 1, nothing released, the memory kept; check then finds the loss once
LRA=$(mktemp -d "$T/lease-rel-a.XXXXXX"); C3c=$(lcard "Three c"); F3c=$(lcf "$C3c")
CLAUDE_CODE_SESSION_ID=S-rel CLAUDE_PID="$LPID" TMPDIR="$LRA" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 "$LS" stake "$LB" "$C3c" --model smoke >/dev/null
LRP "$LRA" S-rel release "$LB" "$C3c" || { echo "3c: the release never read the card"; exit 1; }
setclaim "$F3c" S-other "$(iso $(( $(date -u +%s) + 1500 )))"; wait "$LRPP"
[ "$(cat "$T/lrp.rc")" = 1 ] && grep -q 'held by S-other meanwhile; nothing released' "$T/lrp.err" && [ "$(csess "$F3c")" = S-other ] \
  && [ -n "$(ls "$LRA"/lanework-lease/S-rel/*/"$C3c" 2>/dev/null)" ] || { echo "3c: own release rc $(cat "$T/lrp.rc"), holder $(csess "$F3c"), err: $(cat "$T/lrp.err")"; cat "$F3c"; exit 1; }
RC=0; CO=$(CLAUDE_CODE_SESSION_ID=S-rel CLAUDE_PID="$LPID" TMPDIR="$LRA" "$LS" check "$LB" "$C3c" --model smoke 2>/dev/null) || RC=$?
[ "$CO$RC" = lost3 ] && [ "$(records "$C3c" "**Lease lost**")" = 1 ] || { echo "3c: check after the refused release: '$CO' $RC, records $(records "$C3c" "**Lease lost**")"; exit 1; }
# --force, the holder changed during the pause: exit 1, the new holder kept, no force record
C3f=$(lcard "Three f"); F3f=$(lcf "$C3f"); L S-hold stake "$LB" "$C3f" --model smoke >/dev/null; LRF=$(mktemp -d "$T/lease-rel-f.XXXXXX")
LRP "$LRF" S-owner release "$LB" "$C3f" --force || { echo "3c: the forced release never read the card"; exit 1; }
setclaim "$F3f" S-third "$(iso $(( $(date -u +%s) + 1500 )))"; wait "$LRPP"
[ "$(cat "$T/lrp.rc")" = 1 ] && [ "$(csess "$F3f")" = S-third ] && [ "$(records "$C3f" "**Lease released by force**")" = 0 ] \
  || { echo "3c: forced release over a new holder: rc $(cat "$T/lrp.rc"), holder $(csess "$F3f"), force records $(records "$C3f" "**Lease released by force**")"; exit 1; }
# --force, the holder released during the pause: exit 0, already released, no force record
C3r=$(lcard "Three r"); F3r=$(lcf "$C3r"); L S-hold stake "$LB" "$C3r" --model smoke >/dev/null; LRG=$(mktemp -d "$T/lease-rel-g.XXXXXX")
LRP "$LRG" S-owner release "$LB" "$C3r" --force || { echo "3c: the forced release never read the second card"; exit 1; }
perl -0pi -e 's/^claimed:.*\n(?:[ \t].*\n)*//m' "$F3r"; wait "$LRPP"
[ "$(cat "$T/lrp.rc")" = 0 ] && grep -q 'was already released; nothing released by force' "$T/lrp.out" && ! grep -q '^claimed:' "$F3r" \
  && [ "$(records "$C3r" "**Lease released by force**")" = 0 ] || { echo "3c: forced release of a released card: rc $(cat "$T/lrp.rc"), out: $(cat "$T/lrp.out"), force records $(records "$C3r" "**Lease released by force**")"; exit 1; }
validate "$LB" >/dev/null
ok "lease: a release held while claimed changes clears only its holder's claim: own release over another session exits 1 and the next check records the loss once; --force over a new holder exits 1 with no record; --force on a card released meanwhile exits 0 with no record"

# 4. another session's live lease is refused
HS1=$(shasum < "$F1"); RC=0; L S-four stake "$LB" "$C1" --model smoke >/dev/null 2>&1 || RC=$?
[ $RC = 1 ] && [ "$HS1" = "$(shasum < "$F1")" ] || { echo "stake over a live lease: rc $RC"; exit 1; }
ok "lease: stake over another session's live lease is refused"

# 5. renew: until forward, modified restamped, the body byte for byte
C5=$(lcard "Five"); F5=$(lcf "$C5"); L S-five stake "$LB" "$C5" --model smoke >/dev/null
setclaim "$F5" S-five "$(iso $(( $(date -u +%s) + 600 )))"; U0=$(cuntil "$F5"); B0=$(bodyof "$F5" | shasum)
perl -pi -e 's/^modified: .*$/modified: {at: 2026-01-02T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}/' "$F5"
L S-five renew "$LB" "$C5" --model smoke >/dev/null
[ "$(epoch "$(cuntil "$F5")")" -gt "$(epoch "$U0")" ] && [ "$B0" = "$(bodyof "$F5" | shasum)" ] \
  && grep -q '^modified: {at: 2026-1[1-9]-.*session: "S-five"}}$' "$F5" || { echo "renew:"; cat "$F5"; exit 1; }
ok "lease: renew moves until forward and restamps modified, and leaves the body byte for byte"

# 5b. a body holding a triple brace (a JSON example) is no broken stamp: stake, renew, check (a lapsed own lease), release all write
C5b=$(lcard "Five b"); F5b=$(lcf "$C5b"); printf '\n```json\n{"a": {"b": {"c": 1}}}\n```\n' >> "$F5b"; B0=$(bodyof "$F5b" | shasum)
RC=0; L S-brace stake "$LB" "$C5b" --model smoke >/dev/null 2>&1 || RC=$?; RC2=0; L S-brace renew "$LB" "$C5b" --model smoke >/dev/null 2>&1 || RC2=$?
[ "$RC$RC2" = 00 ] && [ "$(csess "$F5b")" = S-brace ] || { echo "}}} in the body: stake rc $RC, renew rc $RC2"; exit 1; }
setclaim "$F5b" S-brace "$(iso $(( $(date -u +%s) - 60 )))"; RC=0; CO=$(L S-brace check "$LB" "$C5b" --model smoke 2>/dev/null) || RC=$?
[ "$CO$RC" = held0 ] && [ "$(epoch "$(cuntil "$F5b")")" -gt "$(date -u +%s)" ] || { echo "}}} in the body: check '$CO' rc $RC"; exit 1; }
RC=0; L S-brace release "$LB" "$C5b" --model smoke >/dev/null 2>&1 || RC=$?
[ $RC = 0 ] && ! grep -q '^claimed:' "$F5b" && [ "$B0" = "$(bodyof "$F5b" | shasum)" ] || { echo "}}} in the body: release rc $RC"; cat "$F5b"; exit 1; }
validate "$LB" >/dev/null; ok "lease: a card with }}} in its body is staked, renewed, checked and released, the body byte for byte"
# 5b2. stamp values: lease.sh quotes --name and --model by lib.sh by_of; a value it cannot carry is refused with nothing written. A session id with a quote, brace or backslash is refused (the id is also a directory name)
for sv in '{n}' 'a"b' 'a\' 'a\"}}}' 'x: y' '#x'; do for k in name model session; do
  C5s=$(lcard "Five s"); F5s=$(lcf "$C5s"); cp "$F5s" "$T/5s.before"; SS=S-sv; F5a=(--model smoke); AA=()
  case $k in model) F5a=(--model "$sv") ;; name) F5a+=(--name "$sv") ;; session) SS="$sv" ;; esac
  RC=0; L "$SS" stake "$LB" "$C5s" "${F5a[@]}" >/dev/null 2>&1 || RC=$?
  if [ $RC -eq 0 ]; then validate "$LB" >/dev/null && [ "$(csess "$F5s")" = "$SS" ] || { echo "lease stake $k=$sv: exit 0, board or claimed wrong"; cat "$F5s"; exit 1; }; L "$SS" release "$LB" "$C5s" "${F5a[@]}" >/dev/null 2>&1 || true
  else cmp -s "$F5s" "$T/5s.before" || { echo "lease stake $k=$sv: exit $RC and the card changed"; exit 1; }; fi
done; done
RC=0; L S-sv stake "$LB" "$(lcard "Five n")" --model smoke --name "$(printf 'a\nb')" >/dev/null 2>&1 || RC=$?; [ $RC = 2 ] || { echo "lease stake with a newline name: exit $RC, want 2"; exit 1; }
ok "lease: {n}, a\"b, a\, a\\\"}}}, 'x: y' and #x as --name or --model stake a valid card or are refused untouched; as a session id they are refused untouched; a newline name exits 2"

# 5c. a label whose kind carries an icon ends its line in }}}: valid front matter, copied as read. The guard reads only the lines lease.sh writes
grep -q -F '{type: priority, text: Priority, icon: {glyph: flag}' "$SK/lanework/templates/label-kinds.md" && grep -q -F '{text: Medium, rank: 2}' "$SK/lanework/templates/label-kinds.md" || { echo "label-kinds.md: the iconed priority kind moved"; exit 1; }
# the line as the app and the scripts write it on real boards (compact, quoted): 102 characters, ending in }}}
C5c=$(lcard "Five c"); F5c=$(lcf "$C5c"); LBL='labels: [{text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}]'
perl -pi -e 's/^(order: .*)$/$1\n'"$LBL"'/' "$F5c"; grep -qxF "$LBL" "$F5c" && validate "$LB" >/dev/null || { echo "fixture: iconed label"; exit 1; }
RC=0; L S-icon stake "$LB" "$C5c" --model smoke >/dev/null 2>&1 || RC=$?; RC2=0; L S-icon renew "$LB" "$C5c" --model smoke >/dev/null 2>&1 || RC2=$?
setclaim "$F5c" S-icon "$(iso $(( $(date -u +%s) - 60 )))"; RC3=0; CO=$(L S-icon check "$LB" "$C5c" --model smoke 2>/dev/null) || RC3=$?
[ "$RC$RC2$RC3$CO" = 000held ] && [ "$(epoch "$(cuntil "$F5c")")" -gt "$(date -u +%s)" ] && grep -qxF "$LBL" "$F5c" || { echo "iconed label: stake $RC, renew $RC2, check $RC3 '$CO'"; cat "$F5c"; exit 1; }
RC=0; L S-icon release "$LB" "$C5c" --model smoke >/dev/null 2>&1 || RC=$?
[ $RC = 0 ] && ! grep -q '^claimed:' "$F5c" && grep -qxF "$LBL" "$F5c" && validate "$LB" >/dev/null || { echo "iconed label: release rc $RC"; cat "$F5c"; exit 1; }
# control: a model ending in }}} is quoted by by_of, so the stamp lease.sh writes is valid; the stake lands and the board validates
C5d=$(lcard "Five d"); F5d=$(lcf "$C5d"); RC=0; L S-icon stake "$LB" "$C5d" --model 'x}}}' >/dev/null 2>&1 || RC=$?
[ $RC = 0 ] && grep -qF 'model: "x}}}"' "$F5d" && validate "$LB" >/dev/null || { echo "a model ending in }}} was not quoted or not staked: rc $RC"; cat "$F5d"; exit 1; }
L S-icon release "$LB" "$C5d" --model smoke >/dev/null 2>&1 || true
ok "lease: a card whose iconed label ends in }}} is staked, renewed, checked and released and validates; a model ending in }}} is written quoted and validates"

# 6. a changed by: the timer finds the loss and posts one record; then no further write
TP=$(mpid $SID1 "$C1"); setclaim "$F1" S-other "$(iso $(( $(date -u +%s) + 1500 )))"
waitfor '[ "$(records "$C1" "**Lease lost**")" = 1 ]' || { echo "no Lease lost record within 20 s"; exit 1; }
waitfor '! alive "$TP"' || { echo "the timer outlived the loss"; exit 1; }
R=$(grep -l -F '**Lease lost**' "$(dirname "$F1")"/comments/*/index.md)
for w in "session $SID1 no longer holds this card; session S-other does" "branch lease-br" "directory $GR" "wip.txt" "This session writes this card no more."; do
  grep -q -F -- "$w" "$R" || { echo "Lease lost record lacks '$w':"; cat "$R"; exit 1; }; done
grep -q "session: \"$SID1\"" "$R" && validate "$LB" >/dev/null || { echo "loss record not signed by the loser, or the board fails"; exit 1; }
HS1=$(shasum < "$F1"); RC=0; L "$SID1" renew "$LB" "$C1" --model smoke >/dev/null 2>&1 || RC=$?
RC2=0; CO=$(L "$SID1" check "$LB" "$C1" --model smoke 2>/dev/null) || RC2=$?
[ $RC = 3 ] && [ $RC2 = 3 ] && [ "$CO" = lost ] && [ "$HS1" = "$(shasum < "$F1")" ] && [ "$(records "$C1" "**Lease lost**")" = 1 ] \
  || { echo "after the loss: renew rc $RC, check rc $RC2 '$CO', records $(records "$C1" "**Lease lost**")"; exit 1; }
C6g=$(lcard "Six gone"); F6g=$(lcf "$C6g"); L S-six stake "$LB" "$C6g" --model smoke >/dev/null; TP=$(mpid S-six "$C6g")
perl -0pi -e 's/^claimed:.*\n(?:[ \t].*\n)*//m' "$F6g"; waitfor '! alive "$TP"' || { echo "the timer outlived a removed claimed"; exit 1; }
H6=$(shasum < "$F6g"); RC=0; L S-six stake "$LB" "$C6g" --model smoke >/dev/null 2>&1 || RC=$?; RC2=0; CO=$(L S-six check "$LB" "$C6g" --model smoke 2>/dev/null) || RC2=$?
[ "$RC$RC2$CO" = 33lost ] && [ "$H6" = "$(shasum < "$F6g")" ] && [ "$(records "$C6g" "**Lease lost**")" = 1 ] \
  || { echo "stake on a remembered card with claimed gone: stake rc $RC, check rc $RC2 '$CO', records $(records "$C6g" "**Lease lost**")"; cat "$F6g"; exit 1; }
# staking a remembered card now held by another session, live or lapsed: the loss, no takeover notice (its timer stopped first, so stake finds it)
for u in 1500 -60; do
  C6o=$(lcard "Six other $u"); F6o=$(lcf "$C6o"); L S-sixo stake "$LB" "$C6o" --model smoke >/dev/null; TP=$(mpid S-sixo "$C6o"); kill "$TP"; waitfor '! alive "$TP"'
  setclaim "$F6o" S-other "$(iso $(( $(date -u +%s) + u )))"; H6=$(shasum < "$F6o"); RC=0; L S-sixo stake "$LB" "$C6o" --model smoke >/dev/null 2>&1 || RC=$?
  [ $RC = 3 ] && [ "$H6" = "$(shasum < "$F6o")" ] && [ "$(records "$C6o" "**Lease lost**")" = 1 ] && [ "$(records "$C6o" "**Takeover notice**")" = 0 ] \
    && grep -q -F "session S-other does" "$(grep -l -F '**Lease lost**' "$(dirname "$F6o")"/comments/*/index.md)" \
    || { echo "stake on a remembered card held by another (until now$u s): rc $RC, lost $(records "$C6o" "**Lease lost**"), notices $(records "$C6o" "**Takeover notice**")"; exit 1; }
done
ok "lease: a changed by yields one Lease lost record naming branch, directory and files, and no further write; staking a remembered card whose claimed is gone, or held by another, live or lapsed, is the same loss"

# 6b. the timer and six concurrent checks find one loss: exactly one record
C6r=$(lcard "Six race"); F6r=$(lcf "$C6r"); L S-sixr stake "$LB" "$C6r" --model smoke >/dev/null; TP=$(mpid S-sixr "$C6r")
setclaim "$F6r" S-other "$(iso $(( $(date -u +%s) + 1500 )))"; RPS=()
for i in 1 2 3 4 5 6; do L S-sixr check "$LB" "$C6r" --model smoke >/dev/null 2>&1 & RPS+=("$!"); done
wait "${RPS[@]}" || true; waitfor '! alive "$TP"' || { echo "the timer outlived the raced loss"; exit 1; }
[ "$(records "$C6r" "**Lease lost**")" = 1 ] || { echo "timer and six checks: $(records "$C6r" "**Lease lost**") loss records, want 1"; exit 1; }
ok "lease: the timer and six concurrent checks racing on one loss post exactly one Lease lost record"

# 6c. a loss record that cannot land (a read-only comments folder) leaves the loss unmarked; once writable, the next check posts it once
C6w=$(lcard "Six ro"); F6w=$(lcf "$C6w"); L S-sixw stake "$LB" "$C6w" --model smoke >/dev/null; TP=$(mpid S-sixw "$C6w"); kill "$TP"; waitfor '! alive "$TP"'
mkdir -p "$(dirname "$F6w")/comments"; chmod 555 "$(dirname "$F6w")/comments"; setclaim "$F6w" S-other "$(iso $(( $(date -u +%s) + 1500 )))"
RC=0; CO=$(L S-sixw check "$LB" "$C6w" --model smoke 2>/dev/null) || RC=$?
[ "$CO$RC" = lost3 ] && [ "$(records "$C6w" "**Lease lost**")" = 0 ] && [ ! -d "$(mem S-sixw "$C6w").lost" ] || { echo "unlanded loss record: '$CO' $RC, marked: $([ -d "$(mem S-sixw "$C6w").lost" ] && echo yes || echo no)"; chmod 755 "$(dirname "$F6w")/comments"; exit 1; }
chmod 755 "$(dirname "$F6w")/comments"; RC=0; CO=$(L S-sixw check "$LB" "$C6w" --model smoke 2>/dev/null) || RC=$?; RC2=0; L S-sixw check "$LB" "$C6w" --model smoke >/dev/null 2>&1 || RC2=$?
[ "$CO$RC$RC2" = lost33 ] && [ "$(records "$C6w" "**Lease lost**")" = 1 ] && [ -d "$(mem S-sixw "$C6w").lost" ] || { echo "after chmod back: '$CO' $RC $RC2, records $(records "$C6w" "**Lease lost**")"; exit 1; }
ok "lease: a loss record that fails to land is not marked; the next check posts exactly one"

# 7. clock guard: an until over 35 minutes ahead is no lease
C7=$(lcard "Seven"); F7=$(lcf "$C7"); setclaim "$F7" S-skew "$(iso $(( $(date -u +%s) + 3600 )))"
L S-seven stake "$LB" "$C7" --model smoke >/dev/null || { echo "stake over a skewed lease was refused"; exit 1; }
[ "$(csess "$F7")" = S-seven ] && [ "$(records "$C7" "**Lease ignored**")" = 1 ] || { echo "clock guard: holder $(csess "$F7")"; exit 1; }
C7b=$(lcard "Seven b"); F7b=$(lcf "$C7b"); setclaim "$F7b" S-skew "$(iso $(( $(date -u +%s) + 2000 )))"; RC=0
L S-seven stake "$LB" "$C7b" --model smoke >/dev/null 2>&1 || RC=$?; [ $RC = 1 ] || { echo "an until 33 minutes ahead must still hold: rc $RC"; exit 1; }
C7c=$(lcard "Seven c"); F7c=$(lcf "$C7c"); setclaim "$F7c" S-skew X; perl -ni -e 'print unless /^  until: X$/' "$F7c"; [ -z "$(cuntil "$F7c")" ] && [ "$(csess "$F7c")" = S-skew ] || { echo "fixture: no until"; exit 1; }
L S-seven stake "$LB" "$C7c" --model smoke >/dev/null || { echo "stake over a claimed with no until was refused"; exit 1; }
[ "$(csess "$F7c")" = S-seven ] && [ "$(records "$C7c" "**Lease ignored**: until none was")" = 1 ] || { echo "no until: holder $(csess "$F7c"), ignored records $(records "$C7c" "**Lease ignored**")"; exit 1; }
ok "lease: an until over 35 minutes ahead, or none, is no lease; stake posts Lease ignored"

# 8. takeover: a live holder answers the notice and the taker backs off; an unanswered notice is taken over
C8=$(lcard "Eight"); F8=$(lcf "$C8"); L S-holder stake "$LB" "$C8" --model smoke >/dev/null
setclaim "$F8" S-holder "$(iso $(( $(date -u +%s) - 60 )))"; sleep 1
RC=0; NW=2 L S-taker stake "$LB" "$C8" --model smoke >/dev/null 2>&1 || RC=$?
[ $RC = 1 ] && [ "$(csess "$F8")" = S-holder ] && [ "$(epoch "$(cuntil "$F8")")" -gt "$(date -u +%s)" ] && [ "$(records "$C8" "**Takeover notice**")" = 1 ] \
  || { echo "takeover vs live holder: rc $RC, holder $(csess "$F8")"; cat "$F8"; exit 1; }
grep -q -F "session S-taker takes this card from session S-holder" "$(grep -l -F '**Takeover notice**' "$(dirname "$F8")"/comments/*/index.md)" || { echo "notice wording"; exit 1; }
C8b=$(lcard "Eight b"); F8b=$(lcf "$C8b"); setclaim "$F8b" S-dead "$(iso $(( $(date -u +%s) - 60 )))"
mkdir -p "$(dirname "$F8b")/comments/c0000000-0000-4000-8000-0000000000aa"
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: claude, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: claude, kind: agent, model: smoke}}\n---\n**START: the dead holder began here.**\n\n- plan\n' > "$(dirname "$F8b")/comments/c0000000-0000-4000-8000-0000000000aa/index.md"
t0=$(date +%s); O=$(L S-taker stake "$LB" "$C8b" --model smoke) || { echo "takeover of a dead lease refused"; exit 1; }
[ "$(csess "$F8b")" = S-taker ] && [ "$(( $(date +%s) - t0 ))" -ge 1 ] && grep -q -F '**START: the dead holder began here.**' <<<"$O" && [ "$(records "$C8b" "**Takeover notice**")" = 1 ] \
  || { echo "takeover: holder $(csess "$F8b"), output: $O"; exit 1; }
validate "$LB" >/dev/null; ok "lease: takeover posts the notice and waits; the holder renewing makes the taker back off; no change makes it stake"

# 9. check: held, lost, never-held
C9=$(lcard "Nine"); F9=$(lcf "$C9"); L S-nine stake "$LB" "$C9" --model smoke >/dev/null
[ "$(L S-nine check "$LB" "$C9" --model smoke)" = held ] || { echo "check: not held"; exit 1; }
setclaim "$F9" S-nine "$(cuntil "$F9")" fixer; [ "$(cname "$F9")" = fixer ] && [ "$(L S-nine check "$LB" "$C9" --model smoke)" = held ] || { echo "check compared by.name"; exit 1; }
TP=$(mpid S-nine "$C9"); kill "$TP"; waitfor '! alive "$TP"'; setclaim "$F9" S-nine "$(iso $(( $(date -u +%s) - 60 )))"
[ "$(L S-nine check "$LB" "$C9" --model smoke)" = held ] && [ "$(epoch "$(cuntil "$F9")")" -gt "$(( $(date -u +%s) + 1700 ))" ] \
  && TQ=$(mpid S-nine "$C9") && [ "$TQ" != "$TP" ] && alive "$TQ" || { echo "check: lapsed own lease not renewed or timer not restarted"; cat "$F9"; exit 1; }
S9=$(shasum < "$F9"); RC=0; CO=$(L S-stranger check "$LB" "$C9" --model smoke) || RC=$?
C9f=$(lcard "Nine free"); F9f=$(lcf "$C9f"); S9f=$(shasum < "$F9f"); RC2=0; CO2=$(L S-stranger check "$LB" "$C9f" --model smoke) || RC2=$?
[ "$CO$RC$CO2$RC2" = never-held4never-held4 ] && [ "$S9" = "$(shasum < "$F9")" ] && [ "$S9f" = "$(shasum < "$F9f")" ] \
  && [ "$(records "$C9" Lease)" = 0 ] && [ ! -e "$LT/lanework-lease/S-stranger" ] || { echo "check never-held: '$CO' $RC, '$CO2' $RC2"; exit 1; }
C9g=$(lcard "Nine gone"); F9g=$(lcf "$C9g"); L S-nine stake "$LB" "$C9g" --model smoke >/dev/null; TP=$(mpid S-nine "$C9g"); kill "$TP"; waitfor '! alive "$TP"'
perl -0pi -e 's/^claimed:.*\n(?:[ \t].*\n)*//m' "$F9g"
RC=0; CO=$(L S-nine check "$LB" "$C9g" --model smoke) || RC=$?; RC2=0; CO2=$(L S-nine check "$LB" "$C9g" --model smoke) || RC2=$?
[ "$CO$RC$CO2$RC2" = lost3lost3 ] && [ "$(records "$C9g" "**Lease lost**")" = 1 ] || { echo "check lost (claimed gone): '$CO' $RC, '$CO2' $RC2"; exit 1; }
validate "$LB" >/dev/null
ok "lease: check prints held, lost or never-held; renews a lapsed lease of its own and restarts a dead timer; compares the session id, not by.name; and writes nothing for a card this session never staked, free or held by another"

# 9b. the loss record's prefix is lib.sh's constant
LLP=$(. "$SK/lanework/scripts/lib.sh"; printf '%s' "${LEASE_LOST_PREFIX:-}"); [ "$LLP" = '**Lease lost**:' ] || { echo "LEASE_LOST_PREFIX: '$LLP'"; exit 1; }
for c in "$C1" "$C9g"; do R=$(grep -l -F 'Lease lost' "$(dirname "$(lcf "$c")")"/comments/*/index.md); bodyof "$R" | head -1 | grep -q -F -- "$LLP" || { echo "loss record does not open with the prefix"; cat "$R"; exit 1; }; done
ok "lease: the loss record opens with LEASE_LOST_PREFIX"

# 9c. three leases at once
CA=$(lcard "A"); CB=$(lcard "B"); CC=$(lcard "C"); for c in "$CA" "$CB" "$CC"; do L S-multi stake "$LB" "$c" --model smoke >/dev/null; done
PA=$(mpid S-multi "$CA"); PB=$(mpid S-multi "$CB"); PC=$(mpid S-multi "$CC")
[ "$(ls "$(dirname "$(mem S-multi "$CA")")" | grep -c -E '^[0-9a-f-]{36}$')" = 3 ] && alive "$PA" && alive "$PB" && alive "$PC" && [ "$PA" != "$PB" ] && [ "$PB" != "$PC" ] || { echo "three leases: files or timers"; exit 1; }
# a stale pid in B's memory that is now A's timer: release must stop only a timer of B's own board and card
perl -pi -e "s/^pid=.*/pid=$PA/" "$(mem S-multi "$CB")"
L S-multi release "$LB" "$CB" --model smoke >/dev/null; waitfor '! alive "$PB"' || { echo "release left B's timer"; exit 1; }
alive "$PA" || { echo "releasing B stopped A's timer through a stale pid"; exit 1; }
[ "$(L S-multi check "$LB" "$CA" --model smoke)$(L S-multi check "$LB" "$CC" --model smoke)" = heldheld ] && [ -z "$(csess "$(lcf "$CB")")" ] && alive "$PA" && alive "$PC" \
  || { echo "releasing one of three disturbed the others"; exit 1; }
ok "lease: one session holds three leases at once: three files, three timers, and releasing one leaves the other two held, even through a stale pid"

# 10. release
C10=$(lcard "Ten"); F10=$(lcf "$C10"); L S-ten stake "$LB" "$C10" --model smoke >/dev/null; TP=$(mpid S-ten "$C10")
L S-ten release "$LB" "$C10" --model smoke >/dev/null
[ -z "$(csess "$F10")" ] && ! grep -q '^claimed:' "$F10" && waitfor '! alive "$TP"' && [ ! -e "$(mem S-ten "$C10")" ] && grep -q '^modified: .*session: "S-ten"}}$' "$F10" \
  || { echo "release:"; cat "$F10"; exit 1; }
S10=$(shasum < "$F10"); O=$(L S-ten release "$LB" "$C10" --model smoke) && [ -z "$O" ] && [ "$S10" = "$(shasum < "$F10")" ] || { echo "release of no lease: '$O'"; exit 1; }
C10b=$(lcard "Ten b"); F10b=$(lcf "$C10b"); L S-ten stake "$LB" "$C10b" --model smoke >/dev/null; TP=$(mpid S-ten "$C10b"); S10=$(shasum < "$F10b")
RC=0; L S-owner release "$LB" "$C10b" --model smoke >/dev/null 2>&1 || RC=$?; [ $RC = 1 ] && [ "$S10" = "$(shasum < "$F10b")" ] || { echo "release of another's lease: rc $RC"; exit 1; }
L S-owner release "$LB" "$C10b" --model smoke --force >/dev/null
R=$(grep -l -F '**Lease released by force**' "$(dirname "$F10b")"/comments/*/index.md)
! grep -q '^claimed:' "$F10b" && grep -q -F "session S-ten held it until" "$R" && waitfor '! alive "$TP"' || { echo "forced release"; exit 1; }
validate "$LB" >/dev/null; ok "lease: release removes claimed and stops the timer; another session's release is refused; --force releases and records it"

# 11. the timer: renews by elapsed time, answers a notice within one poll, exits with CLAUDE_PID or the lease
C11=$(lcard "Eleven"); F11=$(lcf "$C11"); RE=5 L S-eleven stake "$LB" "$C11" --model smoke >/dev/null; U0=$(cuntil "$F11")
waitfor '[ "$(cuntil "$F11")" != "$U0" ]' || { echo "the timer did not renew after 5 polls"; exit 1; }
C11n=$(lcard "Eleven n"); F11n=$(lcf "$C11n"); L S-eleven stake "$LB" "$C11n" --model smoke >/dev/null; sleep 1.1; U0=$(cuntil "$F11n")
NI=$(uuidgen | tr A-Z a-z); mkdir -p "$(dirname "$F11n")/comments/$NI"; NA=$(date -u +%FT%TZ)
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: {name: claude, kind: agent, model: smoke, session: "S-x"}}\nmodified: {at: %s, by: {name: claude, kind: agent, model: smoke, session: "S-x"}}\n---\n**Takeover notice**: session S-x takes this card from session S-eleven at %s unless the lease is renewed first. It lapsed at %s.\n' "$NA" "$NA" "$NA" "$U0" > "$(dirname "$F11n")/comments/$NI/index.md"
t0=$(date +%s); waitfor '[ "$(cuntil "$F11n")" != "$U0" ]' || { echo "the timer did not answer the notice"; exit 1; }
standin; P11=$SP; C11p=$(lcard "Eleven p"); LPID=$P11 L S-eleven stake "$LB" "$C11p" --model smoke >/dev/null; TP=$(mpid S-eleven "$C11p")
alive "$TP" && kill "$P11" && waitfor '! alive "$TP"' || { echo "the timer outlived its CLAUDE_PID"; exit 1; }
ok "lease: the timer renews by elapsed time, answers a notice within one poll, and exits when its CLAUDE_PID is gone or the lease is lost"

# 11b. a renewal held between its read and its compare (LEASE_TEST_WRITE_PAUSE) while another write lands in place: it lands only
# on the card as it read it, else reads again. LWP <tmpdir> <session>: renewing at every poll, under a TMPDIR of each half's own, so
# the paused renewal's stage is the only one there; inpause waits for its read copy (lease-write.*/read), the pause follows it
LWP() { local d="$1" s="$2"; shift 2; CLAUDE_CODE_SESSION_ID="$s" CLAUDE_PID="$LPID" TMPDIR="$d" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_POLL=0.2 \
  LEASE_TEST_RENEW_EVERY=1 LEASE_TEST_WRITE_PAUSE=1 "$@"; }
inpause() { PD="$1"; waitfor '[ -n "$(ls "$PD"/lease-write.*/read 2>/dev/null)" ]'; }
ppid_of() { sed -n 's/^pid=//p' "$1/lanework-lease/$2/$(printf '%s' "$(cd "$LB" && pwd -P)" | shasum | cut -c1-16)/$3"; }
# inplace <file>: another script's write, staged and renamed over the card, no folder move: waiting dropped, order to the top (-5)
inplace() { perl -ne 'print unless /^waiting:/' "$1" | perl -pe 's/^order: .*$/order: -5/' > "$1.w" && mv "$1.w" "$1"; }
LPA=$(mktemp -d "$T/lease-pause-a.XXXXXX"); C11w=$(lcard "Eleven w"); F11w=$(lcf "$C11w")
perl -pi -e 's/^(order: .*)$/order: 999\nwaiting: {for: owner, since: 2026-01-01T00:00:00Z, comment: 00000000-0000-4000-8000-000000000000}/' "$F11w"
LWP "$LPA" S-pause "$LS" stake "$LB" "$C11w" --model smoke >/dev/null; inpause "$LPA" || { echo "11b: no renewal began"; exit 1; }
U0=$(cuntil "$F11w"); inplace "$F11w"
waitfor '[ "$(cuntil "$F11w")" != "$U0" ]' || { echo "11b: the held renewal never landed"; exit 1; }
! grep -q '^waiting:' "$F11w" && grep -q '^order: -5$' "$F11w" && [ "$(csess "$F11w")" = S-pause ] || { echo "11b: a renewal undid an in-place write:"; cat "$F11w"; exit 1; }
LWP "$LPA" S-pause "$LS" release "$LB" "$C11w" --model smoke >/dev/null
# the same pause, claimed changed to another session during it: the renewal writes nothing; the next poll posts one loss record
LPB=$(mktemp -d "$T/lease-pause-b.XXXXXX"); C11x=$(lcard "Eleven x"); F11x=$(lcf "$C11x")
LWP "$LPB" S-pausex "$LS" stake "$LB" "$C11x" --model smoke >/dev/null; TP=$(ppid_of "$LPB" S-pausex "$C11x")
inpause "$LPB" || { echo "11b: no renewal began on the second card"; exit 1; }
setclaim "$F11x" S-other "$(iso $(( $(date -u +%s) + 1500 )))"; H11x=$(shasum < "$F11x")
waitfor '! alive "$TP"' || { echo "11b: the timer outlived the changed claimed"; exit 1; }
[ "$H11x" = "$(shasum < "$F11x")" ] && [ "$(csess "$F11x")" = S-other ] && [ "$(records "$C11x" "**Lease lost**")" = 1 ] \
  || { echo "11b: a renewal over another session's claimed: records $(records "$C11x" "**Lease lost**")"; cat "$F11x"; exit 1; }
validate "$LB" >/dev/null
ok "lease: a renewal held through another script's in-place write keeps that write (no waiting, the new order); over another session's claimed it writes nothing and the next poll posts one Lease lost record"

# 11c. a memory file holding pid= empty (the timer started, its id not saved yet): the timer waits for its id, alive two polls later
C11e=$(lcard "Eleven e"); L S-epid stake "$LB" "$C11e" --model smoke >/dev/null; TP=$(mpid S-epid "$C11e")
perl -pi -e 's/^pid=.*/pid=/' "$(mem S-epid "$C11e")"; sleep 0.5
alive "$TP" || { echo "11c: the timer exited on an empty pid"; exit 1; }
L S-epid release "$LB" "$C11e" --model smoke >/dev/null; waitfor '! alive "$TP"' || { echo "11c: the timer outlived the release"; exit 1; }
ok "lease: a timer whose memory holds an empty pid keeps running, and still exits on release"

# 11d. TMPDIR on another volume than the board (a RAM disk mounted on a mktemp folder; skipped with a note when one cannot be made):
# the stage cannot be renamed over the card (EXDEV), so the write goes through a temp file at the board root, and none is left behind
RAMD=""; RAMM=$(mktemp -d "$T/lease-ram.XXXXXX")
ram_off() { [ -z "$RAMD" ] || { umount "$RAMM" 2>/dev/null || umount -f "$RAMM" 2>/dev/null; hdiutil detach "$RAMD" -quiet -force 2>/dev/null; RAMD=""; } || true; }
trap 'ram_off; lease_cleanup' EXIT
RAMD=$(hdiutil attach -nomount ram://8192 2>/dev/null | awk 'NR==1 {print $1}') || RAMD=""
if [ -n "$RAMD" ] && newfs_hfs -v leasesmoke "$RAMD" >/dev/null 2>&1 && mount -t hfs "$RAMD" "$RAMM" 2>/dev/null \
  && [ "$(stat -f %d "$RAMM")" != "$(stat -f %d "$LB")" ]; then
  LX() { local s="$1"; shift; CLAUDE_CODE_SESSION_ID="$s" CLAUDE_PID="$LPID" TMPDIR="$RAMM" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_POLL=0.2 \
    LEASE_TEST_RENEW_EVERY="${RE:-1}" "$LS" "$@"; }
  C11v=$(lcard "Eleven v"); F11v=$(lcf "$C11v"); RC=0; LX S-vol stake "$LB" "$C11v" --model smoke >/dev/null 2>"$T/lx.err" || RC=$?
  [ $RC = 0 ] && [ "$(csess "$F11v")" = S-vol ] || { echo "11d: stake across volumes: rc $RC, $(cat "$T/lx.err")"; ram_off; exit 1; }
  U0=$(cuntil "$F11v"); sleep 1.1
  waitfor '[ "$(cuntil "$F11v")" != "$U0" ]' || { echo "11d: the timer never renewed across volumes"; ram_off; exit 1; }
  RC=0; LX S-vol release "$LB" "$C11v" --model smoke >/dev/null 2>"$T/lx.err" || RC=$?
  [ $RC = 0 ] && ! grep -q '^claimed:' "$F11v" || { echo "11d: release across volumes: rc $RC, $(cat "$T/lx.err")"; ram_off; exit 1; }
  # an in-place write while the renewal holds its temp file, between the first compare and the second: the write survives
  C11y=$(lcard "Eleven y"); F11y=$(lcf "$C11y"); RE=1000 LX S-vol2 stake "$LB" "$C11y" --model smoke >/dev/null; U0=$(cuntil "$F11y"); sleep 1.1
  ( RC=0; LEASE_TEST_WRITE_PAUSE=1 RE=1000 LX S-vol2 renew "$LB" "$C11y" --model smoke >/dev/null 2>"$T/lx.err" || RC=$?; echo "$RC" > "$T/lx.rc" ) & RNP=$!
  waitfor '[ -n "$(ls "$LB"/.lease-write.*.lanework-tmp 2>/dev/null)" ]' || { echo "11d: the renewal never held a temp file"; ram_off; exit 1; }
  perl -pe 's/^Body line one\.$/Body edited in place./' "$F11y" > "$F11y.w" && mv "$F11y.w" "$F11y"; wait "$RNP"
  [ "$(cat "$T/lx.rc")" = 0 ] && grep -qx 'Body edited in place.' "$F11y" && [ "$(csess "$F11y")" = S-vol2 ] && [ "$(cuntil "$F11y")" != "$U0" ] \
    || { echo "11d: a renewal across volumes undid an in-place write: rc $(cat "$T/lx.rc"), $(cat "$T/lx.err")"; cat "$F11y"; ram_off; exit 1; }
  RE=1000 LX S-vol2 release "$LB" "$C11y" --model smoke >/dev/null
  # a SIGKILL of lease.sh while perl holds the temp file: the name carries perl's pid, so the sweep by another write leaves it and the write lands
  C11k=$(lcard "Eleven k"); F11k=$(lcf "$C11k"); C11m=$(lcard "Eleven m"); RE=1000 LX S-vol5 stake "$LB" "$C11k" --model smoke >/dev/null; U0=$(cuntil "$F11k"); sleep 1.1
  CLAUDE_CODE_SESSION_ID=S-vol5 CLAUDE_PID="$LPID" TMPDIR="$RAMM" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 LEASE_TEST_WRITE_PAUSE=3 \
    "$LS" renew "$LB" "$C11k" --model smoke >/dev/null 2>"$T/lx.err" & KLS=$!
  waitfor '[ -n "$(ls "$LB"/.lease-write.*.lanework-tmp 2>/dev/null)" ]' || { echo "11d: the kill case never held a temp file"; wait "$KLS"; ram_off; exit 1; }
  KF=$(ls "$LB"/.lease-write.*.lanework-tmp | head -1); KP=${KF%.lanework-tmp}; KP=${KP##*.}
  KPP=""; case "$KP" in ''|*[!0-9]*) ;; *) [ "$KP" -gt 1 ] && KPP=$(ps -o ppid= -p "$KP" 2>/dev/null | tr -d ' ') ;; esac
  if [ -z "$KPP" ] || [ "$KPP" = "$KP" ] || [ "$KPP" != "$KLS" ] || ! ps -ww -p "$KPP" -o command= 2>/dev/null | grep -qF "$LS"; then
    echo "11d: the temp file's pid ($KP, parent '$KPP') is not a process whose parent is the lease.sh started ($KLS)"; wait "$KLS"; ram_off; exit 1
  fi
  kill -9 "$KLS"; wait "$KLS" 2>/dev/null || true
  RE=1000 LX S-vol6 stake "$LB" "$C11m" --model smoke >/dev/null     # a second lease write on the board runs the sweep
  waitfor '[ "$(cuntil "$F11k")" != "$U0" ] && [ -z "$(ls "$LB"/.lease-write.*.lanework-tmp 2>/dev/null)" ]' 10 \
    || { echo "11d: the write of a SIGKILLed lease.sh was dropped (until unchanged or a temp file left)"; ram_off; exit 1; }
  RE=1000 LX S-vol5 release "$LB" "$C11k" --model smoke >/dev/null; RE=1000 LX S-vol6 release "$LB" "$C11m" --model smoke >/dev/null
  sleep 0.5; [ -z "$(find "$LB" -name '.lease-write.*.lanework-tmp' 2>/dev/null)" ] || { echo "11d: a temp file was left:"; find "$LB" -name '.lease-write.*'; ram_off; exit 1; }
  validate "$LB" >/dev/null
  ok "lease: with TMPDIR on another volume than the board, stake, the timer's renewal and release all write; a write landing while the temp file waits survives; no temp file is left"
else
  echo "# skip 11d: no RAM disk volume could be made; the cross-volume lease write is untested in this run"
fi
ram_off

# 11e. lease leftovers: odd session ids refused, the release pointer, the sweep of a dead write's temp file
C11e=$(lcard "Eleven e"); F11e=$(lcf "$C11e")
for sid in 'S,x' 'S}x' 'S\x'; do
  RC=0; L "$sid" stake "$LB" "$C11e" --model smoke >/dev/null 2>"$T/l11e.err" || RC=$?
  [ $RC = 2 ] && grep -qF "$sid" "$T/l11e.err" && ! grep -q '^claimed:' "$F11e" || { echo "11e: stake as '$sid': rc $RC, $(cat "$T/l11e.err")"; exit 1; }
done
L S-own stake "$LB" "$C11e" --model smoke >/dev/null; RC=0; L S-other release "$LB" "$C11e" --model smoke >/dev/null 2>"$T/l11e.err" || RC=$?
[ $RC = 1 ] && grep -qF 'lease.sh list' "$T/l11e.err" || { echo "11e: another session's release: rc $RC, $(cat "$T/l11e.err")"; exit 1; }
( : ) & DP=$!; wait "$DP"; sleep "$STANDIN_SECS" </dev/null >/dev/null 2>&1 & LV=$!; LSP+=("$LV"); echo "$LV" >> "$STANDINS"
DW="$LB/.lease-write.$C11e.$DP.lanework-tmp"; LW="$LB/.lease-write.$C11e.$LV.lanework-tmp"; : > "$DW"; : > "$LW"
P1W="$LB/.lease-write.$C11e.1.lanework-tmp"; : > "$P1W"          # pid 1 is live but not signalable as this user (kill -0 fails with EPERM)
L S-own renew "$LB" "$C11e" --model smoke >/dev/null
[ -e "$P1W" ] || { echo "11e: sweep: a live pid this user may not signal (1) had its temp file deleted"; exit 1; }
rm -f "$P1W"
[ ! -e "$DW" ] && [ -e "$LW" ] || { echo "11e: sweep: dead file present=$([ -e "$DW" ] && echo y || echo n), live file present=$([ -e "$LW" ] && echo y || echo n)"; exit 1; }
rm -f "$LW"; L S-own release "$LB" "$C11e" --model smoke >/dev/null; kill "$LV" 2>/dev/null || true
ok "lease: a session id with a comma, closing brace or backslash is refused (exit 2) with no claim written; another session's release names lease.sh list; a write sweeps the temp file of a dead pid and leaves a live one"

# 11f. find_card on a card in transit between lanes (renamed while the glob expands: in no lane): lease.sh's own function, run with
# a sleep that lands the card in Shaping (or, FDROP set, removes that copy of a card in two lanes), so its first look always
# misses, or always sees two. It looks again and finds the one; a card gone stays 1, a card in two lanes for good 2
FC=$(awk '/^find_card\(\) \{/,/^\}/' "$LS"); SHL2=$(dirname "$(lane_of "$LB" Shaping)"); FDROP=""
fc() { ( BOARD="$LB"; CID="$1"; eval "$FC"
  sleep() { if [ -d "$T/l11f-hold" ]; then /bin/mv "$T/l11f-hold" "$SHL2/$CID"; elif [ -n "$FDROP" ]; then rm -rf "$FDROP"; fi; command sleep "$@"; }
  find_card ); }
C11f=$(lcard "Eleven f"); mv "$LL/$C11f" "$T/l11f-hold"; RC=0; O=$(fc "$C11f") || RC=$?
[ $RC = 0 ] && [ "$O" = "$SHL2/$C11f/index.md" ] || { echo "11f: find_card on a card in transit: rc $RC, '$O'"; exit 1; }
cp -R "$SHL2/$C11f" "$LL/$C11f"; FDROP="$LL/$C11f"; RC=0; O=$(fc "$C11f") || RC=$?; FDROP=""
[ $RC = 0 ] && [ "$O" = "$SHL2/$C11f/index.md" ] || { echo "11f: find_card on a card in two lanes for a moment: rc $RC, '$O'"; exit 1; }
RC=0; fc 00000000-0000-4000-8000-000000000000 >/dev/null || RC=$?; [ $RC = 1 ] || { echo "11f: find_card on no card: rc $RC"; exit 1; }
cp -R "$SHL2/$C11f" "$LL/$C11f"; RC=0; fc "$C11f" >/dev/null || RC=$?; [ $RC = 2 ] || { echo "11f: find_card on a card in two lanes: rc $RC"; exit 1; }
rm -rf "$LL/$C11f"
ok "lease: find_card looks again for a card in transit between lanes, or in two for a moment, and finds it; no card is still 1, a card in two lanes 2"

# 11g. the timer across moves: a card moved between lanes ten times, then out of the board for 1 s (longer than find_card's
# retry, a few polls), keeps its timer; a card deleted ends it within a few polls
C11g=$(lcard "Eleven g"); L S-elg stake "$LB" "$C11g" --model smoke >/dev/null; TP=$(mpid S-elg "$C11g")
for i in 1 2 3 4 5; do mv "$LL/$C11g" "$SHL2/$C11g"; sleep 0.15; mv "$SHL2/$C11g" "$LL/$C11g"; sleep 0.15; done
mv "$LL/$C11g" "$T/l11g-hold"; sleep 1; mv "$T/l11g-hold" "$SHL2/$C11g"; sleep 1
alive "$TP" || { echo "11g: the timer exited while its card moved between lanes"; exit 1; }
rm -rf "$SHL2/$C11g"; waitfor '! alive "$TP"' || { echo "11g: the timer outlived its deleted card"; exit 1; }
# a card found but not readable (moved between the find and the read), or whose comment is gone when read (moved between the
# find and the thread read): shims on the timer's PATH, cat on the card and awk on its comment, each fail once. Neither ends it
CSH="$T/l11g-shim"; mkdir -p "$CSH"; printf '%s\n' '#!/bin/bash' \
  'case "${1:-}" in */"$L11G_CID"/index.md) [ ! -f "$L11G_ONCE" ] || { rm -f "$L11G_ONCE"; exit 1; } ;; esac; exec /bin/cat "$@"' > "$CSH/cat"
printf '%s\n' '#!/bin/bash' \
  'case "${@: -1}" in */"$L11G_CID"/comments/*/index.md) [ ! -f "$L11G_AONCE" ] || { rm -f "$L11G_AONCE"; exit 2; } ;; esac; exec /usr/bin/awk "$@"' > "$CSH/awk"; chmod +x "$CSH/cat" "$CSH/awk"
C11r=$(lcard "Eleven r"); NI=$(uuidgen | tr A-Z a-z); mkdir -p "$(dirname "$(lcf "$C11r")")/comments/$NI"
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n---\nA note.\n' > "$(dirname "$(lcf "$C11r")")/comments/$NI/index.md"
( export PATH="$CSH:$PATH" L11G_CID="$C11r" L11G_ONCE="$T/l11g-once" L11G_AONCE="$T/l11g-aonce"; L S-elr stake "$LB" "$C11r" --model smoke >/dev/null )
TP=$(mpid S-elr "$C11r"); : > "$T/l11g-once"; waitfor '[ ! -e "$T/l11g-once" ]' || { echo "11g: the cat shim never ran"; exit 1; }
sleep 0.6; alive "$TP" || { echo "11g: the timer exited on one unreadable read of its card"; exit 1; }
: > "$T/l11g-aonce"; waitfor '[ ! -e "$T/l11g-aonce" ]' || { echo "11g: the awk shim never ran"; exit 1; }
sleep 0.6; alive "$TP" || { echo "11g: the timer exited on one comment gone while its thread was read"; exit 1; }
L S-elr release "$LB" "$C11r" --model smoke >/dev/null; waitfor '! alive "$TP"' || { echo "11g: the timer outlived the release"; exit 1; }
ok "lease: the timer outlives its card's moves between lanes, a second out of the board, one failed read of the card and one of a comment, and exits once the card is deleted"

# 11h. the timer and an unwritable or unreadable memory (LEASE_TEST_POLL=1). A takeover notice the timer must save while the
# memory folder is read-only: the save fails, the timer lives on; restored, a later poll saves it. Then a memory file made
# unreadable: a foreground _timer ends at once with exit 0 (as released), never by set -e
L1() { local s="$1"; shift; CLAUDE_CODE_SESSION_ID="$s" CLAUDE_PID="$LPID" TMPDIR="$LT" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_POLL=1 LEASE_TEST_RENEW_EVERY=1000 "$LS" "$@"; }
C11h=$(lcard "Eleven h"); L1 S-elh stake "$LB" "$C11h" --model smoke >/dev/null; TP=$(mpid S-elh "$C11h"); MD=$(dirname "$(mem S-elh "$C11h")")
NI=$(uuidgen | tr A-Z a-z); mkdir -p "$LL/$C11h/comments/$NI"; NA=$(iso $(( $(date -u +%s) + 5 )))
printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: {name: claude, kind: agent, model: smoke, session: "S-elh2"}}\nmodified: {at: %s, by: {name: claude, kind: agent, model: smoke, session: "S-elh2"}}\n---\n**Takeover notice**: session S-elh2 takes this card from session S-elh at %s unless the lease is renewed first.\n' \
  "$NA" "$NA" "$NA" > "$LL/$C11h/comments/$NI/index.md"
chmod 500 "$MD"; sleep 2.5; chmod 700 "$MD"
alive "$TP" || { echo "11h: the timer exited while its memory folder was read-only"; exit 1; }
waitfor '[ "$(sed -n "s/^notice=//p" "$(mem S-elh "$C11h")")" = "$NA" ]' 5 || { echo "11h: the notice was never saved once the folder was writable again"; exit 1; }
L1 S-elh release "$LB" "$C11h" --model smoke >/dev/null; waitfor '! alive "$TP"' || { echo "11h: the timer outlived the release"; exit 1; }
C11k=$(lcard "Eleven k"); L1 S-elk stake "$LB" "$C11k" --model smoke >/dev/null; TP=$(mpid S-elk "$C11k"); MF=$(mem S-elk "$C11k")
kill "$TP"; waitfor '! alive "$TP"' || { echo "11h: the stake's timer did not end on kill"; exit 1; }
chmod 000 "$MF"; RC=0; CLAUDE_CODE_SESSION_ID=S-elk TMPDIR="$LT" LEASE_TEST_POLL=0.2 perl -e 'alarm 10; exec @ARGV' "$LS" _timer "$(cd "$LB" && pwd -P)" "$C11k" S-elk "$LPID" 2>/dev/null || RC=$?
chmod 600 "$MF"; [ "$RC" = 0 ] || { echo "11h: an unreadable memory file ended the timer with $RC, not 0"; exit 1; }
L1 S-elk release "$LB" "$C11k" --model smoke >/dev/null
ok "lease: the timer outlives a read-only memory folder and saves the notice once it is writable; an unreadable memory file ends it with exit 0"

# 12. list
C12l=$(lcard "Lapsed one"); setclaim "$(lcf "$C12l")" S-gone "$(iso $(( $(date -u +%s) - 600 )))"
C12v=$(lcard "Voided one"); setclaim "$(lcf "$C12v")" S-skew "$(iso $(( $(date -u +%s) + 7200 )))"
C12u=$(lcard "Unreadable one"); setclaim "$(lcf "$C12u")" S-skew "soon"
L S-multi renew "$LB" "$CA" --model smoke >/dev/null   # staked many cases back: renewed here, so "29 or 30 min left" never hangs on the cases' run time
LO=$("$LS" list "$LB"); line() { awk -F'\t' -v c="$1" '$1==c' <<<"$LO"; }
[ "$(line "$C12l" | cut -f2-)" = "$(printf 'claude (S-gone)\t10 min lapsed\tlapsed\tLapsed one')" ] || { echo "list lapsed: $(line "$C12l")"; exit 1; }
line "$C12v" | grep -q -E "$(printf '^[^\t]*\tclaude \\(S-skew\\)\t1[12][0-9] min left\tvoided\tVoided one$')" || { echo "list voided: $(line "$C12v")"; exit 1; }
line "$C12u" | grep -q -E "$(printf '\t-\tvoided\tUnreadable one$')" || { echo "list unreadable: $(line "$C12u")"; exit 1; }
line "$CA" | grep -q -E "$(printf '^%s\tclaude \\(S-multi\\)\t(29|30) min left\tlive\tA$' "$CA")" || { echo "list live: $(line "$CA")"; exit 1; }
[ -z "$(line "$C10")" ] && [ -z "$(line "$C2")" ] || { echo "list printed a card with no lease"; exit 1; }
ok "lease: list prints held cards with holder, time left, lapsed and voided, the title last"
C12q=$(lcard "Quoted one"); QN='a, b "c" \ d}'; L S-quo stake "$LB" "$C12q" --model smoke --name "$QN" >/dev/null
[ "$("$LS" list "$LB" | awk -F'\t' -v c="$C12q" '$1==c {print $2}')" = "$QN (S-quo)" ] || { echo "list cut a quoted name short: $("$LS" list "$LB" | awk -F'\t' -v c="$C12q" '$1==c')"; exit 1; }
L S-quo release "$LB" "$C12q" --model smoke >/dev/null
# an opening quote never closed (and no later quote on the claimed lines): the bare reading (text up to the next , or }), not an empty name
# (the claim is rewritten only after the release: a live timer would read the rewritten by as a lost lease)
C12r=$(lcard "Unclosed one"); L S-unq stake "$LB" "$C12r" --model smoke >/dev/null; cp "$(lcf "$C12r")" "$T/unq.claimed"; L S-unq release "$LB" "$C12r" --model smoke >/dev/null
cp "$(lcf "$C12r")" "$T/unq.bak"; cp "$T/unq.claimed" "$(lcf "$C12r")"; perl -pi -e 's/^claimed: .*(until: \S+?)\}$/claimed: {by: {name: "open, kind: agent}, $1}/' "$(lcf "$C12r")"; grep -q '^claimed: {by: {name: "open, kind: agent}, until: ' "$(lcf "$C12r")" || { echo "the unclosed-name rewrite did not land"; exit 1; }
[ "$("$LS" list "$LB" | awk -F'\t' -v c="$C12r" '$1==c {print $2}')" = '"open (?)' ] || { echo "list on an unclosed quoted name: $("$LS" list "$LB" | awk -F'\t' -v c="$C12r" '$1==c')"; exit 1; }
cp "$T/unq.bak" "$(lcf "$C12r")"
ok "lease: list prints a stake name holding a comma, quotes, a backslash and a brace whole, and an unclosed quoted name by the bare reading"
# a leased folded card and a leased tabbed card (lib.sh fm_title): 5 fields each, the title whole on one line; then both leave the board
C12f=$(lcard "Folded one"); perl -pi -e 's/^title: .*/title: folded over\n  two lines/' "$(lcf "$C12f")"
C12t=$(lcard "Tabbed one"); perl -pi -e 's/^title: .*/title: "tab\tinside"/' "$(lcf "$C12t")"
for c in $C12f $C12t; do setclaim "$(lcf "$c")" S-ttl "$(iso $(( $(date -u +%s) - 600 )))"; done
LO=$("$LS" list "$LB"); ltf() { awk -F'\t' -v c="$1" '$1==c {print NF "|" $5}' <<<"$LO"; }
[ "$(ltf "$C12f")" = "5|folded over two lines" ] && [ "$(ltf "$C12t")" = "5|tab inside" ] || { echo "list on folded and tabbed titles:"; grep -e "$C12f" -e "$C12t" <<<"$LO" | cat -t; exit 1; }
for c in $C12f $C12t; do mv "$(dirname "$(lcf "$c")")" "$T/lease-title-$c"; done
ok "lease: list prints a leased folded card and a leased tabbed card in 5 fields, the title whole with a space"

# work: the card-writing scripts check the lease first (post-comment, move-card, post-ask), on the lease board, before 13 releases
# what is left. LW <session> <cmd...>: the command as that session, with L's stand-in CLAUDE_PID, TMPDIR and knobs; LN: no session id
LW() { local s="$1"; shift; CLAUDE_CODE_SESSION_ID="$s" CLAUDE_PID="$LPID" TMPDIR="$LT" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_NOTICE_WAIT=1.5 \
  LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 "$@"; }
LN() { env -u CLAUDE_CODE_SESSION_ID CLAUDE_PID="$LPID" TMPDIR="$LT" "$@"; }
lw_fail() { echo "$1"; exit 1; }
PCS="$SK/work/scripts/post-comment.sh"; MCS="$SK/work/scripts/move-card.sh"; PAS="$SK/work/scripts/post-ask.sh"
cdir() { dirname "$(lcf "$1")"; }
ncom() { { ls "$(cdir "$1")/comments" 2>/dev/null || true; } | grep -c . || true; }
landed() { [ -n "$2" ] && [ -f "$(cdir "$1")/comments/$2/index.md" ]; }
# lostcard <session> <title>: a card that session staked, its timer stopped (so the script's own check finds the loss), now S-other's
lostcard() { local c tp; c=$(lcard "$2"); L "$1" stake "$LB" "$c" --model smoke >/dev/null; tp=$(mpid "$1" "$c"); kill "$tp"; waitfor '! alive "$tp"'
  setclaim "$(lcf "$c")" S-other "$(iso $(( $(date -u +%s) + 1500 )))"; echo "$c"; }

# 1. held: the comment lands, the card file (claimed with it) byte for byte
K1=$(lcard "PC held"); FK1=$(lcf "$K1"); L SW-one stake "$LB" "$K1" --model smoke >/dev/null; H=$(shasum < "$FK1")
RC=0; O=$(LW SW-one "$PCS" "$LB" "$K1" --body "$T/pc.md" --model smoke) || RC=$?
[ $RC = 0 ] && landed "$K1" "$O" && [ "$(ncom "$K1")" = 1 ] && [ "$H" = "$(shasum < "$FK1")" ] && [ "$(csess "$FK1")" = SW-one ] \
  || lw_fail "post-comment on a held card: rc $RC, comment '$O', comments $(ncom "$K1")"
ok "post-comment.sh on a card this session holds writes the comment and leaves the card, claimed with it, as it was"

# 2. a lapsed lease still this session's, its timer dead: renewed (until 30 minutes out, a new timer), then the comment lands
K2=$(lcard "PC lapsed"); FK2=$(lcf "$K2"); L SW-two stake "$LB" "$K2" --model smoke >/dev/null; TP=$(mpid SW-two "$K2"); kill "$TP"; waitfor '! alive "$TP"'
setclaim "$FK2" SW-two "$(iso $(( $(date -u +%s) - 60 )))"
RC=0; O=$(LW SW-two "$PCS" "$LB" "$K2" --body "$T/pc.md" --model smoke) || RC=$?; TQ=$(mpid SW-two "$K2")
[ $RC = 0 ] && landed "$K2" "$O" && [ "$(epoch "$(cuntil "$FK2")")" -gt $(( $(date -u +%s) + 1700 )) ] && [ "$TQ" != "$TP" ] && alive "$TQ" \
  || lw_fail "post-comment on a lapsed own lease: rc $RC, until $(cuntil "$FK2"), timer $TQ (was $TP)"
ok "post-comment.sh on a lapsed lease still this session's renews it, restarts its timer, and writes"

# 3. lost (another session's by on a card this session staked): exit 3, only the Lease lost record lands; a second call writes nothing
K3=$(lostcard SW-three "PC lost"); FK3=$(lcf "$K3"); H=$(shasum < "$FK3")
RC=0; O=$(LW SW-three "$PCS" "$LB" "$K3" --body "$T/pc.md" --model smoke 2>"$T/lw-err.txt") || RC=$?
[ $RC = 3 ] && [ -z "$O" ] && grep -q 'lost' "$T/lw-err.txt" && [ "$(records "$K3" "**Lease lost**")" = 1 ] && [ "$(ncom "$K3")" = 1 ] \
  && [ "$(records "$K3" 'Checked the clock rule')" = 0 ] && [ "$H" = "$(shasum < "$FK3")" ] \
  || lw_fail "post-comment on a lost lease: rc $RC, out '$O', comments $(ncom "$K3"), err: $(cat "$T/lw-err.txt")"
RC=0; LW SW-three "$PCS" "$LB" "$K3" --body "$T/pc.md" --model smoke --ahead 2 >/dev/null 2>&1 || RC=$?
[ $RC = 3 ] && [ "$(ncom "$K3")" = 1 ] && [ "$H" = "$(shasum < "$FK3")" ] || lw_fail "post-comment, a second call on a lost lease: rc $RC, comments $(ncom "$K3")"
ok "post-comment.sh on a lost lease exits 3 with the reason on stderr; only the Lease lost record lands, and a second call writes nothing at all"

# 4. not blocked: a free card, another session's lease this session never held, and no session id (even on the card lost in 3)
K4=$(lcard "PC free"); FK4=$(lcf "$K4"); H=$(shasum < "$FK4")
RC=0; O=$(LW SW-four "$PCS" "$LB" "$K4" --body "$T/pc.md" --model smoke) || RC=$?
[ $RC = 0 ] && landed "$K4" "$O" && [ "$H" = "$(shasum < "$FK4")" ] && [ ! -e "$LT/lanework-lease/SW-four" ] || lw_fail "post-comment on a free card: rc $RC"
K4o=$(lcard "PC another's"); FK4o=$(lcf "$K4o"); L SW-four-o stake "$LB" "$K4o" --model smoke >/dev/null; H=$(shasum < "$FK4o")
RC=0; O=$(LW SW-four "$PCS" "$LB" "$K4o" --body "$T/pc.md" --model smoke) || RC=$?
[ $RC = 0 ] && landed "$K4o" "$O" && [ "$H" = "$(shasum < "$FK4o")" ] && [ "$(csess "$FK4o")" = SW-four-o ] || lw_fail "post-comment on another session's lease, never held here: rc $RC"
RC=0; O=$(LN "$PCS" "$LB" "$K3" --body "$T/pc.md" --model smoke --ahead 3) || RC=$?
[ $RC = 0 ] && landed "$K3" "$O" && [ "$(ncom "$K3")" = 2 ] || lw_fail "post-comment with no session id: rc $RC (the check must be skipped)"
ok "post-comment.sh writes as today on a free card, on another session's lease this session never held, and with no session id"

# 5. a subagent: the lead's session id, --name fixer, writes under the lead's lease
K5=$(lcard "PC fixer"); FK5=$(lcf "$K5"); L SW-five stake "$LB" "$K5" --model smoke >/dev/null; H=$(shasum < "$FK5")
RC=0; O=$(LW SW-five "$PCS" "$LB" "$K5" --body "$T/pc.md" --model smoke --name fixer) || RC=$?
[ $RC = 0 ] && landed "$K5" "$O" && grep -q '^created:  {at: [^,]*, by: {name: fixer, kind: agent, model: smoke}}$' "$(cdir "$K5")/comments/$O/index.md" && [ "$H" = "$(shasum < "$FK5")" ] \
  || lw_fail "post-comment as fixer under the lead's lease: rc $RC"
ok "post-comment.sh as a subagent (the session's id, --name fixer) writes under its session's lease"

# 6. --session is a stamp label, never the holder: it neither rescues a lost lease nor blocks a held one
RC=0; LW SW-three "$PCS" "$LB" "$K3" --body "$T/pc.md" --model smoke --session SW-four-o --ahead 4 >/dev/null 2>&1 || RC=$?
[ $RC = 3 ] && [ "$(ncom "$K3")" = 2 ] || lw_fail "--session on a lost lease: rc $RC, comments $(ncom "$K3")"
RC=0; O=$(LW SW-one "$PCS" "$LB" "$K1" --body "$T/pc.md" --model smoke --session "some label" --ahead 2) || RC=$?
[ $RC = 0 ] && landed "$K1" "$O" && grep -q 'session: "some label"}}$' "$(cdir "$K1")/comments/$O/index.md" || lw_fail "--session on a held lease: rc $RC"
ok "post-comment.sh checks the environment's session id: --session neither rescues a lost lease nor blocks a held one"

# 7. --release: the comment lands, then claimed is gone and the timer has exited; on a lost lease nothing is released
K7=$(lcard "PC release"); FK7=$(lcf "$K7"); L SW-seven stake "$LB" "$K7" --model smoke >/dev/null; TP=$(mpid SW-seven "$K7")
RC=0; O=$(LW SW-seven "$PCS" "$LB" "$K7" --body "$T/pc.md" --model smoke --release) || RC=$?
[ $RC = 0 ] && landed "$K7" "$O" && ! grep -q '^claimed:' "$FK7" && waitfor '! alive "$TP"' && [ ! -e "$(mem SW-seven "$K7")" ] \
  || lw_fail "post-comment --release: rc $RC, comment '$O'"
K7l=$(lostcard SW-seven "PC release lost"); FK7l=$(lcf "$K7l"); H=$(shasum < "$FK7l")
RC=0; LW SW-seven "$PCS" "$LB" "$K7l" --body "$T/pc.md" --model smoke --release >/dev/null 2>&1 || RC=$?
[ $RC = 3 ] && [ "$H" = "$(shasum < "$FK7l")" ] && [ "$(csess "$FK7l")" = S-other ] && [ "$(ncom "$K7l")" = 1 ] || lw_fail "post-comment --release on a lost lease: rc $RC"
# the comment first: a comments folder that refuses the mv leaves the lease held, its timer alive (a release before the mv would not)
K7r=$(lcard "PC release ro"); FK7r=$(lcf "$K7r"); L SW-seven stake "$LB" "$K7r" --model smoke >/dev/null; TP=$(mpid SW-seven "$K7r")
mkdir -p "$(cdir "$K7r")/comments"; chmod 555 "$(cdir "$K7r")/comments"
RC=0; LW SW-seven "$PCS" "$LB" "$K7r" --body "$T/pc.md" --model smoke --release >/dev/null 2>&1 || RC=$?; chmod 755 "$(cdir "$K7r")/comments"
[ $RC != 0 ] && [ "$(ncom "$K7r")" = 0 ] && [ "$(csess "$FK7r")" = SW-seven ] && alive "$TP" && [ -f "$(mem SW-seven "$K7r")" ] || lw_fail "post-comment --release whose comment did not land released the lease: rc $RC"
# a free card and another session's lease never held here: the comment lands, nothing is released, a note says so
K7f=$(lcard "PC release free"); FK7f=$(lcf "$K7f"); K7o=$(lcard "PC release other's"); FK7o=$(lcf "$K7o"); L SW-seven-o stake "$LB" "$K7o" --model smoke >/dev/null
for c in "$K7f" "$K7o"; do f=$(lcf "$c"); H=$(shasum < "$f")
  RC=0; O=$(LW SW-seven "$PCS" "$LB" "$c" --body "$T/pc.md" --model smoke --release 2>"$T/lw-err.txt") || RC=$?
  [ $RC = 0 ] && landed "$c" "$O" && [ "$H" = "$(shasum < "$f")" ] && grep -q 'nothing released' "$T/lw-err.txt" || lw_fail "post-comment --release on a card never held here: rc $RC, err: $(cat "$T/lw-err.txt")"; done
[ "$(csess "$FK7o")" = SW-seven-o ] || lw_fail "post-comment --release released another session's lease"
ok "post-comment.sh --release lands the comment, then claimed is gone and the timer has exited; a comment that does not land releases nothing; on a lost lease, a free card and another's lease it releases nothing"

# 8. every existing refusal stays a no-op, lease untouched: a lapsed own lease (a check that ran would renew it) under a bad ask,
# a body with frontmatter, a taken second (every second from now to 10 s ahead seeded) and two cards with one uuid
K8=$(lcard "PC refusals"); FK8=$(lcf "$K8"); D8=$(cdir "$K8"); L SW-eight stake "$LB" "$K8" --model smoke >/dev/null; TP=$(mpid SW-eight "$K8"); kill "$TP"; waitfor '! alive "$TP"'
setclaim "$FK8" SW-eight "$(iso $(( $(date -u +%s) - 60 )))"; H=$(shasum < "$FK8"); M8=$(shasum < "$(mem SW-eight "$K8")")
printf '@owner maybe ship it; worth a try? and also this?\n' > "$T/lw-badask.md"
RC=0; LW SW-eight "$PCS" "$LB" "$K8" --body "$T/lw-badask.md" --model smoke >/dev/null 2>&1 || RC=$?; [ $RC = 1 ] || lw_fail "a failing ask under a lease: want exit 1, got $RC"
RC=0; LW SW-eight "$PCS" "$LB" "$K8" --body "$T/fm.md" --model smoke >/dev/null 2>&1 || RC=$?; [ $RC = 1 ] || lw_fail "a body with frontmatter under a lease: want exit 1, got $RC"
n=$(date -u +%s); for i in 0 1 2 3 4 5 6 7 8 9 10; do s=$(iso $((n + i))); mkdir -p "$D8/comments/00000000-8888-4888-8888-0000000000$((10 + i))"
  printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s}\nmodified: {at: %s}\n---\nseed\n' "$s" "$s" > "$D8/comments/00000000-8888-4888-8888-0000000000$((10 + i))/index.md"; done
RC=0; LW SW-eight "$PCS" "$LB" "$K8" --body "$T/pc.md" --model smoke --ahead 5 >/dev/null 2>"$T/lw-err.txt" || RC=$?
[ $RC = 1 ] && grep -q -- '--ahead' "$T/lw-err.txt" || lw_fail "a taken second under a lease: want exit 1 naming --ahead, got $RC"
rm -rf "$D8"/comments/00000000-8888-*
DUP8="$LB/00000000-0000-4000-8000-0000000000d8"; mkdir -p "$DUP8"; cp -R "$D8" "$DUP8/"
RC=0; LW SW-eight "$PCS" "$LB" "$K8" --body "$T/pc.md" --model smoke >/dev/null 2>&1 || RC=$?; rm -rf "$DUP8"; [ $RC = 2 ] || lw_fail "two cards with one uuid under a lease: want exit 2, got $RC"
[ "$H" = "$(shasum < "$FK8")" ] && [ "$(ncom "$K8")" = 0 ] && [ "$M8" = "$(shasum < "$(mem SW-eight "$K8")")" ] && ! alive "$TP" && [ "$(records "$K8" Lease)" = 0 ] \
  || lw_fail "a refused post touched the lease or wrote: comments $(ncom "$K8")"
ok "post-comment.sh stays a no-op on every existing refusal (bad ask, frontmatter, a taken second, two cards with one uuid), the lease untouched"

# move-card: held moves; lost is exit 3, nothing moved or posted; another's lease, a free card and no session id move as today
SHL=$(dirname "$(lane_of "$LB" Shaping)"); printf 'Moved on.\n\n**Evidence**: none needed.\n' > "$T/lw-mc.md"
M1=$(lcard "MC held"); L SW-m stake "$LB" "$M1" --model smoke >/dev/null
RC=0; O=$(LW SW-m "$MCS" "$LB" "$M1" Shaping --model smoke --comment "$T/lw-mc.md") || RC=$?
[ $RC = 0 ] && [ -f "$SHL/$M1/index.md" ] && [ ! -e "$LL/$M1" ] && [ "$(csess "$SHL/$M1/index.md")" = SW-m ] && [ "$(ncom "$M1")" = 1 ] || lw_fail "move-card on a held card: rc $RC, '$O'"
M2=$(lostcard SW-m "MC lost"); H=$(shasum < "$LL/$M2/index.md")
RC=0; LW SW-m "$MCS" "$LB" "$M2" Shaping --model smoke --comment "$T/lw-mc.md" >/dev/null 2>"$T/lw-err.txt" || RC=$?
[ $RC = 3 ] && grep -q 'lost' "$T/lw-err.txt" && [ -f "$LL/$M2/index.md" ] && [ ! -e "$SHL/$M2" ] && [ "$H" = "$(shasum < "$LL/$M2/index.md")" ] \
  && [ "$(ncom "$M2")" = 1 ] && [ "$(records "$M2" "**Lease lost**")" = 1 ] || lw_fail "move-card on a lost lease: rc $RC, comments $(ncom "$M2"), err: $(cat "$T/lw-err.txt")"
M3=$(lcard "MC another's"); L SW-m-o stake "$LB" "$M3" --model smoke >/dev/null; M4=$(lcard "MC free")
for c in "$M3" "$M4"; do RC=0; LW SW-m "$MCS" "$LB" "$c" Shaping --model smoke >/dev/null || RC=$?; [ $RC = 0 ] && [ -f "$SHL/$c/index.md" ] || lw_fail "move-card on a card never held here: rc $RC"; done
[ "$(csess "$SHL/$M3/index.md")" = SW-m-o ] && [ ! -e "$(mem SW-m "$M4")" ] || lw_fail "move-card on a card never held here touched its lease"
RC=0; LN "$MCS" "$LB" "$M2" Shaping --model smoke >/dev/null || RC=$?; [ $RC = 0 ] && [ -f "$SHL/$M2/index.md" ] || lw_fail "move-card with no session id: rc $RC"
validate "$LB" >/dev/null
ok "move-card.sh checks the lease before it moves: held moves; lost exits 3, nothing moved or posted; another's lease, a free card and no session id move as today"

# post-ask: on a lost lease neither the ask nor waiting lands; held (the control) lands both
A1=$(lostcard SW-a "PA lost"); FA1=$(lcf "$A1"); H=$(shasum < "$FA1")
RC=0; LW SW-a "$PAS" "$LB" "$A1" --body "$T/ask1.md" --for anyone --model smoke >/dev/null 2>&1 || RC=$?
[ $RC = 3 ] && [ "$H" = "$(shasum < "$FA1")" ] && ! grep -q '^waiting:' "$FA1" && [ "$(ncom "$A1")" = 1 ] && [ "$(records "$A1" "**Lease lost**")" = 1 ] \
  && [ "$(records "$A1" 'Ship the thing today')" = 0 ] || lw_fail "post-ask on a lost lease: rc $RC, comments $(ncom "$A1")"
A2=$(lcard "PA held"); FA2=$(lcf "$A2"); L SW-a stake "$LB" "$A2" --model smoke >/dev/null
RC=0; O=$(LW SW-a "$PAS" "$LB" "$A2" --body "$T/ask1.md" --for anyone --model smoke) || RC=$?
[ $RC = 0 ] && landed "$A2" "$O" && grep -q "^waiting: {for: anyone, since: [^,]*, comment: $O}\$" "$FA2" && [ "$(csess "$FA2")" = SW-a ] || lw_fail "post-ask on a held lease: rc $RC"
validate "$LB" >/dev/null
ok "post-ask.sh on a lost lease writes neither the ask nor waiting (exit 3, the Lease lost record only); on a held one both land"

# label-card: the lease check first. Lost: exit 3, nothing written to the card; held: labels land and the claim stays; no session id: as today
LCS="$SK/work/scripts/label-card.sh"
Y1=$(lostcard SW-l "LC lost"); FY1=$(lcf "$Y1"); H=$(shasum < "$FY1")
RC=0; LW SW-l "$LCS" "$LB" "$FY1" "tagged" --model smoke >/dev/null 2>"$T/lw-err.txt" || RC=$?
[ $RC = 3 ] && grep -q 'lost' "$T/lw-err.txt" && [ "$H" = "$(shasum < "$FY1")" ] && ! grep -q 'tagged' "$FY1" && [ "$(records "$Y1" "**Lease lost**")" = 1 ] \
  || lw_fail "label-card on a lost lease: rc $RC, err: $(cat "$T/lw-err.txt")"
Y2=$(lcard "LC held"); FY2=$(lcf "$Y2"); L SW-l2 stake "$LB" "$Y2" --model smoke >/dev/null
RC=0; LW SW-l2 "$LCS" "$LB" "$FY2" "tagged" --model smoke >/dev/null || RC=$?
[ $RC = 0 ] && grep -q '^labels: \[{text: "tagged"' "$FY2" && [ "$(csess "$FY2")" = SW-l2 ] || lw_fail "label-card on a held card: rc $RC"
RC=0; LN "$LCS" "$LB" "$FY1" "tagged" --model smoke >/dev/null || RC=$?
[ $RC = 0 ] && grep -q '^labels: \[{text: "tagged"' "$FY1" || lw_fail "label-card with no session id: rc $RC"
validate "$LB" >/dev/null
ok "label-card.sh checks the lease before it writes: lost exits 3 and the card is untouched; held labels it and keeps the claim; no session id writes as today"

# 10. another copy of the board: a card this session holds on LB, the same uuid on a copy made before the stake, is never held
# there; the write to the copy passes and posts no loss, and the lease on LB stays held (also through a symlink and a trailing slash)
KC=$(lcard "PC board copy"); FKC=$(lcf "$KC"); LBC="$T/Lease copy.lanework"; cp -R "$LB" "$LBC"; ln -s "$LB" "$T/lease-link"
L SW-copy stake "$LB" "$KC" --model smoke >/dev/null; TP=$(mpid SW-copy "$KC"); FCC=$(ls "$LBC"/*/"$KC"/index.md)
RC=0; O=$(LW SW-copy "$PCS" "$LBC" "$KC" --body "$T/pc.md" --model smoke --name fixer) || RC=$?
[ $RC = 0 ] && [ -n "$O" ] && [ -f "$(dirname "$FCC")/comments/$O/index.md" ] && ! grep -rqs -F '**Lease lost**' "$(dirname "$FCC")/comments" \
  || lw_fail "post-comment on a copy of the board: rc $RC (want a never-held write, no loss record)"
RC=0; CO=$(L SW-copy check "$LB" "$KC" --model smoke 2>/dev/null) || RC=$?; RC2=0; O=$(LW SW-copy "$PCS" "$LB" "$KC" --body "$T/pc.md" --model smoke) || RC2=$?
CL=$(L SW-copy check "$T/lease-link/" "$KC" --model smoke 2>/dev/null || true)
[ "$CO$RC$RC2$CL" = held00held ] && landed "$KC" "$O" && alive "$TP" && [ "$(csess "$FKC")" = SW-copy ] && [ "$(records "$KC" "**Lease lost**")" = 0 ] \
  || lw_fail "after a write to a copy: check '$CO' $RC, post rc $RC2, via a symlink '$CL', timer $(alive "$TP" && echo alive || echo gone)"
rm -rf "$LBC" "$T/lease-link"
ok "lease: the memory is keyed by board too: a write to a copy of the board passes as never held, and the lease on the board itself stays held, its timer alive, through a symlink and a trailing slash"

# 11. lanework/scripts/lease.sh missing beside work: post-comment and move-card skip the check with a note on stderr and write as today
SOLO="$T/solo/skills"; mkdir -p "$SOLO/lanework/scripts"; cp "$SK/lanework/scripts/lib.sh" "$SOLO/lanework/scripts/"; cp -R "$SK/work" "$SOLO/work"
# both on a lost lease (K3 is SW-three's loss), so a check that ran would refuse
KS=$(lostcard SW-solo "MC solo")
RC=0; O=$(LW SW-three "$SOLO/work/scripts/post-comment.sh" "$LB" "$K3" --body "$T/pc.md" --model smoke --ahead 6 2>"$T/lw-err.txt") || RC=$?
[ $RC = 0 ] && landed "$K3" "$O" && [ "$(grep -c 'lease.sh' "$T/lw-err.txt")" = 1 ] || lw_fail "post-comment with no lease.sh: rc $RC, err: $(cat "$T/lw-err.txt")"
RC=0; LW SW-solo "$SOLO/work/scripts/move-card.sh" "$LB" "$KS" Shaping --model smoke >/dev/null 2>"$T/lw-err.txt" || RC=$?
[ $RC = 0 ] && [ -f "$SHL/$KS/index.md" ] && grep -q 'lease.sh' "$T/lw-err.txt" || lw_fail "move-card with no lease.sh: rc $RC, err: $(cat "$T/lw-err.txt")"
rm -rf "$T/solo"; validate "$LB" >/dev/null
ok "post-comment.sh and move-card.sh with no lanework/scripts/lease.sh beside work skip the check with one note on stderr and write as today"

# script headers (lanework group): found-board render failure, usage strings, and usage errors exit 2
HB="$T/hdr-lw"; rm -rf "$HB"; mkdir -p "$HB"; HFB="$SK/lanework/scripts/found-board.sh"
HFA=(--index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --model smoke)
# item 3: a template with a slot no --var fills exits 2 and writes nothing; before the fix exit 255 and an empty folder. An existing folder stays.
RC=0; HO=$("$HFB" "$HB/Slot.lanework" "${HFA[@]}" 2>&1) || RC=$?
[ $RC = 2 ] && [ ! -e "$HB/Slot.lanework" ] && [[ "$HO" == *unfilled* ]] || { echo "unfilled slot: rc $RC, $(ls -d "$HB"/Slot* 2>&1): $HO"; exit 1; }
mkdir "$HB/Pre.lanework"; RC=0; "$HFB" "$HB/Pre.lanework" "${HFA[@]}" >/dev/null 2>&1 || RC=$?
[ $RC = 2 ] && [ -d "$HB/Pre.lanework" ] && [ -z "$(ls -A "$HB/Pre.lanework")" ] || { echo "unfilled slot, existing empty folder: rc $RC"; exit 1; }
ok "found-board.sh: a template that fails to render exits 2 with its message and creates no folder; an existing empty folder is left as it was"
# item 6: the non-board usage line names --ignore-board-copy
HE=$(python3 -B "$SK/lanework/scripts/heal-board.py" "$HB" 2>&1 >/dev/null) || true
[[ "$HE" == *--ignore-board-copy* ]] || { echo "heal-board usage: $HE"; exit 1; }
ok "heal-board.py: the usage line printed for a non-board names --ignore-board-copy"
# item 7: _timer with a wrong argument count says so; --force appears once in the usage
HL="$SK/lanework/scripts/lease.sh"
RC=0; HE=$("$HL" _timer a b 2>&1 >/dev/null) || RC=$?; [ $RC = 2 ] && [[ "$HE" == *"_timer is internal"* ]] || { echo "_timer a b: rc $RC: $HE"; exit 1; }
RC=0; HE=$("$HL" bogus 2>&1 >/dev/null) || RC=$?; HU=${HE#*usage: }
[ $RC = 2 ] && [ "$(grep -o -e '\[--force\]' <<<"$HU" | wc -l | tr -d ' ')" = 1 ] || { echo "lease usage: rc $RC: $HE"; exit 1; }
ok "lease.sh: a wrong _timer argument count prints that it is internal and exits 2; the usage lists [--force] once, under release"
# option C: usage errors exit 2 and write nothing (found-board.sh: unknown argument, a flag with no value, no argument; read-board.sh: no or unknown argument; not a board stays 1)
for bad in "--bogus" "--index" "--lanes" "--title" "--var" "--labels" "--model" "--name"; do
  rm -rf "$HB/Bad.lanework"; RC=0; "$HFB" "$HB/Bad.lanework" "${HFA[@]}" $bad >/dev/null 2>&1 || RC=$?
  [ $RC = 2 ] && [ ! -e "$HB/Bad.lanework" ] || { echo "found-board.sh ... $bad: rc $RC"; exit 1; }
done
RC=0; "$HFB" >/dev/null 2>&1 || RC=$?; [ $RC = 2 ] || { echo "found-board.sh no argument: rc $RC"; exit 1; }
HR="$SK/lanework/scripts/read-board.sh"
RC=0; "$HR" >/dev/null 2>&1 || RC=$?; [ $RC = 2 ] || { echo "read-board.sh no argument: rc $RC"; exit 1; }
RC=0; "$HR" "$LB" --bogus >/dev/null 2>&1 || RC=$?; [ $RC = 2 ] || { echo "read-board.sh unknown argument: rc $RC"; exit 1; }
RC=0; "$HR" "$HB/none.lanework" >/dev/null 2>&1 || RC=$?; [ $RC = 1 ] || { echo "read-board.sh not a board: rc $RC"; exit 1; }
ok "found-board.sh and read-board.sh: an unknown argument, a flag with no value or no argument exits 2 and writes nothing; read-board.sh on a non-board stays 1"

# 9. the prose: under skills/work/ no START is read as a claim; START is defined once, in writing.md, and linked; the lease is named to subagents
printf '%s\n' '- **A START / plan comment is a claim.**' | grep 'START' | grep -q -i 'claim' || lw_fail "the START-claim pattern misses the line it retired"
SC=$(grep -rn 'START' "$SK/work" | grep -i 'claim' || true); [ -z "$SC" ] || lw_fail "a START read as a claim under skills/work/: $SC"
[ "$(grep -c '^## START$' "$SK/work/references/writing.md" || true)" = 1 ] && [ -z "$(grep -rl '^#* START' "$SK/work" | grep -v '/references/writing\.md$' || true)" ] \
  || lw_fail "START is not defined once, in writing.md"
for f in companions fixer lead; do grep -q -F '`writing.md` § START' "$SK/work/references/$f.md" || lw_fail "$f.md does not link writing.md § START"; done
grep -q '^Lease: ' "$SK/work/templates/farmed-prompt.md" && grep -q -i 'never run the lease script to stake' "$SK/work/templates/farmed-prompt.md" \
  && grep -q 'A fixer never stakes' "$SK/work/references/fixer.md" && grep -q 'stakes and releases leases' "$SK/work/references/team.md" \
  || lw_fail "the lease is not named in farmed-prompt.md, fixer.md or team.md"
ok "work prose: no START read as a claim; START defined once, in writing.md, and linked from companions, fixer and lead; the farmed prompt names the lease; a fixer never stakes"

# plan: claim-ticket.sh stakes and resolve-ticket.sh checks and releases, through lease.sh, on a plan board of their own. PLS <session>
# <cmd...>: the command as that session, under CLAUDE_PID=PCP (a stand-in of its own, else L's), L's TMPDIR and the test knobs
PB="$T/Lease Plan.lanework"; "$PS/found-plan-board.sh" "$PB" --model smoke >/dev/null; mkguide "$PB" 130; PBR=$(cd "$PB" && pwd -P)
PLS() { local s="$1"; shift; CLAUDE_CODE_SESSION_ID="$s" CLAUDE_PID="${PCP:-$LPID}" TMPDIR="$LT" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_NOTICE_WAIT="${NW:-1.5}" \
  LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 "$@"; }
ptk() { bfirst "$PS/file-ticket.sh" "$PB" "$1" --type research --body "$T/t.md" --model smoke; }
pf() { ls "$PB"/*/"$1"/index.md; }
plb() { sed -n 's/^title: "\(.*\)"$/\1/p' "$(dirname "$(dirname "$(pf "$1")")")/index.md"; }
pmem() { printf '%s' "$LT/lanework-lease/$1/$(printf '%s' "$PBR" | shasum | cut -c1-16)/$2"; }
pmpid() { sed -n 's/^pid=//p' "$(pmem "$1" "$2")"; }
pcount() { { grep -l -F -- "$2" "$(dirname "$(pf "$1")")"/comments/*/index.md 2>/dev/null || true; } | grep -c . || true; }
pclaim() { PLS "$1" "$PS/claim-ticket.sh" "$PB" "$2" --model smoke >/dev/null; }
pres() { local s="$1" c="$2"; shift 2; PLS "$s" "$PS/resolve-ticket.sh" "$PB" "$c" --resolution "$T/res1.md" --model smoke "$@"; }
pl_fail() { echo "$1"; exit 1; }
# released <session> <card> <timer pid>: no claimed key in any layout, the timer gone, the memory file gone, no Lease lost record
released() { [ -n "$3" ] && ! grep -q -E '^(claimed:|  (by|until):)' "$(pf "$2")" && fm_parses "$(pf "$2")" && waitfor "! alive $3" && [ ! -e "$(pmem "$1" "$2")" ] \
  && [ "$(pcount "$2" "**Lease lost**")" = 0 ]; }

# P1. claim stakes, then moves
PC1=$(ptk "Staked"); RC=0; PLS S-pa "$PS/claim-ticket.sh" "$PB" "$PC1" --model smoke >/dev/null || RC=$?
F=$(pf "$PC1"); U=$(cuntil "$F"); D=$(( $(epoch "${U:-1970-01-01T00:00:00Z}") - $(date -u +%s) ))
[ $RC = 0 ] && [ "$(plb "$PC1")" = Working ] && [ "$(csess "$F")" = S-pa ] && [ "$D" -ge 1790 ] && [ "$D" -le 1801 ] && [ "$(pcount "$PC1" '**Claimed** by')" = 1 ] \
  && alive "$(pmpid S-pa "$PC1")" || pl_fail "plan claim: rc $RC, lane $(plb "$PC1"), session '$(csess "$F")', until '$U'"
validate "$PB" >/dev/null; PLS S-pa "$LS" release "$PB" "$PC1" --model smoke
ok "plan claim stakes a lease and moves to Working: claimed.by.session is the session, until 30 minutes ahead, one Claimed comment, the board validates"

# P2. a Frontier ticket another session holds: the claim backs off, writing nothing, the holder named
PC2=$(ptk "Held"); PLS S-pholder "$LS" stake "$PB" "$PC2" --model smoke >/dev/null; H=$(sum "$PB")
RC=0; PLS S-pa "$PS/claim-ticket.sh" "$PB" "$PC2" --model smoke >/dev/null 2>"$T/pl-err.txt" || RC=$?
[ $RC = 1 ] && [ "$(plb "$PC2")" = Frontier ] && [ "$(pcount "$PC2" '**Claimed**')" = 0 ] && [ "$(csess "$(pf "$PC2")")" = S-pholder ] && [ "$H" = "$(sum "$PB")" ] \
  && grep -q S-pholder "$T/pl-err.txt" && ! grep -q 'not released' "$T/pl-err.txt" && [ ! -e "$(pmem S-pa "$PC2")" ] || pl_fail "plan claim over a held ticket: rc $RC, lane $(plb "$PC2"), err: $(cat "$T/pl-err.txt")"
PLS S-pholder "$LS" release "$PB" "$PC2" --model smoke
ok "plan claim backs off a Frontier ticket another session holds: exit 1, the holder on stderr, the board byte for byte"

# P2b. a claim ended (TERM) during its stake: the stake lands, then the claim's trap releases it. A long stake wait opens the window
PC2b=$(ptk "Ended"); F=$(pf "$PC2b"); M2b=$(timers_logged)
env CLAUDE_CODE_SESSION_ID=S-pterm CLAUDE_PID="$LPID" TMPDIR="$LT" LEASE_TEST_STAKE_WAIT=3 LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 \
  "$PS/claim-ticket.sh" "$PB" "$PC2b" --model smoke >/dev/null 2>"$T/pl-err.txt" & CLP=$!
waitfor 'grep -q "^claimed" "$F"' || pl_fail "plan claim TERM: the stake never wrote claimed"
kill -TERM "$CLP"; RC=0; wait "$CLP" 2>/dev/null || RC=$?
[ "$RC" != 0 ] && [ "$(plb "$PC2b")" = Frontier ] && ! grep -q -E '^(claimed:|  (by|until):)' "$(pf "$PC2b")" && [ ! -e "$(pmem S-pterm "$PC2b")" ] \
  && waitfor '[ -z "$(timers_left "$M2b" " $PC2b ")" ]' && [ "$(pcount "$PC2b" '**Claimed**')" = 0 ] && [ "$(pcount "$PC2b" "**Lease lost**")" = 0 ] \
  || pl_fail "plan claim TERM during the stake: rc $RC, lane $(plb "$PC2b"), session '$(csess "$(pf "$PC2b")")', err: $(cat "$T/pl-err.txt"), timers: $(timers_show $(timers_left "$M2b"))"
ok "plan claim ended during its stake releases what the stake left: Frontier, no claimed, no timer, no memory, no Claimed comment"

# P2c. a claim ended once its own move has put the card in Working has landed: it keeps the lease. Shims on that one claim's
# PATH hold it at a set point (each marks a file, then waits for the release file PL_SHIM_GO, 30 s at most): mv just after the
# card's own move into Working, mkdir on the comments folder after it. The TERM lands there every time, the release after it
PSH="$T/plan-shim"; mkdir -p "$PSH"
printf '%s\n' '#!/bin/bash' 'r=0; /bin/mv "$@" || r=$?' \
  'hold() { : > "$PL_SHIM_MARK"; local e=$((SECONDS + 30)); until [ -f "$PL_SHIM_GO" ] || [ $SECONDS -ge $e ]; do sleep 0.1; done; }' \
  'case "${@: -1}" in *"/${PL_SHIM_MV:-none}") hold ;; esac' 'exit $r' > "$PSH/mv"
printf '%s\n' '#!/bin/bash' 'hold() { : > "$PL_SHIM_MARK"; local e=$((SECONDS + 30)); until [ -f "$PL_SHIM_GO" ] || [ $SECONDS -ge $e ]; do sleep 0.1; done; }' \
  'case "${@: -1}" in */comments) [ -z "${PL_SHIM_DIR:-}" ] || hold ;; esac' \
  'exec /bin/mkdir "$@"' > "$PSH/mkdir"; chmod +x "$PSH/mv" "$PSH/mkdir"
WLN=$(basename "$(dirname "$(lane_of "$PB" Working)")")
for hold in move comment; do
  PC2c=$(ptk "Landed $hold"); rm -f "$T/pl-mark" "$T/pl-go"; SV=PL_SHIM_MV; SVV="$WLN/$PC2c"; [ $hold = move ] || { SV=PL_SHIM_DIR; SVV=1; }
  env PATH="$PSH:$PATH" "$SV=$SVV" PL_SHIM_MARK="$T/pl-mark" PL_SHIM_GO="$T/pl-go" CLAUDE_CODE_SESSION_ID=S-pkeep CLAUDE_PID="$LPID" TMPDIR="$LT" LEASE_TEST_STAKE_WAIT=0.3 \
    LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 "$PS/claim-ticket.sh" "$PB" "$PC2c" --model smoke >/dev/null 2>"$T/pl-err.txt" & CLP=$!
  waitfor '[ -f "$T/pl-mark" ]' 30 || { : > "$T/pl-go"; pl_fail "plan claim landed ($hold): the shim never held the claim"; }
  kill -TERM "$CLP"; : > "$T/pl-go"; RC=0; wait "$CLP" 2>/dev/null || RC=$?
  [ "$RC" != 0 ] && [ "$(plb "$PC2c")" = Working ] && [ "$(csess "$(pf "$PC2c")")" = S-pkeep ] && [ -f "$(pmem S-pkeep "$PC2c")" ] && alive "$(pmpid S-pkeep "$PC2c")" \
    && [ "$(pcount "$PC2c" "**Lease lost**")" = 0 ] || pl_fail "plan claim ended at the $hold: rc $RC, lane $(plb "$PC2c"), session '$(csess "$(pf "$PC2c")")', err: $(cat "$T/pl-err.txt")"
  PLS S-pkeep "$LS" release "$PB" "$PC2c" --model smoke
done
validate "$PB" >/dev/null
ok "plan claim ended during or after its own move into Working keeps its lease: claimed, the timer and the memory stay"

# P2e. a card moved out of Frontier into Working by someone else while the stake waits: the claim refuses and releases its stake
PC2e=$(ptk "Moved away"); F=$(pf "$PC2e"); RC=0
env CLAUDE_CODE_SESSION_ID=S-pmoved CLAUDE_PID="$LPID" TMPDIR="$LT" LEASE_TEST_STAKE_WAIT=2 LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1000 \
  "$PS/claim-ticket.sh" "$PB" "$PC2e" --model smoke >/dev/null 2>"$T/pl-err.txt" & CLP=$!
waitfor 'grep -q "^claimed" "$F"' || pl_fail "plan claim moved away: the stake never wrote claimed"
mv "$(dirname "$F")" "$(dirname "$(lane_of "$PB" Working)")/$PC2e"; wait "$CLP" 2>/dev/null || RC=$?
[ $RC = 1 ] && [ "$(plb "$PC2e")" = Working ] && ! grep -q -E '^(claimed:|  (by|until):)' "$(pf "$PC2e")" && [ ! -e "$(pmem S-pmoved "$PC2e")" ] \
  && grep -q 'is in Working, not Frontier' "$T/pl-err.txt" && [ "$(pcount "$PC2e" '**Claimed**')" = 0 ] || pl_fail "plan claim on a card moved away: rc $RC, err: $(cat "$T/pl-err.txt")"
ok "plan claim on a card moved into Working by someone else during the stake exits 1 and releases its stake"

# P2d. a stake refused with exit 2 (a session id with a space) leaves nothing to release: no false "release by hand"
PC2d=$(ptk "Bad session"); H=$(sum "$PB")
RC=0; env CLAUDE_CODE_SESSION_ID='a b' CLAUDE_PID="$LPID" TMPDIR="$LT" "$PS/claim-ticket.sh" "$PB" "$PC2d" --model smoke >/dev/null 2>"$T/pl-err.txt" || RC=$?
[ $RC = 1 ] && [ "$H" = "$(sum "$PB")" ] && grep -q 'stake exit 2' "$T/pl-err.txt" && ! grep -q 'by hand' "$T/pl-err.txt" \
  || pl_fail "plan claim on a stake exit 2: rc $RC, err: $(cat "$T/pl-err.txt")"
ok "plan claim refused by a stake exit 2 writes nothing and prints no release by hand"

# P3. two claims at once from two sessions: one holder, one Claimed comment
PC3=$(ptk "Raced")
( RC=0; PLS S-pra "$PS/claim-ticket.sh" "$PB" "$PC3" --model smoke >/dev/null 2>&1 || RC=$?; echo "$RC" > "$T/pr-a" ) & RPA=$!
( RC=0; PLS S-prb "$PS/claim-ticket.sh" "$PB" "$PC3" --model smoke >/dev/null 2>&1 || RC=$?; echo "$RC" > "$T/pr-b" ) & RPB=$!
wait "$RPA" "$RPB"; RA=$(cat "$T/pr-a"); RB=$(cat "$T/pr-b"); WIN=$(csess "$(pf "$PC3")")
{ { [ "$RA$RB" = 01 ] && [ "$WIN" = S-pra ]; } || { [ "$RA$RB" = 10 ] && [ "$WIN" = S-prb ]; }; } && [ "$(plb "$PC3")" = Working ] && [ "$(pcount "$PC3" '**Claimed**')" = 1 ] \
  || pl_fail "plan claim race: a=$RA b=$RB holder=$WIN lane $(plb "$PC3") claimed comments $(pcount "$PC3" '**Claimed**')"
LOSER=S-pra; [ "$WIN" = S-pra ] && LOSER=S-prb; [ ! -e "$(pmem "$LOSER" "$PC3")" ] && [ "$(pcount "$PC3" "**Lease lost**")" = 0 ] || pl_fail "plan claim race: the loser kept a lease memory or a loss was recorded"
PLS "$WIN" "$LS" release "$PB" "$PC3" --model smoke; validate "$PB" >/dev/null
ok "plan claim race leaves one holder: one exit 0, one exit 1, one Claimed comment, the lease naming the winner"

# P4. no session id, or no CLAUDE_PID: exit 1, nothing written (--session is a stamp label, never the holder)
PC4=$(ptk "Sessionless"); H=$(sum "$PB")
RC=0; env -u CLAUDE_CODE_SESSION_ID CLAUDE_PID="$LPID" TMPDIR="$LT" "$PS/claim-ticket.sh" "$PB" "$PC4" --model smoke --session s1 >/dev/null 2>&1 || RC=$?
RC2=0; env -u CLAUDE_PID CLAUDE_CODE_SESSION_ID=S-pa TMPDIR="$LT" "$PS/claim-ticket.sh" "$PB" "$PC4" --model smoke >/dev/null 2>&1 || RC2=$?
[ "$RC$RC2" = 11 ] && [ "$H" = "$(sum "$PB")" ] && [ "$(plb "$PC4")" = Frontier ] || pl_fail "plan claim without a session id or CLAUDE_PID: rc $RC $RC2"
ok "plan claim without a session id (--session given or not) or a CLAUDE_PID exits 1 and writes nothing"

# P5. resolve drops claimed (the flow line of a short session id, the 3-line block of a real one), keeps waiting, and stops the timer
SIDP=$(uuidgen | tr A-Z a-z); PC5=$(ptk "Flow lease"); PC5b=$(ptk "Block lease")
pclaim S-pa "$PC5"; pclaim "$SIDP" "$PC5b"; grep -q '^claimed: {' "$(pf "$PC5")" && grep -q '^claimed:$' "$(pf "$PC5b")" || pl_fail "plan resolve: the fixtures are not one flow and one block claimed"
for e in "S-pa $PC5" "$SIDP $PC5b"; do
  read -r s c <<<"$e"; TP=$(pmpid "$s" "$c"); F=$(pf "$c"); awk -v w="$WBLOCK" '{print} /^order:/ {print w}' "$F" > "$T/pw.md"; mv "$T/pw.md" "$F"
  RC=0; pres "$s" "$c" --session R-label >/dev/null 2>"$T/pl-err.txt" || RC=$?
  # one write: the card's last stamp is the resolve's own (--session R-label), never a release clearing claimed after it
  [ $RC = 0 ] && [ "$(plb "$c")" = Resolved ] && [ "$(grep -c -E '^(waiting:|  (for|since|comment):)' "$(pf "$c")")" = 4 ] && released "$s" "$c" "$TP" \
    && grep -q '^modified: {at: [0-9TZ:-]*, by: {name: claude, kind: agent, model: smoke, session: "R-label"}}$' "$(pf "$c")" \
    || { cat "$(pf "$c")"; pl_fail "plan resolve did not release ($s): rc $RC, err: $(cat "$T/pl-err.txt")"; }
done
validate "$PB" >/dev/null; ok "plan resolve releases the lease: no claimed in flow or block form, waiting kept, the timer stopped, no Lease lost record"

# P6. resolve refuses another session's lease, writing nothing: one this session lost (the check posts the one loss record), and one
# it never held, live or lapsed. A Working ticket with no lease (claimed before the lease) still resolves
# the lost one: its timer stopped first, so the resolve's own check finds the loss (else the timer may post the record first)
PC6=$(ptk "Lost"); pclaim S-pa "$PC6"; TP=$(pmpid S-pa "$PC6"); kill "$TP" 2>/dev/null || true; waitfor "! alive $TP"; setclaim "$(pf "$PC6")" S-pthief "$(iso $(( $(date -u +%s) + 1500 )))"; H=$(shasum < "$(pf "$PC6")")
RC=0; pres S-pa "$PC6" >/dev/null 2>"$T/pl-err.txt" || RC=$?
[ $RC = 1 ] && [ "$(plb "$PC6")" = Working ] && [ "$H" = "$(shasum < "$(pf "$PC6")")" ] && [ "$(pcount "$PC6" "**Lease lost**")" = 1 ] \
  || pl_fail "plan resolve on a lost lease: rc $RC, lane $(plb "$PC6"), loss records $(pcount "$PC6" "**Lease lost**"), err: $(cat "$T/pl-err.txt")"
PLS S-pthief "$LS" release "$PB" "$PC6" --model smoke   # the stand-in thief's claimed, written by hand: gone before the last check
PC6b=$(ptk "Theirs"); pclaim S-powner "$PC6b"
for u in "$(iso $(( $(date -u +%s) + 1500 )))" "$(iso $(( $(date -u +%s) - 60 )))"; do
  setclaim "$(pf "$PC6b")" S-powner "$u"; H=$(sum "$PB"); RC=0; pres S-pa "$PC6b" >/dev/null 2>"$T/pl-err.txt" || RC=$?
  [ $RC = 1 ] && [ "$(plb "$PC6b")" = Working ] && [ "$H" = "$(sum "$PB")" ] && grep -q S-powner "$T/pl-err.txt" \
    || pl_fail "plan resolve over another session's lease (until $u): rc $RC, err: $(cat "$T/pl-err.txt")"
done
PLS S-powner "$LS" release "$PB" "$PC6b" --model smoke
RC=0; pres S-pa "$PC6b" >/dev/null || RC=$?; [ $RC = 0 ] && [ "$(plb "$PC6b")" = Resolved ] || pl_fail "plan resolve of a Working ticket with no lease: rc $RC"
validate "$PB" >/dev/null; ok "plan resolve refuses another session's lease: lost here (one Lease lost record) or never held here, live or lapsed: exit 1, nothing written; a Working ticket with no lease resolves"

# P7. out of scope from Working releases
PC7=$(ptk "Ruled out"); pclaim S-pa "$PC7"; TP=$(pmpid S-pa "$PC7")
RC=0; pres S-pa "$PC7" --to out-of-scope >/dev/null || RC=$?
[ $RC = 0 ] && [ "$(plb "$PC7")" = "Out of scope" ] && released S-pa "$PC7" "$TP" || pl_fail "plan out-of-scope from Working: rc $RC, lane $(plb "$PC7")"
ok "plan out-of-scope from Working releases the lease"

# P8. resume: lease.sh stake on a Working ticket, no move. Refused while the holder's lease is live; staked after a release; a lapsed
# lease of a session that died is taken after the notice (the knob's wait), and the taker resolves
PC8=$(ptk "Resumed"); standin; PCP=$SP pclaim S-pfirst "$PC8"; O8=$(sed -n 's/^order: //p' "$(pf "$PC8")")
RC=0; PLS S-pnext "$LS" stake "$PB" "$PC8" --model smoke >/dev/null 2>&1 || RC=$?
[ $RC = 1 ] && [ "$(csess "$(pf "$PC8")")" = S-pfirst ] || pl_fail "plan resume over a live lease: rc $RC, holder $(csess "$(pf "$PC8")")"
PLS S-pfirst "$LS" release "$PB" "$PC8" --model smoke; RC=0; PLS S-pnext "$LS" stake "$PB" "$PC8" --model smoke >/dev/null || RC=$?
[ $RC = 0 ] && [ "$(csess "$(pf "$PC8")")" = S-pnext ] && [ "$(plb "$PC8")" = Working ] && [ "$(sed -n 's/^order: //p' "$(pf "$PC8")")" = "$O8" ] \
  && [ "$(pcount "$PC8" "**Takeover notice**")" = 0 ] || pl_fail "plan resume after a release: rc $RC, holder $(csess "$(pf "$PC8")")"
PLS S-pnext "$LS" release "$PB" "$PC8" --model smoke
PC8b=$(ptk "Orphaned"); standin; DEAD=$SP; PCP=$DEAD pclaim S-pdead "$PC8b"; TP=$(pmpid S-pdead "$PC8b")
kill "$DEAD"; waitfor "! alive $TP" || pl_fail "plan resume: the dead session's timer outlived its CLAUDE_PID"
RC=0; PLS S-pnext "$LS" stake "$PB" "$PC8b" --model smoke >/dev/null 2>&1 || RC=$?
[ $RC = 1 ] && [ "$(csess "$(pf "$PC8b")")" = S-pdead ] || pl_fail "plan resume took a live lease of a dead session: rc $RC"
setclaim "$(pf "$PC8b")" S-pdead "$(iso $(( $(date -u +%s) - 60 )))"
t0=$(date +%s); RC=0; PLS S-pnext "$LS" stake "$PB" "$PC8b" --model smoke >/dev/null || RC=$?
[ $RC = 0 ] && [ "$(( $(date +%s) - t0 ))" -ge 1 ] && [ "$(csess "$(pf "$PC8b")")" = S-pnext ] && [ "$(plb "$PC8b")" = Working ] \
  && [ "$(pcount "$PC8b" "**Takeover notice**")" = 1 ] || pl_fail "plan resume of a lapsed lease: rc $RC, holder $(csess "$(pf "$PC8b")")"
TP=$(pmpid S-pnext "$PC8b"); RC=0; pres S-pnext "$PC8b" >/dev/null || RC=$?
[ $RC = 0 ] && [ "$(plb "$PC8b")" = Resolved ] && released S-pnext "$PC8b" "$TP" || pl_fail "plan resume: the taker's resolve: rc $RC"
validate "$PB" >/dev/null; ok "plan resume stakes a Working ticket without moving it: refused while the lease is live, staked after a release, and a dead session's lapsed lease taken after the notice"

# every plan case released what it staked: no lease on the board, no timer for it
[ -z "$("$LS" list "$PB")" ] && waitfor '[ -z "$(timers_left 0 "_timer $PBR ")" ]' || pl_fail "plan cases left a lease or a timer: $("$LS" list "$PB") $(timers_show $(timers_left 0 "_timer $PBR "))"
ok "plan cases leave no lease and no timer on their board"

# 12z. every wrapper that can start a timer logs its pid: a stake through each adds one live timer to the log, the one its memory
# names, and its release ends it. Not here: PE (the plan cases' wrapper, checked there; this section has none), LLL
# (its stand-in already ended), LN (no session) and LX (the RAM disk, gone)
LWD=$(mktemp -d "$T/lease-log-tmp.XXXXXX"); ZPID=$LPID; standin; LPID=$SP   # a fresh stand-in: LPID's sleep may be over under load
for zw in L L1 LW LWP LRP PLS; do
  zc=$(lcard "Logged $zw"); zs="S-log-$zw"; zd=$LT; zm=$(timers_logged)
  case $zw in
    L|L1) "$zw" "$zs" stake "$LB" "$zc" --model smoke >/dev/null ;;
    LW) LW "$zs" "$LS" stake "$LB" "$zc" --model smoke >/dev/null ;;
    LWP) zd=$LWD; LWP "$zd" "$zs" "$LS" stake "$LB" "$zc" --model smoke >/dev/null ;;
    LRP) zd=$LWD; LRP "$zd" "$zs" stake "$LB" "$zc" || { echo "12z: LRP never read the card"; exit 1; }; wait "$LRPP" ;;
    PLS) PCP="" PLS "$zs" "$LS" stake "$LB" "$zc" --model smoke >/dev/null ;;
  esac
  zp=$(timers_left "$zm" " $zc $zs "); zq=$(sed -n 's/^pid=//p' "$zd/lanework-lease/$zs"/*/"$zc" 2>/dev/null || true)
  [ -n "$zp" ] && [ "$zp" = "$zq" ] || { echo "12z: $zw's timer is not logged: logged '$zp', memory '$zq'"; timers_show $zq; exit 1; }
  CLAUDE_CODE_SESSION_ID="$zs" TMPDIR="$zd" "$LS" release "$LB" "$zc" --model smoke >/dev/null
  waitfor '! timer_alive "$zp"' || { echo "12z: $zw's timer outlived its release:"; timers_show "$zp"; exit 1; }
done
LPID=$ZPID
ok "lease timers by pid: a stake through each wrapper (L, L1, LW, LWP, LRP, PLS) logs exactly its memory's timer pid, and the release ends it"

# 13. nothing left: release what is held, end the stand-ins; every timer must be gone within a poll
for c in $(awk -F'\t' '$4=="live"{print $1}' <<<"$("$LS" list "$LB")"); do
  s=$(csess "$(lcf "$c")"); L "$s" release "$LB" "$c" --model smoke >/dev/null || true; done
for p in ${LSP[@]+"${LSP[@]}"}; do stop_standin "$p"; done; LSP=()
waitfor '[ -z "$(timers_left)" ]' || { echo "timers left:"; timers_show $(timers_left); exit 1; }
validate "$LB" >/dev/null; ok "lease: no timer process is left after the run"
# lease.sh on a card that starts with a UTF-8 byte-order mark, its claim this session's and live, the session's memory of it in place (a
# misread claim is then a loss; CLAUDE_PID empty, or a dead pid for stake: no timer): check prints held and list shows the lease, as unmarked, in both locales; stake, renew and release refuse
# by name, nothing written (no Lease lost record either)
BL="$T/bom-lease.lanework"; bom_pipeline "$BL"; BLID=$(basename "$BC"); BLF="$BC/index.md"; BLT=$(mktemp -d "$T/bom-lease-tmp.XXXXXX")
awk -v u="$(date -u -v+1200S +%FT%TZ)" '{ print } /^modified:/ && !d { print "claimed:"; print "  by: {name: claude, kind: agent, model: smoke, session: \"S-bom\"}"; print "  until: " u; d = 1 }' "$BLF" > "$BLF.new" && mv "$BLF.new" "$BLF"
BLE() { local l=$1; shift; env CLAUDE_PID="${BLPID:-}" CLAUDE_CODE_SESSION_ID=S-bom TMPDIR="$BLT" LC_ALL="$l" "$SK/lanework/scripts/lease.sh" "$@"; }
[ "$(BLE C check "$BL" "$BLID" --model smoke 2>/dev/null)" = held ] || { echo "lease.sh check on the unmarked card: want held"; exit 1; }
want_list=$(BLE C list "$BL" | cut -f1,2,4); [ -n "$want_list" ] || { echo "lease.sh list on the unmarked card: want its lease"; exit 1; }
bomify "$BLF"
for L in $BOM_LOCALES; do
  s0=$(sum "$BL")
  rc=0; out=$(BLE $L check "$BL" "$BLID" --model smoke 2>"$T/bom-err") || rc=$?
  { [ "$rc" = 0 ] && [ "$out" = held ] && [ "$(sum "$BL")" = "$s0" ]; } || { echo "lease.sh check on a marked card ($L): want held, exit 0, nothing written (rc $rc): $out"; cat "$T/bom-err"; exit 1; }
  [ "$(BLE $L list "$BL" | cut -f1,2,4)" = "$want_list" ] || { echo "lease.sh list on a marked card ($L): want the unmarked card's line"; exit 1; }
  for sub in stake renew release; do
    rc=0; BLPID=999999 BLE $L $sub "$BL" "$BLID" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
    bom_refused "lease.sh $sub on a marked card ($L)" "$rc" "$T/bom-err" "$BLID" "$BL" "$s0"
  done
done
ok "lease.sh reads a claim through a byte-order mark (check held, list) and refuses stake, renew and release by name, nothing written (C and UTF-8)"
# lease.sh stake over another session's lapsed claim on a card that starts with a UTF-8 byte-order mark: refused by name up front, so no
# Takeover notice lands and nothing is written (C and UTF-8)
BLO="$T/bom-takeover.lanework"; bom_pipeline "$BLO"; BLOID=$(basename "$BC"); BLOF="$BC/index.md"; BLOT=$(mktemp -d "$T/bom-takeover-tmp.XXXXXX")
awk -v u="$(date -u -v-600S +%FT%TZ)" '{ print } /^modified:/ && !d { print "claimed:"; print "  by: {name: claude, kind: agent, model: smoke, session: \"S-gone\"}"; print "  until: " u; d = 1 }' "$BLOF" > "$BLOF.new" && mv "$BLOF.new" "$BLOF"
bomify "$BLOF"
for L in $BOM_LOCALES; do
  s0=$(sum "$BLO"); rc=0
  LC_ALL=$L CLAUDE_CODE_SESSION_ID=S-new CLAUDE_PID=999999 TMPDIR="$BLOT" LEASE_TEST_NOTICE_WAIT=0.5 LEASE_TEST_STAKE_WAIT=0.1 \
    "$SK/lanework/scripts/lease.sh" stake "$BLO" "$BLOID" --model smoke >/dev/null 2>"$T/bom-err" || rc=$?
  bom_refused "lease.sh stake over a lapsed claim on a marked card ($L)" "$rc" "$T/bom-err" "$BLOID" "$BLO" "$s0"
  [ ! -d "$BC/comments" ] || { echo "lease.sh stake on a marked card ($L): a comment landed"; exit 1; }
done
ok "lease.sh stake over another session's lapsed claim on a card that starts with a byte-order mark is refused up front: no Takeover notice, nothing written (C and UTF-8)"
# lease.sh write_card on a spelled modified key: stake and release replace it; a CRLF card is refused (a line-end rule in the writer
# would let the stake through)
c=$(lcard "CRLF stake"); f=$(lcf "$c"); perl -pi -e 's/\n/\r\n/' "$f"; cp "$f" "$T/rk-crlf-card"
rc=0; L S-rk stake "$LB" "$c" --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
{ [ "$rc" = 1 ] && cmp -s "$f" "$T/rk-crlf-card" && [ ! -d "$(dirname "$f")/comments" ]; } || { echo "lease.sh stake on a CRLF card: want exit 1, the card byte-identical (rc $rc)"; cat "$T/rk-err"; exit 1; }
rm -rf "$(dirname "$f")"
ok "lease.sh stake on a CRLF card: refused, the card byte-identical"
RKF=""
for form in $RK_FORMS; do
  c=$(lcard "Stake $form"); f=$(lcf "$c"); rk_spell "$f" "$form"
  rc=0; L S-rk stake "$LB" "$c" --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
  { [ "$rc" = 0 ] && o=$(rk_ok "$f" modified); } || RKF="${RKF}lease.sh stake, $form (rc $rc): ${o:-$(cat "$T/rk-err")}"$'\n'
  o=""; rk_spell "$f" "$form"
  rc=0; L S-rk release "$LB" "$c" --model smoke >/dev/null 2>"$T/rk-err" || rc=$?
  { [ "$rc" = 0 ] && o=$(rk_ok "$f" modified); } || RKF="${RKF}lease.sh release, $form (rc $rc): ${o:-$(cat "$T/rk-err")}"$'\n'
  o=""; rm -rf "$(dirname "$f")"
done
waitfor '[ -z "$(timers_left 0 " S-rk ")" ]' || RKF="${RKF}a timer of these cases is left"$'\n'
[ -z "$RKF" ] || { echo "restamps of a spelled modified key:"; printf '%s' "$RKF"; exit 1; }
ok "lease.sh stake and release replace a spaced, quoted or block modified: written once, canonical"
# a value that holds a comment over several lines (card 796fa76d): stake, renew and release leave it as written, never a key the comment ate;
# a value with no comment is still compacted (controls: a `#` in quotes or a word, a quoted value over two lines, a comment on the key's own line)
ckey() { awk -v k="$2" '$0 ~ ("^" k ":") {f=1; print; next} f && /^[ \t]/ {print; next} {f=0}' "$1"; }   # ckey <file> <key>: the key's lines
CMF=""
cm_keys=(icon created x1 x2 x3 x4 x5 x6)
cm_texts=($'icon: {glyph: star, # why\n  tint: x}\n'
  $'created:  {at: 2026-01-01T00:00:00Z, # why\n  by: {name: smoke, kind: agent, model: smoke}}\n'
  $'x1: {a: 1,#c\n  b: 2}\n' $'x2: {#c\n  a: 2}\n' $'x3: {"glyph":#why\n  star}\n'
  $'x4:\n  - a # why\n  - b\n' $'x5:\n  - a # why\n      b\n' $'x6:\n  k: a # why\n    b: 1\n')
for i in "${!cm_keys[@]}"; do
  k=${cm_keys[$i]}; c=$(lcard "Comment $k"); f=$(lcf "$c")
  if [ "$k" = created ]; then CX="${cm_texts[$i]}" perl -0pi -e 's/^created:.*\n/$ENV{CX}/m' "$f"
  else CX="${cm_texts[$i]}" perl -0pi -e 's/^(order: 1024\n)/$1$ENV{CX}/m' "$f"; fi
  before=$(ckey "$f" "$k"); [ "$(grep -c . <<<"$before")" -ge 2 ] || { echo "fixture: $k is not over lines"; exit 1; }
  for w in stake renew release; do
    rc=0; L S-cmt "$w" "$LB" "$c" --model smoke >/dev/null 2>"$T/cm-err" || rc=$?
    [ "$rc" = 0 ] && [ "$(ckey "$f" "$k")" = "$before" ] || CMF="${CMF}lease.sh $w, $k (rc $rc): $(ckey "$f" "$k" | tr '\n' '|')"$'\n'
    case $w in stake|renew) grep -q 'session: "S-cmt"' "$f" || CMF="${CMF}lease.sh $w, $k: the lease did not land"$'\n' ;; release) ! grep -q '^claimed:' "$f" || CMF="${CMF}lease.sh release, $k: still claimed"$'\n' ;; esac
  done
  rm -rf "$(dirname "$f")"
done
# controls: compacted as today, on the same three writes
cm_keys=(y1 y2 y3); cm_texts=($'y1:\n  glyph: "a #b"\n  tint: c#d\n' $'y2:\n  glyph: "a #\n    b"\n  tint: c\n' $'y3: # note\n  glyph: g\n  tint: c\n')
for i in "${!cm_keys[@]}"; do
  k=${cm_keys[$i]}; c=$(lcard "Plain $k"); f=$(lcf "$c"); CX="${cm_texts[$i]}" perl -0pi -e 's/^(order: 1024\n)/$1$ENV{CX}/m' "$f"
  rc=0; L S-cmt stake "$LB" "$c" --model smoke >/dev/null 2>"$T/cm-err" || rc=$?
  [ "$rc" = 0 ] && [ "$(ckey "$f" "$k" | grep -c .)" = 1 ] || CMF="${CMF}lease.sh stake, $k: want one compact line (rc $rc): $(ckey "$f" "$k" | tr '\n' '|')"$'\n'
  v=$(ckey "$f" "$k"); case $k in y1) grep -qF 'a #b' <<<"$v" || CMF="${CMF}lease.sh stake, $k: the quoted value changed"$'\n' ;; y2) grep -qF 'a # b' <<<"$v" || CMF="${CMF}lease.sh stake, $k: the quoted value changed"$'\n' ;; y3) grep -qF '# note' <<<"$v" || CMF="${CMF}lease.sh stake, $k: the key's comment was lost"$'\n' ;; esac
  L S-cmt release "$LB" "$c" --model smoke >/dev/null 2>&1 || true; rm -rf "$(dirname "$f")"
done
waitfor '[ -z "$(timers_left 0 " S-cmt ")" ]' || CMF="${CMF}a timer of these cases is left"$'\n'
[ -z "$CMF" ] || { echo "lease writes on a value that holds a comment:"; printf '%s' "$CMF"; exit 1; }
ok "lease.sh stake, renew and release leave a value as written when a comment sits inside it over lines (icon, created, a flow with the comment after { or , or a quoted key's colon, a block list or map with a deeper line under a commented item), the lease landing each time; a # in quotes or a word, a quoted value over two lines and a comment on the key's own line are still compacted"
# a key the reader did not read in full (card 2d46e2e9): stake, renew and release leave its lines byte for byte, the lease landing each time and
# the validator's verdict unchanged; found-board.sh does the same for a template; the layouts compaction rewrites today are pinned
hkey() { awk -v k="$2" '$0 ~ ("^" k ":") {f=1; print; next} f && /^([ \t]|-)/ {print; next} {f=0}' "$1"; }   # hkey <file> <key>: the key's lines, a column-0 `- ` item included
hkv() { { python3 "$LB/.schema/bin/lanework-validate.py" "$1" 2>&1 || true; } | grep '^FAIL' | sed 's/ — .*//' || true; }   # the validator's verdict on one file, its line number out
HKF=""
hk_keys=(labels labels labels labels icon extra labels labels labels labels labels labels waiting created tags labels labels extra labels)
hk_names=(short-item stray short-key-in-item col0-dash icon-short unknown-short dup-block dup-flow long-indent pct at backtick waiting-short created-short-by tags-wrapped tab-line quoted-twice depth-two flow-in-block)
hk_texts=($'labels:\n  - {text: a}\n - {text: b}\n  - {text: c}\n'
  $'labels:\n  - {text: a}\n  junk here\n  - {text: b}\n'
  $'labels:\n  - text: a\n    rank: 1\n   color: red\n  - text: b\n'
  $'labels:\n  - {text: a}\n- {text: b}\n'
  $'icon:\n  glyph: star\n tint: x\n'
  $'extra:\n  a: 1\n b: 2\n'
  $'labels:\n  - text: a\n    rank: 1\n    text: b\n'
  $'labels:\n  - {text: a, text: b}\n'
  $'labels:\n  - text: a\n      rank: 3\n'
  $'labels:\n  - %x\n  - b\n'
  $'labels:\n  - @x\n  - b\n'
  $'labels:\n  - `x\n  - b\n'
  $'waiting:\n  for: anyone\n since: 2026-01-01T00:00:00Z\n'
  $'created:\n  at: 2026-01-01T00:00:00Z\n  by:\n    name: smoke\n   kind: agent\n'
  $'tags: [a: b,\n  c]\n'
  $'labels:\n  - {text: a}\n\t- {text: b}\n'
  $'labels:\n  - text: a\n    "text": b\n'
  $'extra:\n  a:\n    k: 1\n    k: 2\n'
  $'labels:\n  - text: a\n    icon: {glyph: x, glyph: y}\n')
for i in "${!hk_keys[@]}"; do
  k=${hk_keys[$i]}; c=$(lcard "Hidden ${hk_names[$i]}"); f=$(lcf "$c")
  if [ "$k" = created ]; then CX="${hk_texts[$i]}" perl -0pi -e 's/^created:.*\n/$ENV{CX}/m' "$f"
  else CX="${hk_texts[$i]}" perl -0pi -e 's/^(order: 1024\n)/$1$ENV{CX}/m' "$f"; fi
  before=$(hkey "$f" "$k"); [ "$(grep -c . <<<"$before")" -ge 2 ] || { echo "fixture: ${hk_names[$i]} is not over lines"; exit 1; }
  vb=$(hkv "$f")
  for w in stake renew release; do
    rc=0; L S-hk "$w" "$LB" "$c" --model smoke >/dev/null 2>"$T/hk-err" || rc=$?
    [ "$rc" = 0 ] && [ "$(hkey "$f" "$k")" = "$before" ] || HKF="${HKF}lease.sh $w, ${hk_names[$i]} (rc $rc): $(hkey "$f" "$k" | tr '\n' '|')"$'\n'
    [ "$(hkv "$f")" = "$vb" ] || HKF="${HKF}lease.sh $w, ${hk_names[$i]}: the validator's verdict changed: $(hkv "$f")"$'\n'
    case $w in stake|renew) grep -q 'session: "S-hk"' "$f" || HKF="${HKF}lease.sh $w, ${hk_names[$i]}: the lease did not land"$'\n' ;; release) ! grep -q '^claimed:' "$f" || HKF="${HKF}lease.sh release, ${hk_names[$i]}: still claimed"$'\n' ;; esac
  done
  rm -rf "$(dirname "$f")"
done
# a faulty key beside a healthy one: the faulty one stays whole, the healthy one is still compacted
c=$(lcard "Hidden beside"); f=$(lcf "$c"); CX=$'extra:\n  a: 1\n b: 2\nhealthy:\n  p: 1\n  q: 2\n' perl -0pi -e 's/^(order: 1024\n)/$1$ENV{CX}/m' "$f"
rc=0; L S-hk stake "$LB" "$c" --model smoke >/dev/null 2>"$T/hk-err" || rc=$?
{ [ "$rc" = 0 ] && [ "$(hkey "$f" extra)" = $'extra:\n  a: 1\n b: 2' ] && [ "$(hkey "$f" healthy)" = 'healthy: {p: 1, q: 2}' ]; } || HKF="${HKF}lease.sh stake, a faulty key beside a healthy one (rc $rc): $(hkey "$f" extra | tr '\n' '|') / $(hkey "$f" healthy | tr '\n' '|')"$'\n'
L S-hk release "$LB" "$c" --model smoke >/dev/null 2>&1 || true; rm -rf "$(dirname "$f")"
# pins: the layouts compaction rewrites today, written as before (a comment line inside a value and a top-level one-line value stay as written)
hp_texts=($'pa:\n  - a\n  - b\n' $'pb:\n    - a\n    - b\n' $'pc:\n- a\n- b\n' $'pd: [a,\n  b]\n' $'pe:\n  - a\n\n  - b\n' $'pf:\n  - a\n  # c\n  - b\n'
  $'pg:\n  - "a: b"\n  - c\n' $'ph:\n  - a:b\n  - c\n' $'pi:\n  - foo\n    bar\n  - c\n' $'project: Fix: it\n' $'pk:\n  - x: 1\n    y: 2\n  - x: 3\n    y: 4\n' $'pm:\n  a:\n    b: 1\n    c: 2\n' $'pn:\n  - "%x"\n  - \'@y\'\n')
hp_want=($'pa: ["a", "b"]' $'pb: ["a", "b"]' $'pc: ["a", "b"]' $'pd: ["a", "b"]' $'pe: ["a", "b"]' $'pf:\n  - a\n  # c\n  - b'
  $'pg: ["a: b", "c"]' $'ph: ["a:b", "c"]' $'pi: ["foo bar", "c"]' $'project: Fix: it' $'pk: [{x: 1, y: 2}, {x: 3, y: 4}]' $'pm: {a: {b: 1, c: 2}}' $'pn: ["%x", "@y"]')
c=$(lcard "Pins"); f=$(lcf "$c")
for i in "${!hp_texts[@]}"; do CX="${hp_texts[$i]}" perl -0pi -e 's/^(order: 1024\n)/$1$ENV{CX}/m' "$f"; done
rc=0; L S-hk stake "$LB" "$c" --model smoke >/dev/null 2>"$T/hk-err" || rc=$?
[ "$rc" = 0 ] || HKF="${HKF}lease.sh stake on the pins (rc $rc)"$'\n'
for i in "${!hp_want[@]}"; do k=${hp_want[$i]%%:*}; [ "$(hkey "$f" "$k")" = "${hp_want[$i]}" ] || HKF="${HKF}pin $k: want $(tr '\n' '|' <<<"${hp_want[$i]}"), got $(hkey "$f" "$k" | tr '\n' '|')"$'\n'; done
L S-hk release "$LB" "$c" --model smoke >/dev/null 2>&1 || true; rm -rf "$(dirname "$f")"
# found-board.sh with a template holding a faulty key: the key lands as written, the template's healthy key is compacted
hk_idx="$T/hk-index.md"; perl -0pe 's/^(config: .*\n)/$1extra:\n  a: 1\n b: 2\nhealthy:\n  p: 1\n  q: 2\n/m' "$SK/lanework/templates/pipeline-index.md" > "$hk_idx"
HKB="$T/Hidden Pipeline.lanework"; rc=0
"$SK/lanework/scripts/found-board.sh" "$HKB" --index "$hk_idx" --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=x --var verified=x --model smoke >/dev/null 2>"$T/hk-err" || rc=$?
{ [ "$rc" = 0 ] && [ "$(hkey "$HKB/index.md" extra)" = $'extra:\n  a: 1\n b: 2' ] && [ "$(hkey "$HKB/index.md" healthy)" = 'healthy: {p: 1, q: 2}' ]; } || HKF="${HKF}found-board.sh with a faulty template key (rc $rc): $(hkey "$HKB/index.md" extra | tr '\n' '|') / $(hkey "$HKB/index.md" healthy | tr '\n' '|')"$'\n'
waitfor '[ -z "$(timers_left 0 " S-hk ")" ]' || HKF="${HKF}a timer of these cases is left"$'\n'
[ -z "$HKF" ] || { echo "writes on a key the reader did not read in full:"; printf '%s' "$HKF"; exit 1; }
ok "lease.sh stake, renew and release leave a key as written when the reader would take it short or wrong (a short item, a stray line, a short key, a column-0 item, a short line under icon, waiting, an unknown key or a block created, a key twice in a block or a flow, a long-indented key line, a value starting with % @ or a backtick, a two-line flow item a: b, a tab-indented line), the lease landing and the validator's verdict unchanged; a healthy key beside one is still compacted; found-board.sh does the same for a template; the pinned layouts are still written as before"
# 14. a claimed key spelled `claimed :` or "claimed": (flow or block) is another session's lease, as the app reads it
SPKF=""; SPU=$(iso $(( $(date -u +%s) + 1200 )))
for v in 'spaced flow' 'spaced block' 'quoted flow' 'quoted block'; do
  read -r sps spf <<<"$v"; c=$(lcard "Spelled $v"); f=$(lcf "$c")
  SPU="$SPU" SPC="$c" perl -0pi -e 's/\A(---\n.*?\n)(---\n)/$1claimed: {by: {name: claude, kind: agent, model: smoke, session: "S-spell"}, until: $ENV{SPU}}\n$2/s' "$f"
  sp_key "$f" claimed "$sps" "$spf"; h0=$(shasum < "$f")
  rc=0; L S-newer stake "$LB" "$c" --model smoke >/dev/null 2>"$T/sp-err" || rc=$?
  { [ "$rc" = 1 ] && [ "$h0" = "$(shasum < "$f")" ]; } || { SPKF="${SPKF}$v: stake over a live lease: want exit 1 and the file byte-identical (rc $rc, claimed keys $(rk_keys "$f" claimed | grep -c .))"$'\n'; continue; }
  L S-newer list "$LB" | grep -F "$c" | grep -q 'S-spell' || SPKF="${SPKF}$v: list does not show the holder"$'\n'
  rc=0; o=$(L S-spell check "$LB" "$c" --model smoke 2>/dev/null) || rc=$?
  { [ "$rc" = 0 ] && [ "$o" = held ]; } || SPKF="${SPKF}$v: check by the holder: want held, exit 0 (rc $rc, '$o')"$'\n'
  rc=0; L S-spell renew "$LB" "$c" --model smoke >/dev/null 2>&1 || rc=$?
  { [ "$rc" = 0 ] && [ "$(rk_keys "$f" claimed | grep -c .)" = 1 ] && rk_keys "$f" claimed | grep -q '^claimed:'; } || SPKF="${SPKF}$v: renew by the holder: want exit 0 and one canonical claimed (rc $rc, keys: $(rk_keys "$f" claimed | tr '\n' '|'))"$'\n'
  rc=0; L S-spell release "$LB" "$c" --model smoke >/dev/null 2>&1 || rc=$?
  { [ "$rc" = 0 ] && [ -z "$(rk_keys "$f" claimed)" ]; } || SPKF="${SPKF}$v: release by the holder: want exit 0 and no claimed in any spelling (rc $rc)"$'\n'
done
validate "$LB" >/dev/null || SPKF="${SPKF}the board does not validate"$'\n'
waitfor '[ -z "$(timers_left 0 " S-spell ")" ] && [ -z "$(timers_left 0 " S-newer ")" ]' || SPKF="${SPKF}a timer of these cases is left"$'\n'
[ -z "$SPKF" ] || { echo "claimed key spellings:"; printf '%s' "$SPKF"; exit 1; }
ok "lease.sh: another session's live claimed key, spelled with a space or quoted (flow or block), refuses a stake (exit 1, file byte-identical), is listed with its holder, and is checked, renewed (written once, canonical) and released by that holder"
}

sec_usage_guard() {
# usage guard: every script run with no arguments exits 2 (64 for the heal scripts) and its header states that code: in the comment lines (shell) or module docstring (.py) among the first 60 lines.
# A script that needs no arguments is listed in NOARG with its code. Catches a new script with no stated usage code, and a code change
# that leaves its header behind. A floor, not a proof: it does not check refusal codes. GUARD_DIR overrides the scanned skills dir (self-test).
# NOARG: "name=code" words for a script that needs no arguments (bash 3.2 has no associative arrays); none yet
NOARG=""
for ug_s in "${GUARD_DIR:-$SK}"/*/scripts/*; do
  ug_n=$(basename "$ug_s"); [ "$ug_n" != lib.sh ] || continue
  case "$ug_n" in heal-board.py|heal-descriptors.py) ug_want=64 ;; *) ug_want=2 ;; esac
  for ug_e in $NOARG; do [ "${ug_e%%=*}" != "$ug_n" ] || ug_want=${ug_e#*=}; done
  ug_rc=0; env -u CLAUDE_MODEL -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID perl -e 'alarm 10; exec @ARGV' "$ug_s" </dev/null >/dev/null 2>&1 || ug_rc=$?
  [ "$ug_rc" = "$ug_want" ] || { echo "$ug_s with no arguments exits $ug_rc, want $ug_want"; exit 1; }
  # the header's prose only: comment lines of a shell script, the module docstring of a .py (code lines like `exit 2` do not count)
  case "$ug_n" in
    *.py) ug_hdr=$(head -60 "$ug_s" | awk '/"""/ { c += gsub(/"""/, "&") } c >= 1 { print } c >= 2 { exit }') ;;
    *) ug_hdr=$(head -60 "$ug_s" | grep -E '^[[:space:]]*#' || true) ;;
  esac
  grep -qi "exit $ug_want" <<<"$ug_hdr" || { echo "$ug_s: first 60 lines never say 'exit $ug_want'"; exit 1; }
done
ok "usage guard: every script with no arguments exits 2 (64 for heal), and its header says so"
}

sec_plugin() {
# plugin: the manifest agrees with the skills folders; one version, in plugin.json
python3 - "$ROOT/.claude-plugin" "$SK" <<'EOF'
import json, os, sys
d, sk = sys.argv[1:]; p = json.load(open(f"{d}/plugin.json"))
want = sorted(f"./skills/{n}" for n in os.listdir(sk) if os.path.isfile(f"{sk}/{n}/SKILL.md"))
assert sorted(p["skills"]) == want, f"plugin.json skills {p['skills']} != folders {want}"
EOF
# claude plugin validate: errors fail (exit status). Warnings fail too, except the one known
# warning: this repo's CLAUDE.md is its dev guide, which sits at the plugin root by design.
# (--strict would turn that warning into an error, and can't be told to skip just it.)
if command -v claude >/dev/null; then
  V=$(claude plugin validate "$ROOT" 2>&1) || { echo "$V"; echo "plugin validate failed"; exit 1; }
  # newer CLIs append a "Plugin directory checks" section (catalog advice such as ICON_MISSING)
  # that, in its own words, does not change the result, and a "Provides:" list of the skills; only warnings above either count
  W=$(printf '%s\n' "$V" | sed -e '/^Provides:/,$d' -e '/^Plugin directory checks/,$d' | grep -E '^ +❯ ' | grep -v -F 'root: CLAUDE.md at the plugin root is not loaded as project context' || true)
  [ -z "$W" ] || { echo "$V"; echo "plugin validate: unexpected warning"; exit 1; }
fi
ok "plugin manifests match the skills folders and validate"
}

sec_signature() {
# signature: lanework/scripts/sign-board.py leaves .plugin.lanework-signature on a board that holds the app's seeded .gitignore, after
# each write a script makes (lanework/references/writes.md § Signature). Throwaway boards only; a fake install record under $SG, never
# the real one; CLAUDECODE and the debug knob unset unless a case sets them.
needs fixture_bodies pc.md ask1.md t.md q5.md r1.md adr.md res1.md
SIGN=.plugin.lanework-signature; SG=$(mktemp -d "$T/sig.XXXXXX"); WS="$SK/work/scripts"; DS="$SK/discovery/scripts"
export LANEWORK_PLUGINS_FILE="$SG/no-record.json"; unset CLAUDECODE LANEWORK_SIGNATURE_DEBUG
VER=$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["version"])' "$ROOT/.claude-plugin/plugin.json")
seed() { printf '# lanework-gitignore v5\n.*.lanework-*\n' > "$1/.gitignore"; }   # the two lines of the app's seed that matter here
pboard() { "$SK/lanework/scripts/found-board.sh" "$1" --index "$SK/lanework/templates/pipeline-index.md" \
  --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Sig --var verified=x --model smoke >/dev/null && mkguide "$1" 130; }
keys() { awk 'NR == 1 { next } $0 == "---" { exit } { sub(/:.*/, ""); printf "%s ", $0 }' "$1"; }
val() { sed -n "s/^$2: //p" "$1"; }
fstat() { stat -f '%i %Fm' "$1"; }   # inode (os.replace makes a new one) and mtime to the nanosecond
norm() { sed -E "s#$2#BOARD#g; s/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/UUID/g" "$1"; }
cleanup_sig() { chmod -R u+w "$SG" 2>/dev/null || true; local p; for p in ${SSP:-}; do stop_standin "$p"; done
  for p in $(timers_left); do kill "$p" 2>/dev/null || true; done; }
trap cleanup_sig EXIT

# 1. the first write on a seeded board creates the file with the always-present keys, git ignores it, and nothing else lands at the root
A="$SG/A.lanework"; pboard "$A"; [ ! -e "$A/$SIGN" ] || { echo "a founded board, never opened by the app, was signed"; exit 1; }
seed "$A"; before=$(ls -A "$A" | sort)
t0=$(date -u +%s); CA=$(bfirst "$WS/file-card.sh" "$A" Ideas "First" --body "$T/t.md" --model smoke 2>/dev/null); t1=$(date -u +%s)
[ -f "$A/$SIGN" ] || { echo "file-card.sh on a seeded board left no $SIGN"; ls -A "$A"; exit 1; }
[ "$(keys "$A/$SIGN")" = "schema kind name version written " ] || { echo "signature keys: $(keys "$A/$SIGN")"; cat "$A/$SIGN"; exit 1; }
{ [ "$(head -1 "$A/$SIGN")" = --- ] && [ "$(tail -1 "$A/$SIGN")" = --- ] && [ "$(val "$A/$SIGN" schema)" = 1 ] && [ "$(val "$A/$SIGN" kind)" = plugin-signature ] &&
  [ "$(val "$A/$SIGN" name)" = lanework ] && [ "$(val "$A/$SIGN" version)" = "\"$VER\"" ]; } || { echo "signature values:"; cat "$A/$SIGN"; exit 1; }
w=$(val "$A/$SIGN" written); we=$(date -j -u -f %Y-%m-%dT%H:%M:%SZ "$w" +%s 2>/dev/null || echo 0)
[ "$we" -ge "$t0" ] && [ "$we" -le "$t1" ] || { echo "written $w is not the clock's ($t0..$t1)"; exit 1; }
[ "$(ls -A "$A" | sort)" = "$(printf '%s\n%s\n' "$before" "$SIGN" | sort)" ] || { echo "the board root gained more than the signature:"; ls -A "$A"; exit 1; }
git init -q "$SG"; git -C "$SG" check-ignore -q "A.lanework/$SIGN" || { echo "git does not ignore $SIGN under the seeded .gitignore"; exit 1; }
ok "signature: the first write on a board with the seeded .gitignore writes schema, kind, name, version \"$VER\" and written from the clock; git ignores it"

# 2. a second write leaves its bytes, inode and mtime alone (a second apart, so a rewrite would change written)
s0=$(shasum "$A/$SIGN"); f0=$(fstat "$A/$SIGN"); sleep 1.1
"$WS/post-comment.sh" "$A" "$CA" --body "$T/pc.md" --model smoke >/dev/null
[ "$(shasum "$A/$SIGN")" = "$s0" ] && [ "$(fstat "$A/$SIGN")" = "$f0" ] || { echo "post-comment.sh rewrote an unchanged signature:"; cat "$A/$SIGN"; exit 1; }
ok "signature: a second write with nothing changed leaves the file's bytes, inode and mtime alone"

# 3. a changed version rewrites it (a copy of the plugin); a symlinked skill folder reads the version of what it points at; no plugin.json, no file
PG="$SG/plug"; mkdir -p "$PG/.claude-plugin"; cp -R "$SK" "$PG/skills"
sed "s/\"version\": \"$VER\"/\"version\": \"9.9.9-test\"/" "$ROOT/.claude-plugin/plugin.json" > "$PG/.claude-plugin/plugin.json"
"$PG/skills/work/scripts/file-card.sh" "$A" Ideas "Copy" --body "$T/t.md" --model smoke >/dev/null 2>&1
[ "$(val "$A/$SIGN" version)" = '"9.9.9-test"' ] && [ "$(fstat "$A/$SIGN")" != "$f0" ] || { echo "a changed version did not rewrite the signature:"; cat "$A/$SIGN"; exit 1; }
mkdir -p "$SG/links"; ln -s "$SK/work" "$SG/links/work"; ln -s "$SK/lanework" "$SG/links/lanework"
"$SG/links/work/scripts/file-card.sh" "$A" Ideas "Linked" --body "$T/t.md" --model smoke >/dev/null 2>&1
[ "$(val "$A/$SIGN" version)" = "\"$VER\"" ] || { echo "a symlinked skill folder did not read its target's plugin.json:"; cat "$A/$SIGN"; exit 1; }
NP="$SG/noplug"; mkdir -p "$NP"; cp -R "$SK" "$NP/skills"; NB="$SG/NB.lanework"; pboard "$NB"; seed "$NB"
"$NP/skills/work/scripts/file-card.sh" "$NB" Ideas "Bare" --body "$T/t.md" --model smoke >/dev/null 2>&1
[ ! -e "$NB/$SIGN" ] || { echo "a copy with no .claude-plugin/plugin.json signed the board"; exit 1; }
ok "signature: a changed plugin version rewrites the file, a symlinked skill folder reads its target's version, no plugin.json writes nothing"

# 4. a fake install record fills installed, updated, commit and scope from the entry whose installPath is the plugin's root; no path, user or host
cat > "$SG/record.json" <<EOF
{"version": 2, "plugins": {
  "other@lanework": [{"scope": "user", "installPath": "$PG", "installedAt": "2001-01-01T00:00:00Z"}],
  "lanework@lanework": [
    {"scope": "project", "installPath": "$SG/elsewhere", "version": "1.0.0", "installedAt": "2020-01-01T00:00:00Z", "gitCommitSha": "ffffffffffffffffffffffffffffffffffffffff"},
    {"scope": "user", "installPath": "$PG", "version": "9.9.9-test", "installedAt": "2026-11-12T10:00:00.123Z",
     "lastUpdated": "2026-11-20T09:30:00+01:00", "gitCommitSha": "1A2B3C4D5E6F7A8B9C0D1E2F3A4B5C6D7E8F9A0B"}]}}
EOF
LANEWORK_PLUGINS_FILE="$SG/record.json" CLAUDECODE=1 "$PG/skills/work/scripts/file-card.sh" "$A" Ideas "Installed" --body "$T/t.md" --model smoke >/dev/null 2>&1
want=$(printf -- '---\nschema: 1\nkind: plugin-signature\nname: lanework\nversion: "9.9.9-test"\ninstalled: 2026-11-12T10:00:00Z\nupdated: 2026-11-20T08:30:00Z\ncommit: 1a2b3c4\nscope: user\nagent: claude-code\n---')
[ "$(grep -v '^written: ' "$A/$SIGN")" = "$want" ] || { echo "signature from the fake install record:"; cat "$A/$SIGN"; exit 1; }
nopath() { local w; ! grep -q -e / -e "$SG" "$1" || return 1
  for w in "$(id -un)" "$(hostname -s)"; do [ -z "$w" ] || ! grep -qiwF "$w" "$1" || return 1; done; }
nopath "$A/$SIGN" || { echo "a path, the user name or the host name reached the signature:"; cat "$A/$SIGN"; exit 1; }
cat > "$SG/bad.json" <<EOF
{"plugins": {"lanework@lanework": [{"scope": "$SG", "installPath": "$PG/skills/..", "installedAt": "yesterday",
  "lastUpdated": "$SG/2026-11-20T08:30:00Z", "gitCommitSha": "$SG/1a2b3c4"}]}}
EOF
LANEWORK_PLUGINS_FILE="$SG/bad.json" "$PG/skills/work/scripts/file-card.sh" "$A" Ideas "Bad record" --body "$T/t.md" --model smoke >/dev/null 2>&1
[ "$(keys "$A/$SIGN")" = "schema kind name version written " ] && nopath "$A/$SIGN" || { echo "values outside the allow-list were written:"; cat "$A/$SIGN"; exit 1; }
ok "signature: a fake install record gives installed, updated, commit (7 hex) and scope in UTC, agent from CLAUDECODE=1; a path-shaped value is left out, never written"

# 5. a signature that cannot be written: the card and the comment still land, with the exit code and output of a signed run.
# (a) a folder at the signature's path: the temp file is written, os.replace fails on it, the temp file is removed.
# (b) a read-only board folder (its lanes writable): the temp file cannot be created
B1="$SG/B1.lanework"; B2="$SG/B2.lanework"; B3="$SG/B3.lanework"; for b in "$B1" "$B2" "$B3"; do pboard "$b"; seed "$b"; done
# run <script...>: "<rc>|<stdout>|<stderr>", the board's path and every uuid normalized (BOARD, UUID); $SG/o keeps the raw stdout
run() { local b="$1" rc=0; shift; "$@" >"$SG/o" 2>"$SG/e" || rc=$?; printf '%s|%s|%s' "$rc" "$(norm "$SG/o" "$b")" "$(norm "$SG/e" "$b")"; }
FC1=$(run "$B1" "$WS/file-card.sh" "$B1" Ideas "Unwritable" --body "$T/t.md" --model smoke); K1=$(basename "$(cat "$SG/o")")
PC1=$(run "$B1" "$WS/post-comment.sh" "$B1" "$K1" --body "$T/pc.md" --model smoke)
{ [ "${FC1%%|*}" = 0 ] && [ "${PC1%%|*}" = 0 ] && [ -f "$B1/$SIGN" ]; } || { echo "the signed control runs failed: $FC1 / $PC1"; exit 1; }
mkdir -p "$B2/$SIGN/x"
FC2=$(run "$B2" "$WS/file-card.sh" "$B2" Ideas "Unwritable" --body "$T/t.md" --model smoke); K2=$(basename "$(cat "$SG/o")")
[ "$FC2" = "$FC1" ] && [ -f "$(cat "$SG/o")/index.md" ] || { echo "file-card.sh under a folder at $SIGN: $FC2 (want $FC1)"; exit 1; }
PC2=$(run "$B2" "$WS/post-comment.sh" "$B2" "$K2" --body "$T/pc.md" --model smoke)
[ "$PC2" = "$PC1" ] && [ -f "$(ls -d "$B2"/*/"$K2")/comments/$(cat "$SG/o")/index.md" ] || { echo "post-comment.sh under a folder at $SIGN: $PC2 (want $PC1)"; exit 1; }
[ -z "$(ls -A "$B2" | grep -F "$SIGN." || true)" ] && [ "$(ls -A "$B2/$SIGN")" = x ] || { echo "a temp file was left beside the folder at $SIGN, or the folder changed:"; ls -A "$B2"; exit 1; }
de=$(LANEWORK_SIGNATURE_DEBUG=1 python3 -I "$SK/lanework/scripts/sign-board.py" "$B2" 2>&1 >/dev/null); grep -q 'IsADirectoryError' <<<"$de" || { echo "the folder case did not reach the failed replace: $de"; exit 1; }
[ -z "$(ls -A "$B2" | grep -F "$SIGN." || true)" ] || { echo "the debug run left a temp file"; exit 1; }
chmod a-w "$B3"
FC3=$(run "$B3" "$WS/file-card.sh" "$B3" Ideas "Unwritable" --body "$T/t.md" --model smoke)
de=$(LANEWORK_SIGNATURE_DEBUG=1 python3 -I "$SK/lanework/scripts/sign-board.py" "$B3" 2>&1 >/dev/null); chmod u+w "$B3"
[ "$FC3" = "$FC1" ] && [ -f "$(cat "$SG/o")/index.md" ] && [ -z "$(ls -A "$B3" | grep -F "$SIGN" || true)" ] || { echo "file-card.sh on a read-only board folder: $FC3 (want $FC1)"; exit 1; }
grep -q 'PermissionError' <<<"$de" || { echo "the read-only case did not fail creating the temp file: $de"; exit 1; }
ok "signature: a folder at its path (os.replace fails, temp removed) or a read-only board folder (no temp file): card and comment land, same exit code and output as a signed run"

# 5b. never blocks: nothing but a regular file is opened. Each run is bounded (20 s, then stopped by its pid and its FIFOs opened for
# writing, which frees a blocked reader). (a) a FIFO at the signature's path is left as it is; (b) a symlink there to a FIFO is replaced,
# the FIFO untouched; (c) a FIFO as the install record gives no install facts; (d) a FIFO as the .gitignore: unsigned
# bounded <board> <fifo...> -- <script...>: BR = "<rc>|<stdout>|<stderr>" normalized as run does, or "hung"
bounded() { local b="$1" p n=0 rc=0 fs=(); shift; while [ "$1" != -- ]; do fs+=("$1"); shift; done; shift
  "$@" >"$SG/o" 2>"$SG/e" </dev/null & p=$!
  while kill -0 "$p" 2>/dev/null && [ "$n" -lt 200 ]; do sleep 0.1; n=$((n + 1)); done
  if kill -0 "$p" 2>/dev/null; then kill "$p" 2>/dev/null || true; wait "$p" 2>/dev/null || true
    for f in "${fs[@]}"; do perl -e 'alarm 3; open(my $f, ">", $ARGV[0])' "$f" 2>/dev/null || true; done; BR=hung; return 0; fi
  wait "$p" || rc=$?; BR="$rc|$(norm "$SG/o" "$b")|$(norm "$SG/e" "$b")"; }
B4="$SG/B4.lanework"; pboard "$B4"; seed "$B4"; mkfifo "$B4/$SIGN"
bounded "$B4" "$B4/$SIGN" -- "$WS/file-card.sh" "$B4" Ideas "Unwritable" --body "$T/t.md" --model smoke
[ "$BR" = "$FC1" ] && [ -p "$B4/$SIGN" ] && [ -z "$(ls -A "$B4" | grep -F "$SIGN." || true)" ] || { echo "file-card.sh with a FIFO at $SIGN: $BR (want $FC1), FIFO kept: $([ -p "$B4/$SIGN" ] && echo yes || echo no)"; exit 1; }
B5="$SG/B5.lanework"; pboard "$B5"; seed "$B5"; mkfifo "$SG/fifo-target"; ln -s "$SG/fifo-target" "$B5/$SIGN"
bounded "$B5" "$SG/fifo-target" -- "$WS/file-card.sh" "$B5" Ideas "Unwritable" --body "$T/t.md" --model smoke
[ "$BR" = "$FC1" ] && [ -f "$B5/$SIGN" ] && [ ! -L "$B5/$SIGN" ] && [ -p "$SG/fifo-target" ] || { echo "a symlink to a FIFO at $SIGN: $BR, now: $(ls -l "$B5/$SIGN")"; exit 1; }
mkfifo "$SG/fifo-record"; B6="$SG/B6.lanework"; pboard "$B6"; seed "$B6"
LANEWORK_PLUGINS_FILE="$SG/fifo-record" bounded "$B6" "$SG/fifo-record" -- "$WS/file-card.sh" "$B6" Ideas "Unwritable" --body "$T/t.md" --model smoke
[ "$BR" = "$FC1" ] && [ "$(keys "$B6/$SIGN")" = "schema kind name version written " ] || { echo "a FIFO as the install record: $BR, keys: $(keys "$B6/$SIGN" 2>&1)"; exit 1; }
B7="$SG/B7.lanework"; pboard "$B7"; mkfifo "$B7/.gitignore"
bounded "$B7" "$B7/.gitignore" -- "$WS/file-card.sh" "$B7" Ideas "Unwritable" --body "$T/t.md" --model smoke
[ "$BR" = "$FC1" ] && [ ! -e "$B7/$SIGN" ] || { echo "a FIFO as the .gitignore: $BR"; exit 1; }
ok "signature: a FIFO at its path is left alone, a symlink there to a FIFO is replaced, a FIFO as the record or the .gitignore is never opened: no run blocks, each exits as a signed run does"

# 6. no .gitignore, or one without the seed's pattern: no file
NG="$SG/NG.lanework"; pboard "$NG"
CN=$(bfirst "$WS/file-card.sh" "$NG" Ideas "Unseeded" --body "$T/t.md" --model smoke 2>/dev/null); "$WS/post-comment.sh" "$NG" "$CN" --body "$T/pc.md" --model smoke >/dev/null
[ ! -e "$NG/$SIGN" ] || { echo "a board with no .gitignore was signed"; exit 1; }
printf '# mine\n*.tmp\n' > "$NG/.gitignore"; "$WS/file-card.sh" "$NG" Ideas "Own ignore" --body "$T/t.md" --model smoke >/dev/null 2>&1
[ ! -e "$NG/$SIGN" ] || { echo "a .gitignore without .*.lanework-* still got a signature"; exit 1; }
seed "$NG"; "$WS/file-card.sh" "$NG" Ideas "Seeded now" --body "$T/t.md" --model smoke >/dev/null 2>&1
[ -f "$NG/$SIGN" ] || { echo "the same board, once seeded, was not signed"; exit 1; }
ok "signature: a board with no .gitignore, or one without .*.lanework-*, gets no file; seeded, the next write signs it"

# 7. a failed founding leaves the folder empty (signing is on the success path only), and a founding never signs: the folder it fills is empty
FE="$SG/Empty.lanework"; mkdir -p "$FE"
rc=0; "$SK/lanework/scripts/found-board.sh" "$FE" --index "$SK/lanework/templates/pipeline-index.md" --lanes "$SK/lanework/templates/pipeline-lanes.md" --model smoke >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] && [ -z "$(ls -A "$FE")" ] || { echo "a failed founding (template unrendered): rc=$rc, left: $(ls -A "$FE")"; exit 1; }
seed "$FE"; rc=0; pboard "$FE" 2>/dev/null || rc=$?
[ "$rc" = 1 ] && [ "$(ls -A "$FE")" = .gitignore ] || { echo "found-board.sh into a folder holding only the seed: rc=$rc, left: $(ls -A "$FE")"; exit 1; }
ok "signature: a failed founding leaves its folder empty; a founding refuses a folder holding the seed, so it never signs"

# 8. every writer in Scope signs a seeded board (a fresh signature each), the lease timer's renewals never do. One loop, one row per writer
SSP=""; sleep "$STANDIN_SECS" </dev/null >/dev/null 2>&1 & SSP=$!; disown "$SSP"; echo "$SSP" >> "$STANDINS"
SLT=$(mktemp -d "$SG/lease-tmp.XXXXXX")
SE() { CLAUDE_CODE_SESSION_ID=S-sig CLAUDE_PID="$SSP" TMPDIR="$SLT" LEASE_TEST_STAKE_WAIT=0.3 LEASE_TEST_NOTICE_WAIT=1.5 LEASE_TEST_POLL=0.2 LEASE_TEST_RENEW_EVERY=1 "$@"; }
W="$SG/W.lanework"; pboard "$W"; mkguide "$W" 130; seed "$W"
DB="$SG/W Discovery.lanework"; "$DS/found-discovery-board.sh" "$DB" --model smoke >/dev/null; mkguide "$DB" 130; seed "$DB"
PB="$SG/W Plan.lanework"; "$PS/found-plan-board.sh" "$PB" --model smoke >/dev/null; mkguide "$PB" 130; mkguide "$PB" 130; seed "$PB"
MR="$SG/repo"; git init -q "$MR"; MB="$MR/M.lanework"; pboard "$MB"; seed "$MB"; ML=$(lane_file "$MB" Ideas); MQ="$MR/Q.lanework"; pboard "$MQ"; seed "$MQ"
G() { git -C "$MR" -c user.name=smoke -c user.email=smoke@example.invalid "$@"; }
G add -A; G commit -qm base; MAIN=$(G symbolic-ref --short HEAD); G checkout -qb theirs
sed -i '' '$d' "$ML"; echo 'Their body.' >> "$ML"; G commit -qam theirs; G checkout -q "$MAIN"; sed -i '' '$d' "$ML"; echo 'Our body.' >> "$ML"; G commit -qam ours
G merge -q theirs >/dev/null 2>&1 && { echo "the merge fixture did not conflict"; exit 1; }
WC=$(bfirst "$WS/file-card.sh" "$W" Ideas "Loop" --body "$T/t.md" --model smoke 2>/dev/null)
mkdir -p "$(dirname "$(lane_file "$W" Ideas)")/c0000000-0000-4000-8000-00000000510a"   # a card heal-board.py repairs (H17: an icon laid out as a block)
printf -- '---\nschema: 1\nkind: card\ntitle: "Block icon"\norder: 9000\nicon:\n  glyph: star\ncreated:  %s\nmodified: %s\n---\nBody.\n' "$STAMP" "$STAMP" > "$(dirname "$(lane_file "$W" Ideas)")/c0000000-0000-4000-8000-00000000510a/index.md"
WL=$(lane_file "$W" Done); awk 'NR == 1 || !e { print } NR > 1 && $0 == "---" { e = 1 }' "$WL" > "$SG/lane" && mv "$SG/lane" "$WL"   # an empty lane body: heal-descriptors fills it
owner_answer() { owner_comment "$(dirname "$(ls "$DB"/*/"$QC"/index.md)")" 'A.'; }
signs() { local name="$1"; shift; rm -f "$SB/$SIGN"; "$@" >/dev/null 2>"$SG/e" || { echo "$name failed:"; cat "$SG/e"; exit 1; }
  [ -f "$SB/$SIGN" ] && [ "$(val "$SB/$SIGN" kind)" = plugin-signature ] || { echo "$name wrote $SB and left no signature"; exit 1; }; N=$((N + 1)); NAMES="$NAMES $name"; }
N=0; NAMES=""
SB="$W"
signs file-card.sh "$WS/file-card.sh" "$W" Ideas "Loop two" --body "$T/t.md" --model smoke
signs move-card.sh "$WS/move-card.sh" "$W" "$WC" Approved --model smoke
signs post-comment.sh "$WS/post-comment.sh" "$W" "$WC" --body "$T/pc.md" --model smoke
signs post-ask.sh "$WS/post-ask.sh" "$W" "$WC" --body "$T/ask1.md" --model smoke --for anyone
signs label-card.sh "$WS/label-card.sh" "$W" "$(ls -d "$W"/*/"$WC")" Loop --model smoke
signs "lease.sh stake" SE "$SK/lanework/scripts/lease.sh" stake "$W" "$WC" --model smoke
rm -f "$W/$SIGN"; m0=$(grep '^modified:' "$(ls "$W"/*/"$WC"/index.md)"); sleep 2.2   # the timer renews on every 0.2 s poll here (LEASE_TEST_RENEW_EVERY=1): it must not sign
[ "$(grep '^modified:' "$(ls "$W"/*/"$WC"/index.md)")" != "$m0" ] || { echo "the lease timer did not renew in 2 s: the no-sign check below would prove nothing"; exit 1; }
grep -q '^claimed:' "$(ls "$W"/*/"$WC"/index.md)" && [ ! -e "$W/$SIGN" ] || { echo "the lease timer's renewals signed the board (or the lease is gone)"; exit 1; }
signs "lease.sh release" SE "$SK/lanework/scripts/lease.sh" release "$W" "$WC" --model smoke
WC2=$(bfirst "$WS/file-card.sh" "$W" Approved "Loop start" --body "$T/t.md" --model smoke 2>/dev/null); printf '**START: loop.**\n' > "$SG/start.md"
signs start-card.sh SE "$WS/start-card.sh" "$W" "$WC2" --comment "$SG/start.md" --model smoke
SE "$SK/lanework/scripts/lease.sh" release "$W" "$WC2" --model smoke >/dev/null   # its timer renews on every poll here: released, so nothing writes the card after
signs heal-board.py python3 -I "$HEAL" "$W" --apply --model smoke
signs heal-descriptors.py python3 -I "$SK/heal/scripts/heal-descriptors.py" "$W" --apply --model smoke
SB="$DB"
signs file-question.sh "$DS/file-question.sh" "$DB" "Loop" --round 1 --body "$T/q5.md" --model smoke; QC=$(pid "$(grep -l '^title: "Loop"$' "$DB"/*/*/index.md)")
signs file-record.sh "$DS/file-record.sh" "$DB" "$QC" --record ADR --title "Loop" --body "$T/adr.md" --model smoke
owner_answer; signs settle-question.sh "$DS/settle-question.sh" "$DB" "$QC" --ruling "$T/r1.md" --model smoke
SB="$PB"
TC=$(bfirst "$PS/file-ticket.sh" "$PB" "Loop" --type task --body "$T/t.md" --model smoke)
signs file-ticket.sh "$PS/file-ticket.sh" "$PB" "Loop two" --type task --body "$T/t.md" --model smoke
signs claim-ticket.sh SE "$PS/claim-ticket.sh" "$PB" "$TC" --model smoke
SE "$SK/lanework/scripts/lease.sh" release "$PB" "$TC" --model smoke >/dev/null   # resolve-ticket.sh runs with no lease to release: its own call alone signs
signs resolve-ticket.sh "$PS/resolve-ticket.sh" "$PB" "$TC" --resolution "$T/res1.md" --model smoke
QL=$(lane_file "$MQ" Ideas); sed -i '' '$d' "$QL"; echo 'Staged by hand.' >> "$QL"; G add "$QL"   # the user's own staged edit, on a board the pass never writes
SB="$MB"; signs merge-board.sh "$SK/merge/scripts/merge-board.sh" "$MR" --model smoke
[ ! -e "$MQ/$SIGN" ] || { echo "merge-board.sh signed a board whose only change was the user's staged edit"; exit 1; }
[ -z "$(G diff --name-only --diff-filter=U)" ] || { echo "merge-board.sh left the fixture unmerged"; exit 1; }
[ "$N" = 17 ] || { echo "the loop ran $N writers, want 17:$NAMES"; exit 1; }
ok "signature: every writer signs a seeded board ($N:$NAMES); found-board.sh never can (case 7); the lease timer's renewals do not sign; merge-board.sh leaves a board it did not write unsigned"

# 9. a guard against a missed call site: every script that calls stamp_args_ok (the stamping writers) calls sign_board, and so do
# merge-board.sh and the two heal scripts; the readers, the lints, commit-board.sh and the import scripts never sign
n=0; for s in "$SK"/*/scripts/*.sh; do [ "$(basename "$s")" != lib.sh ] || continue
  grep -q 'stamp_args_ok "' "$s" || continue; n=$((n + 1))
  grep -q '^[^#]*sign_board "' "$s" || { echo "$s calls stamp_args_ok but never sign_board"; exit 1; }
done
grep -q '^[^#]*sign_board "' "$SK/merge/scripts/merge-board.sh" && grep -q '^[^#]*sign_board(' "$HEAL" && grep -q '^[^#]*sign_board(' "$SK/heal/scripts/heal-descriptors.py" || { echo "merge-board.sh or a heal script never signs"; exit 1; }
awk '/^timer\(\) \{/ { t = 1 } t && /sign_board/ { bad = 1 } t && /^}/ { t = 0 } END { exit bad }' "$SK/lanework/scripts/lease.sh" || { echo "the lease timer signs"; exit 1; }
for s in "$SK"/lanework/scripts/read-board.sh "$SK"/work/scripts/lint-*.sh "$SK"/work/scripts/commit-board.sh "$SK"/import/scripts/* "$SK"/watch/scripts/* "$SK"/merge/scripts/lanework-merge.py "$SK"/plan/scripts/deps.sh "$SK"/plan/scripts/frontier.sh; do
  if grep -q 'sign_board\|sign-board' "$s"; then echo "$s signs, and is no board writer"; exit 1; fi; done
[ "$n" = 14 ] || { echo "$n scripts call stamp_args_ok, want 14: a new writer needs its sign_board call and a row in case 8"; exit 1; }
ok "signature: all $n stamping writers, merge-board.sh and both heal scripts call the signer; readers, lints, commit-board.sh, import, watch and the merge driver never do"

# 10. written: a missing or malformed written line is rewritten; a well-formed one with nothing else changed is left alone
B8="$SG/B8.lanework"; pboard "$B8"; seed "$B8"; "$WS/file-card.sh" "$B8" Ideas "W" --body "$T/t.md" --model smoke >/dev/null 2>&1
wok() { [ "$(grep -c '^written: ' "$B8/$SIGN")" = 1 ] && grep -qE '^written: [0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' "$B8/$SIGN"; }
for bad in drop junk; do
  case $bad in drop) sed -i '' '/^written: /d' "$B8/$SIGN" ;; junk) sed -i '' 's/^\(written: .*\)$/\1 extra/' "$B8/$SIGN" ;; esac
  "$WS/file-card.sh" "$B8" Ideas "W $bad" --body "$T/t.md" --model smoke >/dev/null 2>&1
  wok || { echo "a $bad written line was not rewritten:"; cat "$B8/$SIGN"; exit 1; }
done
sed -i '' 's/^written: .*/written: 2001-01-01T00:00:00Z/' "$B8/$SIGN"; s0=$(shasum "$B8/$SIGN")
"$WS/file-card.sh" "$B8" Ideas "W kept" --body "$T/t.md" --model smoke >/dev/null 2>&1
[ "$(shasum "$B8/$SIGN")" = "$s0" ] || { echo "a well-formed written with nothing else changed was rewritten"; exit 1; }
ok "signature: a deleted or junk written line is rewritten to one UTC stamp; a well-formed one with nothing else changed is left alone"

# 11. one bad install value leaves out its own key, never the file: an overflowing stamp, an offset past +-14:00 or with minutes over 59,
# and an entry whose installPath holds a NUL (skipped; the matching entry after it still counts)
B9="$SG/B9.lanework"; pboard "$B9"; seed "$B9"
rec() { printf '{"plugins": {"lanework@lanework": [{"scope": "user", "installPath": "bad\\u0000path"},
  {"scope": "user", "installPath": "%s", "installedAt": "%s", "lastUpdated": "%s", "gitCommitSha": "1a2b3c4d5e6f"}]}}\n' "$PG" "$1" "$2" > "$SG/rec.json"; }
for pair in '9999-12-31T23:59:59-01:00|2026-11-20T08:30:00+99:99' '0001-01-01T00:00:00+01:00|2026-11-20T08:30:00+14:30' '2026-11-12T10:00:00+05:60|2026-11-20T08:30:00-14:00'; do
  rec "${pair%|*}" "${pair#*|}"; rm -f "$B9/$SIGN"
  LANEWORK_PLUGINS_FILE="$SG/rec.json" "$PG/skills/work/scripts/file-card.sh" "$B9" Ideas "Rec" --body "$T/t.md" --model smoke >/dev/null 2>&1
  case $pair in *-14:00) want="schema kind name version updated commit scope written " ;; *) want="schema kind name version commit scope written " ;; esac
  [ "$(keys "$B9/$SIGN" 2>/dev/null)" = "$want" ] || { echo "install stamps $pair: keys $(keys "$B9/$SIGN" 2>&1), want $want"; exit 1; }
done
[ "$(val "$B9/$SIGN" updated)" = 2026-11-20T22:30:00Z ] || { echo "-14:00 not converted: $(val "$B9/$SIGN" updated)"; exit 1; }
ok "signature: an overflowing stamp, an offset of +99:99, +14:30 or minutes 60 leave out that key alone; a NUL in another entry's installPath is skipped; -14:00 converts"

# 12. the seed's line with trailing blanks or a CR still counts; with leading blanks (git does not apply it) it does not
B10="$SG/B10.lanework"; pboard "$B10"; printf '# lanework-gitignore v5\r\n.*.lanework-*  \r\n' > "$B10/.gitignore"
"$WS/file-card.sh" "$B10" Ideas "Trail" --body "$T/t.md" --model smoke >/dev/null 2>&1; [ -f "$B10/$SIGN" ] || { echo "a seed line with trailing blanks and CRLF was refused"; exit 1; }
B11="$SG/B11.lanework"; pboard "$B11"; printf '# lanework-gitignore v5\n  .*.lanework-*\n' > "$B11/.gitignore"
"$WS/file-card.sh" "$B11" Ideas "Lead" --body "$T/t.md" --model smoke >/dev/null 2>&1; [ ! -e "$B11/$SIGN" ] || { echo "a seed line with leading blanks was taken as the seed"; exit 1; }
ok "signature: the seed's .*.lanework-* line counts with trailing blanks or CRLF, not with leading blanks"
}

sec_import() {
# import: the Trello and Obsidian Kanban converters. Fixtures in tests/fixtures/import, expected CSV compared byte for byte; no network (a fake fetcher), the vault confinement, the non-empty-folder refusal and a contract check of every output, all in import-case.py, run on the system python3 the plugin's users have, and on the PATH's
for py in /usr/bin/python3 python3; do command -v "$py" >/dev/null || continue
  "$py" "$ROOT/tests/import-case.py" "$T/import-$(basename "$py")" >/dev/null || { "$py" "$ROOT/tests/import-case.py" "$T/import-again" | tail -20; exit 1; }
done
ok "import: both converters match their expected CSV, pass the contract check, never reach the network, stay inside the vault and refuse a folder that holds anything"
}

sec_run_lock() {
# run lock (the runner tail): nested runs of the real runner on the cheap `versions` section, each under its own SMOKE_LOCK in the
# scratch dir, never the machine lock. A fake holder is a script named tests/smoke.sh that waits for a file. Every run's lines go to
# one log, each prefixed with the run's tag, so the log's order is the runs' order
RL="$T/run-lock"; mkdir -p "$RL/fake/tests"; RS="$ROOT/tests/smoke.sh"; RLOG="$RL/log"; : > "$RLOG"
printf '#!/bin/bash\nwhile [ ! -e "$1" ]; do sleep 0.2; done\n' > "$RL/fake/tests/smoke.sh"; chmod +x "$RL/fake/tests/smoke.sh"
RLP=""; trap 'for p in $RLP; do kill "$p" 2>/dev/null || true; done' EXIT   # the fakes and sleeps this section starts, by pid
rl_run() { local t=$1 l=$2; shift 2; SMOKE_LOCK="$l" "$RS" --only versions "$RL/scratch-$t" "$@" 2>&1 | awk -v t="$t" '{ print t ": " $0; fflush() }' >> "$RLOG"; }
rl_fake() { "$RL/fake/tests/smoke.sh" "$RL/go-$1" & RF=$!; RLP="$RLP $RF"; lock_op take "$2" "$RF" "fake $1" >/dev/null; }   # a live holder of lock $2
rl_until() { local i=0; until grep -qE "$1" "$RLOG"; do i=$((i + 1)); [ "$i" -lt 600 ] || { echo "run lock: no line /$1/ in 120 s:"; cat "$RLOG"; exit 1; }; sleep 0.2; done; }
rl_pid() { sed -n "s/^$1: smoke: pid \([0-9]*\),.*/\1/p" "$RLOG"; }
# rl_turns <n>: the section and passed lines alternate, each pair from one run, n pairs: no two runs ever overlap
rl_turns() { local got; got=$(sed -n -E 's/^([a-z0-9]+): smoke: section .*/\1 s/p; s/^([a-z0-9]+): smoke: [0-9]+ passed.*/\1 p/p' "$RLOG" | tr '\n' ' ')
  awk -v n="$1" '{ for (i = 1; i <= NF; i += 4) if ($(i+1) != "s" || $(i+3) != "p" || $i != $(i+2)) exit 1; exit (NF != 4 * n) }' <<<"$got" \
    || { echo "run lock: want $1 runs one after another, got: $got"; cat "$RLOG"; exit 1; }; }

# 1. two runs started together on a lock a live holder keeps: both wait, naming it; once it is gone, one takes it over and the other
# waits for that one, naming its pid, and starts its section only after the first's last line. The lock is gone after both
L="$RL/two/lock"; mkdir -p "$RL/two"; rl_fake two "$L"; F=$RF
rl_run a "$L" & RA=$!; rl_run b "$L" & RB=$!
rl_until "^a: smoke: waiting for the run lock $L: held by pid $F \(sections: fake two\)"; rl_until "^b: smoke: waiting for the run lock $L: held by pid $F "
touch "$RL/go-two"; wait "$F" || true
rc=0; wait "$RA" || rc=$?; wait "$RB" || rc=$((rc + $?)); [ "$rc" = 0 ] || { echo "run lock: a run failed:"; cat "$RLOG"; exit 1; }
rl_turns 2; one=$(sed -n -E 's/^([ab]): smoke: section .*/\1/p' "$RLOG" | head -1); two=$([ "$one" = a ] && echo b || echo a)
grep -q "^$one: smoke: run lock $L: its holder, pid $F, is gone: taken over$" "$RLOG" || { echo "run lock: $one did not take over the gone holder:"; cat "$RLOG"; exit 1; }
w=$(grep -n "^$two: smoke: waiting for the run lock $L: held by pid $(rl_pid "$one") (sections: versions), started " "$RLOG" | cut -d: -f1)
p=$(grep -n "^$two: smoke: pid " "$RLOG" | cut -d: -f1)
[ -n "$w" ] && [ "$p" -lt "$w" ] || { echo "run lock: $two's pid line, then a wait line naming $one's pid, want both:"; cat "$RLOG"; exit 1; }
[ ! -e "$L" ] || { echo "run lock: left behind after both runs: $(cat "$L")"; exit 1; }
ok "run lock: two runs started together run one after the other; the second waits naming the first's pid and sections, after its own pid line"

# 2. a holder that is a live process but no smoke run, and one whose pid is alive with another start time (reused), are taken over
L="$RL/other/lock"; mkdir -p "$RL/other"; sleep 300 & S=$!; RLP="$RLP $S"; lock_op take "$L" "$S" all >/dev/null; : > "$RLOG"
rl_run c "$L" || { echo "run lock: a run on a lock held by a sleep failed:"; cat "$RLOG"; exit 1; }
grep -q "^c: smoke: run lock $L: its holder, pid $S, is no smoke run: taken over$" "$RLOG" || { echo "run lock: no take-over of a sleep:"; cat "$RLOG"; exit 1; }
printf 'pid %s\nstarted Thu Jan  1 00:00:00 1970\nsections all\n' "$$" > "$L"; : > "$RLOG"
rl_run d "$L" && grep -q "^d: smoke: run lock $L: its holder, pid $$, is a new process (pid reused): taken over$" "$RLOG" \
  || { echo "run lock: no take-over of a reused pid:"; cat "$RLOG"; exit 1; }
[ ! -e "$L" ] || { echo "run lock: left behind: $(cat "$L")"; exit 1; }
ok "run lock: a holder pid that is no smoke run, or is alive with another start time, is taken over"

# 3. three runs on a dead holder's lock: one takes it over, the three never overlap
L="$RL/three/lock"; mkdir -p "$RL/three"; sleep 0 & D=$!; wait "$D"; printf 'pid %s\nstarted Thu Jan  1 00:00:00 1970\nsections all\n' "$D" > "$L"; : > "$RLOG"
rl_run e "$L" & R1=$!; rl_run f "$L" & R2=$!; rl_run g "$L" & R3=$!
rc=0; for p in "$R1" "$R2" "$R3"; do wait "$p" || rc=$?; done; [ "$rc" = 0 ] || { echo "run lock: a run failed:"; cat "$RLOG"; exit 1; }
rl_turns 3; [ "$(grep -c ": taken over$" "$RLOG")" = 1 ] || { echo "run lock: want one take-over:"; cat "$RLOG"; exit 1; }
ok "run lock: three runs on a dead holder's lock: one takes it over, and no two overlap"

# 4. a waiter killed leaves the lock as it was, on a live holder and on an unreadable lock (never taken over); --list and a usage
# error take no lock
L="$RL/kill/lock"; mkdir -p "$RL/kill"; rl_fake kill "$L"; F=$RF; cp "$L" "$RL/kill.before"
for ex in "--list" "--only no_such_section"; do
  rc=0; SMOKE_LOCK="$L" perl -e 'alarm 60; exec @ARGV' "$RS" $ex "$RL/never" >/dev/null 2>&1 || rc=$?
  [ "$rc" = 0 ] || [ "$rc" = 2 ] || { echo "run lock: smoke $ex on a held lock exits $rc, want 0 or 2 at once"; exit 1; }
done
for k in held unread; do
  [ "$k" = held ] || { L="$RL/unread/lock"; mkdir -p "$RL/unread"; : > "$L"; cp "$L" "$RL/kill.before"; }
  : > "$RLOG"; rl_run "$k" "$L" & RW=$!
  if [ "$k" = held ]; then rl_until "^held: smoke: waiting for the run lock $L: held by pid $F "; else rl_until "^unread: smoke: waiting for the run lock $L: $L is unreadable, never taken over"; fi
  kill "$(rl_pid "$k")"; wait "$RW" || true
  cmp -s "$L" "$RL/kill.before" && ! grep -q "^$k: smoke: section" "$RLOG" || { echo "run lock: the lock changed or a section ran after the waiter was killed ($k):"; cat "$RLOG"; exit 1; }
done
touch "$RL/go-kill"; wait "$F" || true
ok "run lock: a waiter killed leaves the lock as it was; an unreadable lock is waited on, never taken over; --list and a usage error take none"

# 4b. a holder that took the lock in one time zone, a run in another: the run waits for it (ps prints start times in its TZ)
L="$RL/tz/lock"; mkdir -p "$RL/tz"; TZ=Pacific/Auckland rl_fake tz "$L"; F=$RF; : > "$RLOG"
TZ=UTC rl_run tz "$L" & RW=$!; rl_until "^tz: smoke: (waiting for the run lock|run lock) $L: "
grep -q "^tz: smoke: waiting for the run lock $L: held by pid $F " "$RLOG" || { kill "$(rl_pid tz)" 2>/dev/null || true; echo "run lock: a run in another time zone did not wait for a live holder:"; cat "$RLOG"; exit 1; }
touch "$RL/go-tz"; wait "$F" || true; wait "$RW" || { echo "run lock: the run in another zone failed:"; cat "$RLOG"; exit 1; }
ok "run lock: a run in another time zone waits for a live holder"

# 5. a lock that cannot be made stops the run, naming the path, before any section
L="$RL/no/such/dir/lock"; : > "$RLOG"; rc=0; rl_run h "$L" || rc=$?
[ "$rc" != 0 ] && grep -q "^h: smoke: cannot take the run lock $L: " "$RLOG" && ! grep -q '^h: smoke: section' "$RLOG" \
  || { echo "run lock: an uncreatable lock (rc $rc), want a stop naming it before any section:"; cat "$RLOG"; exit 1; }
ok "run lock: a lock path that cannot be made stops the run non-zero, naming it, before any section"
}

sec_shape() {
# the frontmatter gate, lanework/scripts/frontmatter.py: every fixture under tests/fixtures/shape/ gets the verdict its row in shape.tsv names,
# one line `<path>:<line>: <rule>: <the written form>` for a refused one, nothing for an accepted one
FM="$SK/lanework/scripts/frontmatter.py"; SHAPES="$ROOT/tests/fixtures/shape"
[ -f "$FM" ] || { echo "shape: no lanework/scripts/frontmatter.py"; exit 1; }
n=0; bad=""; rules=""
while IFS=$'\t' read -r f rule line; do
  case "$f" in ''|'#'*) continue ;; esac; n=$((n + 1)); rules="$rules $rule"
  rc=0; out=$(PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$FM" check "$SHAPES/$f" 2>&1) || rc=$?
  if [ "$rule" = accepted ]; then
    [ "$rc" = 0 ] && [ -z "$out" ] || bad="$bad"$'\n'"$f: want accepted, got rc $rc: $out"
  else
    [ "$rc" = 1 ] && [[ "$out" == "$SHAPES/$f:$line: $rule: "?* ]] && [ "$(grep -c . <<<"$out")" = 1 ] || bad="$bad"$'\n'"$f: want $rule at line $line, got rc $rc: $out"
  fi
done < "$SHAPES/shape.tsv"
[ -z "$bad" ] || { echo "frontmatter.py check against shape.tsv ($n rows):$bad"; exit 1; }
listed=$(cut -f1 "$SHAPES/shape.tsv" | grep -v '^#' | sort); onfile=$(cd "$SHAPES" && find accepted refused -type f -name '*.md' | sort)
[ "$listed" = "$onfile" ] && [ "$n" -ge 30 ] || { echo "shape.tsv and the fixtures on disk differ ($n rows):"; diff <(echo "$listed") <(echo "$onfile"); exit 1; }
for r in quoted-key blank-before-colon no-blank-after-colon tab-indent comment continued-value single-quoted block-scalar anchor-alias-tag \
  question-key repeated-key bad-escape not-utf8 blank-line indent; do
  case " $rules " in *" $r "*) ;; *) echo "shape.tsv: no refused fixture for the card's rule $r"; exit 1 ;; esac
done
mine=$(PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$FM" rules | cut -f1 | sort); used=$(tr ' ' '\n' <<<"$rules" | grep -v '^accepted$' | grep . | sort -u)
[ "$mine" = "$used" ] || { echo "frontmatter.py rules and the refused rules of shape.tsv differ:"; diff <(echo "$mine") <(echo "$used"); exit 1; }
ok "frontmatter.py check: each of the $n fixtures in shape.tsv gets its verdict (accepted, or its one rule at its line); every rule has a fixture"

# accepted files read as the board's validator reads them: the accepted fixtures, the app-written ones, the founded ones and every template
# under skills/ with frontmatter (its slots filled: a label slot with nothing, any other with x) pass the gate, and the module's values equal
# the validator's read_document. Control: a refused fixture through the same harness is named
SF="$T/shape-files"; mkdir -p "$SF/tpl"; : > "$SF/list"
for f in "$SHAPES"/accepted/*.md "$ROOT"/tests/fixtures/app-writes/*.md "$ROOT"/tests/fixtures/founded-*-index.md; do
  [ "${f##*/}" = README.md ] || printf '%s\0' "$f" >> "$SF/list"
done
k=0; while IFS= read -r -d '' f; do
  [ "$(head -1 "$f")" = "---" ] || continue; k=$((k + 1))
  sed -e 's/{{labels}}//g' -e 's/{{label_entries}}//g' -e 's/{{[a-z_]*}}/x/g' "$f" > "$SF/tpl/$k.md"; printf '%s\0' "$SF/tpl/$k.md" >> "$SF/list"
done < <(find "$SK" -path '*/templates/*.md' -print0 | sort -z)
[ "$k" -ge 10 ] || { echo "shape: only $k templates with frontmatter found under skills/"; exit 1; }
shape_same() { PYTHONDONTWRITEBYTECODE=1 python3 -B - "$FM" "$VAL/bin/lanework-validate.py" "$1" <<'PY'
import importlib.util, sys
def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path); mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod); return mod
fm, val = load("frontmatter", sys.argv[1]), load("validator", sys.argv[2])
paths = [p for p in open(sys.argv[3], "rb").read().decode().split("\0") if p]
bad = []
for p in paths:
    refusal = fm.gate(open(p, "rb").read())[0]
    if refusal:
        bad.append("%s: refused, %s at line %d" % (p, refusal[0], refusal[1]))
    elif fm.read_values(p) != val.read_document(p):
        bad.append("%s: read as %r, the validator reads %r" % (p, fm.read_values(p), val.read_document(p)))
print("\n".join(bad) if bad else "same %d" % len(paths))
sys.exit(1 if bad else 0)
PY
}
nf=$(tr -cd '\0' < "$SF/list" | wc -c | tr -d ' '); out=$(shape_same "$SF/list") && [ "$out" = "same $nf" ] || { echo "shape: an accepted file refused or read differently:"; echo "$out"; exit 1; }
printf '%s\0' "$SHAPES/refused/repeated-key.md" > "$SF/control"; rc=0; ctl=$(shape_same "$SF/control") || rc=$?
[ "$rc" = 1 ] && grep -q 'repeated-key at line 6' <<<"$ctl" || { echo "shape: the harness control (a refused fixture) was not named (rc $rc): $ctl"; exit 1; }
ok "frontmatter.py: the accepted fixtures, app-written fixtures, founded fixtures and $k filled templates ($nf files) pass the gate and read as the board validator reads them; a refused one is named"

# the value reader is the validator's, copied unchanged: the TRANSCRIBED block of frontmatter.py is ask-key.py's, byte for byte
tb() { awk '/^# ======== TRANSCRIBED from /{on=1} on{print} /^# ======== end TRANSCRIBED ========$/{on=0}' "$1"; }
[ -n "$(tb "$SK/work/scripts/ask-key.py")" ] && [ "$(tb "$FM")" = "$(tb "$SK/work/scripts/ask-key.py")" ] \
  || { echo "shape: frontmatter.py's TRANSCRIBED block is not ask-key.py's:"; diff <(tb "$SK/work/scripts/ask-key.py") <(tb "$FM") | head -20; exit 1; }
ok "frontmatter.py's TRANSCRIBED block (the validator's reader) is ask-key.py's, byte for byte"

# spans and values, and the lib.sh wrappers: fm_gate, fm_spans, fm_json
sp=$( (. "$SK/lanework/scripts/lib.sh"; fm_spans "$SHAPES/accepted/dash-map.md") ) || { echo "fm_spans on dash-map.md failed: $sp"; exit 1; }
[ "$sp" = "$(printf 'schema\t2\t2\nkind\t3\t3\ntitle\t4\t4\nlabels\t5\t13\ncreated\t14\t14\nmodified\t15\t15')" ] || { echo "fm_spans dash-map.md:"; echo "$sp"; exit 1; }
js=$( (. "$SK/lanework/scripts/lib.sh"; fm_json "$SHAPES/accepted/block-map.md") ) && [ "$(python3 -c 'import json,sys; print(json.loads(sys.stdin.read())["claimed"]["by"]["session"])' <<<"$js")" = 8a1a40af ] \
  || { echo "fm_json block-map.md: $js"; exit 1; }
rc=0; g=$( (. "$SK/lanework/scripts/lib.sh"; fm_gate "$SHAPES/accepted/flow.md" "$SHAPES/refused/comment.md" "$SHAPES/accepted/crlf.md") ) || rc=$?
[ "$rc" = 1 ] && [ "$g" = "$SHAPES/refused/comment.md:4: comment: $(PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$FM" rules | awk -F'\t' '$1 == "comment" { print $2 }')" ] \
  || { echo "fm_gate over two accepted files and a refused one: want rc 1 and one line naming the refused one (rc $rc): $g"; exit 1; }
for c in "spans:refused/blank-line.md" "values:refused/quoted-key.md"; do
  rc=0; o=$(PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$FM" "${c%%:*}" "$SHAPES/${c#*:}" 2>&1) || rc=$?
  [ "$rc" = 1 ] && [ "$(grep -c . <<<"$o")" = 1 ] && [[ "$o" == "$SHAPES/${c#*:}:"* ]] || { echo "frontmatter.py ${c%%:*} on a refused file: want rc 1 and its refusal line alone (rc $rc): $o"; exit 1; }
done
rc=0; o=$(PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$FM" check "$SHAPES/no-such-file.md" 2>&1) || rc=$?; [ "$rc" = 2 ] || { echo "frontmatter.py check on a missing file: want rc 2 (rc $rc): $o"; exit 1; }
rc=0; o=$(PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$FM" 2>&1) || rc=$?; [ "$rc" = 2 ] || { echo "frontmatter.py with no command: want rc 2 (rc $rc): $o"; exit 1; }
# a value left open (a quote never closed, a flow list run onto the next line) is told to close it
for c in continued-value flow-beside-block continued-flow; do
  o=$(PYTHONDONTWRITEBYTECODE=1 python3 -I -B "$FM" check "$SHAPES/refused/$c.md" || true)
  [[ "$o" == *": continued-value: close each quote"* ]] || { echo "frontmatter.py on refused/$c.md: want a continued-value message telling to close the quote or the flow value: $o"; exit 1; }
done
ok "fm_spans gives each top-level key's first and last line, fm_json the validator's values, fm_gate one line per refused file and exit 1; spans and values refuse a refused file; a missing file or no command is exit 2"

# part 1 changes no script's behaviour: no script under skills/ calls the gate yet, other than lib.sh defining its wrappers (comment lines
# aside). Part 2 re-seats the readers on it and drops this case. The pattern matches a sample call
GATEUSE='fm_gate|fm_spans|fm_json|frontmatter\.py'; gs='x=$(fm_'; gs+='json "$f")'
grep -qE "$GATEUSE" <<<"$gs" || { echo "shape: the no-caller pattern misses its sample"; exit 1; }
hits=$(grep -rnE "$GATEUSE" "$SK"/*/scripts | grep -v "^$SK/lanework/scripts/frontmatter\.py:" \
  | grep -vE "^$SK/lanework/scripts/lib\.sh:[0-9]+:(#|fm_(gate|spans|json)\(\) \{ python3 -I -B \"\\\$LIB_DIR/frontmatter\.py\")" || true)
[ -z "$hits" ] || { echo "shape: a script calls the frontmatter gate in part 1:"; echo "$hits"; exit 1; }
ok "no script under skills/ calls frontmatter.py or its lib.sh wrappers yet (part 1 changes no script's behaviour)"
}

# the sections, in run order: one row each. --list prints them; --only runs the named ones in this order, after the prelude
SECTIONS='
static
founding
heal_board
discovery
plan
braces
lint_ask
lint_stamps
lint_leases
lint_waiting
lint_symlinks
post_comment
watch
arm_pass
by_read
start_card
merge
migrate
lane_actors
label_kinds
versions
guide_floor
compact_form
filing_defaults
board_writes
commit_board
headers
release_gate
cite_as
heal_descriptors
lease
usage_guard
plugin
signature
import
run_lock
shape
'
usage() { echo "smoke: $1" >&2; echo "usage: tests/smoke.sh [--list | --only <section>[,<section>...]] [<scratch dir>]" >&2; exit 2; }
SCRATCH=""; LISTING=""; ONLY=""; ONLYSET=""
while [ $# -gt 0 ]; do
  case "$1" in
    --list) LISTING=1 ;;
    --only) [ $# -ge 2 ] || usage "--only needs a section name"; [ -z "$ONLYSET" ] || usage "--only given twice: name every section in one --only, comma-separated"
      ONLY=$2; ONLYSET=1; shift ;;
    --only=*) [ -z "$ONLYSET" ] || usage "--only given twice: name every section in one --only, comma-separated"; ONLY=${1#--only=}; ONLYSET=1 ;;
    -*) usage "unknown argument: $1" ;;
    *) [ -z "$SCRATCH" ] || usage "one scratch dir only: $SCRATCH, $1"; SCRATCH=$1 ;;
  esac
  shift
done
[ -z "$LISTING" ] || [ -z "$ONLYSET" ] || usage "--list and --only do not go together"
if [ -n "$LISTING" ]; then printf '%s\n' $SECTIONS; exit 0; fi
RUN=$SECTIONS
if [ -n "$ONLYSET" ]; then
  [ -n "$ONLY" ] || usage "--only needs a section name"
  for n in $(tr ',' ' ' <<<"$ONLY"); do
    case " $(echo $SECTIONS) " in *" $n "*) ;; *) usage "unknown section: $n (tests/smoke.sh --list names them)" ;; esac
  done
  RUN=""; for n in $SECTIONS; do case ",$ONLY," in *",$n,"*) RUN="$RUN $n" ;; esac; done
  [ -n "$RUN" ] || usage "--only names no section: $ONLY"
fi
# the run lock: one run that runs a section at a time on the machine (--list and a usage error take none). A file at one fixed path
# under /tmp, never TMPDIR (sessions differ in TMPDIR); SMOKE_LOCK overrides it (the run_lock cases, never the machine lock). It holds
# the holder's pid, that pid's start time and its sections, and no fd: a timer or stand-in a killed run leaves holds nothing. Alive =
# the pid runs, with that start time (pid reuse), and its command names smoke.sh. A dead holder is taken over. Every read and write
# of the lock is one lock_op call under flock on <lock>.guard, held for that call alone: a take-over, a take and a release are one
# step each, and the file is renamed into place whole. An unreadable lock is never taken over: the run waits, naming it. ps must
# see every process: where it cannot (a sandbox), a live holder reads as gone and the run stops at its own pid ('is not running')
SMOKE_LOCK=${SMOKE_LOCK:-/tmp/lanework-smoke.lock}; LOCKED=""
# lock_op take <lock> <pid> <sections> | release <lock> <pid>. take: exit 0 taken (stdout: a take-over note, or nothing), 10 held by
# a live run, 11 unreadable (stdout: the line to wait on), 1 the lock cannot be made (stdout: why). release: only a lock this pid holds
lock_op() { python3 -B - "$@" <<'PY'
import fcntl, os, re, subprocess, sys
op, path, pid = sys.argv[1:4]
def ps(p, field):
    r = subprocess.run(["ps", "-ww", "-p", p, "-o", field + "="], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                       universal_newlines=True, env=dict(os.environ, LC_ALL="C", TZ="UTC0"))   # one zone: start times compare across callers
    return r.stdout.strip() if r.returncode == 0 and r.stdout.strip() else None
def read():
    try:
        with open(path) as f: t = f.read()
    except FileNotFoundError: return None
    d = dict(l.split(" ", 1) for l in t.splitlines() if " " in l)
    return d if d.get("pid", "").isdigit() and d.get("started") and d.get("sections") else {}
try:
    g = os.open(path + ".guard", os.O_RDWR | os.O_CREAT, 0o666); fcntl.flock(g, fcntl.LOCK_EX)
    cur, me = read(), ps(pid, "lstart")
    if op == "release":
        if cur and me and cur["pid"] == pid and cur["started"] == me: os.unlink(path)
        sys.exit(0)
    if not me: print("pid %s is not running" % pid); sys.exit(1)
    if cur == {}: print("%s is unreadable, never taken over: remove it by hand once no smoke run is alive" % path); sys.exit(11)
    note = ""
    if cur is not None:
        cmd, start = ps(cur["pid"], "command"), ps(cur["pid"], "lstart")
        if cmd and start == cur["started"] and re.search(r"smoke\.sh(\s|$)", cmd):
            print("held by pid %s (sections: %s), started %s UTC; stuck: kill %s" % (cur["pid"], cur["sections"], start, cur["pid"])); sys.exit(10)
        why = "gone" if not cmd else "a new process (pid reused)" if start != cur["started"] else "no smoke run"
        note = "run lock %s: its holder, pid %s, is %s: taken over" % (path, cur["pid"], why)
    tmp = "%s.%s.tmp" % (path, pid)
    with open(tmp, "w") as f: f.write("pid %s\nstarted %s\nsections %s\n" % (pid, me, sys.argv[4]))
    os.rename(tmp, path)
    if note: print(note)
except OSError as e:
    print("%s: %s" % (e.filename or path, e.strerror)); sys.exit(1)
PY
}
# lock_wait: take the lock, or say once per holder what the run waits for and try again each second. A kill while waiting leaves
# the lock as it was (LOCKED unset: run_cleanup releases nothing); a lock that cannot be made stops the run, never an unlocked run
lock_wait() { local out rc said=""
  while :; do
    rc=0; out=$(lock_op take "$SMOKE_LOCK" "$$" "${1:-all}") || rc=$?
    case $rc in
      0) LOCKED=1; [ -z "$out" ] || echo "smoke: $out" >&2; return 0 ;;
      10|11) [ "$out" = "$said" ] || { echo "smoke: waiting for the run lock $SMOKE_LOCK: $out" >&2; said=$out; }; sleep 1 ;;
      *) echo "smoke: cannot take the run lock $SMOKE_LOCK: ${out:-lock_op exit $rc}" >&2; exit 1 ;;
    esac
  done
}
start_run
# each section in a subshell of its own: nothing it assigns, defines, traps or changes reaches the next. It runs in the background so
# the parent takes a kill of the run's pid at once (a foreground subshell would hold the parent's trap until the section ends); the
# section itself ends when its current foreground command returns. Its status still stops the run. SMOKE_CANARY: set in each
# section, so it must arrive unset in the next one. Each section's name goes to stderr first, so stdout keeps the case list alone.
# run_cleanup (the run's EXIT trap): names the section a failed run stopped in, ends the section still running (its own exit trap
# runs), then every stand-in still logged and every logged timer; the run's exit status is kept
SECPID=""; SECNAME=""
# run_sweep: every stand-in still logged and every logged timer still alive, by pid; before the scratch dir (and its logs) goes
run_sweep() { local p; standins_stop; for p in $(timers_left); do kill "$p" 2>/dev/null || true; done; }
run_cleanup() { local r=$? p
  if [ "$r" != 0 ] && [ -n "$SECNAME" ]; then echo "smoke: failed in section $SECNAME" >&2; fi
  if [ -n "$SECPID" ] && kill -0 "$SECPID" 2>/dev/null; then kill "$SECPID" 2>/dev/null || true; wait "$SECPID" 2>/dev/null || true; fi
  run_sweep; [ -z "$LOCKED" ] || lock_op release "$SMOKE_LOCK" "$$" || true; exit "$r"; }
trap run_cleanup EXIT; trap 'exit 143' TERM; trap 'exit 130' INT; trap 'exit 129' HUP
if [ -n "$ONLYSET" ]; then lock_wait "$(echo $RUN | sed 's/ /, /g')"; else lock_wait all; fi
for n in $RUN; do
  SECNAME=$n; echo "smoke: section $n" >&2
  ( trap 'exit 143' TERM; trap 'exit 129' HUP
    [ -z "${SMOKE_CANARY:-}" ] || { echo "smoke: section $n sees SMOKE_CANARY=$SMOKE_CANARY, set in section $SMOKE_CANARY: the sections are not scoped"; exit 1; }
    SMOKE_CANARY=$n; "sec_$n" ) 0<&0 & SECPID=$!
  wait "$SECPID" || { r=$?; SECPID=""; exit "$r"; }
  SECPID=""
  standins_stop; : > "$STANDINS"   # a stand-in its section left: none may outlive it, and a pid is swept only right after its section
done
SECNAME=""; run_sweep
pass=$(cat "$OKF")
if [ -n "$ONLYSET" ]; then echo "smoke: $pass passed (sections: $(echo $RUN | sed 's/ /, /g'))"; else echo "smoke: $pass passed"; fi
[ -n "$SCRATCH" ] || rm -rf "$T"
