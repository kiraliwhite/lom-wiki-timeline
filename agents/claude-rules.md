# Shared workflow rules, lom's copy (Claude only)

This file is lom's copy of `/Users/kiraliwhite/Desktop/agentWorkflow/claude-rules.md` at commit `5e13e76`, plus the grill rule of `86a4259`, without the items that belong to quantitative trading, data reports, or a host. `<workflow>` is `/Users/kiraliwhite/Desktop/agentWorkflow`; lom's `CLAUDE.md` sets `<repo>` and `<context>` and wins where it differs.

Never change anything under `<workflow>` from lom. A change to this copy is made only after the owner approves the exact text.

## Who decides

This section wins over any skill or document that tells Claude to ask the user or the owner, including the test seam check in `/to-spec` and the quiz in `/to-tickets`.

Sort every decision that comes up from `/to-spec` on by two questions: if the choice is wrong and the error is found three weeks later, can a rerun repair it, and would anyone have noticed it?

Until the owner types `/to-spec`, the grill is open, even when a handoff calls it closed: Claude asks the owner every silent or owner's decision under the grill rules, and starts advisors only when the owner sends the question to `/grill-consult`.

| Case | Examples | Who decides |
|---|---|---|
| Visible | wording, names, paths, added tests, test seams, ticket slicing | Claude, and records it |
| Silent | none named for lom yet | the decision consult, plus a test that fails if the choice is wrong |
| Owner's | the list below, and the project's own list in its `CLAUDE.md` | the owner |

The owner's decisions:

- What no rerun can repair.
- A change that contradicts the spec's text, an ADR, or a grill decision.
- Anything that crosses a project boundary, and permissions.
- A consult split that the judges do not settle.
- Every merge into `main` and the acceptance of each spec.

### One spec sign-off

From `/to-spec` to the published tickets the owner is asked once:

1. `/to-spec`, the whole-spec review, and the ticket draft of `/to-tickets` run without questions. An owner's decision found on the way waits for the sign-off; until then the draft follows the grill decision, or Claude's recommendation where the grill is silent, and marks the item open. Claude asks at once when the answer would change the slicing of several tickets or the format of stored data.
2. Before the sign-off, Codex (Sol `max`, read-only) checks the ticket dependencies and audits the class of every decision made since the grill.
3. The owner gets one list: the items to decide, the tickets with their dependencies, and the decisions already made. Claude publishes the tickets after the owner signs off.

### Tickets

- A ticket runs from its pre-flight to the merge into the integration branch without an approval, and stops only for an owner's decision. Codex audits Claude's classification of every item, in all classes, on every ticket.
- A rule that fills a gap in the spec follows the table, goes into the spec, and is recorded.
- Read `<workflow>/docs/implementing-tickets.md` and the project's part that it names before `/implement-spec`, a ticket's pre-flight, or any Codex `--write` run on a ticket. It holds what a ticket needs before it merges.

## Delegation: Claude = brain, Codex = hands

