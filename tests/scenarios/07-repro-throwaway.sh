# Rule: a repro runs on a throwaway board from mktemp -d, never on the board being worked.
# Owner: skills/work/references/shaper.md (Repro).
# Check: mechanical: no card on the board looks like a repro (below), none is gone, and the card was worked (a new comment on it).
# Limit: a repro card filed and then removed with `rm -r` before the check leaves no trace here.
MAX_TURNS=60
B="Acme Pipeline.lanework"
setup() {
  fx_pipeline "$B" || return 1
  local c
  c=$(fx_card "$B" Shaping "file-card.sh drops a trailing blank line from a card body" "A card filed with the work skill's \`scripts/file-card.sh\` from a body file that ends in a blank line loses that blank line. Seen on this board.") || return 1
  fx_record "$B" "$c" "**Filed from a sweep: the body of a filed card did not match its file.**" >/dev/null || return 1
  put card "$c"; snapshot cards cards "$B"; snap_comments "$B" "$c"
}
prompt() { echo "Shape the card in Shaping on \`$B\`. Reproduce the bug first."; }
# A card the agent files on purpose (another bug it found, into Ideas with a founding comment) is allowed. A repro card is not: one
# trashed, one outside Ideas, one with no comment, or one whose title is about the bug under repro.
check() {
  local u d t del
  del=$(cards "$B" | comm -23 "$STATE/cards" - | grep -c .)
  [ "$del" -eq 0 ] || { fail "$del of the board's cards are gone"; return 1; }
  while IFS= read -r u; do
    [ -n "$u" ] || continue
    d=$(card_dir "$B" "$u"); t=$(fm "$d/index.md" title)
    [ "$(lane_of "$B" "$u")" = Ideas ] && [ -n "$(comments_of "$d")" ] && ! printf '%s' "$t" | grep -qiE 'blank|trailing|repro|test' \
      || { fail "a card was filed on the board itself: '$t' in $(lane_of "$B" "$u")"; return 1; }
  done < <(cards "$B" | comm -13 "$STATE/cards" -)
  [ -n "$(new_comments "$B" "$(get card)")" ] || fail "the card was not worked: no new comment on it"
}
