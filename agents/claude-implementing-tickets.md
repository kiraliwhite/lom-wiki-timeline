# Implementing tickets: lom's part (Claude only)

`<workflow>/docs/implementing-tickets.md` is the procedure. This file holds the values and traps it
leaves to the project, and the places where lom differs from it; where they differ, this file wins.

## Branches, not worktrees

A worktree of the wiki is a checkout of about 245 MB that needs its own `npm ci`, and the build takes
an 8 GB heap. lom therefore has no ticket worktrees:

- The integration branch `spec-<letter>` and each ticket branch `ticket-N` live in the main clone,
  `<repo>`. One ticket runs at a time.
- Codex always runs through `codex exec -C <repo>` ("How to call Codex" in `claude-rules.md`); the
  companion route is not used. The implementation run takes `-s workspace-write`, and each review or
  correction is a new run with a self-contained prompt.
- Before a run, check out the ticket branch and confirm with `git status --short` that the working
  tree holds no file outside the ticket.

## Commands

| For | Command, from `<repo>` |
|---|---|
| Install | `npm ci` |
| Tests | TODO: decided in the grill; the wiki has no test runner |
| Lint | none: the wiki has no lint script |
| Build | `npm run build` |
| Dev server | `npm run dev`, which serves `http://localhost:5173/LoM-wiki/` |

- Give Codex the test command only. Its sandbox has no network, so `npm ci` fails in it, and a
  read-only run has no writable temporary directory. Claude runs the install and the build outside.

## Gates

A ticket merges into the integration branch when all of these hold:

1. The tests pass.
2. `npm run build` exits 0.
3. After the build, `git status --short` lists only the ticket's files.
4. `git diff --stat <integration branch>` lists no file that must not change.
5. The page answers on the dev server. TODO: what on the page shows that the ticket works, decided in
   the grill.
6. The review passes: step 3 of the procedure is done.

## Live run

The dev server is lom's live run: gate 5.

## What only the host shows

None: lom has no host. The wiki deploys only after its maintainer merges the pull request.

## Files that must not change

List these in every prompt: `AGENTS.md`, `CLAUDE.md`, `GLOSSARY.md`, `adr/`, `agents/`, `.claude/`,
`.github/`, `package.json`, and `package-lock.json`. Codex reports a change one of them needs.

## Traps

- Never run `npm install`: it rewrites `package-lock.json`.
- A Markdown file under `docs/` becomes a page, and a dead link in it fails the build.
