# Round-2 raw output (796fa76d, 404c8092 vs bbfada41)

```
base	h1	card rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10ca3527-85e4-470e-b8bd-181b17ecd4d8: unreadable lane: card-d	ticket rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10
base	h2	card rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10ca3527-85e4-470e-b8bd-181b17ecd4d8: unreadable lane: card-d	ticket rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10
base	h3	card rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10ca3527-85e4-470e-b8bd-181b17ecd4d8: unreadable lane: card-d	ticket rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10
base	h4	card rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10ca3527-85e4-470e-b8bd-181b17ecd4d8: unreadable lane: card-d	ticket rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10
base	h5	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	h6	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
base	cut	card rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/10ca3527-85e4-470e-b8bd-181b17ecd4d8: unreadable lane: card-d	ticket rc=1  | union_lane_defaults: <scratch>/r1-base/P.lanework/1
wt	h1	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	h2	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	h3	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	h4	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	h5	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	h6	card rc=0 labels: | file-card.sh: note: no .schema/bin/lanework-validate.py on the board; card not validated 	ticket rc=0 labels: | 
wt	cut	card rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/3afeceb8-f085-489f-a50b-4bc657284b4f: unreadable lane: card-def	ticket rc=1  | union_lane_defaults: <scratch>/r1-wt/P.lanework/3afec
h1	{"card-defaults":{"labels":["real","b"],"note":"a # x\nb\n"}}
h2	{"card-defaults":{"labels":["real","b"],"note":"a # x\nb"}}
h3	{"card-defaults":{"labels":["real","b"],"note":"a # x b\n"}}
h4	{"card-defaults":{"labels":["real","b"],"note":"a # x\nb\n"}}
h5	{"card-defaults":{"labels":["real","b"],"note":"a # x\nb\n"}}
h6	REFUSED (<unknown>): did not find expected comment or line break while scanning a block 
cut	REFUSED (<unknown>): did not find expected ',' or ']' while parsing a flow sequence at l
```

Fuzz seed 11: newly exit 1 = 0 (was 24 at bbfada41) over 7745 app-readable; seed 12: 0 over 7860. Byte identity: 28181 files, 825 compacted each side, 0 differ; control differ 1.
