# Reviewer raw output (796fa76d, fix-wrong-key at bbfada41)

Paths replaced by <scratch>. base = 2daf11cb, wt = bbfada41.

## r1: file-card.sh and file-ticket.sh into a lane with a commented card-defaults (rc, labels' first line, stderr head), then the app's reading (ruby libyaml 0.2.1)

```
base	ownline-bar	card rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/85c0f478-8dd5-4036-9930-35c1b13041d5: unreadable lane: expect	ticket rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/85c0f478-8dd5-4036-99
base	sameline-bar	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	bar-nospace	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	ownline-gt-in-entry	card rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/85c0f478-8dd5-4036-9930-35c1b13041d5: unreadable lane: expect	ticket rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/85c0f478-8dd5-4036-99
base	dash-text-comment	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	tab-before-hash	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	comment-lines-between	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	quoted-hash	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	word-hash	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	plain-cont	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	plain-cont2	card rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/85c0f478-8dd5-4036-9930-35c1b13041d5: unreadable lane: expect	ticket rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/85c0f478-8dd5-4036-99
base	key-twice	card rc=0 labels: [{text: "zzz", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}] | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	labels-note	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	flow-colon-cut	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	empty-then-comment	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	seq-in-seq	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	ownline-bar	card rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d-15bb1a0c8ca0: unreadable lane: card-def	ticket rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d
wt	sameline-bar	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	bar-nospace	card rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d-15bb1a0c8ca0: unreadable lane: card-def	ticket rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d
wt	ownline-gt-in-entry	card rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d-15bb1a0c8ca0: unreadable lane: card-def	ticket rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d
wt	dash-text-comment	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	tab-before-hash	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	comment-lines-between	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	quoted-hash	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	word-hash	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	plain-cont	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	plain-cont2	card rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d-15bb1a0c8ca0: unreadable lane: expected	ticket rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d
wt	key-twice	card rc=0 labels: [{text: "zzz", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}] | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	labels-note	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	flow-colon-cut	card rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d-15bb1a0c8ca0: unreadable lane: card-def	ticket rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/4aa45b05-f5e0-441d-b43d
wt	empty-then-comment	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	seq-in-seq	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
ownline-bar	{"card-defaults":{"labels":["real","b"],"note":"text # x\nmore\n"}}
sameline-bar	{"card-defaults":{"labels":["real","b"],"note":"text # x\nmore\n"}}
bar-nospace	{"card-defaults":{"labels":["real","b"],"note":"text # x\nmore\n"}}
ownline-gt-in-entry	{"card-defaults":{"labels":["real",{"text":"b","note":"t # x u\n"}]}}
dash-text-comment	{"card-defaults":{"labels":["real",{"text":"b","kind":{"type":"text"}}]}}
tab-before-hash	{"card-defaults":{"labels":["real","b"]}}
comment-lines-between	{"card-defaults":{"labels":["real","b"]}}
quoted-hash	{"card-defaults":{"labels":["real","b"],"note":"x # y z"}}
word-hash	{"card-defaults":{"labels":["real","b"],"note":"a#b"}}
plain-cont	{"card-defaults":{"labels":["real","b"],"note":"a long value"}}
plain-cont2	{"card-defaults":{"labels":["real","b"],"note":"a long \"q"}}
key-twice	{"card-defaults":{"labels":["zzz"]}}
labels-note	{"card-defaults":{"labels":["real","b"]}}
flow-colon-cut	REFUSED (<unknown>): did not find expected ',' or '}' while parsing a flow mapping at li
empty-then-comment	{"card-defaults":{"labels":["real","b"]}}
seq-in-seq	{"card-defaults":{"labels":["real","b"],"x":[["a","b"]]}}
```

## r3: label-card.sh on commented labels values, output with the modified line taken out, base vs branch

```
L1 same: rc=0
L2 same: rc=0
L3 same: rc=0
L4 same: rc=0
L5 same: rc=0
L6 same: rc=0
L7 same: rc=0
L10 same: rc=0
L11 same: rc=1
== L12 DIFFERS
cat: illegal option -- A
usage: cat [-belnstuv] [file ...]
== L13 DIFFERS
cat: illegal option -- A
usage: cat [-belnstuv] [file ...]
== L14 DIFFERS
cat: illegal option -- A
usage: cat [-belnstuv] [file ...]
== L15 DIFFERS
cat: illegal option -- A
usage: cat [-belnstuv] [file ...]
-- L12 diff base -> branch
6c6
< labels:
---
> labels: #why
-- L13 diff base -> branch
6,7c6,9
< labels: [{text: a, kind: {type: text}},#why
<   {text: b, kind: {type: text}}]
---
> labels: #why
>   - {text: "a", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}
>   - {text: "b", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}
>   - {text: "newone", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}
11c13
< rc=1
---
> rc=0
-- L14 diff base -> branch
7,8c7
<   # inside
<   - {text: "a", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}, note: "| has more"}
---
>   - {text: "a", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}, note: "| has"}
-- L15 diff base -> branch
7,9c7,11
<   # inside
<   - {text: "a", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}, note: "|#c has more"}
<   - {text: "newone", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}
---
>   - text: a
>     note: |#c
>       has # inside
>       more
>     kind: {type: text}
13c15
< rc=0
---
> rc=1
```

## r4: compact_fm (the lease's compaction) on values the guard must catch; ruby reads orig, base and branch output

```
tab	base rewritten CHANGED:{"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","# why tint":"x"}}	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
crlf	base rewritten CHANGED:{"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","# why tint":"x"}}	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
mixed-cr	base rewritten CHANGED:{"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","# why\r tint":"x"}}	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
openquote	base kept same-read	branch kept same-read	app: REFUSED (<unknown>): found unexpected end of stream while scanning a
twice	base kept same-read	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
quotedkey	base rewritten CHANGED:{"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","# why tint":"x"}}	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
spacedkey	base rewritten CHANGED:{"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","# why tint":"x"}}	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
afterclose	base kept same-read	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":["a","b"],"tint":"x"}}
afterquote	base kept same-read	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"s","tint":"x"}}
plaincont	base kept same-read	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star \"x","tint":"x"}}
blockmap	base rewritten same-read	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
blockmap-commentline	base kept same-read	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
nocomment	base rewritten same-read	branch rewritten same-read	app: {"schema":1,"kind":"card","title":"t","icon":{"glyph":"star","tint":"x"}}
dash-hash-word	base rewritten same-read	branch rewritten same-read	app: {"schema":1,"kind":"card","title":"t","tags":["a#b","c"]}
flow-hash-word	base rewritten same-read	branch rewritten same-read	app: {"schema":1,"kind":"card","title":"t","tags":["a#b","c"]}
barnospace	base kept same-read	branch kept same-read	app: {"schema":1,"kind":"card","title":"t","tags":["t # u\n","c"]}
```
