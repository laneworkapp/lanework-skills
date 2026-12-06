# Companion sessions

Other sessions (sweeps, /loop runners, watches, fixers) work the same board concurrently.

- **The lease is the claim** (`lanework/references/lease.md`; `lanework/scripts/lease.sh list <board>`). A live lease from another session: that card is theirs. Don't double-dispatch, even if an earlier owner comment called for the work. A lapsed one: take it over as `lanework/references/lease.md` § Calls says.
  - Who stakes: `team.md` § Roster. A plan says what, never who (`writing.md` § START).
- **Attribute before alleging.** A surprising commit or move has an author: read commit trailers, `by` stamps (session identity), companion leases, and the board's `.log/<UTC day>.log` when it logs (`grep ' card.move '`; `by=owner` = no stamp) first. A "fabricated commit" has turned out to be a concurrent session's owner-ruled landing.
- **Relay, don't engage** on a companion-owned card = don't take over its work: forward card, lane and gist via SendMessage if reachable. Reply only on what you own.
  - **Never leave the owner unanswered.** Owner comment on that card + companion unreachable → reply on the card: an answer `in-reply-to` the owner's comment, or the ruling folded into the body, saying it was answered from the record.
  - Chat gets one line on what arrived. Never the answer itself, never a question that belongs on the card (`writing.md` § When to ask).
- **Stamp your own `by.name`** (`team.md` § Roster), never another session's name.
