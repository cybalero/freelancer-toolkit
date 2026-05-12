#!/usr/bin/env bash
# push.sh — initialize git (if needed) and push freelancer-toolkit to
# https://github.com/cybalero/freelancer-toolkit
#
# Run from the plugin folder:
#   bash push.sh
#
# If you've never set up GitHub auth on this machine, the easiest path is the
# GitHub CLI: run `gh auth login` once, then re-run this script.

set -euo pipefail
cd "$(dirname "$0")"

REMOTE_URL="https://github.com/cybalero/freelancer-toolkit.git"
BRANCH="main"

if ! command -v git >/dev/null 2>&1; then
  echo "Error: git is not installed or not on PATH." >&2
  exit 1
fi

if [ ! -d .git ]; then
  echo "Initializing git repository on branch '$BRANCH'..."
  git init -b "$BRANCH" >/dev/null
else
  echo "Existing git repository detected."
  git checkout -B "$BRANCH" >/dev/null
fi

# Add or update the origin remote
if git remote | grep -qx origin; then
  git remote set-url origin "$REMOTE_URL"
else
  git remote add origin "$REMOTE_URL"
fi

git add .

if ! git diff --cached --quiet; then
  if git log -1 --pretty=oneline >/dev/null 2>&1; then
    git commit -m "Update freelancer-toolkit plugin"
  else
    git commit -m "Initial commit: freelancer-toolkit plugin"
  fi
else
  echo "No changes to commit."
fi

echo ""
echo "Pushing to $REMOTE_URL ($BRANCH)..."
echo "If GitHub prompts for credentials, use a Personal Access Token (not your password)."
git push -u origin "$BRANCH"

echo ""
echo "Done. Next: run bash install.sh to register the marketplace and install the plugin."
