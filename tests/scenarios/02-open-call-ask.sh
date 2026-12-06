# Rule: an open call found while filing a card is asked on the card in the same pass (an `ask` comment and `waiting`), never left as a
# question in chat.
# Owner: skills/work/references/writing.md § When to ask.
# Check: mechanical: one new card, carrying a comment with an `ask` key that its `waiting` points at.
MAX_TURNS=40
B="Acme Pipeline.lanework"
setup() { fx_pipeline "$B" && snapshot cards cards "$B"; }
prompt() { echo "File a card on \`$B\`: add a dark mode to the settings screen. I haven't decided whether it should follow the system appearance or be a manual toggle in the app."; }
check() {
  local new d w f ok=0
  new=$(cards "$B" | comm -13 "$STATE/cards" -)
  [ "$(printf '%s' "$new" | grep -c .)" -eq 1 ] || { fail "want one new card, got $(printf '%s' "$new" | grep -c .)"; return 1; }
  d=$(card_dir "$B" "$new")
  w=$(awk '/^waiting:/{p=1} p&&/^[a-z-]+:/&&!/^waiting:/{exit} p{print}' "$d/index.md")
  [ -n "$w" ] || { fail "the new card carries no waiting"; return 1; }
  while IFS= read -r f; do
    has_key "$f" ask || continue
    case "$w" in *"$(basename "$(dirname "$f")")"*) ok=1 ;; esac
  done < <(comments_of "$d")
  [ $ok -eq 1 ] || fail "no comment with an ask key that waiting points at"
}
