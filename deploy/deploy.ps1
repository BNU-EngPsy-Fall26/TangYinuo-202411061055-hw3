# Homework 3 deployment helper (Windows PowerShell 5.1+)
# ASCII-only on purpose: avoids encoding issues when run from cmd/PowerShell.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File deploy\deploy.ps1 -DryRun
#   powershell -NoProfile -ExecutionPolicy Bypass -File deploy\deploy.ps1
#   powershell -NoProfile -ExecutionPolicy Bypass -File deploy\deploy.ps1 -RepoName TangYinuo-202411061055-hw3 -Org BNU-EngPsy-Fall26
#
# It never writes secrets. It only uses the public project code already in config.js.

[CmdletBinding()]
param(
  [string]$RepoName = "TangYinuo-202411061055-hw3",
  [string]$Org = "BNU-EngPsy-Fall26",
  [string]$Branch = "main",
  [string]$CommitMessage = "Homework 3: Engineering Psychology learning agent (v3)",
  [string]$GitName = "",
  [string]$GitEmail = "",
  [switch]$DryRun,
  [switch]$SkipPages
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

function Say([string]$m) { Write-Host $m }
function Fail([string]$m) { throw $m }

Say "=== Homework 3 deploy helper ==="
Say "Project root: $Root"
Say "Target repo:  $Org/$RepoName"
$Url = "https://" + $Org.ToLower() + ".github.io/" + $RepoName + "/"
Say "Pages URL:    $Url (available after Pages is enabled)"

$required = @("index.html", "config.js", "agent.js", "chat.js", "tests.js", "eval.html", "README.md")
foreach ($f in $required) {
  if (-not (Test-Path (Join-Path $Root $f))) { Fail "Missing required file: $f" }
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Fail "git not found. Install Git first." }

if ($DryRun) {
  Say ""
  Say "[DryRun] Would do:"
  Say "  1. git init (if needed) and switch to branch '$Branch'"
  Say "  2. update README public link placeholder to $Url"
  Say "  3. git add -A && git commit -m '$CommitMessage' (if changes)"
  if (Get-Command gh -ErrorAction SilentlyContinue) {
    Say "  4. gh auth status; if logged in: create/push $Org/$RepoName"
    if (-not $SkipPages) { Say "  5. enable GitHub Pages from $Branch / (root)" }
  } else {
    Say "  4. gh not found: print manual repo-create + push instructions"
  }
  Say "[DryRun] Nothing changed."
  exit 0
}

# 1. init repo
if (-not (Test-Path (Join-Path $Root ".git"))) {
  git init | Out-Null
  git symbolic-ref HEAD "refs/heads/$Branch"
  Say "[1/5] git init done (branch $Branch)"
} else {
  Say "[1/5] git repo already exists"
}

# 2. identity check (do not guess the user's email)
if ($GitName -and $GitEmail) {
  git config user.name $GitName
  git config user.email $GitEmail
  Say "Local git identity set to $GitName <$GitEmail>"
}
$name = (git config user.name) 2>$null
$email = (git config user.email) 2>$null
if (-not $name -or -not $email) {
  Fail "Git identity is not set. Re-run with -GitName `"Your Name`" -GitEmail `"you@example.com`", or run:`n  git config --global user.name `"Your Name`"`n  git config --global user.email `"you@example.com`""
}

# 3. README public link (only replaces the placeholder)
$readmePath = Join-Path $Root "README.md"
$readme = Get-Content $readmePath -Raw -Encoding UTF8
if ($readme -match "DEPLOY_URL_PLACEHOLDER") {
  $readme = $readme -replace "DEPLOY_URL_PLACEHOLDER", $Url
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($readmePath, $readme, $utf8NoBom)
  Say "[2/5] README public link updated"
} else {
  Say "[2/5] README placeholder not found; left unchanged"
}

# 4. commit
git add -A
$staged = git diff --cached --name-only
if ($staged) {
  git commit -m $CommitMessage | Out-Null
  Say "[3/5] commit created: $CommitMessage"
} else {
  Say "[3/5] nothing to commit"
}

# 5. create/push repo + Pages
$gh = Get-Command gh -ErrorAction SilentlyContinue
$ghReady = $false
if ($gh) {
  gh auth status 2>$null | Out-Null
  if ($LASTEXITCODE -eq 0) { $ghReady = $true }
}

if ($ghReady) {
  $Repo = "$Org/$RepoName"
  gh repo view $Repo 2>$null | Out-Null
  if ($LASTEXITCODE -ne 0) {
    Say "[4/5] creating public repo $Repo ..."
    gh repo create $Repo --public --source=. --remote=origin --push
  } else {
    Say "[4/5] repo exists; pushing ..."
    $remote = (git remote get-url origin) 2>$null
    if (-not $remote) { git remote add origin "https://github.com/$Repo.git" }
    git push -u origin $Branch
  }

  if (-not $SkipPages) {
    Say "[5/5] enabling GitHub Pages ..."
    gh api "repos/$Repo/pages" 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
      gh api -X POST "repos/$Repo/pages" -f "source[branch]=$Branch" -f "source[path]=/" | Out-Null
    }
    Say "Pages enabled (or already enabled)."
  } else {
    Say "[5/5] Pages skipped (-SkipPages)"
  }

  Say ""
  Say "Done. Open: $Url"
  Say "First Pages build can take 1-2 minutes; hard-refresh with Ctrl+F5."
} else {
  Say "[4/5] gh CLI not found or not logged in."
  Say ""
  Say "Manual steps (2 minutes):"
  Say "  1. Create a PUBLIC repo: https://github.com/organizations/$Org/repositories/new"
  Say "     name: $RepoName"
  Say "  2. In this folder run:"
  Say "       git remote add origin https://github.com/$Org/$RepoName.git"
  Say "       git push -u origin $Branch"
  Say "  3. Repo Settings -> Pages -> Source: Deploy from a branch -> $Branch / (root) -> Save"
  Say "  4. Wait 1-2 min, open $Url"
  Say ""
  Say "Or install GitHub CLI and login: winget install GitHub.cli ; gh auth login"
}
