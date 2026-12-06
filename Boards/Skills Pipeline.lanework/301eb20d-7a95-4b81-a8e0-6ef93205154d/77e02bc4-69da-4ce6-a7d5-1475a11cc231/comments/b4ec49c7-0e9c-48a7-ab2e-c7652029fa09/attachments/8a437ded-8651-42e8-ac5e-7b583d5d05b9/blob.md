# Measured on main (4cbe68b5), no git, no driver

`parse_value` and `merge_doc` of `skills/merge/scripts/lanework-merge.py` called directly; YAML = PyYAML 6.0.3 on libyaml. Merge cases: base `labels: [x]`, ours `labels: [x, o]`, theirs later and as written below.

| theirs, as written | YAML reads | the merge writes today |
|---|---|---|
| `labels: [a: b, x]` | `[{a: b}, x]` | `labels: ["x", "o", "a: b"]` |
| `labels: ["a": b, x]` | `[{a: b}, x]` | `labels: ["x", "o", "a", ": b"]` |
| `labels: \|` over `a`, `b` | a string | `labels: ["o"]` |
| `labels:` over `- &a x`, `- !!str y`, `- *a` | `[x, y, x]` | `labels: ["o", "&a x", "!!str y", "*a"]` |
| `labels: &l [x, t]` | `[x, t]` | `labels: ["o"]` |
| `labels: [x, t] junk` | refused | `labels: ["x", "o", "t"]` |
| `labels:` over `- \|` then `- x` | `["", x]` | `labels: ["x", "o", "\|"]` |
| `labels: [{"text":#why` then `a}, x]` | `[{text: a}, x]` | `labels: ["x", "o", {text: "#why a"}]` |
| board `config:` over `a: 1`, `n: \|`, `t: 3` | `n` empty | `config: {a: 1, o: 2, n: "\|", t: 3}` |
| board `config:` over `a: &x 1`, `t: *x` | `{a: 1, t: 1}` | `config: {a: "&x 1", o: 2, t: "*x"}` |

No loss line in any row.

`parse_value` alone:

| written | YAML reads | reader today |
|---|---|---|
| `l: "a" b` | refused | `a" ` |
| `l: ["a":b]` | `[{a: b}]` | `['a', ':b']` |
| `title: \|` over `one` | `one` | `\| one` (shown in the loss line) |
| `title: say` then `  "x # y"` | `say "x` | `say "x # y"`; the loss line shows `say "x` |
| `title: [a` on both sides | refused | `ValueError`, not caught in `merge_doc`: the driver leaves the whole file a conflict |

Refused already, by the unread-line rule: a block scalar with text under it inside a list or mapping; a plain value over several lines inside a list or mapping; text after a closer inside `{…}`.
