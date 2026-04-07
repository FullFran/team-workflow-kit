<!--
PR template — fill what applies and DELETE the sections you don't need.
The only mandatory sections are Summary, Changes, and Test plan.
Everything else is optional but recommended for non-trivial changes.
-->

## Summary

<!-- 1-3 bullets that describe what this PR does and why. Reviewer-first writing. -->

-

## Linked issue

<!-- Optional today, encouraged. Will become required when the team adopts issue-first enforcement. -->
<!-- Use one of: Closes #N · Fixes #N · Resolves #N -->

Closes #

## Type

<!-- Tick exactly one. The matching label should also be added to the PR. -->

- [ ] Bug fix (`type:bug`)
- [ ] New feature (`type:feature`)
- [ ] Enhancement to existing feature (`type:enhancement`)
- [ ] Documentation only (`type:docs`)
- [ ] Tech debt / refactor (`type:tech-debt`)
- [ ] Chore / tooling (`type:chore`)
- [ ] Breaking change (`breaking-change`)

## Changes

<!-- Concrete list of what changed. File-level granularity is welcome for small PRs; module-level for large ones. -->

| File / area | Change |
|-------------|--------|
|             |        |

## Architecture diagram

<!--
Optional but VERY recommended for any change that touches more than one component.
Use a Mermaid diagram (architecture-blueprint style) showing the affected pieces and how they interact AFTER this PR.
Highlight new/changed nodes with a different color.
Delete this section if the change is purely local.
-->

```mermaid
flowchart LR
    user([User])
    feature[New thing this PR adds]
    existing[Existing component it integrates with]

    user --> feature
    feature --> existing

    style feature fill:#7aa2f7,color:#1a1b26
```

## Test plan

<!-- Mandatory. How did you verify this works? Use checkboxes so reviewers can tick what they re-tested. -->

- [ ]
- [ ]

## Screenshots / recordings

<!-- Optional. Required for any user-visible UI change. Before/After if applicable. -->

## Notes for other developers

<!--
Optional. Anything OTHER teams (frontend, mobile, infra, data) need to know.
Examples:
  - "Frontend: this changes the response shape of /api/users — update the TS types in the client repo"
  - "Mobile: new feature flag `dark_mode_v2` added, default OFF until rollout"
  - "Data: this adds a new event `cart_abandoned` — pipeline already wired"
Delete the section if not applicable.
-->

## Deployment notes

<!--
Optional. Required for any change that needs special handling in deploy.
Examples: feature flags to flip, secrets to provision, env vars to add, services to restart in a specific order.
Delete if the deploy is "merge and forget".
-->

## Migration steps

<!--
Optional. Required for any change that needs schema migrations, data backfills, manual cleanups, or coordinated rollouts.
List the steps in order, with the command for each one when possible.
Delete if there is no migration.
-->

1.

## Rollback plan

<!--
Optional. Required for any change with non-trivial deployment or migration.
"How do we revert if this breaks production?" Be honest if it is irreversible.
Delete if the change is trivially revertable via `git revert`.
-->

## Breaking changes

<!--
Optional. Required if the PR is marked breaking-change.
What breaks, who is affected, and what they have to do to adapt.
-->

## Checklist

- [ ] Tests added or updated (or N/A)
- [ ] Docs updated (or N/A)
- [ ] No `Co-Authored-By` trailers in commits
- [ ] Conventional commit format used (encouraged)
- [ ] PR is ready for review (not draft) OR marked as draft
- [ ] Squash-merge friendly: each commit is self-contained, or you are OK with the squash collapsing them
