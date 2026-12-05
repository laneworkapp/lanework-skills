---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:36:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:36:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
ask:
  for: anyone
  options:
    - {label: Budget 800, text: "Tight; forces more splits"}
    - {label: Budget 1200, text: "Fits most files after the three splits"}
    - {label: Budget 1500, text: "Loose; only the largest split"}
    - {label: Recap, text: "Explain this in plain terms first"}
---
What word budget per reference file should check-sizes.sh enforce? Three files are over 2,000 words today. Default: 1,200, set after the splits land.
