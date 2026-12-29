# blood-app

## Project instructions

- `GOAL.md` is the authoritative Blood Web implementation and verification contract. Run it with OpenCode's built-in `/goal <objective>` runner; do not override that runner with a custom project command.
- The repository does not yet contain the Blood Web implementation or its build tooling.
- During Phase 0, replace the status note above and this placeholder with exact setup, build, test, lint, formatting, architecture, source-policy, and verification rules; the current placeholder does not satisfy `SETUP-03`.
- Do not substitute a plan, prototype, or unsupported completeness claim for the implementation and evidence required by `GOAL.md`.
- Keep framework and application authoring in Blood. Do not add handwritten JavaScript/TypeScript or browser WebAssembly/native code payloads.
- Run the checks relevant to each change and review the final diff before finishing.

## Git commit and push policy

- Create a small local Git commit after every completed, verified logical unit of work. Include its tests, documentation, and `docs/goal/` state updates in the same commit where applicable.
- Before every commit, run the relevant checks, review the staged diff, and exclude secrets, generated artifacts, unrelated user changes, and known-failing work.
- Keep `origin` pointed at `https://github.com/hembrow-innovations/blood-app.git` and keep the current branch tracking its corresponding upstream branch.
- After every commit, check `git rev-list --count @{upstream}..HEAD` when an upstream exists. If the result is greater than `20` (21 or more commits ahead), push the current branch to its upstream with a normal `git push`; a successful push resets the ahead count to zero.
- If the branch has no upstream but `origin` exists, use `git push -u origin <current-branch>` when publishing that branch under this policy. The initial publication of `main` is explicitly authorized.
- The commits and routine pushes described here have standing user authorization and need no additional approval. Do not force-push, rewrite published history, push release tags, deploy, or create remote releases under this policy; those require separate authorization.
- If a push fails, do not rewrite history to force it through. Fetch and integrate remote changes safely, resolve ordinary failures, and retain local commits until a normal push succeeds.
