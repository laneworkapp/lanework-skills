#!/bin/bash
# lib.sh: board helpers shared by every skill's scripts. Source it; never run it.
# From a sibling skill: . "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# flat_str <s>: a title on one line: each CRLF, CR and LF becomes one space. Markdown headings use it as is.
flat_str() { local s="${1//$'\r\n'/ }"; s="${s//$'\n'/ }"; printf '%s' "${s//$'\r'/ }"; }

# title_str <s>: a title's text for use inside double quotes (no outer quotes, so a prefix like "Q3: " can precede it):
# flat_str, then backslash and quote are escaped. Every title a script writes goes through it.
title_str() { local s; s="$(flat_str "$1")"; s="${s//\\/\\\\}"; printf '%s' "${s//\"/\\\"}"; }

# merge_kinds <list> <have> <new>: a repeated --labels. Appends <new>'s kinds to <list> (comma list; <have> non-empty once a --labels was given),
# skipping a kind an earlier flag already named. An empty name is kept, so found-board.sh rejects it.
merge_kinds() {
  local out="$1" have="$2" rest="$3," k
  while [ -n "$rest" ]; do
    k="${rest%%,*}"; rest="${rest#*,}"
    if [ -n "$k" ]; then case ",$1," in *",$k,"*) continue ;; esac; fi
    if [ -n "$have" ]; then out="$out,$k"; else out="$k"; have=1; fi
  done
  printf '%s' "$out"
}

# require_model <script> <usage>: MODEL from --model, else CLAUDE_MODEL; exit 2 with the usage line when neither. Never stamps a guess.
require_model() {
  MODEL="${MODEL:-${CLAUDE_MODEL:-}}"
  [ -n "$MODEL" ] || { printf '%s: no model: pass --model <your model> or set CLAUDE_MODEL\nusage: %s\n' "$1" "$2" >&2; exit 2; }
}

