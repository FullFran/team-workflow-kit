# team-workflow-kit

Portable GitHub PR/issue templates, labels, conventions, and a one-shot bootstrap script for AI-assisted teams. Drop it into any repository and you get a consistent contribution flow that works for humans and AI coding agents alike.

> **Why this exists**: every team eventually needs the same scaffolding — issue templates, a PR template, a label set, branch naming rules, merge strategy. Most teams reinvent it per repo, drift over time, and end up with three slightly different versions in three repos. This kit makes the scaffolding **one command** away and **per-repo overridable**, so the standard is real but not rigid.

---

## What you get

```mermaid
flowchart LR
    user([Developer])
    cmd[bin/team-bootstrap.sh]
    repo[(Target repo)]
    skills[Optional:<br/>AI agent skills]
    convs[(.agents/<br/>team-conventions.md)]

    user -->|one shot| cmd
    cmd -->|writes| repo
    cmd -->|creates labels via gh| repo
    repo --> convs
    convs -.read by.-> skills
    user -->|/pr or /issue| skills

    style cmd fill:#9ece6a,color:#1a1b26
    style convs fill:#7aa2f7,color:#1a1b26
```

After running `team-bootstrap.sh` in a target repo you have:

```
<repo>/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug.yml          # GitHub YAML form
│   │   ├── feature.yml      # brand new capability
│   │   ├── enhancement.yml  # improve existing capability
│   │   ├── docs.yml         # docs problem
│   │   ├── tech-debt.yml    # surface internal debt
│   │   └── config.yml       # blank issues disabled
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── labels.yml           # team's default label set
└── .agents/
    └── team-conventions.md  # per-repo overrides for AI agents
```

Plus the corresponding labels created in GitHub via `gh label create` (skip with `--no-labels`).

---

## Quick start

### One repo

```bash
# clone this kit somewhere stable
git clone https://github.com/FullFran/team-workflow-kit ~/tools/team-workflow-kit

# bootstrap a target repo
cd ~/projects/my-repo
~/tools/team-workflow-kit/bin/team-bootstrap.sh .
```

### Many repos at once

```bash
for repo in ~/projects/repo-a ~/projects/repo-b ~/projects/repo-c; do
  ~/tools/team-workflow-kit/bin/team-bootstrap.sh "$repo"
done
```

The script is **idempotent**. Running it twice does nothing the second time (use `--force` to overwrite existing files).

---

## What the script does

```bash
team-bootstrap.sh [OPTIONS] [<target-repo-path>]

Options:
  --no-labels   Skip creating GitHub labels via gh
  --force       Overwrite existing files (default: skip)
  -h, --help    Show this help

Templates location is auto-detected. Override with:
  TEAM_WORKFLOW_TEMPLATES_DIR=/path/to/templates
```

Steps:

1. **Issue templates** → copies the 5 YAML forms to `.github/ISSUE_TEMPLATE/` plus a `config.yml` that disables blank issues.
2. **PR template** → copies `pull-request.md` to `.github/PULL_REQUEST_TEMPLATE.md`.
3. **Labels file** → copies `labels.yml` to `.github/labels.yml`.
4. **Conventions file** → copies `team-conventions.md` to `.agents/team-conventions.md`.
5. **GitHub labels** → reads `labels.yml` and runs `gh label create --force` for each label so the repo on github.com has them. Skipped with `--no-labels`.

Existing files are skipped unless you pass `--force`. Safe to run on a repo that already has some of these files.

---

## The PR template — what is in it

The full template at `templates/pull-request.md` has these sections (★ = mandatory):

| Section | Mandatory | When to use |
|---------|-----------|-------------|
| ★ Summary | yes | Always — 1-3 reviewer-first bullets |
| Linked issue | no | `Closes/Fixes/Resolves #N`. Encouraged today; required when the team adopts issue-first |
| ★ Type | yes | Tick exactly one (`bug`, `feature`, `enhancement`, `docs`, `tech-debt`, `chore`, `breaking-change`) |
| ★ Changes | yes | File/area table with what changed |
| **Architecture diagram** | no | Mermaid `flowchart` / `sequenceDiagram` showing the AFTER state. Highlight new/changed nodes. **Recommended for any change touching multiple components.** |
| ★ Test plan | yes | Checkbox list of how this was verified |
| Screenshots | no | Required for any user-visible UI change |
| **Notes for other developers** | no | What frontend / mobile / infra / data teams need to know to integrate (e.g. "the response shape of `/api/users` changed — update the TS types in the client repo") |
| **Deployment notes** | no | Feature flags to flip, secrets to provision, env vars to add, services to restart in order |
| **Migration steps** | no | Schema migrations, data backfills, manual cleanups |
| **Rollback plan** | no | How to revert if it breaks production |
| Breaking changes | only if breaking | What breaks and how consumers adapt |
| ★ Checklist | yes | Tests, docs, no `Co-Authored-By`, conventional commits, draft state, squash-friendly |