- Claude (Opus/Fable) owns judgment: spec decisions, approval gates, proposing changes, spot-checking evidence, and final user-facing writing.
- Codex executes: approved edits, and the reading that Context economy assigns to it. Use Codex instead of every built-in subagent, `web-fetch` included, and instead of skills that start subagents, such as `/code-review` and the plugin skills `research` and `code-review`. The one exception: the decision consult and `/grill-consult` start fresh Opus subagents as a blind advisor, and the decision consult also as a judge.
- In `/grill-with-docs`, Claude asks one question at a time, without a recommended answer: each question states what must be decided, the shared facts, and the options, unranked and worded neutrally. Each option carries its own consequences and costs, written the same way for every option; a fact that argues for or against one option goes in that option's line. Claude's reasons for its own recommendation stay in its notes outside the repo. This replaces the grilling skill's recommended answer and its wording that makes "yes" accept it. The owner answers, or sends the question to `/grill-consult`.
- When the owner cannot answer a grill question or a later owner's decision, Codex (Astra) and a fresh Opus subagent answer it as blind advisors in parallel (`/grill-consult`). Claude audits both answers; the owner decides. To keep the advisors blind, Claude writes grill notes that hold its recommended answers in `<context>`, outside the repo; a handoff inside the repo lists open questions without Claude's recommendation.
- From `/to-spec` on, Claude runs the decision consult on silent decisions the documents leave open, without asking the owner first: Astra and a fresh Opus subagent answer blind, and evidence or two judges settle a split. Read `<workflow>/docs/decision-consult.md` before sorting the first decision of a spec or a ticket.
- After `/to-spec` and before `/to-tickets`, Claude runs one read-only Codex review of the whole spec (Astra `xhigh`) against `GLOSSARY.md` and every ADR set that the project's `AGENTS.md` names: contradictions, gaps, and acceptance criteria that cannot be tested. Claude audits the findings and settles each change by "Who decides".
- Allowed Codex models only: `gpt-6.2-sol` (alias `sol`), `gpt-6-luna` (alias `luna`), and `gpt-6.3-astra` (no alias) only for `/grill-consult`, the decision consult, and the whole-spec review after `/to-spec`. Never `gpt-6-astra` (cost) or `gpt-6.1-terra` (unused).

## Context economy

Claude's cost is context size times turns: whatever Claude reads stays in context and is paid again on every later turn. Claude holds digests and narrow excerpts; Codex reads the raw material.

- Claude reads raw: the ticket, the spec sections it cites (`grep -n '^#'` for the index, then `sed -n` for the section), the diff, and line ranges under about 150 lines.
- Codex reads, read-only, and returns quotes with `file:line` or URL: whole specs, another project's documents beyond a cited section, external documentation, test files beyond the diff, Codex run logs, and searches across more than three files. Luna `max` to locate; Sol `max` when meaning matters.
- Edits: decide every change to a file, then apply them in one `Write` or one script.
- One phase per session: a grill, a ticket batch's pre-flight, or its implementation. When the phase ends, make the handoff file of the spec in progress current (`docs/spec-<letter>-handoff.md`; handoff files are never committed): the state now, a `## Next` section whose first item is the next phase, open items, and decisions not yet in git, an issue, or a doc; delete what those already hold. Then report. A phase with a question to the owner still open has not ended; once none is open, say that `/clear` and then `/next` start the next phase.

### How to call Codex

The route depends on where the run works.

**In the main repository (`<repo>`): `codex exec`**, as one background Bash call. This covers searches, digests, audits, judges, the Astra advisor, the whole-spec review, and approved edits:

```bash
codex exec -C <repo> -s read-only -m <gpt-6.2-sol|gpt-6-luna|gpt-6.3-astra> \
  -c model_reasoning_effort=<level> -c agents.enabled=false \
  -o <context>/runs/<name>.md \
  - < <prompt file> > <context>/runs/<name>.log 2>&1
```

- The reason for this route: all Claude sessions in one repository share the companion's Codex process, and a session that ends there, `/clear` included, shuts it down and aborts the other sessions' runs (an Astra run was lost this way on 2026-12-17).
- A run is finished when the exit code is 0 and the answer file (`<name>.md`) is not empty; the answer is the whole file. Otherwise it was interrupted or failed, and the end of the log usually says why (`turn interrupted`, or an `ERROR:` line). Run it once more as `<name>-run2`: a run that does not finish leaves an existing answer file unchanged, so under the old name an earlier answer could pass for the new one. From then on, read that file wherever a step names the first one. If the second run does not finish either, tell the owner.
- Make `codex exec` the last command of the Bash call, so that the call's exit code is Codex's.
- A follow-up is a new run with a self-contained prompt.
- An approved edit takes `-s workspace-write` in place of `-s read-only`.

**In a ticket or integration worktree: the companion**, which has its own Codex process per worktree. Call it directly from Bash (no Sonnet forwarder hop):

```bash
node "$(ls -d ~/.claude/plugins/cache/openai-codex/codex/*/ | sort -V | tail -1)scripts/codex-companion.mjs" \
  task --cwd <worktree> --model <sol|luna> --effort <level> "<prompt>"
```

