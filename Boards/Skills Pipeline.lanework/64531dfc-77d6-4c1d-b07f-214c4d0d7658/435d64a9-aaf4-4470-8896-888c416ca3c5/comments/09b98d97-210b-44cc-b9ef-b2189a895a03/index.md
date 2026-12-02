---
schema: 1
kind: comment
in-reply-to: 2af76dda-2145-477f-a414-3b1bb0a094b9
created:  {at: 2026-12-02T01:37:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T01:37:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The decisions that are yours and not yet made. Four, each with what is recommended.

1. **Questions typed in the app composer.** The app will read a question only from the `ask` key. A person typing a question in the composer writes no key, so it gets no buttons. Either the composer gets a control that writes the key, or typed questions simply have no buttons. Recommended: a composer control, later; until then typed questions are plain comments. The ask at the top of this card is this one.

2. **The handle in the body.** The key now says who is asked (`for: anyone`). You ruled that a handle is a required part of a question. Either the key alone meets that, or the body must still open with `@anyone` or the person. Recommended: the key is what counts, and the skill scripts still open the body with the handle as an ordinary mention, so the person is notified.

3. **Two new pieces of app interface.** The app must draw each option text itself, since it is no longer in the body. And a question whose key is malformed gets a "malformed question" marker. Both need your yes on the app side, and how they look is yours.

4. **Release order.** 0.13.0 either ships now with the old rule restored, [Every ask leads with a handle again: revert the handle-free default](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9809ff82-d5fb-4582-b517-3d0454b653a5), and the new format follows in the next release. Or 0.13.0 waits until the app reads the key. Recommended: ship now.

Not a decision, but waiting on you all the same: the app work has no card on the app Pipeline board yet, and three cards here sit in Proposed for review.
