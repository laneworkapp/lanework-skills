---
schema: 1
kind: comment
created:  {at: 2026-12-02T02:05:56Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-12-02T02:05:56Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
VERIFICATION: GREEN (full smoke not run, as instructed)

GATE: env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only static,migrate,headers,usage_guard; bash tests/check-sizes.sh; bash tests/check-refs.sh. Counts in MEASURED.

CHANGES:
- skills/migrate/scripts/migrate-asks.py: converts one board, `<board> [--dry-run] [--force]`. Python 3 standard library only. Old reading ported from AskShape.read(_:), read(_:addressedTo:), parseOption, isOptionLabel, labelSplit, tailPrefixes and MentionGrammar (tokens, code and fence exclusions, email boundary); fold = lower().
- skills/migrate/SKILL.md and references/rules.md: flow, the app-build warning in words, the find one-liner, the blocked-write command, never commits.
- .claude-plugin/plugin.json: skills list. README.md: skills table, sizes tables, install line, names. Plugin version and CHANGELOG.md untouched.
- tests/fixtures/migrate/: 26 case folders (before.md, after.md; marker files waiting, skip, odd). tests/smoke.sh: section `migrate`, 8 cases.

Validator YAML reader (the unverified point in the spec): both forms parse cleanly. Block `ask:` with indented `for:` and `options:`, each option a flow map `- {label: A, text: "..."}`, and a fully flow `ask: {for: kim, options: [{...}]}`, both give the same dict, including `for: [kim, sam]` and text holding a colon, a hash, quotes, a backslash, a leading `@`, non-ASCII and `\t` / `\u007f` / ` ` escapes. Chosen: block form as in the format card. Labels that read as bool (Yes, No) are quoted.

Design decisions where the spec left room:
- Trashed comments (any dot folder) skipped. A symlinked comment is skipped with a skip line.
- `@anyone` anywhere on line 1 counts as a question reading when there are 2+ options (the app read it for every viewer). A named handle mid-line is not read (viewer-specific); the one old reading not ported.
- `for`: contiguous opening handles (spaces or tabs between), repeats dropped; `anyone` among them collapses to `anyone`; `@kim, @sam` stops at the comma.
- Line 1 loses handles then leading spaces and tabs; a line left empty is removed. Blank collapse only where a removal made two blanks adjacent.
- CRLF: parse with CR off, kept lines keep their CR, added lines use the frontmatter's ending. BOM kept. Not UTF-8 or no frontmatter: skip line.
- `--dry-run` never refuses a dirty board: stderr note, exit 0. Refusal exit 1; usage exit 2. Label quoted only when it could read as non-string.
- Dirty test: git status of exactly the files it would rewrite, untracked included.

TESTS: 8 smoke cases: dry run writes nothing and prints the same lines; every fixture byte for byte; skip line and silent cases; board validator passes; rerun changes nothing; non-board, bad flags; dirty repo refused, dry-run note, --force; clean repo migrates. Cases cover every item in the brief. A flake found in the first ten runs (a digest that included .git, which git status refreshes) was fixed by leaving .git out.

MEASURED: smoke --only static,migrate,headers,usage_guard: 18 passed. migrate section alone, run serially: 10 of 10 smoke: 8 passed. check-sizes: 61 rows, 0 wrong. check-refs: 277 references, 0 missing. Commit 43385a48 on branch migrate-skill, not pushed. SKILL.md 426 words, rules.md 633.

PENDING: none in the build. Not done by design: full smoke, CHANGELOG.md, version bump, the board `Skill` label value `migrate` (a board write, the lead's).

CHANGELOG DRAFT: A new migrate skill converts a board's old-style questions to the new question format in one step, with a dry run first and the board checked afterwards.
