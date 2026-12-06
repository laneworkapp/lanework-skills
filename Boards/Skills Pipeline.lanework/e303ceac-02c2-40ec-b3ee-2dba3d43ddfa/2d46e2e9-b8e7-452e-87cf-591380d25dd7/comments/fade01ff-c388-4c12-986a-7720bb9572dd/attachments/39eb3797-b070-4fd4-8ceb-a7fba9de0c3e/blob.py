"""Shapes the app and the guide write that a false hide would catch: each must be hidden by no test, and compact_fm's result must match the base's."""
import sys, os, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import harness as h
base, branch = sys.argv[1], sys.argv[2]
ctx = h.Ctx(base, branch)
SHAPES = [
 ("colon-no-space", "labels:\n  - a:b\n  - c\n"),
 ("url", "labels:\n  - http://example.com/x\n  - c\n"),
 ("timestamp", "waiting:\n  for: anyone\n  since: 2026-12-06T10:58:21Z\n  comment: 868f92a0-0f9a-4f3f-87f8-29ac28a0a0cc\n"),
 ("lanework-link", "refs:\n  - lanework://04b8692e/2d46e2e9\n  - b\n"),
 ("quoted-at", "labels:\n  - \"@x\"\n  - '@y'\n"),
 ("quoted-colon-space", "labels:\n  - \"x: y\"\n  - 'p: q'\n"),
 ("empty-flow", "a: []\nb: {}\n"),
 ("empty-flow-in-list", "labels:\n  - []\n  - {}\n"),
 ("bare-dash-block", "labels:\n  -\n    text: a\n    rank: 1\n  - b\n"),
 ("key-comment-above-block", "labels: # note\n  - {text: a}\n  - {text: b}\n"),
 ("quoted-keys", "\"my key\":\n  \"a b\": 1\n  'c d': 2\n"),
 ("spaced-key", "my key:\n  a: 1\n  b: 2\n"),
 ("non-ascii", "labels:\n  - {text: \"Zażółć gęślą\", rank: 1}\n  - {text: \"日本語: テスト\"}\n"),
 ("deep-map", "config:\n  show-card-body: 3\n  labels:\n    - {text: a, kind: {type: priority, text: Priority, icon: {glyph: flag}}}\n    - {text: b}\n"),
 ("ask-block", "ask:\n  question: Which one?\n  options:\n    - {label: Yes, text: Do it}\n    - {label: No, text: Stop}\n"),
 ("hash-in-word", "labels:\n  - a#b\n  - \"a #b\"\n"),
 ("trailing-colon-quoted", "labels:\n  - \"x:\"\n  - y\n"),
 ("wrapped-plain", "labels:\n  - foo\n    bar baz\n  - c\n"),
 ("flow-list-quoted-pair", "tags: [\"a: b\", c]\n"),
 ("flow-map-value-colon-nospace", "icon: {glyph: a:b, tint: c}\n"),
 ("percent-mid", "labels:\n  - 100%\n  - a%b\n"),
 ("at-mid", "labels:\n  - me@x.com\n  - b\n"),
 ("backtick-mid", "labels:\n  - a`b\n  - c\n"),
]
w = tempfile.mkdtemp(prefix="vs-")
bad = 0
for crlf in (False, True):
    for name, text in SHAPES:
        for kind in ("", "tail"):
            body = h.CARD_HEAD + text + h.CARD_TAIL
            doc = "---\n" + body + "---\nBody.\n"
            if crlf: doc = doc.replace("\n", "\r\n")
            p = h.write(w, "v.md", doc.replace("\r\n", "\r\n") if crlf else doc)
            open(p, "wb").write(doc.encode("utf-8"))
            rb = h.run_one(ctx, p, False); rr = h.run_one(ctx, p, True)
            hid = rr[2] if rr[0] == "ok" else rr
            same = (rb[0], rb[1]) == (rr[0], rr[1])
            ok = same and not hid
            bad += not ok
            if kind == "" or not ok:
                print("%-4s %-30s hidden=%s base==branch=%s base-compacted=%s %s" % ("CRLF" if crlf else "LF", name, hid, same, rb[1] is not None, "" if ok else "<-- FALSE HIDE / DIFF"))
            break
print("shapes %d x 2 line-ends, failures %d" % (len(SHAPES), bad))
