---
name: next
description: Read the handoff of the spec in progress and start its next phase.
disable-model-invocation: true
---

# Next

Start the next phase from the handoff, so that the owner types the same line after every `/clear`.

1. **Find the handoff**: `docs/spec-*-handoff.md` in the repository, the one changed last. When there is none, or two hold an unfinished `## Next`, ask the owner which work to continue.
2. **Check it against reality**: the branch and the last commits, the state of the issues it names, and any run it calls unfinished. Where they differ, reality wins: correct the handoff and say what changed.
3. **Pick the phase**: the owner's argument when there is one, such as `/next #12`, otherwise the first item under `## Next`.
4. **Say it and start**: two or three sentences in Chinese on where the work stands and what this session does, then begin without waiting for a confirmation. Two cases wait for the owner instead:
   - The phase begins with an owner's decision ("Who decides"): ask it.
   - The phase needs a skill that only the owner can type, such as `/to-spec`, `/to-tickets`, or `/implement-spec`: give the exact line to type. A grill already in progress continues without it: call the Skill tool with `grilling` and `domain-modeling`, under the grill rules of `claude-rules.md`.
5. **Stop at the end of the phase**, as "One phase per session" in `claude-rules.md` says.
