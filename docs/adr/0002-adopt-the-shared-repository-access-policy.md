<!-- SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# 2. Adopt the shared repository access policy

## Status

Proposed

## Context

[alunduil-infrastructure's ADR 0008][0008] gates every merge on
code-owner review. The admin and Renovate bypass that review. Required
checks bind everyone. GitHub's automatic merging stays off.

An organization owns dungeon-studio's repositories, so they have
members. GitHub offers merge queues only to organization-owned
repositories. The repositories follow Git flow, so pull requests merge
into `main` and `release/**` as well as `develop`.

## Decision

We will follow ADR 0008 in every dungeon-studio repository, with these
differences:

- CODEOWNERS names `@alunduil`. The organization has no teams, and
  alunduil is the only one with write access.
- neoproxy and velveteer are organization members with read access. They
  contribute from forks, on ADR 0008's terms for fork contributors.
- Code-owner review gates `develop`, `main` and `release/**`, so a
  release is promoted through the same review. `main` and `release/**`
  also require the "Check Git flow source branch" check, because
  rulesets on GitHub Free can't restrict a pull request's source branch.
- Renovate's branches accept pushes from the `dungeon-studio-hook-fix`
  App as well as from Renovate. The App pushes pre-commit fixes with its
  own token, because a push made with `GITHUB_TOKEN` doesn't re-run the
  required checks.
- genshin.dungeon.studio merges `develop` through a merge queue, because
  two pull requests that each pass alone can break `develop` together
  (genshin.dungeon.studio#1302). Automatic merging is how pull requests
  enter the queue, so genshin.dungeon.studio keeps it on. Renovate adds
  its pull requests to the queue rather than merging around it.
- genshin.dungeon.studio's `code_scanning` and `code_quality` rules block
  merges that add new findings. Like every required check, they bind
  Renovate too.

## Consequences

A pull request from a member or outside contributor waits for a code
owner's approval. Anyone with write access can then merge it. Today
alunduil is the only code owner and the only one with write access.

genshin.dungeon.studio has no CODEOWNERS file, so its code-owner rule
gates nothing. #291 tests whether Renovate's bypass still applies to
pull requests in the queue once a code owner is required.

[0008]: https://github.com/alunduil/alunduil-infrastructure/pull/1433
