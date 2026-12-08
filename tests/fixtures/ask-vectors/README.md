# The `ask` conformance vectors

Copied unchanged from the Lanework app repository, `Schema/1/ask-vectors/` (`accept/`, `reject/`, `expected.json`), at app commit `a9e0488fc`. The spec they test is that repository's `Schema/1/ASK.md`. Never edit these files: re-copy the folder when the app changes them, and keep skills-only cases out of it.

`tests/smoke.sh` (section `lint_ask`) runs every vector through `skills/work/scripts/lint-ask.sh`: an `accept` vector prints no `ask-*` code, a `reject` vector prints exactly the set of codes `expected.json` names. `schema-fails` is the app validators' own column and is not checked here.

Where the app checkout sits beside this repository, the same section fails when these files differ from the app's, or when the app's validator is at another version than the one `ask-key.py` was transcribed from. Elsewhere, CI included, it prints a skip line.
