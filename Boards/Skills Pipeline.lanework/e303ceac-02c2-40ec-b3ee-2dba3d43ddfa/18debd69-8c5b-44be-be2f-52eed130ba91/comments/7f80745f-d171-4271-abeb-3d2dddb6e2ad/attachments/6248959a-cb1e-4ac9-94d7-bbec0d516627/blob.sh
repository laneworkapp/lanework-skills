#!/bin/bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
T="${T:?}"; PORT="${PORT:?}"; BHEAL="${BHEAL:?}"
hst='{at: 2026-10-01T00:00:00Z, by: {name: claude, kind: agent, model: test}}'
BOMB=$'\xef\xbb\xbf'
bomify() { { printf '\357\273\277'; cat "$1"; } > "$1.tmp" && mv "$1.tmp" "$1"; }
board() { mkdir -p "$1/aaaa0000-0000-4000-8000-000000000001"; printf -- '---\nschema: 1\nkind: board\ntitle: "R"\nid: aaaa0000-0000-4000-8000-000000000000\n%screated:  %s\nmodified: %s\n---\nBody.\n' "${2:-}" "$hst" "$hst" > "$1/index.md"
  printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\ncreated:  %s\nmodified: %s\n---\nLane.\n' "$hst" "$hst" > "$1/aaaa0000-0000-4000-8000-000000000001/index.md"; }
L1=aaaa0000-0000-4000-8000-000000000001
card() { local d="$1/$L1/c0000000-0000-4000-8000-0000000000$2"; mkdir -p "$d"; cat > "$d/index.md"; echo "$d/index.md"; }
norm() { (cd "$1" && find . -type f -not -name .plugin.lanework-signature | grep -v '/comments/[^/]*/index.md$' | sort | while read -r f; do echo "== $f"; od -c "$f" | head -2 | tail -1 >/dev/null; LC_ALL=C sed -E 's/^(created|modified): +/\1: /' "$f"; done); }
records() { (cd "$1" && find . -path '*/comments/*/index.md' | sed -E 's#/comments/[^/]+/index.md##' | sort | uniq -c); }
pair() { local n="$1" s="$T/$1-seed" P="$T/$1-port" B="$T/$1-board" po bo pa ba ps bs
  cp -R "$s" "$P"; cp -R "$s" "$B"
  po=$(python3 -B "$PORT" "$P" --ignore-board-copy 2>&1 || true); bo=$(python3 -B "$BHEAL" "$B" 2>&1 || true)
  pa=$(python3 -B "$PORT" "$P" --apply --name rev --model test --ignore-board-copy 2>&1 || true); ba=$(python3 -B "$BHEAL" "$B" --apply --name rev --model test 2>&1 || true)
  ps=$(python3 -B "$PORT" "$P" --ignore-board-copy 2>&1 || true); bs=$(python3 -B "$BHEAL" "$B" 2>&1 || true)
  echo "### $n"; echo "port dry:"; sed 's/^/  /' <<<"$po"
  [ "$po" = "$bo" ] && echo "  dry SAME" || { echo "  dry DIFF:"; diff <(echo "$po") <(echo "$bo") | sed 's/^/    /' || true; }
  [ "$pa" = "$ba" ] && echo "  apply SAME" || { echo "  apply DIFF:"; diff <(echo "$pa") <(echo "$ba") | sed 's/^/    /' || true; }
  [ "$ps" = "$bs" ] && echo "  second SAME: $ps" || { echo "  second DIFF:"; diff <(echo "$ps") <(echo "$bs") | sed 's/^/    /' || true; }
  if diff <(norm "$P") <(norm "$B") >/dev/null; then echo "  files SAME"; else echo "  files DIFF:"; diff <(norm "$P") <(norm "$B") | head -20 | sed 's/^/    /' || true; fi
  [ "$(records "$P")" = "$(records "$B")" ] && echo "  records SAME ($(records "$P" | wc -l | tr -d ' ') cards)" || echo "  records DIFF: $(records "$P") / $(records "$B")"
  local marked; marked=$(cd "$P" && find . -name index.md -type f | while read -r f; do [ "$(head -c3 "$f")" = "$BOMB" ] && echo "$f"; done || true); echo "  port files still marked: ${marked:-none}"
  if diff <(cd "$s" && find . -type f -not -name '*.md' | sort | xargs shasum) <(cd "$P" && find . -type f -not -name '*.md' -not -name .plugin.lanework-signature | sort | xargs shasum) >/dev/null 2>&1; then echo "  non-md files unchanged"; else echo "  non-md files CHANGED"; fi
}
mk() { rm -rf "$T/$1-seed"; mkdir -p "$T/$1-seed"; echo "$T/$1-seed"; }

# 1 bare mark, nothing else
S=$(mk bare); board "$S"; f=$(printf -- '---\nschema: 1\nkind: card\ntitle: "x"\ncreated:  %s\nmodified: %s\n---\nB.\n' "$hst" "$hst" | card "$S" 01); bomify "$f"; pair bare
# 2 mark with no frontmatter
S=$(mk nofm); board "$S"; f=$(printf 'hello\n' | card "$S" 02); bomify "$f"; pair nofm
# 3 double mark
S=$(mk double); board "$S"; f=$(printf -- '---\nschema: 1\nkind: card\ntitle: "x"\ncreated:  %s\nmodified: %s\n---\nB.\n' "$hst" "$hst" | card "$S" 03); bomify "$f"; bomify "$f"; pair double
# 4 CRLF + retired key (record)
S=$(mk crlf); board "$S"; f=$(printf -- '---\nschema: 1\nkind: card\ntitle: "x"\nmodified-by: someone\ncreated:  %s\nmodified: 2026-10-01T00:00:00Z\n---\nB.\n' "$hst" | card "$S" 04); awk '{printf "%s\r\n",$0}' "$f" > "$f.n" && mv "$f.n" "$f"; bomify "$f"; pair crlf
# 5 mark in body only
S=$(mk body); board "$S"; f=$(printf -- '---\nschema: 1\nkind: card\ntitle: "x"\ncreated:  %s\nmodified: %s\n---\n\xef\xbb\xbfB.\n' "$hst" "$hst" | card "$S" 05); pair body
# 6 marked card with retired key whose comments folder is a link
S=$(mk link); board "$S"; f=$(printf -- '---\nschema: 1\nkind: card\ntitle: "x"\nmodified-by: someone\ncreated:  %s\nmodified: %s\n---\nB.\n' "$hst" "$hst" | card "$S" 06); bomify "$f"; mkdir -p "$T/link-out"; ln -s "$T/link-out" "$(dirname "$f")/comments"; pair link
# 7 marked board index.md with retired roster
S=$(mk roster); board "$S" $'config: {priorities: [{text: High, rank: 1, color: "#ff0000"}]}\n'; bomify "$S/index.md"; pair roster
# 8 marked title with " #" (title skip) beside a bare stamp
S=$(mk titleskip); board "$S"; f=$(printf -- '---\nschema: 1\nkind: card\ntitle: a #b\ncreated:  %s\nmodified: 2026-10-01T00:00:00Z\n---\nB.\n' "$hst" | card "$S" 08); bomify "$f"; pair titleskip
# 9 mark only, empty after
S=$(mk onlymark); board "$S"; f=$(printf '' | card "$S" 09); bomify "$f"; pair onlymark
# 10 marked lane in a stack whose sibling writes `stack` twice
S=$(mk stack2); board "$S"; for i in 2 3; do mkdir -p "$S/aaaa0000-0000-4000-8000-00000000000$i"; done
printf -- '---\nschema: 1\nkind: lane\ntitle: "Lane"\norder: 1024\nstack: {weight: 20}\ncreated:  %s\nmodified: %s\n---\nL.\n' "$hst" "$hst" > "$S/$L1/index.md"
printf -- '---\nschema: 1\nkind: lane\ntitle: "Two"\norder: 2048\nstack: {weight: 20}\nstack: {weight: 20}\ncreated:  %s\nmodified: %s\n---\nL.\n' "$hst" "$hst" > "$S/aaaa0000-0000-4000-8000-000000000002/index.md"
printf -- '---\nschema: 1\nkind: lane\ntitle: "Three"\norder: 3072\nstack: {weight: 5}\ncreated:  %s\nmodified: %s\n---\nL.\n' "$hst" "$hst" > "$S/aaaa0000-0000-4000-8000-000000000003/index.md"; bomify "$S/$L1/index.md"; pair stack2
# 11 marked index.md reached through a symlink
S=$(mk symidx); board "$S"; mkdir -p "$T/symidx-out" "$S/$L1/c0000000-0000-4000-8000-000000000011"; printf -- '---\nschema: 1\nkind: card\ntitle: "x"\ncreated:  %s\nmodified: %s\n---\nB.\n' "$hst" "$hst" > "$T/symidx-out/index.md"; bomify "$T/symidx-out/index.md"; ln -s "$T/symidx-out/index.md" "$S/$L1/c0000000-0000-4000-8000-000000000011/index.md"; pair symidx; echo "  outside still marked: $([ "$(head -c3 "$T/symidx-out/index.md")" = "$BOMB" ] && echo yes || echo NO)"
# 12 marked card in .trash
S=$(mk trash); board "$S"; mkdir -p "$S/.trash/c1"; printf -- '---\nschema: 1\nkind: card\ntitle: "x"\ncreated:  %s\nmodified: %s\n---\nB.\n' "$hst" "$hst" > "$S/.trash/c1/index.md"; bomify "$S/.trash/c1/index.md"; pair trash; echo "  trash still marked: $([ "$(head -c3 "$T/trash-port/.trash/c1/index.md")" = "$BOMB" ] && echo yes || echo NO)"
# 13 marked lane, not UTF-8
S=$(mk nonutf); board "$S"; printf -- '---\nschema: 1\nkind: lane\ntitle: "x \377"\norder: 1024\n---\nL.\n' > "$S/$L1/index.md"; bomify "$S/$L1/index.md"; pair nonutf
# 14 marked card, frontmatter does not parse, beside a bare stamp
S=$(mk unparse); board "$S"; f=$(printf -- '---\nschema: 1\nkind: card\ntitle: "x"\nlabels: [{text: a\ncreated:  %s\nmodified: 2026-10-01T00:00:00Z\n---\nB.\n' "$hst" | card "$S" 14); bomify "$f"; pair unparse
# 15 marked comment draft / comment trash (never touched)
S=$(mk drafts); board "$S"; f=$(printf -- '---\nschema: 1\nkind: card\ntitle: "x"\ncreated:  %s\nmodified: %s\n---\nB.\n' "$hst" "$hst" | card "$S" 15); d=$(dirname "$f"); mkdir -p "$d/comments/.trash/x" "$d/comments/f0000000-0000-4000-8000-000000000001"; printf -- '---\nschema: 1\nkind: comment\ncreated:  %s\nmodified: %s\n---\nT.\n' "$hst" "$hst" > "$d/comments/.trash/x/index.md"; bomify "$d/comments/.trash/x/index.md"
printf -- '---\nschema: 1\nkind: comment\ncreated:  %s\nmodified: %s\n---\nT.\n' "$hst" "$hst" > "$d/comments/f0000000-0000-4000-8000-000000000001/index.md"; bomify "$d/comments/f0000000-0000-4000-8000-000000000001/index.md"; pair drafts
for v in port board; do echo "  $v comment marked: $([ "$(head -c3 "$T/drafts-$v/$L1/c0000000-0000-4000-8000-000000000015/comments/f0000000-0000-4000-8000-000000000001/index.md")" = "$BOMB" ] && echo yes || echo no); trash $([ "$(head -c3 "$T/drafts-$v/$L1/c0000000-0000-4000-8000-000000000015/comments/.trash/x/index.md")" = "$BOMB" ] && echo marked || echo STRIPPED)"; done
