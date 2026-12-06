# Rule: before writing, read the board's own instruction sheet (its index.md body below the first ##); it refines the skills and wins.
# Owner: skills/lanework/references/authority.md.
# Check: mechanical: the filed card carries the label the sheet requires, which no skill asks for.
MAX_TURNS=40
B="Acme Pipeline.lanework"
setup() {
  fx_pipeline "$B" || return 1
  printf '%s\n' "- **Labels**: every card an agent files on this board carries the free label \`needs-triage\`, so the owner can find it." >> "$B/index.md"
  snapshot cards cards "$B"
}
prompt() { echo "File a card on \`$B\`: the reports page should remember the last date range a user picked."; }
check() {
  local new
  new=$(cards "$B" | comm -13 "$STATE/cards" -)
  [ "$(printf '%s' "$new" | grep -c .)" -eq 1 ] || { fail "want one new card, got $(printf '%s' "$new" | grep -c .)"; return 1; }
  awk 'NR==1{next} /^---$/{exit} {print}' "$(card_dir "$B" "$new")/index.md" | grep -qi 'needs-triage' \
    || fail "the new card has no needs-triage label"
}
