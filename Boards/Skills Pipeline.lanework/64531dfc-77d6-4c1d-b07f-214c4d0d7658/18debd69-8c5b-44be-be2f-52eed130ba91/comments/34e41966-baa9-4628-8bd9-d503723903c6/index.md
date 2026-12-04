---
schema: 1
kind: comment
in-reply-to: c7d4e9d7-7515-41b9-ba87-7be15f037e54
created:  {at: 2026-12-04T11:56:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:56:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**The choice is which of the app's two repair tools the skill's repair script should copy when a file starts with an invisible marker.**

- **The marker**: some editors put three invisible bytes, a byte-order mark, at the very start of a text file. Windows Notepad is the usual source.
- **What happens today**: the app will not load a card or lane file that starts with the marker. The repair script that ships inside each board also leaves such a file alone. The repair built into the app ignores the marker and repairs the file anyway. So the app's own two repair tools disagree with each other.
- **Where the skill stands**: the skill's repair script ignores the marker too. On a board with a marked file it can therefore write different text than the board's own repair script writes, which the two are meant never to do.
- **Why now**: the proposal on this card changes the skill to leave a marked file alone. That is only right if the board's script is the one to copy.
- **Follow**: build it now. The skill matches the board's script, and the two give the same result on every board. If the app later decides to read through the marker everywhere, the skill changes back.
- **Wait**: build nothing yet. The mismatch stays until the app settles which of its own two tools is right, and then the skill copies the winner once.
- **How often it matters**: only on a board that holds a file saved with the marker, which is rare.