# need_value "$@": call as the first line of a flag's case arm; no second argument, or an empty one -> "<script>: <flag> needs a value", the usage, exit 2.
need_value() {
  [ $# -ge 2 ] && [ -n "$2" ] || { printf '%s: %s needs a value\nusage: %s\n' "$(basename "$0")" "$1" "${USAGE:-}" >&2; exit 2; }
}

# A board file that starts with a UTF-8 byte-order mark (EF BB BF): every reader reads through the mark; no script writes to the file but the heal.
# BOM_AWK: an awk rule spliced first into a reading program (awk "$BOM_AWK"'...'), ahead of any line-1 match: drops the mark from each
# file's line 1, alike under LC_ALL=C and a UTF-8 locale (index and length agree on the mark in both). A writer calls bom_free first instead.
BOM_AWK='FNR == 1 && index($0, "\357\273\277") == 1 { $0 = substr($0, length("\357\273\277") + 1) }
'
# nobom <file>: the file with a leading mark dropped, on stdout. Read it through <(nobom f), not a pipe: an awk's early exit would fail a pipefail pipeline with SIGPIPE.
nobom() { perl -pe 's/^\xEF\xBB\xBF// if $. == 1' "$1"; }
# has_bom <file>: 0 when the file starts with the mark.
has_bom() { [ "$(head -c 3 "$1" 2>/dev/null)" = $'\xef\xbb\xbf' ]; }
# bom_note <file>: the one refusal message, on stderr. bom_free <file>...: the guard ahead of a script's first write: bom_note and 1 for
# the first file that has the mark, else 0. Writing a new file beside a marked one (a comment under a marked card) is no write to it.
bom_note() { printf '%s: %s starts with a UTF-8 byte-order mark, which the validator fails: heal the board, or where the heal leaves the file, save it as UTF-8 without the mark, then run again; nothing written\n' "$(basename "$0")" "$1" >&2; }
bom_free() { local f; for f in "$@"; do if has_bom "$f"; then bom_note "$f"; return 1; fi; done; }

# A CR anywhere in a file a script would restamp and append LF text to (resolve-ticket.sh, settle-question.sh) refuses it: the readers read a
# CRLF file, but such a write would mix line ends. label-card.sh keeps its own check. has_cr, cr_note, cr_free: has_bom, bom_note, bom_free's
# shapes, called where those are.
has_cr() { LC_ALL=C grep -q $'\r' "$1" 2>/dev/null; }
cr_note() { printf '%s: %s holds a carriage return (CRLF line endings), which this script does not rewrite: save it with LF line ends, then run again; nothing written\n' "$(basename "$0")" "$1" >&2; }
cr_free() { local f; for f in "$@"; do if has_cr "$f"; then cr_note "$f"; return 1; fi; done; }

# A card holding a byte that is not UTF-8 (anywhere, the body included) is a file the app and the validator (`not-utf8`) refuse, and an awk
# under a UTF-8 locale dies on it. post-ask.sh refuses it before it writes. has_non_utf8, utf8_note, utf8_free: has_bom, bom_note, bom_free's
# shapes. The test is Python's strict decode, the validator's own call: iconv passes a code point above U+10FFFF, Perl's utf8::decode a surrogate.
# has_non_utf8 <file>: 0 only when the file reads and does not decode.
has_non_utf8() { python3 -I -B -c 'import sys
try: data = open(sys.argv[1], "rb").read()
except OSError: sys.exit(1)
try: data.decode("utf-8")
except UnicodeDecodeError: sys.exit(0)
sys.exit(1)' "$1"; }
utf8_note() { printf '%s: %s is not valid UTF-8, which the app and the validator refuse: save it as UTF-8, then run again; nothing written\n' "$(basename "$0")" "$1" >&2; }
utf8_free() { local f; for f in "$@"; do if has_non_utf8 "$f"; then utf8_note "$f"; return 1; fi; done; }

# FM_KEY_FN: the one key rule, readers' and writers'. fm_key(line): the text before the first colon, blanks before the colon and one pair
# of quotes round it dropped, so `title : x` and `"title": x` are `title`; "" with no colon. A value is what follows the colon, so
# `key:value` reads as `key`. Accepted limit: a quoted key holding an escape (or a colon) is not decoded, so it matches no key.
# A writer that restamps `order` or `modified` splices this function alone: with FM_KEY_AWK's line rule it would rewrite a CRLF file as LF.
FM_KEY_FN='function fm_key(l,   n, k) { n = index(l, ":"); if (!n) return ""; k = substr(l, 1, n - 1); sub(/[ \t]+$/, "", k)
  if (k ~ /^"[^"]*"$/ || k ~ /^\x27[^\x27]*\x27$/) k = substr(k, 2, length(k) - 2); return k }
'
# FM_KEY_AWK: the one line and key rule of fm_value, fm_last and fm_title, spliced after BOM_AWK (read-board.sh's Python fm_value mirrors
# it): the CR before each LF is dropped, the `---` fences included (a CR elsewhere stays: the validator fails such a file), then FM_KEY_FN.
FM_KEY_AWK='{ sub(/\r$/, "") }
'"$FM_KEY_FN"

# fm_value <file> <key>: raw scalar of a top-level frontmatter key, from its first line (FM_KEY_AWK). Byte-wise (LC_ALL=C); a leading mark read through.
fm_value() {
  LC_ALL=C awk -v key="$2" "$BOM_AWK$FM_KEY_AWK"'
    NR==1 && $0=="---" { fm=1; next }
    fm && $0=="---" { exit }
    fm && fm_key($0) == key { v = substr($0, index($0, ":") + 1); sub(/^[ \t]+/, "", v); print v; exit }
  ' "$1"
}

# fm_last <file> <key>: fm_value for a key written twice: the raw scalar from the last matching line, as the app reads it ('' if none). `order`
# (arm-pass.sh; read-board.sh agrees) and `cite-as` (cite_of, next_cite) read this way; fm_title has its own awk for the last `title:`;
# every other read is fm_value, first-wins (next_order's `order`, lane lookup and next_cite's `title` included).
fm_last() {
  LC_ALL=C awk -v key="$2" "$BOM_AWK$FM_KEY_AWK"'
    NR==1 && $0=="---" { fm=1; next }
    fm && $0=="---" { exit }
    fm && fm_key($0) == key { v = substr($0, index($0, ":") + 1); sub(/^[ \t]+/, "", v) }
    END { print v }
  ' "$1"
}

# scalar_text <raw>: the text of a one-line YAML scalar, as fm_value returns it. Double-quoted: escapes decoded (YAML table: \\ \" \/ \xNN
# \uNNNN \UNNNNNNNN, a \u surrogate pair, the one-letter ones); an unknown escape or a lone surrogate stays as written. Single-quoted: '' -> '.
# Plain: a trailing ` # comment` and trailing blanks dropped; a value that is only a comment is empty. After a closing quote, the same.
# A decoded line break or tab (\r\n counts once) -> one space: a title stays one line. A quote never closed (a broken file): as written, less
# trailing blanks and one " at each end, so a listing still names the card.
# Fast path, no process: "<text with no \ or ">", or a plain value with no quote, no # and no trailing blank. Else one perl call (bytes in, UTF-8 out).
scalar_text() {
  local s="$1" in
  case "$s" in
    \"*\") in="${s:1:${#s}-2}"; case "$in" in *[\\\"]*) ;; *) printf '%s' "$in"; return 0 ;; esac ;;
    \'*) ;;
    *) case "$s" in *[\"\'#]*|*[[:space:]]) ;; *) printf '%s' "$s"; return 0 ;; esac ;;
  esac
  perl -e '
    sub u8 { my $c = chr($_[0]); utf8::encode($c); $c }
    sub cp { my $n = $_[0]; return " " if $n == 9 || $n == 10 || $n == 13 || $n == 0x85 || $n == 0x2028 || $n == 0x2029; u8($n) }
    my %one = ("0" => "\0", a => "\a", b => "\b", t => " ", "\t" => " ", n => " ", v => "\x0b", f => "\f", r => " ", e => "\e",
      " " => " ", "\"" => "\"", "/" => "/", "\\" => "\\", N => " ", _ => u8(0xA0), L => " ", P => " ");
    sub esc {
      my ($all, $hi, $lo, $x, $u, $U, $c) = @_;
      return " " if $all eq "\\r\\n";
      return u8(0x10000 + ((hex($hi) - 0xD800) << 10) + (hex($lo) - 0xDC00)) if defined $hi;
      return cp(hex $x) if defined $x;
      if (defined $u) { my $n = hex $u; return ($n >= 0xD800 && $n <= 0xDFFF) ? $all : cp($n); }
      if (defined $U) { my $n = hex $U; return ($n > 0x10FFFF || ($n >= 0xD800 && $n <= 0xDFFF)) ? $all : cp($n); }
      return exists $one{$c} ? $one{$c} : $all;
    }
    my $s = $ARGV[0]; my $tail = qr/(?:[ \t]+#.*)?[ \t\r]*\z/s;
    if ($s =~ /\A"((?:[^"\\]|\\.)*)"$tail/s) {
      ($s = $1) =~ s{(\\(?:r\\n|u([dD][89abAB][0-9a-fA-F]{2})\\u([dD][c-fC-F][0-9a-fA-F]{2})|x([0-9a-fA-F]{2})|u([0-9a-fA-F]{4})|U([0-9a-fA-F]{8})|(.)))}{esc($1, $2, $3, $4, $5, $6, $7)}gse;
    } elsif ($s =~ /\A\x27((?:[^\x27]|\x27\x27)*)\x27$tail/s) {
      ($s = $1) =~ s/\x27\x27/\x27/g;
    } elsif ($s =~ /\A["\x27]/) {
      $s =~ s/[ \t\r]+\z//; $s =~ s/\A"//; $s =~ s/"\z//;
    } else {
      $s =~ s/(?:\A|[ \t])#.*\z//s; $s =~ s/[ \t\r]+\z//;
    }
    print $s;
  ' -- "$s"
}

# lane_by_title <board> <title>: path of the lane with that title (scalar_text: its real title, whatever form it is written in).
lane_by_title() {
  local d
  for d in "$1"/*/; do
    d="${d%/}"
    [ -f "$d/index.md" ] || continue
    [ "$(fm_value "$d/index.md" kind)" = lane ] || continue
    [ "$(scalar_text "$(fm_value "$d/index.md" title)")" = "$2" ] && { printf '%s' "$d"; return 0; }
  done
  return 1
}

# WORKING_LANES: the titles of the lanes a card enters as a session starts building it, one per line (references/board-kinds.md:
# pipeline Active, also a datapoint board's optional task lane; plan Working, claim-ticket.sh's). Exact title, as lane_by_title. Nothing
# else is one: work in another agent lane (Shaping, Mockups, Drafting) is not started by a move. The note in work/scripts/move-card.sh,
# the missing-lease finding in work/scripts/lint-leases.sh and watch/scripts/arm-pass.sh, and work/scripts/start-card.sh read it.
WORKING_LANES=$'Active\nWorking'
# is_working_lane <title>: 0 when the title is one of WORKING_LANES
is_working_lane() { case $'\n'"$WORKING_LANES"$'\n' in *$'\n'"$1"$'\n'*) [ -n "$1" ] ;; *) return 1 ;; esac; }
# working_lane <board>: path of the board's working lane, the first of WORKING_LANES it has; exit 1 when none
working_lane() { local t; while IFS= read -r t; do lane_by_title "$1" "$t" && return 0; done <<<"$WORKING_LANES"; return 1; }
# START_ERE, SHAPE_ERE: a START record (work/references/writing.md § START) is a comment whose first non-blank body line matches START_ERE,
# and a shaping start one whose first line, lowercased, also matches SHAPE_ERE (a handoff, not a builder). Extended regexes for bash =~ and awk.
START_ERE='^(\*\*)?START'
SHAPE_ERE='^(\*\*)?start( \(shaping\)|:[[:blank:]]*shaping)'

# next_order <lane>: bottom of the lane (max order + 1024, or 1024 when empty).
next_order() {
  local f o max=""
  for f in "$1"/*/index.md; do
    [ -f "$f" ] || continue
    o=$(fm_value "$f" order)
    case "$o" in ''|*[!0-9.-]*) continue ;; esac
    if [ -z "$max" ] || awk -v a="$o" -v b="$max" 'BEGIN{exit !(a>b)}'; then max="$o"; fi
  done
  if [ -z "$max" ]; then echo 1024; else awk -v m="$max" 'BEGIN{print m+1024}'; fi
}

# owner_handle <board>: from the guide's "human answers to `@handle`" line; empty + exit 1 if none.
owner_handle() {
  local h=""
  local f; for f in "$1/CLAUDE.md" "$1/AGENTS.md"; do   # the app writes both, byte-identical
    [ -r "$f" ] || continue
    h=$(grep -o 'human answers to `@[^`]*`' "$f" | head -1 | sed 's/.*`@\([^`]*\)`/\1/'); [ -n "$h" ] && break
  done
  printf '%s' "$h"; [ -n "$h" ]
}

# guide_version <board>: N from the `lanework-agent-guide vN` stamp on line 1 of the board's CLAUDE.md; empty + exit 1 if none.
guide_version() {
  local v=""
  local f; for f in "$1/CLAUDE.md" "$1/AGENTS.md"; do   # the app writes both, byte-identical
    [ -r "$f" ] || continue
    v=$(head -1 "$f" 2>/dev/null | grep -o -E 'lanework-agent-guide v[0-9]+' | grep -o -E '[0-9]+$' || true); [ -n "$v" ] && break
  done
  printf '%s' "$v"; [ -n "$v" ]
}

# guide_absent <board>: true when neither guide file (CLAUDE.md, AGENTS.md) exists, a dangling link counting as one that exists.
guide_absent() { local f; for f in "$1/CLAUDE.md" "$1/AGENTS.md"; do [ ! -e "$f" ] && [ ! -L "$f" ] || return 1; done; }

# GUIDE_FLOOR: the oldest guide line the scripts work (the first with the `ask` key). The one place the number lives.
GUIDE_FLOOR=130
# guide_floor <board>: 0 when guide_version is GUIDE_FLOOR or more. Else one line on stderr (the guide's number, `missing`, or no readable
# number; the way up: the current app installs the guide, then the heal skill, then migrate) and 1. Every board script calls it right after
# its not-a-board check, exiting with that check's code; heal, migrate, merge and the founding scripts never do.
guide_floor() {
  local v w; v=$(guide_version "$1" || true); case "$v" in *[!0-9]*) v="" ;; esac   # a line stamped twice has no one number
  if [ -n "$v" ] && [ "$v" -ge "$GUIDE_FLOOR" ]; then return 0; fi
  if [ -n "$v" ]; then w="guide line is $v"; elif guide_absent "$1"; then w="guide is missing"; else w="guide has no readable version number"; fi
  printf '%s: %s: the board'"'"'s %s, below %s: open it once in the current Lanework app, then run the heal skill, then migrate, to bring it up; nothing written\n' \
    "$(basename "$0")" "$1" "$w" "$GUIDE_FLOOR" >&2
  return 1
}

# relation_file <card dir> <rel> <to> <at> <by>: the one relation writer. Writes <card dir>/relations/<uuid>/index.md in the guide's shape (schema,
# kind, a one-line created, rel, to; no body) and prints the uuid. <by> = by_of's mapping, <to> written as given (the full link).
relation_file() {
  local id; id=$(uuid); mkdir -p "$1/relations/$id"
  printf -- '---\nschema: 1\nkind: relation\ncreated: {at: %s, by: %s}\nrel: %s\nto: %s\n---\n' "$4" "$5" "$2" "$3" > "$1/relations/$id/index.md"
  printf '%s\n' "$id"
}

# relation_canon <rel>: a rel as the app compares it: lower case, each `_` or space a `-` (`Depends_On`, `depends on` -> depends-on).
relation_canon() { printf '%s' "$1" | tr 'A-Z_ ' 'a-z--'; }

# relation_targets <card dir> <rel>: the `to` of each live relation on the card whose rel matches (relation_canon both sides), one per line, quotes
# and surrounding blanks stripped. relations/.trash and every dot folder are skipped; a relation with no `to` prints nothing.
relation_targets() {
  local f r to want; want=$(relation_canon "$2")
  for f in "$1"/relations/*/index.md; do
    [ -f "$f" ] || continue
    r=$(fm_value "$f" rel | sed -E "s/[[:space:]]+\$//; s/^[\"']//; s/[\"']\$//")
    [ "$(relation_canon "$r")" = "$want" ] || continue
    to=$(fm_value "$f" to | sed -E "s/[[:space:]]+\$//; s/^[\"']//; s/[\"']\$//")
    [ -z "$to" ] || printf '%s\n' "$to"
  done
}

# fm_title <file>: a title as one line, for a listing or link text. The last `title:` (the app's reading; fm_last) value plus every following line that starts with a space or
# tab (a folded continuation), up to the next key or the closing ---, joined by one space; scalar_text decodes it; every whitespace run is one
# space, ends trimmed. Whitespace = Python's str.split set, as read-board.sh reads it, literal or decoded: tab, LF, VT, FF, CR, U+001C..U+001F,
# space, U+0085, U+00A0, U+1680, U+2000..U+200A, U+2028, U+2029, U+202F, U+205F, U+3000. Matched as bytes, so every locale reads the same.
# Linear in the title: awk (LC_ALL=C) folds space and tab runs (YAML blanks, so a ` #` comment still reads as one) and flags a title holding a
# backslash or another whitespace byte; only a flagged title takes one perl pass after scalar_text. The line and key rule is FM_KEY_AWK's, a
# leading mark read through. fm_value stays the one-line reader for lane lookup and the citation-prefix scans.
fm_title() {
  local t
  t=$(LC_ALL=C awk "$BOM_AWK$FM_KEY_AWK"'
    NR==1 && $0=="---" { fm=1; next }
    fm && $0=="---" { exit }
    got { if ($0 ~ /^[ \t]/) { sub(/^[ \t]+/, ""); v = v " " $0; next } got = 0 }
    fm && fm_key($0) == "title" { v = substr($0, index($0, ":") + 1); sub(/^[ \t]+/, "", v); got = 1; seen = 1 }
    END { if (!seen) exit
      f = match(v, /[\\\013\014\015\034-\037]|\302[\205\240]|\341\232\200|\342\200[\200-\212\250\251\257]|\342\201\237|\343\200\200/) ? 1 : 0
      gsub(/[ \t]+/, " ", v); print f v }
  ' "$1")
  case "$t" in
    1*) scalar_text "${t#1}" | perl -0777 -ne 's/(?:[\t\n\x0b\f\r\x1c-\x1f ]|\xc2[\x85\xa0]|\xe1\x9a\x80|\xe2\x80[\x80-\x8a\xa8\xa9\xaf]|\xe2\x81\x9f|\xe3\x80\x80)+/ /g; s/\A //; s/ \z//; print' ;;
    *) t=$(scalar_text "${t#0}"); t=${t# }; printf '%s' "${t% }" ;;
  esac
}

# cite_of <index.md>: the card's `cite-as`, from its last line (the app's reading), quotes stripped; empty when it has none.
cite_of() { fm_last "$1" cite-as | sed -E "s/[[:space:]]+\$//; s/^[\"']//; s/[\"']\$//"; }

# card_ref <index.md>: what to write between the brackets of a link to the card: its citation, else its title (fm_title), escaped as link text.
card_ref() {
  local c; c=$(cite_of "$1"); [ -n "$c" ] || c=$(fm_title "$1")
  printf '%s' "$c" | perl -pe 's/([\\\[\]])/\\$1/g'
}

# next_cite <board> <prefix>: the next citation for a prefix (`Q`, `T`, `ADR`, `PDR`): the highest trailing number over every card, `.trash/`
# flat and in trashed lanes included, plus one. Counts a card's last `cite-as: <prefix><n>` (any case, a trailing `# comment` ignored) and a legacy `<prefix><n>: ` title prefix. Call it as late as possible.
next_cite() {
  local f c t max=0 re_c="^$(printf '%s' "$2" | tr a-z A-Z)([0-9]+)\$" re_t="^$2([0-9]+): "
  for f in "$1"/*/*/index.md "$1"/.trash/*/index.md "$1"/.trash/*/*/index.md; do
    [ -f "$f" ] || continue
    c=$(fm_last "$f" cite-as | sed -E "s/[[:space:]]+#.*\$//; s/[[:space:]]+\$//; s/^[\"']//; s/[\"']\$//" | tr a-z A-Z); t=$(scalar_text "$(fm_value "$f" title)")
    if [[ "$c" =~ $re_c ]] && [ "$((10#${BASH_REMATCH[1]}))" -gt "$max" ]; then max=$((10#${BASH_REMATCH[1]})); fi   # 10#: a zero-padded number is decimal
    if [[ "$t" =~ $re_t ]] && [ "$((10#${BASH_REMATCH[1]}))" -gt "$max" ]; then max=$((10#${BASH_REMATCH[1]})); fi
  done
  printf '%s%s' "$2" $((max + 1))
}

# stamp_cite <staged frontmatter> <board> <prefix>: a gated filing script renders `cite-as: CITEPENDING`; this scans (next_cite) and fills it in,
# so the scan runs after everything slow and just before the card is written. Prints the citation.
stamp_cite() {   # dies if the prefix gave no citation or the placeholder survived (no `cite-as: CITEPENDING` line to fill)
  local c; [ -n "$3" ] && c=$(next_cite "$2" "$3") || { echo "stamp_cite: no citation for prefix '$3'" >&2; return 1; }
  perl -pi -e "s/^cite-as: CITEPENDING\$/cite-as: $c/" "$1"
  if grep -qx 'cite-as: CITEPENDING' "$1" || ! grep -qxF "cite-as: $c" "$1"; then echo "stamp_cite: $c not stamped into $1" >&2; return 1; fi
  printf '%s' "$c"
}

# yaml_scalar <v>: the one quoting rule for a stamp value; yaml_quote <v>: always double-quoted, \ and " escaped.
# merge/scripts/lanework-merge.py signer() and heal/scripts/heal-descriptors.py scalar() apply the same rule.
yaml_quote() {
  local v=$1 bs='\' dq='"'
  v=${v//"$bs"/"$bs$bs"}; v=${v//"$dq"/"$bs$dq"}; printf '"%s"' "$v"
}
# Bare only when the value reads back as the same string: [A-Za-z0-9._-]+ with at least one letter, not null/true/false/yes/no/on/off (any case)
# and not number-shaped (sign, digits, `1e3`, `0x1F`, `0o17`, `.inf`, `.nan`). Anything else is quoted. Plain ids (`claude`, `claude-fable-5-2`) stay bare.
YAML_NUM='^[-+]?(0[xob][0-9a-f_]+|[0-9._]+(e[-+]?[0-9]+)?|\.?(inf|nan))$'
yaml_scalar() {
  local v=$1 l
  if [[ $v =~ ^[A-Za-z0-9._-]+$ ]] && [[ $v =~ [A-Za-z] ]]; then
    l=$(printf '%s' "$v" | tr 'A-Z' 'a-z')
    case $l in null|true|false|yes|no|on|off) yaml_quote "$v"; return ;; esac
    if [[ $l =~ $YAML_NUM ]]; then yaml_quote "$v"; else printf '%s' "$v"; fi
  else yaml_quote "$v"; fi
}

# by_of <name> <model> [session]: the stamp's `by` mapping. The one writer: name and model through yaml_scalar, session always yaml_quote'd.
by_of() {
  local n m; n=$(yaml_scalar "$1"); m=$(yaml_scalar "$2")
  if [ -n "${3:-}" ]; then printf '{name: %s, kind: agent, model: %s, session: %s}' "$n" "$m" "$(yaml_quote "$3")"
  else printf '{name: %s, kind: agent, model: %s}' "$n" "$m"; fi
}

# deprecated_new <before> <after>: the DEPRECATED lines of the validator output <after> that <before> lacks, whole, one per line (empty when
# none). A line is compared from its "deprecated at" on (its path, a lane move, is left out) with the numbers in its pointers read as N, and as
# a multiset: a retired key the card already carried, or an entry that shifted position, is not new. A write script fails only on these.
deprecated_new() {
  LW_B="$1" LW_A="$2" awk '
    function key(l,   i) { i = index(l, ": deprecated at "); l = substr(l, i + 2); gsub(/\/[0-9]+/, "/N", l); return l }
    BEGIN {
      n = split(ENVIRON["LW_B"], b, "\n"); for (i = 1; i <= n; i++) if (b[i] ~ /^DEPRECATED /) have[key(b[i])]++
      n = split(ENVIRON["LW_A"], a, "\n")
      for (i = 1; i <= n; i++) if (a[i] ~ /^DEPRECATED /) { k = key(a[i]); if (have[k] > 0) have[k]--; else print a[i] }
    }' </dev/null
}

# stamp_args_ok <name> <model> [session]: call right after require_model. The exit-2 causes every stamping script shares, listed here only,
# each "nothing written": an empty --name or --model; a control character (newline, tab, a C1 control) in any value, which no quoting carries;
# a name with leading or trailing whitespace (refused, never trimmed: a stamp is written as given); a name the guide reserves
# (RESERVED_NAMES, any case; heal-board.py and heal/scripts/heal-descriptors.py hold the same set).
RESERVED_NAMES='anyone board healer shortcuts tracker'
stamp_args_ok() {
  local w v i=0 LC_ALL=C   # bytes: a C1 control (U+0080-U+009F, UTF-8 C2 80-9F) is caught like the ASCII ones
  for w in name model session; do
    i=$((i + 1)); [ $i -le $# ] || break; v=${!i}
    if [ -z "$v" ] && [ "$w" != session ]; then printf '%s: empty --%s; nothing written\n' "$(basename "$0")" "$w" >&2; exit 2; fi
    if [ "$i" = 3 ] && [ -z "$v" ]; then continue; fi
    case "$v" in *[[:cntrl:]]*|*$'\xc2'[$'\x80'-$'\x9f']*) printf '%s: control character in the stamp %s; nothing written\n' "$(basename "$0")" "$w" >&2; exit 2 ;; esac
  done
  # padded: ASCII space, or a Unicode space Python's str.strip() removes (heal-board.py canon()) that the control check misses, as UTF-8:
  # U+00A0 C2 A0, U+1680 E1 9A 80, U+2000-200A E2 80 80-8A, U+2028/2029/202F E2 80 A8/A9/AF, U+205F E2 81 9F, U+3000 E3 80 80
  local u2=$'\xc2\xa0' u3=$'\xe1\x9a\x80' u4=$'\xe2\x81\x9f' u5=$'\xe3\x80\x80' e=$'\xe2\x80'
  case "$1" in [[:space:]]*|*[[:space:]]|"$u2"*|*"$u2"|"$u3"*|*"$u3"|"$u4"*|*"$u4"|"$u5"*|*"$u5"|"$e"[$'\x80'-$'\x8a'$'\xa8'$'\xa9'$'\xaf']*|*"$e"[$'\x80'-$'\x8a'$'\xa8'$'\xa9'$'\xaf']) printf "%s: '%s' has leading or trailing whitespace; sign as yourself; nothing written\n" "$(basename "$0")" "$1" >&2; exit 2 ;; esac
  local r l; l=$(printf '%s' "$1" | tr 'A-Z' 'a-z')
  for r in $RESERVED_NAMES; do
    [ "$l" != "$r" ] || { printf '%s: %s is a reserved name; sign as yourself; nothing written\n' "$(basename "$0")" "$1" >&2; exit 2; }
  done
}

# LEASE_LOST_PREFIX: the fixed opening of the "Lease lost" record. lease.sh writes it; a lint that counts losses greps for it.
LEASE_LOST_PREFIX='**Lease lost**:'

# sign_board <board>: the plugin's signature in the board (sign-board.py, references/writes.md § Signature). Call once, after the
# landing write, on the success path only. Never fails its caller, prints nothing (LANEWORK_SIGNATURE_DEBUG=1: the writer's reason
# on stderr). No .gitignore on the board: returned before Python starts, as the writer would write nothing there.
sign_board() {
  [ -f "$1/.gitignore" ] || return 0
  if [ "${LANEWORK_SIGNATURE_DEBUG:-}" = 1 ]; then python3 -I "$LIB_DIR/sign-board.py" "$1" >/dev/null || true
  else python3 -I "$LIB_DIR/sign-board.py" "$1" >/dev/null 2>&1 || true; fi
}

# side_note <text>: a stderr write the script carries on from; never changes the exit or stdout, in the main body or an EXIT trap.
# exec 1>&2 || exit 0 keeps the text off stdout (stderr closed: nothing written; a broken pipe: bash 3.2 keeps a failed write buffered
# and flushes it to the subshell's stdout, here that same pipe); || true keeps the exit; trap '' PIPE only makes both SIGPIPE settings
# take one path. A `{ ...; } 2>/dev/null` around it would send the note to /dev/null.
side_note() { ( trap '' PIPE; exec 1>&2 || exit 0; echo "$1" ) || true; }

uuid() { uuidgen | tr 'A-Z' 'a-z'; }
now_utc() { date -u ${1:+-v+${1}S} +%FT%TZ; }   # now_utc [seconds-ahead]

# render <template> key value ...: print the template with every {{key}} filled.
# Dies on a {{key}} left unfilled.
render() {
  perl -e '
    my $f = shift; my %v; while (@ARGV) { my $k = shift; $v{$k} = shift; }
    open my $fh, "<", $f or die "render: $f: $!\n"; local $/; my $t = <$fh>;
    $t =~ s/\{\{(\w+)\}\}/exists $v{$1} ? $v{$1} : die "render: {{$1}} unfilled in $f\n"/ge;
    print $t;
  ' "$@"
}

# frontmatter_of <file>: the frontmatter block, both --- lines included.
frontmatter_of() { LC_ALL=C awk "$BOM_AWK"'NR==1 && $0=="---" {print; fm=1; next} fm {print} fm && $0=="---" {exit}' "$1"; }

# COMMENT_RULE_PY: the one comment rule, as Python source. compact_fm, union_labels and union_lane_defaults load heal-board.py as `hb`, then exec it
# (LW_COMMENT_RULE) beside it; nothing else defines `uncomment`. heal-board.py joins a value's lines before it parses them and its flow parser has
# no comments, so a comment left inside a value became a key or a label (`{glyph: star, # why` then `tint: x}` a key `# why tint`). Where a comment opens
# (what the app reads): at the line start, after a blank or tab, straight after `{`, `[` or `,` inside a flow value, and straight after a closing quote,
# a counted `]` or `}`, or the `:` of a quoted key. `a#c` in a plain value and `key:#c` are no comment, nor is anything inside quotes or under a `|` or `>`
# (those lines are text). uncomment(lines) -> (code, notes, cut, open_quote): the lines with their comments out; each comment as (line number, blanks
# before it, text); cut = a comment falls inside a value and the next content follows with no separator (the app refuses it): in a flow value the text
# before the comment does not end in `{ [ , :` and the next content does not start with `, ] }`; in a block value an unquoted scalar whose next content
# line is indented deeper than the key or dash holding it; open_quote = a quote still open at the end. read_value(path, key) -> the first `key` read with
# its comments out, as Doc.get reads it, hb.ParseError when a comment cuts it short. hide_commented(doc): the compaction guard.
IFS= read -r -d '' COMMENT_RULE_PY <<'COMMENT_RULE_EOF' || true
import re
def uncomment(lines):
    """-> (code, notes, cut, open_quote). code: the lines with their comments out. notes: each comment as (line number, blanks before it, text).
    cut: a comment falls inside a value and the next content follows with no separator. open_quote: a quote still open at the end."""
    code, notes, marks, text, fresh = [], [], [], [], []
    q, depth, start, hashok, qc, last, bs, cont = None, 0, True, False, False, "", None, None
    def holder(k):   # the column of the key or dash that holds line k's value, and whether that value is a plain scalar
        ln = code[k]; col = len(ln) - len(ln.lstrip(" ")); body = ln.strip(); dash = None
        while body[:1] == "-" and body[1:2] in ("", " "):
            rest = body[1:]; dash, col = col, col + 1 + len(rest) - len(rest.lstrip(" ")); body = rest.strip()
        try:
            kv = hb.split_key(body) if body else None
        except hb.ParseError:
            return None, False
        if kv:
            v = kv[1].strip(); return col, bool(v) and v[0] not in "\"'[{|>"
        if dash is None:   # a bare scalar: the lines at its own indent and deeper go on with it
            return (col - 1, bool(body) and body[0] not in "\"'[{|>") if col else (None, False)
        return dash, bool(body) and body[0] not in "\"'[{|>"
    for n, line in enumerate(lines):
        if bs is not None:
            if not line.strip() or len(line) - len(line.lstrip(" ")) > bs:   # the lines under a | or > are text
                code.append(line); text.append(True); fresh.append(False); continue
            bs = None
        text.append(False); fresh.append(not q and not depth)
        again = False   # a line under a plain scalar, deeper than its key or dash, goes on with that scalar: nothing opens in it
        if not q and not depth:
            start = True   # a quote opens only where a scalar starts
            again = cont is not None and bool(line.strip()) and line.lstrip()[:1] != "#" and len(line) - len(line.lstrip(" ")) > cont
            if again:
                start = False
        hashok, qc, i, cut, nbs = False, False, 0, None, None
        while i < len(line):
            c, after = line[i], line[i + 1:i + 2]
            nh, nq = False, False
            if q:
                if q == '"' and c == "\\":
                    i += 1
                elif c == q and q == "'" and after == "'":
                    i += 1
                elif c == q:
                    q, nh, nq = None, True, True   # a comment may follow the closing quote at once
            elif c == "#" and (i == 0 or line[i - 1] in " \t" or hashok):
                cut = i; break
            elif c in "\"'" and start:
                q, start = c, False
            elif c in "[{" and (start or depth):
                depth, start, nh = depth + 1, True, True
            elif c in "]}" and depth:
                depth, start, nh = depth - 1, False, True
            elif c == "," and depth:
                start, nh = True, True
            elif c == ":" and (depth or after in ("", " ", "\t", "\r")):
                start, nh = True, bool(depth and qc)   # in a flow, the colon of a quoted key takes a comment at once
            elif c in "|>" and start and not depth and re.match(r"[|>][-+0-9]*(?:[ \t]*#.*|[ \t]*)\r?$", line[i:]):
                nbs, start = parent_col(line, i), False
            elif c not in " \t\r" and not (c == "-" and start and after in ("", " ")):
                start = False
            if c not in " \t\r":
                last = c
            hashok, qc = nh, nq
            i += 1
        if cut is not None:
            before = line[:cut].rstrip(" \t")
            notes.append((n, line[len(before):cut], line[cut:].rstrip()))
            marks.append((n, depth > 0, last))
            line = before
        code.append(line)
        bs = nbs
        if line.strip() and not q and not depth and not again and fresh[-1]:
            col, plain = holder(n)
            cont = col if plain else None
        elif q or depth:
            cont = None
    def content(m):
        return next((k for k in range(m, len(code)) if not text[k] and code[k].strip()), None)
    cut_short = False
    for n, in_flow, prev in marks:
        m = content(n + 1)
        if m is None:
            continue
        nxt = code[m].lstrip()[0]
        if in_flow:
            cut_short = cut_short or (prev not in "{[,:" and nxt not in ",]}")
        else:
            k = n if code[n].strip() else max((j for j in range(n) if not text[j] and code[j].strip()), default=None)
            if k is not None and fresh[k]:
                col, plain = holder(k)
                cut_short = cut_short or (plain and len(code[m]) - len(code[m].lstrip(" ")) > col)
    return code, notes, cut_short, q is not None
def parent_col(line, i):   # the column of the key, or of the last dash, that holds a block scalar opening at line[i]
    m = re.match(r"( *)((?:- +)*)(.*)", line[:i])
    ind, dashes, rest = len(m.group(1)), m.group(2), m.group(3)
    if rest.strip():
        return ind + len(dashes)
    return ind + len(dashes) - len(re.findall(r"- +", dashes)[-1]) if dashes else ind


def read_value(path, key):
    ls = hb.Doc(path).raw_lines(key)
    if ls is None:
        return None
    code, _, cut, _ = uncomment(ls)
    if cut:
        raise hb.ParseError("%s: a comment cuts a value short" % key)
    return hb.block([l for l in code if l.strip()], 0, 0)[0][key]


def hide_commented(doc):   # a key with a comment inside its value is left as written, every span of a key written twice: its name is set aside
    hidden = set()
    for key, ls in doc.spans:
        if key is None:
            continue
        try:
            _, notes, _, open_quote = uncomment(ls)
        except hb.ParseError:
            hidden.add(key); continue   # any doubt leaves the key
        carried = bool(notes) and all(n == 0 for n, _, _ in notes) and bool(hb.key_comment(ls))   # the key line's own comment: Doc.set carries it
        if open_quote or (notes and not carried):
            hidden.add(key)
    for span in doc.spans:
        if span[0] in hidden:
            span[0] = None
COMMENT_RULE_EOF

# HIDDEN_KEYS_PY: the compaction guard for a key the reader did not read in full. compact_fm execs it beside COMMENT_RULE_PY; `hb` is heal-board.py's
# copy. heal_layout rewrites a collection from what the reader got out of it, so a key the reader took short or took wrongly lost text and the write
# still landed. Five tests over the key's own lines (blank and comment lines out, as heal_layout reads them), run on the functions of that copy
# (block, scalar, Flow.mapping, Flow.value, Flow.sequence), patched for the one read and restored before heal_layout reads anything:
#   1 a read stops before its last line (the key's own, or a `- ` entry's: a call that starts at line 0 of its lines)
#   2 the lines yield a second key (a tab-indented line, a `- ` line at column 0 holding a `: `)
#   3 one mapping holds a key twice, block or flow
#   4 an unquoted value inside the collection holds `:` before a blank or ends in `:`, or starts with `%`, `@` or a backtick
#   5 a flow list holds an item written `a: b` (the one shape 4 leaves to this test)
# A key is judged only where heal_layout would rewrite it: a non-empty list or mapping, no comment line inside it (hide_commented has those), no block
# scalar, anchor, alias or tag (heal_layout leaves those). A top-level one-line value is never tested. A read that raises hb.ParseError is left to heal_layout, which skips
# it; any other error hides the key, as 0. hide_unread(doc) -> {key: [tests]}: the guard's answer for a caller that wants it, no output of its own.
# Every span of a hidden key is set aside: its name is blanked, as hide_commented does.
IFS= read -r -d '' HIDDEN_KEYS_PY <<'HIDDEN_KEYS_EOF' || true
import re
PAIR_MARK = re.compile(r":(?:\s|$)")
def judge_key(key, content):
    """-> the tests (1 to 5) the read of this key fails, sorted, or None when the read raises hb.ParseError."""
    fired, plains, pairs, flow_keys = set(), [], set(), []
    o_block, o_scalar, o_mapping, o_value, o_sequence = hb.block, hb.scalar, hb.Flow.mapping, hb.Flow.value, hb.Flow.sequence
    def w_scalar(t):
        v = o_scalar(t)
        if isinstance(v, hb.Plain):
            plains.append(v)
        return v
    def w_block(ls, i, ind):
        v, j = o_block(ls, i, ind)
        if i == 0 and j < len(ls):   # the top call, or a `- ` entry's mapping (whose end the reader drops)
            fired.add(1)
        if isinstance(v, dict):
            ks = [kv[0] for kv in (hb.split_key(l[ind:]) for l in ls[i:j] if hb.indent(l) == ind and not (l[ind:].startswith("- ") or l[ind:] == "-")) if kv]
            if len(ks) != len(set(ks)):
                fired.add(3)
        return v, j
    def w_mapping(self):
        flow_keys.append([])
        try:
            return o_mapping(self)
        finally:
            ks = flow_keys.pop()
            if len(ks) != len(set(ks)):
                fired.add(3)
    def w_value(self, in_map_key=False):
        v = o_value(self, in_map_key)
        if in_map_key and flow_keys:
            flow_keys[-1].append(str(v))
        return v
    def w_sequence(self):
        out = o_sequence(self)
        for x in out:
            if isinstance(x, hb.Plain) and PAIR_MARK.search(x):
                fired.add(5); pairs.add(id(x))
        return out
    hb.block, hb.scalar, hb.Flow.mapping, hb.Flow.value, hb.Flow.sequence = w_block, w_scalar, w_mapping, w_value, w_sequence
    try:
        try:
            got, _ = hb.block(content, 0, 0)
        except hb.ParseError:
            return None
    finally:
        hb.block, hb.scalar, hb.Flow.mapping, hb.Flow.value, hb.Flow.sequence = o_block, o_scalar, o_mapping, o_value, o_sequence
    val = got.get(key) if isinstance(got, dict) else None
    if not isinstance(val, (dict, list)) or not val:
        return []   # heal_layout rewrites a non-empty collection only
    if len(got) > 1:
        fired.add(2)
    if any(id(p) not in pairs and (PAIR_MARK.search(p) or p[:1] in ("%", "@", "`")) for p in plains):
        fired.add(4)
    return sorted(fired)

def hide_unread(doc):
    hidden = {}
    for key, ls in doc.spans:
        if key is None:
            continue
        try:
            content = [l for l in ls if l.strip() and not l.lstrip().startswith("#")]
            if any(l.lstrip().startswith("#") for l in ls[1:]) or any(hb.UNREAD.search(hb.QUOTED.sub("", l)) for l in content):
                continue   # a comment inside it, a block scalar, an anchor, an alias or a tag: left already
            tests = judge_key(key, content)
        except Exception:
            tests = [0]   # any doubt leaves the key
        if tests:
            hidden[key] = sorted(set(hidden.get(key, [])) | set(tests))
    for span in doc.spans:
        if span[0] in hidden:
            span[0] = None
    return hidden
HIDDEN_KEYS_EOF

# compact_fm <file>: rewrite a staged file's frontmatter collections in the writer's compact form (guide § Frontmatter):
# one flow line while it fits 120 characters, else a block whose entries stay on one line where theirs fit.
# heal-board.py's compact-collection pass, so a script's write is never a heal's next repair. Lines already compact stay.
# A key with a comment inside its value (COMMENT_RULE_PY) is left as written, whatever its layout; the one exception is a comment on the key's own
# line that Doc.set carries. A quote left open counts as a comment: any doubt leaves the key.
# A key the reader did not read in full (HIDDEN_KEYS_PY: a line it dropped, a second key, a key twice in one mapping, a value it took for text)
# is left as written too, its lines byte for byte: no refusal, no message, the file still fails the board validator, which is the signal.
compact_fm() {
  LW_COMMENT_RULE="$COMMENT_RULE_PY" LW_HIDDEN_KEYS="$HIDDEN_KEYS_PY" python3 -B - "$LIB_DIR/heal-board.py" "$1" <<'EOF'   # -B: no __pycache__ in the skill tree
import importlib.util, os, sys
spec = importlib.util.spec_from_file_location("heal_board", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
exec(os.environ["LW_COMMENT_RULE"])
exec(os.environ["LW_HIDDEN_KEYS"])
path = sys.argv[2]; doc = hb.Doc(path)
hide_commented(doc)
hide_unread(doc)
if hb.Heal(".", {}).heal_layout(doc):
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(doc.text())
EOF
}

# union_labels [--strict] [--json] [--card <path>] <staged-fm> <board> <entry>...: the one label model. Rewrites the staged file's `labels` as the app's setLabelEntries
# does: each readable entry of the card re-stamped from the board's current config.labels (heal-board.py flattened), then each <entry> it lacks, stamped
# the same way, entries of one kind and text (case-insensitive) folded to the first; an entry the reader cannot read (no `kind`, a bare string) keeps its
# value and its place among such entries, at the tail (guide § Frontmatter, labels: re-stamp the whole list on a labels write). Not byte for byte: keys in
# order, a block entry folded to one line, strings quoted, a number in its plain form (007 -> 7). Comments are kept: the `labels:` line's stays there;
# every other one of the list (a comment line, one trailing a line) goes directly under `labels:` in file order, and the list is then a block whatever
# its length. An extra value of a `single` kind already on the card
# stays (trimming it is the heal's H14). An entry is `Text` (a free label) or
# `Text:kind` (the part after the last colon names the kind; `Text:text` for a free label whose text holds a colon); with --json each is one JSON value:
# a string (a free label as is) or a label map. An entry is dropped when the card has the same text and kind (case-insensitive), or its own value of a
# `single` kind; several of one `single` kind keep one (lowest rank, a ranked entry before an unranked, else the first). An undefined kind stays as
# written, in a map. Nothing to add: the file is left untouched, nothing re-stamped (never on a read). --strict (a caller's own labels, not a lane's defaults): an undefined kind, a value a
# closed kind does not list, a different value of a `single` kind the card holds (or another entry names), or an <entry> the card holds only in a spelling
# that reads after normalizing (the app draws none: the line names it and heal-board.py; a readable entry of that text and kind beside it: a no-op) is
# stderr and exit 1, nothing written, the owner's value never overwritten. Without --strict that match is a silent skip. The heal's label model, loaded
# by path. The filing scripts run compact_fm after it (run it first); label-card.sh runs no compact_fm: it relays out no other key.
# --card <path> (label-card.sh): the name the messages give the card, in place of the staged file. With it, a card that cannot be read (the
# document, or its `labels`) or the staged file that cannot be written is one stderr line, `<path>: unreadable card: <reason>` or
# `<path>: cannot write the card: <reason>`, and exit 1. Without it those failures are Python's traceback (the filing scripts).
union_labels() {
  local flags="" card=""
  while [ $# -gt 0 ]; do case "$1" in --strict) flags="${flags}s"; shift ;; --json) flags="${flags}j"; shift ;; --card) card="$2"; shift 2 ;; *) break ;; esac; done
  LW_COMMENT_RULE="$COMMENT_RULE_PY" python3 -B - "$LIB_DIR/heal-board.py" "$flags" "$card" "$@" <<'EOF'   # -B: no __pycache__ in the skill tree
import importlib.util, json, os, sys
spec = importlib.util.spec_from_file_location("heal_board", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
exec(os.environ["LW_COMMENT_RULE"])
flags, card, staged, board, args = sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6:]
strict, asjson = "s" in flags, "j" in flags
def die(msg):
    print("union_labels: " + msg, file=sys.stderr); sys.exit(1)
card_errors = (OSError, hb.ParseError, ValueError) if card else ()   # ValueError: bad UTF-8, a short \u escape, a lone surrogate
def card_die(what, e):   # an OSError's own text names the staged copy: its reason alone
    die("%s: %s: %s" % (card, what, getattr(e, "strerror", None) or e))
try:
    cfg = read_value(os.path.join(board, "index.md"), "config")
except (OSError, hb.ParseError, UnicodeDecodeError) as e:
    die("%s: unreadable board: %s" % (board, e))
if isinstance(cfg, dict) and cfg.get("labels") is not None and not isinstance(cfg["labels"], list):
    die("%s: config.labels is not a list" % board)
defs = hb.definitions_of([hb.normalize_definition(e)[0] for e in cfg["labels"]] if isinstance(cfg, dict) and isinstance(cfg.get("labels"), list) else [])   # the same read, comments out
raw = []
for a in args:
    if asjson:
        raw.append(json.loads(a)); continue
    text, kind = a, "text"
    if ":" in a:
        text, kind = a.rsplit(":", 1)
    if not text.strip() or not kind.strip():
        die("not a label: %r (Text or Text:kind)" % a)
    t = hb.canon(kind)
    if t != "text" and t not in defs:
        die("%s: undefined kind %r on this board" % (a, kind.strip()))
    raw.append({"text": text.strip(), "kind": {"type": defs[t]["type"] if t in defs else "text"}})
try:
    doc = hb.Doc(staged)
except card_errors as e:
    card_die("unreadable card", e)
span = doc.raw_lines("labels") or []
try:
    code, notes, cut, _ = uncomment(span)
    if cut:
        raise hb.ParseError("a comment cuts a value short in labels")
    own = hb.block([l for l in code if l.strip()], 0, 0)[0]["labels"] if span else []
except card_errors as e:
    card_die("unreadable card", e)
if own is None:
    own = []
if not isinstance(own, list):
    die("%s: labels is not a list" % (card or staged))
def key(e):
    return (hb.canon(e["text"]), hb.canon(e["kind"]["type"]))
have, single_have, readable, hidden = set(), {}, set(), {}   # hidden: reads only after normalizing, so the app draws none
for item in own:
    n = hb.normalize_entry(item)[0]
    if hb.entry_of(n):
        have.add(key(n))
        if hb.entry_of(item):
            readable.add(key(item))
        else:
            hidden.setdefault(key(n), n["text"])
        d = defs.get(hb.canon(n["kind"]["type"]))
        if d and d["single"]:
            single_have[hb.canon(n["kind"]["type"])] = n["text"]
cands, seen, best, named = [], set(), {}, {}
for item in raw:
    n = hb.normalize_entry(item)[0]
    if not hb.entry_of(n):   # only a lane's --json item can be unreadable: a spec always builds text and kind
        continue
    k, t = key(n), hb.canon(n["kind"]["type"])
    d = defs.get(t)
    if strict and d and d["closed"] and hb.matched(n, d) is None:
        die("%s is not a value of the closed kind %s" % (n["text"], d["type"]))
    if strict and k in hidden and k not in readable:
        die("the card holds %s in a spelling the app does not read; nothing added; heal it with lanework/scripts/heal-board.py" % json.dumps(hidden[k], ensure_ascii=False))
    if k in have or k in seen:
        continue
    if d and d["single"] and t in single_have:
        if strict:
            die("the card already has %s of the single kind %s; %s not added" % (single_have[t], t, n["text"]))
        continue
    if strict and d and d["single"] and t in named:
        die("two values of the single kind %s: %s and %s" % (t, named[t], n["text"]))
    seen.add(k)
    if d and d["single"]:
        named[t] = n["text"]
    f = hb.flattened(n, defs)
    cands.append((t, f, bool(d and d["single"])))
    if d and d["single"]:
        cur = best.get(t)
        r = hb.numeric_rank(f.get("rank")); cr = hb.numeric_rank(cur.get("rank")) if cur else None
        if cur is None or (r is not None and (cr is None or r < cr)):
            best[t] = f
added = [f for t, f, single in cands if not single or best[t] is f]
if not added:
    sys.exit(0)
# the app's setLabelEntries: readable entries re-stamped, then the new ones, kind+text folded (first kept); unreadable ones as written, at the tail
out, keys = [], set()
for f in [hb.flattened(item, defs) for item in own if hb.entry_of(item)] + added:
    if key(f) not in keys:
        keys.add(key(f)); out.append(f)
out += [item for item in own if not hb.entry_of(item)]
new = hb.emit_key("labels", out)
inner = ["  " + text for n, _, text in notes if n > 0]
if inner:   # entries are re-stamped, folded and reordered: the top of the list is the one stable place for a comment
    new = ["labels:"] + inner + [l for x in out for l in hb.emit_item(x, 2)]
if notes and notes[0][0] == 0 and not hb.key_comment(span):   # else Doc.set carries the key line's comment itself
    new[0] += (notes[0][1] or " ") + notes[0][2]   # a comment straight after `,` or `]` had no blank: it needs one to stay a comment
doc.set("labels", new)
try:
    with open(staged, "w", encoding="utf-8", newline="") as fh:
        fh.write(doc.text())
except card_errors as e:
    card_die("cannot write the card", e)
EOF
}

# union_lane_defaults <lane> <board> <staged-fm>: a card born by file into <lane> starts with the lane's card-defaults.labels (guide § Frontmatter, lanes).
# Reads the lane's labels and hands them to union_labels (the merge: own entries first, kinded ones stamped, `single` kinds resolved). No card-defaults or
# no labels in it: the file is left untouched. A card-defaults that is not a mapping, or labels that are neither a list nor one name: message on stderr,
# exit 1, nothing written, by this card's ruling (the app would ignore the value and still make the card). A bare number or boolean is the label's text as
# typed. Unreadable single items are skipped. Run it after `render`, before compact_fm; never on a move.
union_lane_defaults() {
  local out line items=()
  out=$(LW_COMMENT_RULE="$COMMENT_RULE_PY" python3 -B - "$LIB_DIR/heal-board.py" "$1" <<'EOF'   # -B: no __pycache__ in the skill tree
import importlib.util, json, os, sys
spec = importlib.util.spec_from_file_location("heal_board", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
exec(os.environ["LW_COMMENT_RULE"])
lane = sys.argv[2]
def die(msg):
    print("union_lane_defaults: " + msg, file=sys.stderr); sys.exit(1)
def read_lane(typed):
    # Depends on heal-board.py's `scalar` (it coerces a bare 1.10 to 1.1 and true to True, losing the text) and `Plain`: the lane is read twice,
    # once as the parser gives it, once with `scalar` keeping a bare number or boolean as its text, and only label NAME positions take the second.
    orig = hb.scalar
    if typed:
        hb.scalar = lambda t: hb.Plain(t.strip()) if isinstance(orig(t), (bool, int, float)) else orig(t)
    try:
        return read_value(os.path.join(lane, "index.md"), "card-defaults")   # comments out; a value one cuts short is hb.ParseError
    finally:
        hb.scalar = orig
def named(n, t):   # the entry as parsed, with its text and kind.type/kind.text taken from the typed read
    if not (isinstance(n, dict) and isinstance(t, dict)):
        return t if isinstance(n, (bool, int, float)) else n
    out = dict(n)
    if "text" in t: out["text"] = t["text"]
    if isinstance(n.get("kind"), dict) and isinstance(t.get("kind"), dict):
        out["kind"] = dict(n["kind"], **{k: t["kind"][k] for k in ("type", "text") if k in t["kind"]})
    return out
try:
    cd, td = read_lane(False), read_lane(True)
except (OSError, hb.ParseError, UnicodeDecodeError) as e:
    die("%s: unreadable lane: %s" % (lane, e))
if isinstance(cd, dict) and isinstance(td, dict) and cd.get("labels") is not None:
    nl, tl = cd["labels"], td.get("labels")
    if isinstance(nl, list) and isinstance(tl, list) and len(nl) == len(tl):
        cd = dict(cd, labels=[named(n, t) for n, t in zip(nl, tl)])
    elif isinstance(nl, (bool, int, float)):
        cd = dict(cd, labels=tl)
if cd is None:
    sys.exit(0)
if not isinstance(cd, dict):
    die("%s: card-defaults is not a mapping" % lane)
raw = cd.get("labels")
if raw is None:
    sys.exit(0)
if hb.is_text(raw):
    raw = [raw]
if not isinstance(raw, list):
    die("%s: card-defaults.labels is neither a list nor one name" % lane)
for item in raw:
    print(json.dumps(item, default=str))
EOF
  ) || return 1
  [ -n "$out" ] || return 0
  while IFS= read -r line; do items+=("$line"); done <<<"$out"
  union_labels --json "$3" "$2" "${items[@]}"
}

# stamp_lines_ok <file> <key>...: the guard for the stamp lines a script wrote. Reads the front matter only (line 2 to the closing ---, trailing
# blanks allowed), keeps each top-level line whose key is listed plus its indented continuation lines, and returns 1 if the kept lines hold `}}}`
# or unequal counts of `{` and `}` outside double-quoted strings (the last guard: by_of quotes what it must). Copied lines and the body legitimately end in `}}}` (a label whose
# kind carries an icon, a JSON example), so never test a whole file.
stamp_lines_ok() {
  local f=$1 keys; shift
  keys=$(IFS='|'; echo "$*")
  awk -v k="$keys" 'NR == 1 { next } /^---[ \t]*$/ { exit }
    /^[^ \t]/ { w = ($0 ~ ("^(" k "):")) }
    w { q = $0; gsub(/"([^"\\]|\\.)*"/, "", q)   # double-quoted values (by_of quotes a value that needs it) may hold any brace
        if (q ~ /[}][}][}]/) bad = 1; o += gsub(/[{]/, "{", q); c += gsub(/[}]/, "}", q) }
    END { exit (bad || o != c) }' "$f"
}

# comment_file <path> <created-at> <by> [in-reply-to] [ask block file] < body: write a comment index.md. The ask block (work/scripts/ask-key.py
# emit's lines) goes in whole after `modified`.
comment_file() {
  {
    printf '%s\n' '---' 'schema: 1' 'kind: comment'
    [ -n "${4:-}" ] && printf 'in-reply-to: %s\n' "$4"
    printf 'created:  {at: %s, by: %s}\n' "$2" "$3"
    printf 'modified: {at: %s, by: %s}\n' "$2" "$3"
    [ -z "${5:-}" ] || cat "$5"
    printf '%s\n' '---'
    cat
  } > "$1"
}

# CONTEXT_CLICK_BODY: the body the app's Add Context action writes (work/references/writing.md § Context). Matched whole: surrounding blank
# space and a byte-order mark ignored, one extra word and it is an ordinary comment.
CONTEXT_CLICK_BODY='Context: Add the context this record leaves out'

# comment_facts <comment index.md>: one tab-separated line `<kind> <ask key 1/0> <in-reply-to or -> <body is CONTEXT_CLICK_BODY 1/0>`.
# kind = human (no `created.by`, or by_kind human), agent, or other. The `ask` key is read by its top-level line alone, as the lints read it.
comment_facts() {
  LW_CB="$CONTEXT_CLICK_BODY" LC_ALL=C awk "$BY_KIND_AWK$BOM_AWK"'
    BEGIN { cb = ENVIRON["LW_CB"] }
    { sub(/\r$/, "") }
    NR == 1 { if ($0 == "---") fm = 1; next }
    fm && $0 == "---" { fm = 0; body = 1; next }
    fm && /^["\x27]?ask["\x27]?[ \t]*:/ { haskey = 1 }
    fm && /^[A-Za-z-]+:/ { key = $0; sub(/:.*/, "", key); if (key == "created") cr = cr " " $0
      if (key == "in-reply-to") { irt = $0; sub(/^[^:]*:[ \t]*["\x27]?/, "", irt); sub(/["\x27 \t]*$/, "", irt) } next }
    fm && key == "created" && /^[ \t]/ { cr = cr " " $0; next }
    body { b = b $0 "\n" }
    END {
      gsub(/\357\273\277/, "", b); sub(/^[ \t\n]+/, "", b); sub(/[ \t\n]+$/, "", b)
      kind = "human"
      if (cr ~ /(^|[ {,])by:/) { kind = by_kind(cr); if (kind != "agent" && kind != "human") kind = "other" }
      printf "%s\t%d\t%s\t%d\n", kind, haskey + 0, (irt == "" ? "-" : irt), (b == cb)
    }' "$1"
}

# is_context_click <comment index.md>: exit 0 when the comment is an Add Context click: `created.by` human or absent, the body exactly
# CONTEXT_CLICK_BODY, and `in-reply-to` a sibling comment by an agent that carries no `ask` key. Anything else (the same body in reply to
# an ask, to a human comment, to nothing, or a comment that is not there) is an ordinary comment. The one reader: arm-pass.sh,
# lint-waiting-clears.sh and settle-question.sh call it.
is_context_click() {
  local f=$1 kind hk irt ex t
  [ -f "$f" ] || return 1
  grep -qF -- "$CONTEXT_CLICK_BODY" "$f" 2>/dev/null || return 1   # cheap pre-filter: most comments end here
  IFS=$'\t' read -r kind hk irt ex < <(comment_facts "$f")
  [ "$ex" = 1 ] && [ "$kind" = human ] || return 1
  case "$irt" in -|*/*|.*) return 1 ;; esac
  t="${f%/*}/../$irt/index.md"; [ -f "$t" ] || return 1
  IFS=$'\t' read -r kind hk _ _ < <(comment_facts "$t")
  [ "$kind" = agent ] && [ "$hk" = 0 ]
}

# unreadable_files: paths on stdin, one per line. Each that passes [ -r ] prints on stdout; each that fails -> "<script>: could not read <path>"
# on stderr. Returns 2 if any failed.
unreadable_files() {
  local p rc=0
  while IFS= read -r p; do
    if [ -r "$p" ]; then printf '%s\n' "$p"; elif [ ! -e "$p" ]; then :   # moved since find listed it
    else printf '%s: could not read %s\n' "$(basename "$0")" "$p" >&2; rc=2; fi
  done
  return "$rc"
}

# show_name <text>: prints a path, card name or comment id for a one-line finding: tab -> \t, newline -> \n, carriage return -> \r, byte \001 -> \001,
# backslash -> \\ (so a name holding the two characters \t is not read as a tab). Any other name prints as it is. The lints use it on
# everything they print; SHOW_NAME_AWK is the same rule as an awk function (show_name(s)) to splice in front of an awk program.
show_name() {
  local s=$1 b='\'
  s=${s//"$b"/"$b$b"}; s=${s//$'\t'/"${b}t"}; s=${s//$'\n'/"${b}n"}; s=${s//$'\r'/"${b}r"}; s=${s//$'\001'/"${b}001"}
  printf '%s' "$s"
}
SHOW_NAME_AWK='function show_name(s,   o, i, c) {
  o = ""
  for (i = 1; i <= length(s); i++) { c = substr(s, i, 1); o = o (c == "\\" ? "\\\\" : c == "\t" ? "\\t" : c == "\n" ? "\\n" : c == "\r" ? "\\r" : c == "\001" ? "\\001" : c) }
  return o
}
'
# KEY_TOK, KEY_END: the key rule, written once and spliced as regex text into by_kind and by_read: a key is a quoted string or a run of
# non-blank characters (KEY_TOK), then a colon, then a blank or the end (KEY_END). So `kind:human` holds no key and `x:y` stays in a value.
KEY_TOK='("[^"]*"|\x27[^\x27]*\x27|[^ \t]+)'
KEY_END=':([ \t]|$)'
# BY_KIND_AWK: function by_kind(blk), spliced in front of an awk program run under LC_ALL=C (bytes, alike in every caller locale). blk = a
# `created` block, its lines joined by blanks (by_read's by_rest). The key rule (KEY_TOK, KEY_END) finds `kind` and ends a bare value.
# Prints the value of the first `kind` key (bare or in either quote; at the start, or after a blank, `{` or `,`: not `subkind`), "" with
# none: quoted -> up to the closing quote; bare -> cut at `,` or `}`, then at a blank before `#` (a YAML comment; `human#me` stays), then
# at a blank before the next key. Two `kind` keys in one map: the first is read; the app does not load such a file, and the validator
# fails it. Trimmed of space, tab and Unicode White_Space (U+0085 U+00A0 U+1680 U+2000-200A U+2028 U+2029 U+202F U+205F U+3000) as whole UTF-8
# sequences (a lead byte never continues another: half a space is never cut), then lowercased. The app's isHuman reading; one list, here.
BY_KIND_AWK='function by_kind(blk,   k, ws) {
  if (!match(blk, /(^|[ \t{,])("kind"|\x27kind\x27|kind)'"$KEY_END"'/)) return ""
  k = substr(blk, RSTART + index(substr(blk, RSTART, RLENGTH), ":"))   # from the blank after the colon
  if (k ~ /^[ \t]*"/) { sub(/^[ \t]*"/, "", k); sub(/".*/, "", k) }
  else if (k ~ /^[ \t]*\x27/) { sub(/^[ \t]*\x27/, "", k); sub(/\x27.*/, "", k) }
  else { sub(/[,}].*/, "", k); sub(/[ \t]#.*/, "", k); sub(/[ \t]+'"$KEY_TOK$KEY_END"'.*/, "", k) }
  ws = "([ \t]|\302\205|\302\240|\341\232\200|\342\200\200|\342\200\201|\342\200\202|\342\200\203|\342\200\204|\342\200\205|\342\200\206|\342\200\207|\342\200\210|\342\200\211|\342\200\212|\342\200\250|\342\200\251|\342\200\257|\342\201\237|\343\200\200)"
  sub("^" ws "+", "", k); sub(ws "+$", "", k)
  return tolower(k)
}
'

# BY_READ_AWK: function by_read(blk), spliced like BY_KIND_AWK (after it, LC_ALL=C). blk = a comment's `created` block, its lines joined
# by line ends (the `created:` line first; a leading line end allowed). The one reader of `created.by.session` and `created.by.name`,
# as YAML reads the map: it walks `created`, then `by`, entry by entry, flow and block form, finding keys by KEY_TOK, KEY_END. Only
# entries of `by` count: a `session` beside `by`, in a map under `by`, or under a `by` written as a bare name is no value. Limits, not a
# YAML parser: an anchor or tag before a map reads as a scalar (`created: &a {...}`: no `by` map, no session; `by: &b {...}`: a bare
# value holding a key end, garbled); a block scalar's indicator is its value (`session: >-` then `merge` reads `>-`). No writer makes
# either. Sets:
#   by_ses, by_nm  the value; "" = no value (no entry, `~`, `null`, `""`, a list, a map). Quoted: to the closing quote, `\\` `\"` (double)
#                  and `''` (single) decoded, any other escape as written, a line end folded to a blank (a blank line to a line end). Bare:
#                  trimmed, cut at a blank then `#`, in flow form at `,` or `}`, and at the line end (a bare value over two lines: its first).
#   by_bad         1 = garbled, judged on every entry of `created` and of `by`: a bare value holding a key end (`fix: a`), a bare block
#                  value followed by a deeper line that starts with a key, a quote never closed, a key written twice, text after a closing
#                  quote other than a blank, a comment, `,`, `}` or the line end. Then the walk is not trusted: by_ses and by_nm hold the
#                  text as written (a key written twice: each, joined by a line end); a session the walk lost is the line of the first
#                  `session` key (the key rule) from the key on, never empty; by_rest is the whole block, nothing cut.
#   by_rest        blk without by's session and name entries, line ends turned to blanks: what by_kind reads.
# by_app(): 1 when the comment is the app's (name board, healer or shortcuts, any case) or the merge skill's (session exactly `merge`),
# from clean values only: a garbled map is never either. Callers escape by_ses for their own records.
# by_work(): the one verdict, a session's work. Clean: by_kind agent, a session, not by_app. Garbled: a session key written, and by_kind
# of the whole block not human.
BY_READ_AWK='
function br_ln(   e) { e = index(substr(br_s, br_p), "\n"); return e ? substr(br_s, br_p, e - 1) : substr(br_s, br_p) }
function br_nl(   e) { e = index(substr(br_s, br_p), "\n"); br_p = e ? br_p + e : br_n + 1 }   # the start of the next line
function br_ind(q,   i) { i = q; while (i <= br_n && substr(br_s, i, 1) ~ /[ \t]/) i++; return i - q }
function br_sp(   c) {   # flow form: blanks, line ends and comments
  while (br_p <= br_n) { c = substr(br_s, br_p, 1)
    if (c == " " || c == "\t" || c == "\n") br_p++
    else if (c == "#" && (br_p == 1 || substr(br_s, br_p - 1, 1) ~ /[ \t\n]/)) br_nl()
    else break }
}
function br_key(   l, k) {   # a key at br_p (the key rule): its text, one pair of quotes dropped, br_p past the colon; "\001" = none
  l = br_ln(); if (!match(l, /^'"$KEY_TOK$KEY_END"'/)) return "\001"
  k = substr(l, 1, RLENGTH); sub(/[ \t]$/, "", k); k = substr(k, 1, length(k) - 1); br_p += length(k) + 1
  if (k ~ /^".*"$/ || k ~ /^\x27.*\x27$/) k = substr(k, 2, length(k) - 2)
  return k
}
function br_skip(stop,   d, c, q) {   # past a flow collection (stop 0, at its opening bracket), or to the next , or } of this map (stop 1)
  d = 0
  while (br_p <= br_n) { c = substr(br_s, br_p, 1)
    if (c == "\"" || c == "\x27") { q = c; br_p++
      while (br_p <= br_n && substr(br_s, br_p, 1) != q) { if (q == "\"" && substr(br_s, br_p, 1) == "\\") br_p++; br_p++ } }
    else if (c == "{" || c == "[") d++
    else if (c == "}" || c == "]") { if (stop && !d) return; d--; if (!stop && !d) { br_p++; return } }
    else if (c == "," && stop && !d) return
    br_p++ }
}
function br_scalar(flow,   st, c, q, v, i, k, e) {   # sets br_v (the value), br_raw (as written), br_g (garbled)
  st = br_p; c = substr(br_s, br_p, 1)
  if (c == "\"" || c == "\x27") {
    br_q = 1; q = c; v = ""; i = br_p + 1
    while (i <= br_n) { c = substr(br_s, i, 1)
      if (q == "\"" && c == "\\" && i < br_n) { c = substr(br_s, i + 1, 1); v = v ((c == "\\" || c == "\"") ? c : "\\" c); i += 2; continue }
      if (c == q) { if (q == "\x27" && substr(br_s, i + 1, 1) == q) { v = v q; i += 2; continue } break }
      if (c == "\n") { sub(/[ \t]+$/, "", v); k = 0
        while (i <= br_n && substr(br_s, i, 1) == "\n") { k++; i++; while (i <= br_n && substr(br_s, i, 1) ~ /[ \t]/) i++ }
        if (k == 1) v = v " "; else while (--k) v = v "\n"
        continue }
      v = v c; i++ }
    if (i > br_n) { br_raw = br_ln(); sub(/[ \t]+$/, "", br_raw); br_v = br_raw; br_g = 1; br_nl(); br_p--; return }   # never closed
    br_p = i + 1; br_v = v; e = br_p
    while (e <= br_n && substr(br_s, e, 1) ~ /[ \t]/) e++
    c = substr(br_s, e, 1)
    if (c == "" || c == "\n" || c == "," || c == "}" || (c == "#" && e > br_p)) { br_raw = substr(br_s, st, br_p - st); return }
    while (e <= br_n && substr(br_s, e, 1) !~ (flow ? "[,}\n]" : "\n")) e++   # text after the closing quote: garbled
    br_raw = substr(br_s, st, e - st); sub(/[ \t]+$/, "", br_raw); br_v = br_raw; br_g = 1; br_p = e; return
  }
  br_q = 0; e = br_p
  while (e <= br_n) { c = substr(br_s, e, 1)
    if (c == "\n" || (flow && (c == "," || c == "}")) || (c == "#" && e > br_p && substr(br_s, e - 1, 1) ~ /[ \t]/)) break
    e++ }
  v = substr(br_s, br_p, e - br_p); sub(/[ \t]+$/, "", v); br_p = e
  if (v ~ /'"$KEY_END"'/) br_g = 1
  if (v ~ /^(~|null|Null|NULL)$/) v = ""
  br_v = br_raw = v
}
function br_val(nl, flow, ind,   c, q, s) {   # the value at br_p, after a colon: "scalar", "fmap", "bmap", "seq" or "none"
  br_v = br_raw = ""; br_g = 0
  while (br_p <= br_n && substr(br_s, br_p, 1) ~ /[ \t]/) br_p++
  if (flow) br_sp()
  c = substr(br_s, br_p, 1)
  if (!flow && (c == "" || c == "\n" || c == "#")) {   # on the lines below, deeper than the key
    br_nl(); q = br_p
    while (q <= br_n) { s = q + br_ind(q); c = substr(br_s, s, 1)
      if (c == "\n") { q = s + 1; continue }
      if (c == "#") { br_p = s; br_nl(); q = br_p; continue }
      break }
    br_p = q
    if (q > br_n || s - q <= ind) return "none"
    br_p = s; if (br_key() == "\001" && c != "-") { br_scalar(0); return "scalar" }
    br_p = q; br_bmap(nl, s - q); return "bmap"
  }
  if (flow && (c == "" || c == "," || c == "}")) return "none"
  if (c == "{") { br_p++; br_fmap(nl); return "fmap" }
  if (c == "[") { br_skip(0); return "seq" }
  br_scalar(flow); return "scalar"
}
function br_entry(k, t, es, ee) {   # an entry of by
  if (t == "scalar" && br_g) by_bad = 1
  if (k != "session" && k != "name") return
  br_cut = br_cut es " " ee " "
  if (t != "scalar") br_v = br_raw = ""
  if (k == "session") { if (br_ns++) { by_bad = 1; br_sr = br_sr "\n" br_raw } else { br_sv = br_v; br_sr = br_raw } }
  else { if (br_nn++) { by_bad = 1; br_nr = br_nr "\n" br_raw } else { br_nv = br_v; br_nr = br_raw } }
}
function br_judge(lvl, k, t) {   # the garbled list, on every entry of created and by: a garbled value, a key written twice
  if (lvl < 0 || lvl > 1) return
  if (t == "scalar" && br_g) by_bad = 1
  if ((br_id, lvl, k) in br_seen) by_bad = 1
  br_seen[br_id, lvl, k] = 1
}
function br_lvl(lvl, k) { return (lvl < 0 && k == "created") ? 0 : (lvl == 0 && k == "by") ? 1 : 9 }
function br_fmap(lvl,   c, k, es, t) {   # a flow map, br_p past its {
  while (1) {
    br_sp(); if (br_p > br_n) return
    c = substr(br_s, br_p, 1)
    if (c == "}") { br_p++; return }
    if (c == ",") { br_p++; continue }
    es = br_p; k = br_key()
    if (k == "\001") { br_skip(1); continue }
    t = br_val(br_lvl(lvl, k), 1, 0)
    br_judge(lvl, k, t); if (lvl == 1) br_entry(k, t, es, br_p)
    br_sp(); c = substr(br_s, br_p, 1); if (br_p <= br_n && c != "," && c != "}") br_skip(1)
  }
}
function br_bmap(lvl, ind,   ls, i, c, k, nl, t, sc, e) {   # a block map whose entries sit at indent ind, br_p at a line start
  while (br_p <= br_n) {
    ls = br_p; i = br_ind(ls); c = substr(br_s, ls + i, 1)
    if (c == "\n" || c == "#" || c == "") { br_nl(); continue }
    if (i < ind) return
    if (i > ind) { br_nl(); continue }
    br_p = ls + i; k = br_key()
    if (k == "\001") { br_nl(); continue }
    nl = br_lvl(lvl, k); t = br_val(nl, 0, ind)
    if (t != "bmap" && t != "none") br_nl()
    br_judge(lvl, k, t); sc = (t == "scalar" && !br_q)
    while (br_p <= br_n) { i = br_ind(br_p); c = substr(br_s, br_p + i, 1); if (c != "\n" && c != "" && i <= ind) break   # deeper lines belong to the entry
      if (sc && c != "\n" && c != "#" && lvl >= 0 && lvl <= 1) { e = br_p; br_p += i; if (br_key() != "\001") by_bad = 1; br_p = e }   # a bare value, then a deeper key
      br_nl() }
    if (lvl == 1) br_entry(k, t, ls, br_p)
    if (nl == 0) return   # the created entry read: done
  }
}
function by_read(blk,   a, n, i, p, o) {
  br_id++
  br_s = blk; br_n = length(blk); br_p = 1; br_cut = ""; br_ns = br_nn = 0; br_sv = br_sr = br_nv = br_nr = ""; by_bad = 0
  while (br_p <= br_n && substr(br_s, br_p, 1) == "\n") br_p++
  br_bmap(-1, 0)
  by_ses = by_bad ? br_sr : br_sv; by_nm = by_bad ? br_nr : br_nv
  if (by_bad) {   # garbled: the block as written decides; nothing cut, the session never empty when a session key is written
    by_rest = blk; gsub(/\n/, " ", by_rest)
    if (by_ses == "" && match(blk, /(^|[ \t{,\n])("session"|\x27session\x27|session)'"$KEY_END"'/)) {
      o = substr(blk, RSTART); sub(/^[ \t{,\n]/, "", o); sub(/\n.*/, "", o); sub(/[ \t]+$/, "", o); by_ses = o }
    return }
  n = split(br_cut, a, " "); o = ""; p = 1
  for (i = 1; i < n; i += 2) { o = o substr(blk, p, a[i] - p); p = a[i + 1] }
  o = o substr(blk, p); gsub(/\n/, " ", o); by_rest = o
}
function by_app() { return !by_bad && (tolower(by_nm) ~ /^(board|healer|shortcuts)$/ || by_ses == "merge") }
function by_work(   k) {   # the one verdict: this comment is a session s work
  k = by_kind(by_rest)
  if (by_bad) return by_ses != "" && k != "human"
  return k == "agent" && by_ses != "" && !by_app()
}
'

# board_index_files <dir> <outfile>: writes every readable index.md under <dir> (not .dot or attachments folders), NUL-separated, to <outfile>
# (a shell variable cannot hold NULs, and a name may hold a newline). Symlinked folders, lanes and cards included, are followed (find -L; a symlink loop is skipped by find without a message, exit 0), spelled as
# the caller wrote <dir>. A card reachable under two spellings (a lane that is a symlink to a sibling lane) is listed once, under the first spelling
# in sort order; checked only when the board holds a symlink. Anything it could not read (a folder find cannot enter, an index.md that fails [ -r ]) ->
# "<script>: could not read <path>" on stderr and return 2; the readable paths are still written. The lints finish their findings, then exit 2 on that.
board_index_files() {
  local err rc=0 l p pre=""
  local d=$1 o=$2; case "$d" in -*) d=./$d; pre=./ ;; esac   # find reads a leading - as an option; the prefix is stripped from every path printed
  err=$(mktemp "${TMPDIR:-/tmp}/lw-find.XXXXXX") || return 2
  : > "$o"
  find -L "$d" -mindepth 1 \( -name '.*' -o -name attachments \) -prune -o -type f -name index.md -print0 2>"$err" \
    | while IFS= read -r -d '' p; do
        if [ -r "$p" ]; then printf '%s\0' "${p#"$pre"}" >> "$o"
        elif [ -e "$p" ]; then printf '%s: could not read %s\n' "$(basename "$0")" "${p#"$pre"}" >&2; echo x >> "$err.bad"
        fi   # else: moved since find listed it
      done
  [ ! -e "$err.bad" ] || { rm -f "$err.bad"; rc=2; }
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    l=${l#find: }; l=${l%: *}; l=${l#"$pre"}
    printf '%s: could not read %s\n' "$(basename "$0")" "$l" >&2; rc=2
  done < "$err"
  rm -f "$err"
  if [ -s "$o" ] && [ -n "$(find -H "$d" -mindepth 1 -type l -print -quit 2>/dev/null)" ]; then   # a symlink somewhere: keep one spelling per physical folder
    local q f n1 n2 tmp="$o.dedupe"
    sort -z "$o" > "$tmp.s"
    while IFS= read -r -d '' q; do printf '%s\0' "${pre}${q%/*}"; done < "$tmp.s" | xargs -0 realpath 2>/dev/null | awk '{ print (seen[$0]++) ? 0 : 1 }' > "$tmp.f"   # one pass; 1 = first of its real folder
    n1=$(tr -cd '\0' < "$tmp.s" | wc -c); n2=$(wc -l < "$tmp.f")
    if [ "$n1" -eq "$n2" ] && [ "$(tr -cd '\n' < "$tmp.s" | wc -c)" -eq 0 ]; then
      while IFS= read -r -d '' q <&3 && IFS= read -r f <&4; do [ "$f" = 1 ] && printf '%s\0' "$q"; done 3< "$tmp.s" 4< "$tmp.f" > "$tmp"
    else   # a newline in any name (it shifts realpath's lines, and a vanished path could cancel that out in the count) or a path that vanished: one folder at a time
      local seen=$'\n' ph
      while IFS= read -r -d '' q; do
        ph=$(cd -- "${pre}${q%/*}" >/dev/null 2>&1 && pwd -P; echo x); ph=$(show_name "${ph%x}")
        case "$seen" in *$'\n'"$ph"$'\n'*) continue ;; esac
        seen="$seen$ph"$'\n'; printf '%s\0' "$q"
      done < "$tmp.s" > "$tmp"
    fi
    mv "$tmp" "$o"; rm -f "$tmp.s" "$tmp.f"
  fi
  return "$rc"
}

# priorities_of <card index.md>...: one Python start for any number of cards. For each card with a `priority` label entry prints
# `<path>\t<text>\t<rank>`: the entry of the lowest rank (guide § Frontmatter, labels); `-` as the rank when no priority entry has a
# readable rank (the first entry's text). A card with no priority entry, or unreadable labels, prints nothing. Reads the block form
# scripts write and the one-line flow form the app writes, through heal-board.py's parser (loaded by path). Read-only.
priorities_of() {
  [ $# -gt 0 ] || return 0
  python3 -B - "$LIB_DIR/heal-board.py" "$@" <<'EOF2'   # -B: no __pycache__ in the skill tree
import importlib.util, math, sys
spec = importlib.util.spec_from_file_location("heal_board", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
def one(path):
    try:
        doc = hb.Doc(path)
        items = doc.get("labels") if doc.has("labels") else None
    except Exception:
        return
    if isinstance(items, (str, dict)):
        items = [items]
    if not isinstance(items, list):
        return
    best = None
    first = None
    for item in items:
        try:
            e = hb.normalize_entry(item)[0]
        except Exception:
            continue
        if not hb.entry_of(e) or hb.canon(e["kind"]["type"]) != "priority":
            continue
        r = hb.numeric_rank(e.get("rank"))
        if r is not None and not math.isfinite(r):
            r = None   # "1e400" overflows to inf: no readable rank
        if first is None:
            first = e
        if r is not None and (best is None or r < best[0]):
            best = (r, e)
    if first is None:
        return
    text = " ".join(str(first["text"] if best is None else best[1]["text"]).split()).replace("\t", " ")
    if best is None:
        print("%s\t%s\t-" % (path, text))
    else:
        r = best[0]
        print("%s\t%s\t%s" % (path, text, int(r) if r == int(r) and abs(r) < 1e15 else repr(r)))
for path in sys.argv[2:]:
    try:
        one(path)
    except Exception:
        pass   # one bad card never stops the others
EOF2
}

# priority_of <card index.md>: `<text>\t<rank>` for the card's priority (see priorities_of); nothing when it has none. One card at a time:
# for a board, call priorities_of once with every card.
priority_of() { priorities_of "$1" | cut -f2-; }

# The frontmatter gate, frontmatter.py beside this file: the written form, or one refusal `<path>:<line>: <rule>: <the written form>`.
# No script calls these yet (the frontmatter-reader card, part 1). fm_gate <file>...: nothing and 0 when every file is in the written
# form, a refusal line per refused file and 1, 2 when a file cannot be read. fm_spans <file>: `<key>\t<first line>\t<last line>` per
# top-level key. fm_json <file>: the frontmatter as JSON, read as the board validator reads it. A refused file: its line and 1.
fm_gate() { python3 -I -B "$LIB_DIR/frontmatter.py" check "$@"; }
fm_spans() { python3 -I -B "$LIB_DIR/frontmatter.py" spans "$1"; }
fm_json() { python3 -I -B "$LIB_DIR/frontmatter.py" values "$1"; }
