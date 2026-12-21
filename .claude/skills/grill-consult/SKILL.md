---
name: grill-consult
description: Send open questions the owner cannot answer, from a grill or a later owner's decision, to two blind advisors in parallel (Codex Astra and a fresh Opus subagent), audit both answers against a rubric, and return each question's agreed rules, additions, and splits for the owner's decision.
disable-model-invocation: true
---

# Grill consult

`<repo>` and `<context>` are set in the project's `CLAUDE.md`.

Run when the owner names open questions they cannot answer, in a grill or among the later owner's decisions, for example `/grill-consult Q2 Q4` or `/grill-consult 5`. Two advisors answer blind and in parallel, Astra and a fresh Opus subagent; Claude audits both; the owner decides every question, whether the advisors agree or split. Each proposal the owner accepts becomes the owner's answer to that question.

Claude holds no position of its own: it framed the question and grades the answers, and in Onchain's #38 (A19, A29) its recommendation matched Astra's while the owner chose Opus's proposal.

## 1. Group

Read the named questions from the message that asked them (in a grill, the current round). Two questions are **coupled** when the answer to one narrows the valid answers to the other (they were asked together, so neither is a prerequisite of the other). Coupled questions share one brief; every other question gets its own.

Done when every named question sits in exactly one brief.

## 2. Write each brief

Path: `<context>/prompts/consult-<YYYYMMDD>-<qids>.md`.

Fill every field:

```
Decision: <what must be decided, one sentence per question>
Context: <the spec, ADR, and GLOSSARY passages that bear on it, as file:line pointers plus short quotes>
Decided so far: <every decision already settled, one line each, conclusion only: in a grill, this session's; in a later phase, the grill notes', the ADRs', and this session's>
Constraints: <ADRs and project boundaries the answer must respect>
Owner's doubt: <where the owner is stuck, in their words>
Known options: <options from the question body, unranked>
```

Keep the brief **blind**: Claude's recommended answer and any ranking of the options stay out, so the advisors answer independently and the comparison in step 4 carries information. Write settled decisions into the brief itself: grill notes can hold Claude's recommendations on items still open. Codex cannot reach GitHub; point at the saved issue copies in `<context>/issue-N.md`, refreshing a copy with `gh issue view` when it is missing or stale.

The brief gives the advisors no role or persona; it states the decision, the evidence, and the answer format.

Files that hold Claude's recommended answers or option rankings (working notes, briefs, run outputs) live in `<context>/`, outside the repository, so a search of the repository cannot surface them. When such a file sits inside the repository, including notes handed over from an earlier session, ask the owner to move it into `<context>` before the first run.

Append this block verbatim:

```
Answer each decision with these sections:
1. Proposal: one sentence.
2. Kind: reasoned (decidable from the documents and domain knowledge) or empirical (only data settles it). For empirical, give a defensible default, the tunable it becomes, and the metric and data that would settle it.
3. Alternatives: at least two, each with the reason it loses.
4. Evidence: every claim with its source (file:line, or URL for an external source) and status (read | inferred | unverified).
5. Fails when: the conditions under which the proposal would be wrong.
6. Test: the smallest test or data check that fails if the proposal is wrong, with its inputs and expected result.
7. Plain version: two or three sentences a non-specialist owner can judge.

Rules: read-only; the whole answer goes in your final message. Outside this repository, read only the files this brief names. Choose and state your assumptions instead of stopping to ask. The known options are a starting point: combine, change, or replace them when the evidence supports it, and say so when a fact in this brief is wrong. The shell has no network; use your built-in web tool for external sources, preferring primary ones (papers, exchange or API docs).

Report in full sentences. For each claim: evidence (file:line) + status (read | inferred | unverified).
Do not spawn sub-agents; do the work in this thread.
```

Done when every field is filled, the brief reads without this conversation, and no file holding Claude's recommendations sits inside the repository.

## 3. Run

Start both advisors on every brief, all briefs in parallel:

