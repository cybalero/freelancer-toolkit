# push.ps1 — initialize git (if needed) and push freelancer-toolkit to
# https://github.com/cybalero/freelancer-toolkit
#
# Run from PowerShell in the plugin folder:
#   .\push.ps1
#
# If you've never set up GitHub auth on this machine, the easiest path is the
# GitHub CLI: run `gh auth login` once, then re-run this script.

# Don't use "Stop" — git legitimately writes informational text to stderr
# (e.g. "Initialized empty Git repository"), and PowerShell would treat
# that as a terminating error. We check $LASTEXITCODE manually instead.
$ErrorActionPreference = "Continue"
Set-Location -Path $PSScriptRoot

$RemoteUrl = "https://github.com/cybalero/freelancer-toolkit.git"
$Branch = "main"

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Args)
    & git @Args 2>&1 | ForEach-Object { "$_" } | Write-Host
    return $LASTEXITCODE
}

function Test-GitOk {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Args)
    # Run git silently and return $true only on exit 0.
    & git @Args *> $null
    return ($LASTEXITCODE -eq 0)
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: git is not installed or not on PATH." -ForegroundColor Red
    Write-Host "Install Git for Windows from https://git-scm.com/download/win and try again."
    exit 1
}

if (-not (Test-Path ".git")) {
    Write-Host "Initializing git repository on branch '$Branch'..."
    git init -b $Branch *> $null
} else {
    Write-Host "Existing git repository detected; switching to '$Branch'..."
    git checkout -B $Branch *> $null
}

# Configure remote (add or update)
$remotes = @(git remote 2>$null)
if ($remotes -contains "origin") {
    git remote set-url origin $RemoteUrl
} else {
    git remote add origin $RemoteUrl
}

# Make sure git knows who is committing. Without user.name/user.email,
# `git commit` fails with "Author identity unknown". If global config is
# unset, fall back to the author block in .claude-plugin/plugin.json.
$existingName  = (& git config --get user.name)  2>$null
$existingEmail = (& git config --get user.email) 2>$null
if ([string]::IsNullOrWhiteSpace($existingName) -or [string]::IsNullOrWhiteSpace($existingEmail)) {
    $fallbackName  = "Cynde Balero"
    $fallbackEmail = "cynde.balero@gmail.com"
    $pluginJsonPath = Join-Path $PSScriptRoot ".claude-plugin\plugin.json"
    if (Test-Path $pluginJsonPath) {
        try {
            $manifest = Get-Content $pluginJsonPath -Raw | ConvertFrom-Json
            if ($manifest.author.name)  { $fallbackName  = $manifest.author.name }
            if ($manifest.author.email) { $fallbackEmail = $manifest.author.email }
        } catch {
            # ignore parse errors and stick with hardcoded fallback
        }
    }
    Write-Host "Setting local git identity for this repo:"
    Write-Host "  user.name  = $fallbackName"
    Write-Host "  user.email = $fallbackEmail"
    Write-Host "(To make this global instead, run: git config --global user.name '...' / user.email '...')"
    git config --local user.name  $fallbackName
    git config --local user.email $fallbackEmail
}

git add .

# Determine whether anything is actually staged
git diff --cached --quiet *> $null
$hasStaged = ($LASTEXITCODE -ne 0)

if ($hasStaged) {
    $hasCommits = Test-GitOk rev-parse --verify HEAD
    $msg = if ($hasCommits) { "Update freelancer-toolkit plugin" } else { "Initial commit: freelancer-toolkit plugin" }
    # Merge stderr into stdout so git's own error message is visible.
    $commitOutput = & git commit -m $msg 2>&1
    $commitOutput | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "ERROR: git commit failed. See git's message above." -ForegroundColor Red
        Write-Host "Common causes:"
        Write-Host "  - Missing identity: git config --global user.name 'Your Name'"
        Write-Host "                      git config --global user.email 'you@example.com'"
        Write-Host "  - A pre-commit hook rejecting the commit."
        exit 1
    }
} else {
    Write-Host "No changes to commit."
}

Write-Host ""
Write-Host "Pushing to $RemoteUrl ($Branch)..."
Write-Host "If GitHub prompts for credentials, use a Personal Access Token (not your password)."
git push -u origin $Branch
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "ERROR: git push failed." -ForegroundColor Red
    Write-Host "If the remote already has commits, try one of:"
    Write-Host "  git pull origin $Branch --rebase    # merge remote history, then re-run push"
    Write-Host "  git push -u origin $Branch --force  # only if your local copy is the source of truth"
    exit 1
}

Write-Host ""
Write-Host "Done. Next: run .\install.ps1 to register the marketplace and install the plugin."