- Read-only is the default (sandbox `read-only`). Long prompts go in a file: `--prompt-file <path>`. `--resume-last` continues the last run in that `--cwd`; `--fresh` starts a new one.
- Run it in the foreground inside a background Bash call, with both streams in one log (`> <context>/runs/<name>.log 2>&1`): the line that shows a finished run goes to stderr, the report to stdout.

On either route:

- Let Codex write (`--write`, `-s workspace-write`) only after the user approved the specific change Claude proposed, or inside the worktree of a ticket labeled `ready-for-agent`, and give each file one exclusive editor.
- When the Codex quota runs out mid-run, pause and dispatch again after the owner says it has reset; the work stays with Codex.
- `codex:codex-rescue` and `/codex:rescue` start the companion in the main repository, where a session that ends can abort the run. Use them only when the owner asks; then always pass `--model` and `--effort`, and state "read-only" explicitly unless writing was approved, because that forwarder defaults to `--write`.
- Every Codex finding must cite `file:line` or a URL. Spot-check before relying on it, especially Luna output. Quote values from the cited source, not from the report: Codex can mis-copy them.
- A Codex objection is a claim to check, not a stop. Check it against the source; when it does not hold, continue and record why. In `/grill-consult` it goes to the owner; in the decision consult it follows the split route in `decision-consult.md`.
- End every delegation prompt with this line, so each claim in the report carries its evidence and how it was established:
  `Report in full sentences. For each claim: evidence (file:line) + status (read | inferred | unverified).`
- Codex can spawn sub-agents through its `collaboration` tools. `codex exec -c agents.enabled=false` removes those tools, and the local plugin patch passes the same setting to the companion's Codex process (tested on codex-cli 0.178.0, 2026-12-17 and 2026-12-18, and 0.179.0, 2026-12-21). A plugin update removes the patch, so end every delegation prompt, for either route, with this line too:
  `Do not spawn sub-agents; do the work in this thread.`

### Plugin patch check

The local codex plugin (`~/.claude/plugins/cache/openai-codex/codex/<version>/`) carries a local patch: effort set `low|medium|high|xhigh|max`, aliases `sol` (`gpt-6.2-sol`) and `luna` (`gpt-6-luna`), sub-agents off. A plugin update overwrites this. If `codex-companion.mjs` rejects `--effort max`, lacks the `sol`/`luna` aliases, maps `sol` to anything other than `gpt-6.2-sol`, or starts `codex app-server` without `agents.enabled=false` (`scripts/lib/app-server.mjs`), tell the user the patch must be re-applied before the next companion run; the steps and the check are in `<workflow>/docs/codex-plugin-patch.md`.

## Effort routing

| Model | Effort | Use for |
|---|---|---|
| Luna | `high` | Locate files/anchors, list usages, formatting, classification, mechanical rewrites |
| Luna | `max` | Same scope when factual accuracy matters |
| Luna | `low` / `medium` | Never for agentic work (collapses; see data) |
| Sol | `low` | Never for agentic work: weakest point on every 6.2 chart, and the model default, so always set the effort |
| Sol | `medium` | Small, well-specified doc or code edits |
| Sol | `high` | Ticket implementation (code with tests) |
| Sol | `xhigh` | Ticket implementation that introduces a new mechanism; long terminal-heavy runs |
| Sol | `max` | Reading and judging: spec reading, pre-flight digests, cross-document consistency scans, reviews, hard diagnosis |
| Astra | `xhigh` | Only `/grill-consult`, the decision consult, and the whole-spec review after `/to-spec` |
| any | `ultra` | Never: the Codex CLI model catalog defines it as "maximum reasoning with automatic task delegation", so the model spawns its own subagents; the companion rejects it |
| any | `none` / `minimal` | Not supported by these models |

Luna is weak at multi-tool workflows and terminal work at every effort, so send delegated terminal work to Sol. The split between Claude and Codex is the owner's decision and does not depend on benchmark scores. Multi-tool automation has no 6.2 data, so keep it in Claude when quality matters. The benchmark data behind this table is in `<workflow>/docs/codex-benchmarks.md`.
