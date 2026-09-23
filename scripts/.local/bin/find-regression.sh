#!/usr/bin/env bash
# Find the commit that introduced a regression by checking out commits
# at HEAD~N, running a test command, and narrowing the range.
#
# Usage: find-regression.sh [-s|--start N] -- <test-command...>
#   Exit code 0 from the test command means "good" (no error).
#   Any nonzero exit code means "bad" (error present).

set -euo pipefail

start=20

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--start)
      start="$2"
      shift 2
      ;;
    --)
      shift
      break
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 [-s|--start N] -- <test-command...>" >&2
  exit 1
fi

test_cmd=("$@")

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Working tree is not clean. Commit or stash changes before running this." >&2
  exit 1
fi

orig_ref="$(git symbolic-ref --quiet --short HEAD || git rev-parse HEAD)"
total_commits="$(git rev-list --count HEAD)"

restore() {
  git checkout --quiet "$orig_ref"
}
trap restore EXIT

# test_at N: checks out HEAD~N and runs the test command.
# Returns 0 for good, 1 for bad.
test_at() {
  local n="$1"
  git checkout --quiet "HEAD~${n}"
  if "${test_cmd[@]}" >/dev/null 2>&1; then
    echo "HEAD~${n} ($(git rev-parse --short HEAD)): good"
    return 0
  else
    echo "HEAD~${n} ($(git rev-parse --short HEAD)): bad"
    return 1
  fi
}

echo "Checking HEAD is bad..."
if test_at 0; then
  echo "HEAD is good; nothing to bisect." >&2
  exit 1
fi

bad=0
good=""

distance="$start"
if (( distance >= total_commits )); then
  echo "Start distance ${distance} exceeds available history (${total_commits} commits)." >&2
  exit 1
fi

if test_at "$distance"; then
  good="$distance"
else
  bad="$distance"
  # Widen outward until we find a good commit or run out of history.
  while true; do
    next=$(( distance * 2 ))
    if (( next >= total_commits )); then
      next=$(( total_commits - 1 ))
      if (( next <= distance )); then
        echo "Reached repository root without finding a good commit." >&2
        exit 1
      fi
    fi
    distance="$next"
    if test_at "$distance"; then
      good="$distance"
      break
    else
      bad="$distance"
    fi
  done
fi

if [[ -z "$good" ]]; then
  # Narrow inward from a known-good start distance until we find a bad commit.
  good="$distance"
  while (( distance > 1 )); do
    distance=$(( distance / 2 ))
    if test_at "$distance"; then
      good="$distance"
    else
      bad="$distance"
      break
    fi
  done
fi

# Binary search between known-good (larger distance) and known-bad (smaller distance).
while (( good - bad > 1 )); do
  mid=$(( bad + (good - bad) / 2 ))
  if test_at "$mid"; then
    good="$mid"
  else
    bad="$mid"
  fi
done

bad_sha="$(git rev-parse "HEAD~${bad}")"
bad_subject="$(git log -1 --format=%s "HEAD~${bad}")"

echo
echo "First bad commit: ${bad_sha} (HEAD~${bad})"
echo "  ${bad_subject}"
echo "Last good commit: HEAD~${good}"
