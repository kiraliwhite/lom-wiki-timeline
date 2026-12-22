# Repository Instructions

lom is the owner's working copy of LoM-wiki, the VitePress wiki of the game 活俠傳 (Legend of Mortal), for one feature: a new page that shows event branches as an interactive flowchart. It reads the wiki from `upstream` and sends the finished page to it as one pull request from a fork.

## Two repositories

- `upstream` is the wiki, `Mr-Smilin/LoM-wiki`. Agents never write to it: no push, branch, issue, comment, or pull request. The one pull request for the finished page is the owner's, and `CLAUDE.md` governs it.
- `origin` is `kiraliwhite/lom-wiki-timeline`, a public repository. Its `main` holds the wiki plus lom's workflow files, and its Issues hold the specs and tickets.
- These files exist only in lom and never go to the wiki: `AGENTS.md`, `CLAUDE.md`, `GLOSSARY.md`, `adr/`, `agents/`, `.claude/`, `.mcp.json`, `mermaid-mcp-server/`. The last two are a local Mermaid drawing tool and stay out of git altogether (`.git/info/exclude`).

## Where the truth lives

Follow the first source that speaks to the question:

1. `adr/` holds accepted decisions. Read every ADR before proposing a design change.
2. The published spec issue and its tickets say what to build now (GitHub Issues, see below).
3. `GLOSSARY.md` is the vocabulary. Use its terms in code, tests, tickets, and commits.

## Workflow

Work moves through `/grill-with-docs`, `/to-spec`, `/to-tickets`, `/implement-spec`.

## The wiki's conventions

- VitePress builds every Markdown file under `docs/` into a page, and a dead link fails the build: `docs/.vitepress/config.mjs` sets no `ignoreDeadLinks`. No workflow file, note, or handoff goes under `docs/`.
- Components live in `docs/.vitepress/theme/components/`. Read `docs/develop/2-vitepress.md` before changing anything under `docs/.vitepress/`.
- Images go in `docs/public/images/<category>/<page>/<file>`.
- English and Japanese versions of pages live in `docs/en/` and `docs/ja/`. The build generates the simplified Chinese pages into `docs/zh-hans/`, which git ignores; never edit them.
- Install with `npm ci`, never `npm install`, which rewrites `package-lock.json`. Use Node 20, as `.github/workflows/deploy.yml` does.
- Wiki content is written in Traditional Chinese, with game names as the game writes them. Comments in code that goes to the wiki are in Traditional Chinese too, as in its existing components. Agent files are written in English.

## Domain rules agents get wrong

- TODO: add a rule when an agent has got it wrong, or when the grill shows that it will.

## Editing traps

- Search with `rg`. On macOS write alternation as `grep -E 'A|B'`; `grep 'A\|B'` returns a false zero. Confirm an important zero-hit search with a known-present term.
- Wiki pages use emoji in VitePress container titles, as `docs/develop/1-start.md` does; follow the style of the page you edit. Agent files have no emoji.

## Agent skills

### Issue tracker

Issues live in GitHub Issues for `kiraliwhite/lom-wiki-timeline` (via `gh` CLI). Pass `-R kiraliwhite/lom-wiki-timeline` to every `gh issue` and `gh pr` command: the clone has two remotes, and `upstream` is the wiki. See `agents/issue-tracker.md`.

### Triage labels

Default five-role vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `agents/triage-labels.md`.

### Domain docs

Single-context: root `GLOSSARY.md` + `adr/`. See `agents/domain.md`.
