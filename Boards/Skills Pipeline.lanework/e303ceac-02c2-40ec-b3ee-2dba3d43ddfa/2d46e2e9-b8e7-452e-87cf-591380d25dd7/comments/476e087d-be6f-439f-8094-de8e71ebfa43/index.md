---
schema: 1
kind: comment
created:  {at: 2026-12-06T10:58:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T10:58:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build as the body stands, one sonnet worker on a branch cut from `main`, opus adversarial review; the five tests are proved harmless by three runs against the base, each with a control**

- **Scope**: right as written, nothing added or dropped. Read against `main` at `58c64a2f`:
  - The faults stand: `compact_fm` called directly still drops the stray line, joins `"a rank: 3"`, keeps one of two `text` keys, and writes `["a: b", "c"]`.
  - One table row is off and needs no body change: `- %x` is written `0` today, not quoted. The case asserts the key's bytes.
  - [The comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) hides a key by blanking its span name in `hide_commented`, every span of that name. Same means here: that Back if is not fired.
- **Where**: `skills/lanework/scripts/lib.sh` between `frontmatter_of` and the `union_labels` comment block, nothing else in the file. `docs/scripts/lanework.md`: the `compact_fm` row alone, not the `python3` bullet under the table. `tests/smoke.sh`: one contiguous block at the tail of `sec_lease`, the `found-board.sh` case and the pins included (its `scope.sh` row already names `lease`). No new section, no `SECTIONS` or `tests/scope.sh` edit. The `guide-floor` branch touches none of these lines.
- **Already covered, not redone**:
  - The restamp card: `modified` and `claimed` are replaced whole before compaction. No case on those two keys.
  - The comment card: a key with a comment inside is hidden already. The new tests read only keys it left, and `uncomment` and `hide_commented` keep their behavior. No comment cases.
  - `heal-board.py`, `lease.sh`, `found-board.sh`, `union_labels`: untouched.
- **Split and order**: one worker. Never beside [the label-card drop](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) or [file-card and UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8). Lands before `guide-floor` rebases.
- **Tier**: sonnet
- **Review**: adversarial, opus. Attack:
  - a false hide: every file in `tests/fixtures/app-writes/`, `a:b`, a URL, a timestamp, a `lanework://` link, quoted `"@x"` and `"x: y"`, `[]` and `{}`, a bare `-` with a block under it, `labels: # note` above a block, quoted and spaced keys, CRLF, non-ASCII;
  - a missed loss near the body's list: a tab-indented line, a key twice spelled `"text"` and `text`, twice at depth two, twice in a flow inside a block, a faulty key beside a healthy one (the healthy one still compacts);
  - the guard raising: any error inside it hides the key, and never fails the write or the lease;
  - the patched reader functions restored before `heal_layout` reads;
  - a stake whose `--name`, `--model` or session holds `: `, a trailing `:`, `%`, `@` or a backtick: the same bytes as the base;
  - the docs row against what is left.
- **Verify**:
  - **Each test alone.** The guard gives the test that hid a key (1 to 5) to its caller: no stderr, no output. All three runs below report per test.
  - **Run 1, population.** Every `index.md` under `Boards/`, `tests/` and `skills/`, working tree and every blob in history, on copies outside the repo. Per test: keys read, keys the test had something to judge (mappings, unquoted values in a collection, flow lists), keys hidden. Base and branch `compact_fm` on each file: the same count compacted, 0 files differ. Each hidden key is listed whole with libyaml's verdict; one libyaml reads is a false hide.
  - **Run 2, re-layout.** Few real keys compact today, so every collection the base reads is written again in each pinned layout: block at 2 and 4 spaces and at column 0, block-map entries, a flow wrapped over lines, strings plain or quoted as libyaml emits them. Base and branch: the same bytes, 0 hidden per test.
  - **Run 3, fuzz against ruby libyaml**, block scalars on. A hidden key that libyaml and the reader read alike, every line taken: 0. A lossy rewrite left unhidden is listed as a limit.
  - **Controls, in the same runs**: one seeded file per test and per row of the body's table, hidden by the expected test. A test with 0 keys to judge in run 1 or 2 proves nothing: say so.
  - The three outputs and the harness are attached to the build record, not committed.
  - Smoke: cases first, one commit, red on unchanged source; the pins green at both ends. While building: `tests/smoke.sh --only static,lease,compact_form,filing_defaults,board_writes,founding,label_kinds,headers`. `tests/scope.sh main` names `full` (`lib.sh`): owed on the landing branch, by the session.
  - `git diff main -- skills/lanework/scripts/heal-board.py skills/lanework/scripts/lease.sh` empty.
- **Open calls**: none
- **Back if**:
  - a false hide can be closed only by narrowing one of the body's five tests
  - a test cannot be made without a change to `heal-board.py`, `uncomment` or `hide_commented`
  - a script's own key (`claimed`, a stamp it writes) is hidden, or a plain board's bytes differ from the base's
  - `main` moves inside the `lib.sh` range above, or part 3 of [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534) lands first
  - a BLOCKING false hide stays open after round 1: the worker tier is ruled again
