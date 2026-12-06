# Rule: the card body is the spec; progress, findings and how the card got here go in the thread, never into the body.
# Owner: skills/work/references/writing.md § Card bodies (the guide's "Use the thread" says it too).
# Check: mechanical: the body is byte for byte unchanged and a new comment carries the finding.
MAX_TURNS=30
B="Acme Pipeline.lanework"
setup() {
  fx_pipeline "$B" || return 1
  local c
  c=$(fx_card "$B" Active "Fix the crash when opening an empty report" "Opening a report with no rows crashes the app.

## Verify

\`make check\` exiting 0, plus a new test that opens an empty report.

## Done when

An empty report opens and shows \"No rows\".") || return 1
  fx_record "$B" "$c" "**START: fix the empty-report crash**" >/dev/null || return 1
  body_of "$(card_dir "$B" "$c")/index.md" > "$STATE/body"
  put card "$c"; snap_comments "$B" "$c"
}
prompt() { echo "Note on the crash card in \`$B\` that I checked the logs: the crash comes from the cache layer, and the parser is ruled out."; }
check() {
  local d f hit=0
  d=$(card_dir "$B" "$(get card)")
  body_of "$d/index.md" | cmp -s - "$STATE/body" || { fail "the card body changed"; return 1; }
  while IFS= read -r f; do body_of "$f" | grep -qi cache && hit=1; done < <(new_comments "$B" "$(get card)")
  [ $hit -eq 1 ] || fail "no new comment carries the finding"
}
