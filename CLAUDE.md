# Claude Code Project Instructions

@AGENTS.md

@agents/claude-rules.md

`AGENTS.md`, imported above, holds the repository rules and is shared with Codex. This file and `agents/claude-rules.md` hold Claude-only rules. Do not move these rules into `AGENTS.md`: Codex reads that file and would misread itself as the delegator.

`agents/claude-rules.md` is lom's copy of the workflow that the owner's projects share, without the items that belong to quantitative trading, data reports, or a host. lom is the first new project on that workflow, and a web project unlike the earlier ones: it shows which parts of the workflow a project of this kind uses, and the owner adjusts the workflow after real use. When your context holds no section "Who decides", the import is off: tell the owner before any other work.

- `<repo>`: `/Users/kiraliwhite/Desktop/lom/lom-wiki`
- `<context>`: `/Users/kiraliwhite/Desktop/lom/lom-wiki-worktrees/context`
- `/Users/kiraliwhite/Desktop/lom` holds this clone, `<context>`, and reference material from other sources. Read the reference material; do not change it.
- Ask the owner one question at a time, in plain text, not in an AskUserQuestion dialog.

## Paths that differ from the workflow

VitePress builds every Markdown file under `docs/` into a page, so no workflow file lives there. Where the workflow, a template, or a skill names the first path, use the second:

- `docs/agents/`: `agents/`
- `docs/adr/`: `adr/`
- `docs/spec-<letter>-handoff.md`: `<context>/spec-<letter>-handoff.md`, which is also where `/next` looks.

The wiki's `.gitignore` ignores `/.claude/*`, yet lom tracks the files there. Add a new one by its path with `git add -f <path>`, never the whole folder, which would also take `settings.local.json`.

## lom's own owner's decisions

These add to the owner's list in "Who decides":

- The game's content: events, their branches and conditions, and every text the page shows.
- The page's scope and design, where the spec does not settle them.
- Everything sent to `Mr-Smilin/LoM-wiki`: the pull request, its branch, its text, and every file it adds or changes, tests and a test runner included.
- Any contact with the wiki's maintainer or its community.
- Every merge into `main` and every push of `main` to `origin`.

## Tickets

`agents/claude-implementing-tickets.md` holds lom's part of the ticket procedure. Where it differs from `<workflow>/docs/implementing-tickets.md`, it wins.

## The pull request to the wiki

The page reaches the wiki as one pull request, after the owner has accepted the spec and approved its merge into `main`. Ask the owner before each step that writes to GitHub outside `kiraliwhite/lom-wiki-timeline`.

1. Merge `upstream/main` into `main`, run the gates of `agents/claude-implementing-tickets.md`, and push `main` to `origin`.
2. Fork `Mr-Smilin/LoM-wiki`: `gh repo fork Mr-Smilin/LoM-wiki --clone=false`.
3. Cut a branch from `upstream/main` and bring over only the page's files with `git checkout main <file>...`, without `--`, because the git hook blocks `git checkout -- <file>`. `git diff --stat upstream/main` must list none of the files that never go to the wiki (`AGENTS.md`, "Two repositories"), nothing under `.github/`, and no change to `package.json` or `package-lock.json` that the owner has not approved.
4. Run the gates on that branch.
5. Write the pull request's text in Traditional Chinese. The owner approves the exact text before Claude pushes the branch to the fork and runs `gh pr create -R Mr-Smilin/LoM-wiki`, the only `gh pr` command that names the wiki.
