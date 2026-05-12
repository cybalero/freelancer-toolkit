# install.ps1 — register the marketplace and install freelancer-toolkit.
# Run AFTER push.ps1 has successfully pushed the repo to GitHub.

$ErrorActionPreference = "Stop"

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Error "Claude Code CLI ('claude') is not installed or not on PATH. Install it first, then re-run."
}

Write-Host "Adding marketplace cybalero/freelancer-toolkit..."
claude plugin marketplace add cybalero/freelancer-toolkit

Write-Host ""
Write-Host "Installing freelancer-toolkit@freelancer-toolkit-marketplace..."
claude plugin install freelancer-toolkit@freelancer-toolkit-marketplace

Write-Host ""
Write-Host "Verifying..."
claude plugin list
claude plugin marketplace list

Write-Host ""
Write-Host "Done. Open Claude Code and try /onboard-client or /weekly-report."
