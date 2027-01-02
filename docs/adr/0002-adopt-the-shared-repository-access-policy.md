<!-- SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# 2. Adopt the shared repository access policy

## Status

Proposed

## Context

alunduil is admin of the organization and code owner of its
repositories. The repositories share one merge policy,
[ADR 0008][0008]:

- A code owner approves the last push before a merge.
- The admin and Renovate bypass that review.
- Required checks bind everyone.
- GitHub's automatic merging stays off.

[ADR 0009][0009] decides which Renovate pull requests merge without
that review and which wait for the admin.

dungeon-studio differs from ADR 0008 in two ways: who has access, and which branches
the review covers.

neoproxy and velveteer are members with read access, the organization's
base permission. They contribute from forks. The organization has no
teams.

## Decision

dungeon-studio follows ADR 0009 unchanged, and ADR 0008 with these
differences:

- Every repository has a CODEOWNERS file naming `@alunduil`. Nobody else
  can merge, so a team would hold one person.
- Every repository follows Git flow, and code-owner review guards
  `develop`. In a repository that releases to an environment or as an
  artifact, the review also guards `main` and `release/**`. Pull
  requests into those branches must pass `Check Git flow source branch`,
  because rulesets on GitHub Free can't restrict a pull request's source
  branch.

## Consequences

- A member's pull request waits for a code owner's approval. Anyone with
  write access can then merge it. Today alunduil is the only code owner
  and the only one with write access.

[0008]: https://github.com/alunduil/alunduil-infrastructure/pull/1433
[0009]: https://github.com/alunduil/alunduil-infrastructure/blob/main/docs/adr/0009-hold-only-the-updates-checks-cannot-cover.md
