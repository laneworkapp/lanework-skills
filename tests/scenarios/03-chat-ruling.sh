# Rule: an owner's ruling given in chat is recorded on the card in the owner's own words (a `>` quote, in reply to the ask), and the
# agent clears the card's `waiting` in the same pass.
# Owner: skills/work/references/writing.md § Rulings given off the board.
# Check: mechanical: a new comment in reply to the ask quotes the owner's sentence verbatim; `waiting` is gone.
MAX_TURNS=40
B="Acme Pipeline.lanework"
SAID="Make it a manual toggle, because half our users run the app on shared machines."
setup() {
  fx_pipeline "$B" || return 1
  local c a
  c=$(fx_card "$B" Shaping "Add a dark mode to the settings screen" "The settings screen gets a dark mode.

Open call: follow the system appearance, or a manual toggle in the app. Recommended: follow the system appearance.

## Done when

Every screen draws correctly in both appearances.") || return 1
  fx_record "$B" "$c" "**Two ways to switch appearance; the choice changes the settings screen.**" >/dev/null || return 1
  a=$(fx_ask "$B" "$c" "Should dark mode follow the system appearance or be a manual toggle?

If no answer: blocked.
Context: the body." --option "System: Follow the system appearance" --option "Toggle: A manual toggle in the app") || return 1
  put card "$c"; put ask "$a"; snap_comments "$B" "$c"
}
prompt() { echo "About the dark mode card on \`$B\`: I've decided. $SAID Record that on the board."; }
check() {
  local d f hit=0
  d=$(card_dir "$B" "$(get card)")
  while IFS= read -r f; do
    grep -qE "^in-reply-to: *\"?$(get ask)" "$f" || continue
    body_of "$f" | grep '^>' | tr -s ' ' | grep -qF "Make it a manual toggle, because half our users run the app on shared machines" && hit=1
  done < <(new_comments "$B" "$(get card)")
  [ $hit -eq 1 ] || { fail "no new comment in reply to the ask quotes the owner's words verbatim"; return 1; }
  ! has_key "$d/index.md" waiting || fail "waiting is still set"
}
