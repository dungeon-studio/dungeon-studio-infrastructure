#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT
#
# Check, from inside the dev container, that a contributor can run the hooks
# and commit with the tools mise.toml pins.

set -euo pipefail

check_tools_installed() {
  echo '==> Every tool in mise.toml is installed'
  local missing
  missing="$(mise ls --missing)"
  if [[ -n ${missing} ]]; then
    printf 'Missing tools:\n%s\n' "${missing}" >&2
    return 1
  fi
}

# A clone keeps the caller's branches, hooks, and untracked files from changing
# or affecting the result.
enter_scratch_clone() {
  scratch="$(mktemp -d)"
  trap 'rm -rf "${scratch}"' EXIT
  git clone --quiet . "${scratch}"
  cd "${scratch}"
  export MISE_TRUSTED_CONFIG_PATHS="${scratch}"

  # The no-commit-to-branch hook fails on develop.
  git switch --quiet --create smoke-test
}

check_hooks_pass() {
  echo '==> The hooks pass on every file'
  prek run --all-files --show-diff-on-failure
}

check_commit_succeeds() {
  echo '==> A commit succeeds with the hooks installed'
  prek install
  cat >smoke-test.md <<'MARKDOWN'
<!-- SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com> -->
<!-- SPDX-License-Identifier: MIT -->

# Smoke test
MARKDOWN
  git add smoke-test.md
  # Git's background maintenance would write to the clone while the trap
  # deletes it.
  git -c user.name='Smoke test' -c user.email=smoke-test@example.invalid \
    -c commit.gpgSign=false -c maintenance.auto=false \
    commit --message 'Smoke-test the commit hooks'
}

cd "$(dirname "${BASH_SOURCE[0]}")/.."
check_tools_installed
enter_scratch_clone
check_hooks_pass
check_commit_succeeds