- **Astra**: one background Bash call:

  ```bash
  codex exec -C <repo> -s read-only -m gpt-6.3-astra \
    -c model_reasoning_effort=xhigh -c agents.enabled=false \
    -o <context>/runs/consult-<same name>-astra.md \
    - < <brief> > <context>/runs/consult-<same name>-astra.log 2>&1
  ```

  `claude-rules.md`, "How to call Codex", says why this is not a plugin run, when the run is finished, and how to repeat it.

- **Opus**: one `Agent` call, `subagent_type: general-purpose`, `model: opus`, `effort: xhigh`, `run_in_background: true`. Prompt: the brief's path, then "Read the brief and only the files it names. Change no file. Your final message is the answer." The background agent returns that message as the `message` input of its last `SubagentHandback` call in the task output JSONL; extract it with a script, never by reading the file, and save it to `<context>/runs/consult-<same name>-opus.md`. When the script finds no such message, make the call once more; if the second run also has none, tell the owner.

Done when every brief has both answers saved: Astra's from a finished run, Opus's in its `-opus.md` file.

## 4. Audit

Grade each answer, Astra's and Opus's, on every rubric item, pass or fail, with a one-line reason:

- **R1 Fit**: respects every item in the brief's Constraints field, every ADR, `GLOSSARY.md` term, and project boundary, and the domain rules in the project's `AGENTS.md`. Spot-check each cited file:line.
- **R2 Alternatives**: at least two, each with the reason it loses.
- **R3 Evidence**: every claim carries a source and a status.
- **R4 Fails when**: concrete failure conditions.
- **R5 Kind**: the reasoned or empirical call is right; an empirical answer carries the default, the tunable, and the settling metric.
- **R6 Scope**: answers the decision asked and stops there. A point that answers another question moves to that question and leaves this grade untouched.
- **R7 Plain**: the owner can judge it without a quant background.
- **R8 Test**: names a check, with inputs and expected result, that would fail if the proposal were wrong.

Then compare the two answers rule by rule: the option each picks, and each sub-rule, printed format, and Test item. Two answers that pick the same option can still differ on a sub-rule (in Onchain's #36 such a split inside J6 went unnoticed until the review). Put every point of either answer in one class:

- **Agreed**: both answers hold it.
- **Split**: the two answers state contradicting rules on it. When a check tells them apart (a reading of code or documents, a query, a measurement), run it before step 6; the point becomes **Settled** by the result, and only a part the result leaves open stays split.
- **Addition**: one answer raises it, and the other says nothing against it.
- **Moved**: it answers another question; it goes to that question.

Done when every answer has eight grades, every point of both answers sits in one class, and every split a check can tell apart has its result.

## 5. Redo once

For each answer with a failed item, run its advisor once more with a new brief: the original brief, then that advisor's previous answer, then the failed items with their reasons. Astra: the step 3 command, which always starts a new thread, with `-redo-astra` in place of `-astra` in both file names. Opus: a new `Agent` call as in step 3. Grade the redo as in step 4.

Done when every answer passes or has had its one redo.

## 6. Present

Keep one question open at a time: present a result once no other question awaits the owner's answer, and ask the next question once the owner has answered the result. In EV's Spec A grill on 2026-12-14, a result, a corrected re-ask, and two new questions waited at once.

Per question, in this order:

- Agreed: the option and the rules both answers hold, in one line, with Kind.
- Settled: each split a check decided, with the check and its result.
- Split: each point still split, each position quoted from its advisor's saved answer (`-astra.md`, `-opus.md`) and labeled Astra or Opus. A quote keeps each rule under its own advisor's name: in EV's Spec A grill on 2026-12-14 a paraphrase put Opus's mitigation under Astra's label, and the owner chose by that label.
- Additions: each in one line, labeled with the advisor that raised it.
- Moved: each point, with the question it now belongs to.
- Rubric: all pass, or each advisor's items still failing after the redo.
- Plain version, key evidence, and Fails when; on a split, each advisor's.

The owner answers each question with yes or no, accepts or drops the additions in one answer that names any exceptions, and picks a position on each split. The owner's answer becomes the answer to that question; a no returns the question, with the owner's reason, to the phase that asked it.

Done when every named question has the owner's answer.
