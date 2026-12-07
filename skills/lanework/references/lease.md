# Lease

A card's `claimed` key: one session is working the card. Custom metadata (guide § Frontmatter, unknown keys): the app keeps it and draws nothing. `scripts/lease.sh` is its only writer.

```yaml
claimed:
  by: {name: claude, kind: agent, model: <model>, session: "<CLAUDE_CODE_SESSION_ID>"}
  until: 2026-11-14T15:30:00Z
```

## Holder

- **The holder is the session**: `by.session` from `CLAUDE_CODE_SESSION_ID`, never a flag. Only the session id is compared, never `by.name`, so a fixer under its lead's session passes.
- No session id → no lease. A session id holding a slash, backslash, quote, space, comma or closing brace → exit 2: a claim the script could not read back would strand.
- **Subagents never stake.**
- One machine. Across machines a lease is a hint that lapses by its `until`.
- **Remembered per board folder path.** A copy of a board is another board: its cards were never held. A board folder renamed or moved under a live lease is forgotten: once it lapses and another session takes it, the next write lands, with no **Lease lost** record.

## Timing

- **30 min** from stake or renewal. `stake` starts a detached timer, tied to the session's `CLAUDE_PID`, that renews every 15 min and stops when the lease is released or lost, or the session's process is gone. One timer per card: a session may hold any number.
- **Clock guard**: `until` missing, unreadable or over 35 min ahead of now = no lease. Staking over one posts **Lease ignored**. A past `until` is lapsed, not guarded.

## Calls

- **Check before every card write**: `lease.sh check` → `held` (a lapsed own lease renewed, a dead timer restarted), `lost`, or `never-held` (free, or another's, and never staked here: not blocked, nothing written).
- **Stake**: written, then read back after 1 s. Another session's `by` → back off. A lease this session already holds renews.
- **Takeover** of a lapsed lease this session never staked (one it staked is lost): `stake` posts the notice, waits 2 min, reads again. `until` or `by` changed → back off; unchanged → stake. A live holder's timer renews on a notice naming it. So `stake` over a lapsed lease **blocks 2 min**: give the call a timeout over that.
- **Before working**, read the thread's latest START or **Lease lost** record (`stake` prints its first line): it may point at work to keep.
- **Lapsed and still yours** (a sleep): renew and carry on.
- **Lost** (another session's `by`, or `claimed` gone, on a card this session staked): stop. One **Lease lost** record naming the work left in place (branch, directory, files touched in stake's directory), then never write that card again. The work stays; the new holder decides.
- **Release** in the holder's closing write (done, at a gate, given up): `claimed` deleted, timer stopped. Another session's claim, found before the write or during it → exit 1, memory kept, and the next lease call records the loss. `lease.sh list <board>` shows whether it lapsed; take a lapsed one with `stake`. `--force` only on the owner's word: it posts **Lease released by force**.

## Writes

- Every stake, renewal and release restamps `modified` whole, with the writer's `by`.
- A lease write lands only on the card as it read it, else it reads again. No lock is shared with the app or other writers: the race is narrowed, not closed.
- Never committed alone: a lease write rides with the holder's next board commit. A merge keeps the side with the later `modified`, as for any state.

## Exit codes

0 ok (`check`: held) · 1 refused (held by another, backed off, nothing to renew, a card outside the written form, or a write on a card with CRLF line ends) · 2 usage: no model, no session id, no `CLAUDE_PID` (`stake`), a session id with a character above, not a board, not one card with that uuid, or a card that cannot be read · 3 lost, or `renew` on another session's claim · 4 `check`: never held.

## Records

Fixed wording: the timer and the lints match on it. Never an ask, no handle.

- `**Lease lost**: session <session> no longer holds this card; session <other> does. Work left in place: branch <b>, directory <d>, files touched: <list>. This session writes this card no more.` (`<other>` is `none` when `claimed` was removed)
- `**Takeover notice**: session <taker> takes this card from session <holder> at <time> unless the lease is renewed first. It lapsed at <until>.`
- `**Lease ignored**: until <x> was over 35 minutes ahead of <now>, so the card was staked as free.` (`<x>` is `none` when `until` is missing)
- `**Lease released by force** on the owner's word: session <s> held it until <until>.`
