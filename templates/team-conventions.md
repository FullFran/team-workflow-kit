# Team conventions for this repository

> **Where this file lives**: `.agents/team-conventions.md` at the root of every repo that uses the team's PR/issue workflow.
>
> **Who reads it**: the `branch-pr` and `issue-creation` agent skills check for this file before falling back to global defaults. If you delete a section, the skills use the default instead. If you change a value, the skills respect it.
>
> **Bootstrap**: created automatically by `team-bootstrap.sh`. Edit it by hand for repo-specific overrides.

---

## Branch naming

```
format:  {github-username}/{description}
example: fullfran/dark-mode
regex:   ^[a-z0-9-]+/[a-z0-9._-]+$
```

- `{github-username}` is the GitHub login of the author (lowercase).
- `{description}` is kebab-case, no spaces, max ~40 chars.
- The agent must NOT enforce this regex with hard rejection — it warns the user instead.

## Issue-first enforcement

```
required:           false
require_approval:   false
```

- `required: false` → PRs without `Closes/Fixes/Resolves #N` are allowed but the agent suggests linking one.
- `require_approval: false` → no `status:approved` gate before opening a PR.
- Migrate to `true` when the team is ready. The skill will start blocking unlinked PRs at that point.

## Conventional commits

```
required: false
regex:    ^(build|chore|ci|docs|feat|fix|perf|refactor|revert|style|test)(\([a-z0-9._-]+\))?!?: .+
```

- `required: false` → encouraged in commit messages but the agent does not reject other formats.
- The squash-merge target message MUST follow conventional commits regardless of `required`, because that is what ends up in `main`.

## Merge strategy

```
strategy: squash
delete_branch_after_merge: true
```

- Default is **squash and merge**. The squashed message is the PR title (which must be conventional).
- The remote branch is deleted after merge unless the branch has known downstream consumers.

## Labels

The default label set lives in `.github/labels.yml` at the root of this repo and is mirrored from the team's central template. Override per repo by editing that file directly. The agent must use the labels that exist in the repo, not invent new ones.

Defaults:

- `type:` — `bug`, `feature`, `enhancement`, `docs`, `tech-debt`, `chore`
- `priority:` — `high`, `medium`, `low`
- `status:` — `needs-triage` (auto on creation), `in-progress`, `blocked`, `approved`
- specials — `breaking-change`, `good-first-issue`, `help-wanted`

## CI required checks

```
required_checks: []
```

- Empty by default (the team is on Org Free and watches Actions minutes).
- When the team starts running tests/lint/build in CI, list each check name here so the agent knows what must be green before suggesting merge.

## External tracker

```
type: none
```

- `none` → all tracking happens in GitHub issues.
- Future: `linear`, `jira`, etc. The skill will know to link external tickets in PR bodies if set.

## PR template sections in scope

The full template (in `.github/PULL_REQUEST_TEMPLATE.md`) supports a lot of sections (Architecture diagram, Notes for other developers, Deployment notes, Migration steps, Rollback plan, Breaking changes). They are ALL optional except Summary, Changes, and Test plan. The agent should:

- Always fill the mandatory three.
- Fill optional sections only when they apply to the change.
- Delete the unused sections from the rendered PR body.

## Notes for the agent

- Branch names are warned, not enforced.
- Issue links are suggested, not enforced.
- Conventional commits are suggested, not enforced.
- The agent must NEVER force-push to the default branch and must always confirm before destructive `gh` commands.
- The agent must use `gh api` instead of scraping `gh` text output for any automation.
