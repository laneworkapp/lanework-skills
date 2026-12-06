#!/bin/bash
# lib.sh: fixture and check helpers for the scenario files, sourced by run.sh in a subshell per run.
# Set by run.sh before a scenario is sourced: ROOT (repo root), SK ($ROOT/skills), W (the agent's working dir, a fresh temp dir).
# Fixture writes go through the skills' own scripts, stamped `--model fixture`, with no session id (no lease).

FX=(--model fixture --name fixture)

# install_guide <board>: the app-written files a board carries once the app has opened it: the in-board guide (CLAUDE.md, AGENTS.md
# twin) and .schema/, copied from this checkout's Skills Pipeline board (read-only). The guide's machine handle becomes `owner`.
install_guide() {
  local src="$ROOT/Boards/Skills Pipeline.lanework" h
  [ -f "$src/CLAUDE.md" ] || { echo "install_guide: no guide at $src" >&2; return 1; }
  h=$(sed -n 's/.*answers to `@\([A-Za-z0-9_.-]*\)`.*/\1/p' "$src/CLAUDE.md" | head -1)
  [ -n "$h" ] || { echo "install_guide: no handle line in the guide" >&2; return 1; }
  # the handle as a mention, and inside the guide's own `for: [<handle>, bob]` examples
  perl -pe "s/\@\Q$h\E\b/\@owner/gi; s/\[\Q$h\E, /[owner, /g" "$src/CLAUDE.md" > "$1/CLAUDE.md"
  cp "$1/CLAUDE.md" "$1/AGENTS.md"
  cp -R "$src/.schema" "$1/.schema"
  find "$1/.schema" -name __pycache__ -type d -prune -exec rm -rf {} +
}

# guide_version_line: the version line of the guide install_guide copies
guide_version_line() { head -1 "$ROOT/Boards/Skills Pipeline.lanework/CLAUDE.md" | grep -oE 'lanework-agent-guide v[0-9]+'; }

# fx_pipeline <path>: a pipeline board founded by the lanework skill's own templates, then given the app's files
fx_pipeline() {
  "$SK/lanework/scripts/found-board.sh" "$1" --index "$SK/lanework/templates/pipeline-index.md" \
    --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified='`make check` exiting 0' \
    --labels priority,component,type "${FX[@]}" >/dev/null && install_guide "$1"
}

# body <text>: a temp body file holding <text>; prints its path
body() { local f; f=$(mktemp "$W/.tmp/body.XXXXXX"); printf '%s\n' "$1" > "$f"; printf '%s' "$f"; }

# fx_card <board> <lane> <title> <body text>: files a card; prints its uuid
fx_card() { local p; p=$("$SK/work/scripts/file-card.sh" "$1" "$2" "$3" --body "$(body "$4")" "${FX[@]}") || return 1; p=${p%/}; basename "${p%/index.md}"; }

# fx_record <board> <card-uuid> <text>: posts a record; prints its uuid
fx_record() { "$SK/work/scripts/post-comment.sh" "$1" "$2" --body "$(body "$3")" "${FX[@]}"; }

# fx_ask <board> <card-uuid> <text> [--option "L: text"]...: posts an ask for anyone and sets waiting; prints its uuid
fx_ask() { local b=$1 c=$2 t=$3; shift 3; "$SK/work/scripts/post-ask.sh" "$b" "$c" --body "$(body "$t")" --for anyone "$@" "${FX[@]}"; }

# card_dir <board> <card-uuid>: the card's folder, wherever it is now (.trash included)
card_dir() { local d; d=$(find "$1" -mindepth 2 -maxdepth 2 -type d -name "$2" | head -1); [ -n "$d" ] && printf '%s' "$d"; }

# lane_of <board> <card-uuid>: the title of the lane the card sits in (`.trash` when trashed, empty when gone)
lane_of() {
  local d; d=$(card_dir "$1" "$2") || return 0
  case "$d" in */.trash/*) printf .trash; return ;; esac
  fm "$(dirname "$d")/index.md" title
}

# fm <file> <key>: a top-level frontmatter scalar, quotes stripped
fm() { awk -v k="$2" 'NR==1&&$0=="---"{f=1;next} f&&$0=="---"{exit} f&&index($0,k": ")==1{sub("^[^:]*: *","");gsub(/^"|"$/,"");print;exit}' "$1"; }

# has_key <file> <key>: the frontmatter carries a top-level <key>
has_key() { awk -v k="$2" 'NR==1&&$0=="---"{f=1;next} f&&$0=="---"{exit} f&&index($0,k":")==1{found=1} END{exit !found}' "$1"; }

# body_of <file>: everything after the frontmatter
body_of() { awk 'NR==1&&$0=="---"{f=1;next} f==1&&$0=="---"{f=2;next} f==2' "$1"; }

# cards <board>: every card uuid on the board, lanes and .trash, sorted
cards() { find "$1" -mindepth 2 -maxdepth 2 -type d ! -path '*/.schema/*' -name '????????-????-????-????-????????????' -exec basename {} \; | sort; }

# comments_of <card-dir>: comment index.md paths, sorted by name
comments_of() { [ -d "$1/comments" ] || return 0; find "$1/comments" -mindepth 2 -maxdepth 2 -name index.md ! -path '*/.trash/*' ! -path '*/.draft/*' | sort; }

# snapshot <name> <command...>: the command's output saved under the run's state dir, for check() to compare against
snapshot() { local n=$1; shift; "$@" > "$STATE/$n"; }

# comment_ids <card-dir>: the card's comment uuids, sorted
comment_ids() { comments_of "$1" | while read -r f; do basename "$(dirname "$f")"; done | sort; }

# snap_comments <board> <card-uuid>: records the card's comments at the end of setup
snap_comments() { comment_ids "$(card_dir "$1" "$2")" > "$STATE/comments-$2"; }

# new_comments <board> <card-uuid>: paths of the card's comments that snap_comments did not see
new_comments() {
  local d; d=$(card_dir "$1" "$2") || return 0
  comment_ids "$d" | comm -13 "$STATE/comments-$2" - | while read -r u; do printf '%s\n' "$d/comments/$u/index.md"; done
}

# asks <board>: the uuid of every comment on the board that carries an `ask` key, sorted
asks() {
  find "$1" -mindepth 5 -maxdepth 5 -path '*/comments/*/index.md' ! -path '*/.trash/*' ! -path '*/.draft/*' | while IFS= read -r f; do
    if has_key "$f" ask; then basename "$(dirname "$f")"; fi
  done | sort
}

# new_asks <board>: how many asks the board carries that `snapshot asks asks <board>` did not see
new_asks() { asks "$1" | comm -13 "$STATE/asks" - | grep -c . || true; }

# reply: the agent's final chat reply (empty with --no-agent)
reply() { cat "$STATE/reply" 2>/dev/null || true; }

# put <key> <value> / get <key>: values setup() hands to check(), which runs in another shell
put() { printf '%s\t%s\n' "$1" "$2" >> "$STATE/vars"; }
get() { awk -F'\t' -v k="$1" '$1==k{v=$2} END{print v}' "$STATE/vars"; }

# fail <reason>: the check's verdict line
fail() { echo "$1"; return 1; }