Optional sections should be **deleted** when they don't apply — empty placeholders are noise.

---

## The label set

```
type:        bug | feature | enhancement | docs | tech-debt | chore
priority:    high | medium | low
status:      needs-triage (auto on creation) | in-progress | blocked | approved
specials:    breaking-change | good-first-issue | help-wanted
```

Override per repo by editing `.github/labels.yml` directly. The bootstrap script will not pick up edits unless you re-run it with `--force`.

---

## Per-repo overrides via `.agents/team-conventions.md`

The conventions file has these sections:

| Section | Default | What to override |
|---------|---------|------------------|
| Branch naming | `<github-username>/<description>` | Change the format if your team uses a different one |
| Issue-first enforcement | not required | Set `required: true` to enforce `Closes #N` |
| Approval gating | none | Set `require_approval: true` to require `status:approved` |
| Conventional commits | encouraged | Set `required: true` to validate with regex |
| Merge strategy | squash | Switch to `rebase` or `merge` if needed |
| Labels | the default set | Document repo-specific labels |
| CI required checks | empty | List check names that must be green before merge |
| External tracker | none | Document Linear/Jira workspace if you use one |

The two AI agent skills in `skills/` (`branch-pr` and `issue-creation`) read this file at runtime and adapt their behavior accordingly. If you don't use AI agents, the file is still a useful README for human contributors.

---

## AI agent skills (optional)

If your team uses Claude Code, OpenCode, Codex, or any other agent that consumes [Anthropic Skills format](https://github.com/anthropics/skills), drop the two skills in `skills/` into your agent's skill pool:

```bash
# example: copy into the central pool used by ~/.agents/skills, ~/.claude/skills, etc.
cp -r skills/branch-pr skills/issue-creation ~/.agents/skills/
```

The skills will:

- Read `.agents/team-conventions.md` from the repo where they run
- Apply per-repo overrides automatically
- Fall back to the relaxed defaults if no conventions file exists

They are inspired by [`gentleman-programming/agent-teams-lite`](https://github.com/Gentleman-Programming/agent-teams-lite) but adapted to be portable across teams.

---

## Migrating to stricter enforcement

Today's defaults are intentionally relaxed. When the team is ready for more discipline, edit each repo's `.agents/team-conventions.md`:

| Change | Effect |
|--------|--------|
| `Issue-first / required: false → true` | The agent blocks PRs without `Closes/Fixes/Resolves #N` |
| `Issue-first / require_approval: false → true` | The agent requires `status:approved` label before opening PR |
| `Conventional commits / required: false → true` | The agent validates commit messages with the regex |
| `CI required checks: [] → [ci, lint, test]` | The agent waits for those checks to be green before suggesting merge |

No code changes needed in the kit — only in the per-repo conventions file.

---

## Repo layout

```
team-workflow-kit/
├── README.md               (this file)
├── bin/
│   └── team-bootstrap.sh   (the one-shot installer)
├── templates/
│   ├── issue/
│   │   ├── bug.yml
│   │   ├── feature.yml
│   │   ├── enhancement.yml
│   │   ├── docs.yml
│   │   └── tech-debt.yml
│   ├── pull-request.md
│   ├── labels.yml
│   └── team-conventions.md
└── skills/
    ├── branch-pr/SKILL.md
    └── issue-creation/SKILL.md
```

---

## Requirements

- **bash** (any reasonably modern version)
- **gh** ([GitHub CLI](https://cli.github.com/manual/)) — for label creation. Skip with `--no-labels`.
- **python3** — used by the script to parse `labels.yml` (no PyYAML required, only stdlib).
- **git** — the target must be a git repository.

---

## Contributing

Bug or improvement? Open an issue using one of the templates this kit provides (yes, it eats its own dog food).

Inspired by [`gentleman-programming/agent-teams-lite`](https://github.com/Gentleman-Programming/agent-teams-lite). Thanks to that project for the original structure.
