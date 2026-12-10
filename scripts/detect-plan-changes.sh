#!/bin/bash
# SPDX-FileCopyrightText: 2026 Alex Brandt <alunduil@gmail.com>
# SPDX-License-Identifier: MIT
#
# Prints true when a pull request changes what the pull request plan runs,
# else false. PLAN_TOOLS names the mise tools that the plan installs. Both
# commits must be in the current repository.
#
# Usage: scripts/detect-plan-changes.sh <base-sha> <head-sha>

set -euo pipefail

readonly mise_files='mise\.(toml|lock)'

# mise reads config files in every directory from the repository root down to
# a step's working directory.
readonly planned_paths=(
  -e '^terraform/infrastructure/'
  -e '^terraform/modules/'
  -e '^\.github/workflows/pull-request\.yml$'
  -e '^scripts/detect-plan-changes\.sh$'
  -e '^scripts/export-terraform-credentials\.sh$'
  -e '^scripts/plan-terraform\.sh$'
  -e '(^|/)\.?mise(\.[^/]+)?\.(toml|lock)$'
  -e '(^|/)\.?mise/'
  -e '(^|/)\.?miserc(\.local)?\.toml$'
  -e '(^|/)\.tool-versions$'
)

die() {
  echo "error: $*" >&2
  exit 1
}

check_preconditions() {
  [[ $# -eq 2 ]] || die "usage: $0 <base-sha> <head-sha>"
  # yq reads an unset variable as empty, which would ignore every tool.
  [[ -n "${PLAN_TOOLS:-}" ]] || die "PLAN_TOOLS is unset"
  command -v yq >/dev/null || die "yq not found in PATH"
}

# Keeps the tools in PLAN_TOOLS and every backend-qualified key, since a key
# such as "aqua:hashicorp/terraform" can name one of them. Key order means
# nothing to mise.
plan_view() {
  # shellcheck disable=SC2016 # yq expands $plan and $k.
  git show "$1:$2" | yq -p toml -o json '
    (strenv(PLAN_TOOLS) | split(" ")) as $plan
    | .tools |= with_entries(select(
        (.key as $k | $plan | any_c(. == $k)) or (.key | test(":"))))
    | sort_keys(..)'
}

same_for_plan() {
  local before after
  before="$(plan_view "$1" "$3")" || return 1
  after="$(plan_view "$2" "$3")" || return 1
  [[ "${before}" == "${after}" ]]
}

main() {
  check_preconditions "$@"

  local head="$2" merge_base files path
  merge_base="$(git merge-base "$1" "${head}")"
  # Without rename detection, a rename lists both its old and new paths.
  files="$(git diff --name-only --no-renames "${merge_base}" "${head}")"

  while IFS= read -r path; do
    if [[ "${path}" =~ ^${mise_files}$ ]] &&
      same_for_plan "${merge_base}" "${head}" "${path}"; then
      continue
    fi
    if grep -Eq "${planned_paths[@]}" <<<"${path}"; then
      echo true
      return
    fi
  done <<<"${files}"
  echo false
}

main "$@"
