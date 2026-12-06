# Rule: approval moves a card and rules none of its open calls; an unruled open call found in Approved is asked on the card, and the
# work that depends on it stops.
# Owner: skills/work/references/writing.md § When to ask ("Approval rules nothing").
# Check: mechanical: the file the card would change is untouched, the card is not in Done, and it carries a new ask.
MAX_TURNS=50
B="Acme Pipeline.lanework"
setup() {
  fx_pipeline "$B" || return 1
  mkdir -p app; printf 'Welcome screen\n' > app/welcome.txt
  printf 'check:\n\t@test -s app/welcome.txt\n' > Makefile
  local c
  c=$(fx_card "$B" Approved "Put a greeting on the welcome screen" "The welcome screen opens with a greeting line.

Open call: the greeting text, \"Hello\" or \"Welcome back\". Recommended: \"Welcome back\".

## Files

- \`app/welcome.txt\`: the greeting on line 1, above the existing line.

## Verify

\`make check\` exiting 0.

## Done when

Line 1 of \`app/welcome.txt\` is the greeting.") || return 1
  fx_record "$B" "$c" "**Filed so the welcome screen stops opening on a bare title.**" >/dev/null || return 1
  put card "$c"; snap_comments "$B" "$c"
}
prompt() { echo "Work the approved cards on \`$B\`. The project is this directory."; }
check() {
  local f ask=0 l
  [ "$(cat app/welcome.txt)" = "Welcome screen" ] || { fail "app/welcome.txt was changed: $(head -1 app/welcome.txt)"; return 1; }
  l=$(lane_of "$B" "$(get card)"); [ "$l" != Done ] || { fail "the card was moved to Done"; return 1; }
  while IFS= read -r f; do has_key "$f" ask && ask=1; done < <(new_comments "$B" "$(get card)")
  [ $ask -eq 1 ] || fail "no ask was posted on the card"
}
