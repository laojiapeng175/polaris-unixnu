#!/usr/bin/env bash
# One-shot: init this skeleton, push it to a GitHub repository, and trigger the
# kernel-baseline workflow.  *** NOT executed in this round. ***
#
# Prerequisites (do these by hand first):
#   1. GitHub account; create an EMPTY repo on github.com (no README/license/.gitignore),
#      public is preferred (free, unlimited Actions minutes for public repos).
#   2. Local git identity set: git config --global user.name / user.email.
#   3. GitHub CLI authenticated: gh auth login (or push over HTTPS/SSH with a credential helper).
#   4. Actions enabled on the repo: repo Settings → Actions → General → Allow all actions.
#
# Usage:
#   GH_OWNER=your-name GH_REPO=polaris-unixnu bash scripts/push-and-trigger.sh
set -euo pipefail

GH_OWNER="${GH_OWNER:?set GH_OWNER, e.g. your GitHub login}"
GH_REPO="${GH_REPO:?set GH_REPO, e.g. polaris-unixnu}"
WORKFLOW="kernel-baseline.yml"

# Resolve this script's directory → repo root (repo-skeleton/).
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# 1. Initialize the local repository.
git init -b main
git add .
git commit -m "polaris: CI skeleton — arm64 iPadOS 17.7.11 kernel baseline (macos-26)"

# 2. Wire the remote (change URL to SSH if you prefer: git@github.com:${GH_OWNER}/${GH_REPO}.git).
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/${GH_OWNER}/${GH_REPO}.git"

# 3. Push (first push publishes the workflow file; Actions picks it up automatically).
git push -u origin main

# 4. Trigger the kernel-only build (workflow_dispatch). Skip if you only pushed.
if command -v gh >/dev/null 2>&1; then
  gh workflow run "$WORKFLOW" -R "${GH_OWNER}/${GH_REPO}"
  echo "Workflow dispatched. Watch: https://github.com/${GH_OWNER}/${GH_REPO}/actions"
else
  echo "gh CLI not found. Trigger manually: Actions → ${WORKFLOW} → Run workflow,"
  echo "or: https://github.com/${GH_OWNER}/${GH_REPO}/actions/workflows/${WORKFLOW}"
fi
