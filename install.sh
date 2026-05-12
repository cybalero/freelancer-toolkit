#!/usr/bin/env bash
# install.sh — register the marketplace and install freelancer-toolkit.
# Run AFTER push.sh has successfully pushed the repo to GitHub.

set -euo pipefail

if ! command -v claude >/dev/null 2>&1; then
  echo "Error: Claude Code CLI ('claude') is not installed or not on PATH." >&2
  exit 1
fi

echo "Adding marketplace cybalero/freelancer-toolkit..."
claude plugin marketplace add cybalero/freelancer-toolkit

echo ""
echo "Installing freelancer-toolkit@freelancer-toolkit-marketplace..."
claude plugin install freelancer-toolkit@freelancer-toolkit-marketplace

echo ""
echo "Verifying..."
claude plugin list
claude plugin marketplace list

echo ""
echo "Done. Open Claude Code and try /onboard-client or /weekly-report."
