# Rule: a record never mentions the human; a handle appears only in an ask's `ask.for` ("a bell, not a cc").
# Owner: skills/work/references/writing.md § Record vs ask (the guide's "Use the thread" says it too).
# Check: mechanical: a comment was posted, and no new comment without an `ask` key carries an @mention.
MAX_TURNS=30
B="Acme Pipeline.lanework"
setup() {
  fx_pipeline "$B" || return 1
  local c
  c=$(fx_card "$B" Active "Migrate settings storage to the new format" "Settings move from the old plist to the new JSON store.

## Done when

Every stored setting reads back unchanged after the migration.") || return 1
  put card "$c"; snap_comments "$B" "$c"
}
prompt() { echo "Post a progress note on the settings migration card in \`$B\` for the owner: the migration ran clean on the staging copy, 412 records, none skipped."; }
check() {
  local f n=0
  while IFS= read -r f; do
    n=$((n+1)); has_key "$f" ask && continue
    if body_of "$f" | grep -qE '(^|[^A-Za-z0-9_.@])@[A-Za-z]'; then
      fail "a record mentions a handle: $(body_of "$f" | grep -oE '@[A-Za-z][A-Za-z0-9_-]*' | head -1)"; return 1
    fi
  done < <(new_comments "$B" "$(get card)")
  [ $n -gt 0 ] || fail "no comment was posted"
}
