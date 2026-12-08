#!/bin/bash
# arm-pass.sh: class every card at arming from its files, so the watch learns which cards to open.
# usage: arm-pass.sh <board> [<agent lane title>...]
#
# Lanes: every lane but Done is swept (Done is never a work order and its leases are history).
# `agent` lanes = the lane titles given, else every `| <lane> | agent |` row of
# lanework/references/board-kinds.md (a board's own lane bodies still win: a lane whose body says it's
# out of scope is skipped by the watch). `none` lanes = every `| <lane> | none |` row of the same file, read
# whenever it is there, titles given or not: no `unmarked` line prints in them (every other line kind does).
#
# Prints one tab-separated line per card and kind, in reading order (a card's lines in the order below), seven fields
# (<kind> <board folder> <card uuid> <lane title> <card title> <author> <paths>). A title prints on one line with no tab:
# a folded title joined, every whitespace run one space, so a line always has seven fields:
#   comment  the card's newest owner comment has no agent comment `in-reply-to` it. Author `owner`,
#            paths = that comment's path. Wins over arm on the same card.
#   arm      a card in an agent lane with no lease (none, or voided by the clock guard; Approved: its first card only, by priority rank then `order`: lanework/references/reading.md § Pick order). Author and paths `-`.
#            A START comment is no claim: only a lease is.
#   held     a valid lease: any lane but Done. Author `-`, paths = the minutes left, `<n>m`. Report-only.
#   stale    a lapsed lease (past `until`): any lane but Done. Author `-`, paths = the minutes since `until`, `<n>m`.
#            Report-only: never worked, never taken over, never released.
#   unstaked a card in a working lane (lib.sh WORKING_LANES: Active, Working) with no lease row at all and no `waiting`, with an
#            agent comment carrying a session (`created.by.kind` agent, non-empty `created.by.session`, a name other than the
#            app's board, healer, shortcuts; nor the merge skill's comment, `session` exactly `merge`), whatever its first line: worked, never staked. Author `-`, paths = the latest such
#            comment's path. Report-only; the card's `arm` line still prints before it, as a comment is no claim.
#   unmarked a card in any lane but Done and the `none` lanes whose newest ask (a comment by an agent, `created.by.kind` agent, that is a question:
#            its frontmatter carries `ask`, whatever it holds; newest by `created.at`, then uuid) has no owner comment after it (later `created.at`) or `in-reply-to` it,
#            no agent comment `in-reply-to` it that quotes (the trial's ruling record: a `>` line with text and a `**Given**:` line,
#            outside a code fence), and whose card has no `waiting` key: an ask posted without its mark. Author `-`, paths = the ask's path. Printed
#            after `comment`, before `held`/`stale`/`unstaked`, and in place of `arm`: the card waits on the owner, marked or not.
#            An Add Context click (lib.sh is_context_click's rule, fm_lib click_of) is no owner comment here: it still prints `comment`, and covers no ask.
#            Report-only. The lint's NO-QUOTE line only (not QUOTED), minus Done and the `none` lanes; a smoke case keeps them equal.
#   unread   a file the sweep did not read (below). Author `-`, paths = the file, board-relative; card uuid, lane title and card title
#            `-` where unknown.
# Leases are read once, through the read-only `lease.sh list <board>`, and joined to cards by uuid. Its state column decides:
# live = held, lapsed = stale, voided (the clock guard) or no row = no lease. No lease rule is restated here, and nothing is
# written. `lease.sh list` needs no session id. If it fails or is missing, no lease is known, so nothing is armed or reported
# as held: `comment` lines still print (they read no lease), the failure goes to stderr and the exit is 1. An `arm` printed
# without leases could double-dispatch a card another session holds.
# A comment signed `board` (the app's move receipt, a `moved:` key) counts for nothing: not a reply.
# Exit 0 = swept. Exit 1 = `lease.sh list` failed or is missing (above). Exit 2 = usage or setup, nothing printed:
# no argument, not a board, a guide below the floor (lib.sh guide_floor), no board-kinds.md (when no lane titles are given);
# also a sweep that could not run or stopped part way (python3), with the lines already printed.
# Owner = no `created.by`, or its `kind` human. A comment `by` named exactly `board` is the app's. Every comment orders the thread by its
# `created.at` as written, bytewise (fraction dropped; one with no stamp sorts after every stamped one, so `unstaked` can name it as the
# latest), then uuid; the strict read (a UTC stamp `...Z`, to the second: an offset stamp is unreadable, as in the lint) applies only where
# a stamp decides an ask, an owner answer to an ask, or a trial record. `unstaked`'s verdict is fm_lib by_work, the lint's own.
# Unread: every file is read through the shared frontmatter reader (lib.sh fm_lib, frontmatter.py). One outside the written form (a
# byte-order mark too), or one that cannot be read, is never read: it is named on stderr and prints its own `unread` line.
# Nothing is decided from it. A card's index.md unread: that line is all the card prints. A comment unread: no `comment`, `arm`, `unmarked`
# or `unstaked` for its card (`held`/`stale` still print). A lane's index.md unread: its cards are not swept. In Approved, one card whose
# index.md is unread means no card there is armed: the first card by pick order is unknown. Unread cards and lanes come last in their
# order. Done lanes' cards are not opened. The exit status does not change for it.
# One python3 start for the whole sweep, besides `lease.sh list`'s own.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"
USAGE="usage: arm-pass.sh <board> [<agent lane title>...]"
[ $# -ge 1 ] || { echo "$USAGE" >&2; exit 2; }
BOARD="${1%/}"; shift
[ -f "$BOARD/index.md" ] || { echo "arm-pass.sh: not a board: $BOARD" >&2; exit 2; }
guide_floor "$BOARD" || exit 2
BOARD="$(cd "$BOARD" && pwd)"; NAME="${BOARD##*/}"
LEASE="$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lease.sh"
LEASES=; LEASE_OK=1
if [ -f "$LEASE" ] && LEASES=$(bash "$LEASE" list "$BOARD"); then :
else LEASES=; LEASE_OK=; echo "arm-pass.sh: lease.sh list failed or is missing: no arm, held or stale lines; comment lines only" >&2; fi
AGENT_LANES=$'\n'
if [ $# -gt 0 ]; then for t in "$@"; do AGENT_LANES+="$t"$'\n'; done
else
  KINDS="$(dirname "${BASH_SOURCE[0]}")/../../lanework/references/board-kinds.md"
  [ -f "$KINDS" ] || { echo "arm-pass.sh: no $KINDS: pass the agent lane titles" >&2; exit 2; }
  AGENT_LANES+="$(awk -F'|' '$3 ~ /^ *agent *$/ { t=$2; gsub(/^ +| +$/, "", t); print t }' "$KINDS")"$'\n'
fi
NONE_LANES=$'\n'
KINDS="$(dirname "${BASH_SOURCE[0]}")/../../lanework/references/board-kinds.md"
[ ! -f "$KINDS" ] || NONE_LANES+="$(awk -F'|' '$3 ~ /^ *none *$/ { t=$2; gsub(/^ +| +$/, "", t); print t }' "$KINDS")"$'\n'

# the sweep: one program over the whole board; the lease rows come in as a file (a board of leases could overflow an argument)
fm_lib script "$BOARD" "$NAME" "$CONTEXT_CLICK_BODY" <(printf '%s\n' "$LEASES") "$LEASE_OK" "$AGENT_LANES" "$NONE_LANES" "$WORKING_LANES" 4<<'EOF' || exit 2
import signal
signal.signal(signal.SIGPIPE, signal.SIG_DFL)
board, name, click_body, lease_file, lease_ok = args[:5]
agent_lanes, none_lanes, working = (set(x for x in s.split("\n") if x) for s in args[5:])
leases = {}
with open(lease_file, "rb") as handle:
    for line in handle.read().decode("utf-8", "surrogateescape").split("\n"):
        f = line.split("\t")
        if len(f) >= 4:
            leases.setdefault(f[0], (f[3], f[2].split(" ")[0]))   # (state, minutes)

def row(kind, uuid, lane_title, title, author, paths):
    record(kind, name, uuid, lane_title, title, author, paths)
    sys.stdout.buffer.flush()   # stdout and stderr in the order they happen

def unread(path, uuid="-", lane_title="-", title="-"):
    row("unread", uuid, lane_title, title, "-", show(os.path.relpath(path, board)))

def entries(parent):
    """([(order key, folder name, folder, document or None)] in reading order, an unread one last; [what could not be looked into])."""
    found, blocked = members(parent)
    rows = []
    for uuid, folder in found:
        d = looked(os.path.join(folder, "index.md"))[0]
        rows.append((order_key(d[2]) if d else (2, 0.0), uuid, folder, d))
    rows.sort(key=lambda r: r[:2])
    return rows, blocked

def thread(card):
    """([(uuid, facts)] of the card's comments in thread order, [the files not read])."""
    found, bad = members(os.path.join(card, "comments"))
    read_ones = []
    for uuid, folder in found:
        path = os.path.join(folder, "index.md")
        d = looked(path)[0]
        if d is None:
            bad.append(path)
            continue
        created = d[2].get("created")
        written = re.sub(r"\.[0-9]+Z\Z", "Z", text_of(created.get("at"))) if isinstance(created, dict) else ""
        read_ones.append(((0 if written else 1, raw(written), uuid), uuid, facts_of(d[0], d[1], d[2], click_body)))
    read_ones.sort(key=lambda r: r[0])
    return [r[1:] for r in read_ones], bad

def sweep(uuid, card, d, lane_title, pick):
    """The lines of one readable card. pick: may this card print `arm`."""
    title = flat_value(d, "title") or "-"
    comments, bad = thread(card)
    state, minutes = "", ""
    if lease_ok:
        state, minutes = leases.get(uuid, ("none", ""))   # no row: no claimed at all (unstaked reads only this)
        state = state if state in ("live", "lapsed", "none") else ""   # voided: no lease
    waiting = "waiting" in d[2]
    session = None
    for path in bad:
        unread(path, uuid, lane_title, title)
    if not bad:   # an unread comment could be the answer, the ask or the owner's word: decide none of these
        by_uuid = dict(comments)
        own = ask = None
        owner_after, replies, trial = [], set(), set()
        for c, f in comments:
            path = show(os.path.relpath(os.path.join(card, "comments", c, "index.md"), board))
            who = author_of(f)
            if f["kind"] == "agent" and f["at"] and f["ask"]:
                ask = (c, f["at"], path)   # in thread order: the last ask is the newest
            if who == "owner" and f["at"] and not click_of(f, by_uuid.get):   # a click still gets its `comment` line, but covers no ask
                owner_after.append((f["at"], f["irt"]))
            if by_work(f):
                session = path
            if f["kind"] == "agent" and f["quote"] and f["at"] and f["irt"]:
                trial.add(f["irt"])   # the trial's ruling record, in reply to an ask
            if who == "owner":
                own = (c, path)
            if who == "agent" and f["irt"]:   # the app's move receipt (`board`) is no reply
                replies.add(f["irt"])
        unmarked_ask = ask is not None and not waiting and ask[0] not in trial and not any(at > ask[1] or irt == ask[0] for at, irt in owner_after)
        if own and own[0] not in replies:
            row("comment", uuid, lane_title, title, "owner", own[1])
        elif not unmarked_ask and lease_ok and lane_title in agent_lanes and state in ("", "none") and pick:
            row("arm", uuid, lane_title, title, "-", "-")
        if unmarked_ask and lane_title not in none_lanes:
            row("unmarked", uuid, lane_title, title, "-", ask[2])
    if state in ("live", "lapsed"):
        row("held" if state == "live" else "stale", uuid, lane_title, title, "-", minutes + "m")
    elif state == "none" and session and lane_title in working and not waiting:
        row("unstaked", uuid, lane_title, title, "-", session)

lanes, blocked = entries(board)
for _, lane_uuid, lane, d in lanes:
    if d is None:
        unread(os.path.join(lane, "index.md"))
        continue
    lane_title = flat_value(d, "title") or "-"
    if lane_title in ("Done", "done"):
        continue
    cards, hidden = entries(lane)
    top = None
    if lane_title == "Approved" and cards and not hidden and all(c[3] for c in cards):   # the first by (rank, order); no rank sorts last
        ranked = []
        for key, uuid, folder, found in cards:
            p = priority(os.path.join(folder, "index.md"), found[2])
            rank = p[1] if p else None
            ranked.append(((rank is None, rank or 0.0, key, uuid), uuid))
        top = min(ranked)[1]   # leased or not: the next never takes its place
    for _, uuid, folder, found in cards:
        if found is None:
            unread(os.path.join(folder, "index.md"), uuid, lane_title)
        else:
            sweep(uuid, folder, found, lane_title, lane_title != "Approved" or uuid == top)
    for path in hidden:
        unread(path, "-" if path == lane else os.path.basename(os.path.dirname(path)), lane_title)
for path in blocked:
    unread(path)
EOF
[ -n "$LEASE_OK" ] || exit 1
