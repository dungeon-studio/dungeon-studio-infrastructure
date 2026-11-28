<!-- SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# 2. Adopt the shared repository access policy

## Status

Proposed

## Context

[alunduil-infrastructure's ADR 0008][0008] gates every merge on
code-owner review. The admin and Renovate bypass that review, required
checks bind everyone, and GitHub's automatic merging stays off. It was
written for personal repositories that merge to one branch. dungeon-studio's
repositories belong to an organization, which adds members and merge
queues, and they follow Git flow, which adds `main` and `release/**`.

## Decision

We will follow ADR 0008 in every dungeon-studio repository, with these
differences:

- CODEOWNERS names @alunduil. The organization has no teams, and
  alunduil holds every write.
- neoproxy and velveteer are organization members with read access. They
  contribute from forks, on ADR 0008's terms for fork contributors.
- Code-owner review gates `develop`, `main` and `release/**`, so a
  release is promoted through the same review. `main` and `release/**`
  also require the "Check Git flow source branch" check, because
  rulesets on GitHub Free can't restrict a pull request's source branch.
- The `dungeon-studio-hook-fix` App bypasses the `renovate` ruleset
  alongside Renovate. It pushes pre-commit fixes to Renovate's branches
  with an App token, because a push made with `GITHUB_TOKEN` doesn't
  re-run the required checks.
- genshin.dungeon.studio merges `develop` through a merge queue, because
  two pull requests that each pass alone can break `develop` together
  (genshin.dungeon.studio#1302). Pull requests enter the queue through
  automatic merging, so that repository keeps it on. Renovate adds its
  pull requests to the queue rather than merging around it.
- genshin.dungeon.studio's `code_scanning` and `code_quality` rules block
  merges that add new findings. Like every required check, they bind
  Renovate too.

## Consequences

Every pull request from a member or outside contributor waits for
alunduil's approval.

genshin.dungeon.studio has no CODEOWNERS file yet, so its code-owner rule
gates nothing. Nobody has tested whether Renovate's bypass still applies
once its pull requests go through the queue with a code owner required
(#291).

[0008]: https://github.com/alunduil/alunduil-infrastructure/pull/1433
