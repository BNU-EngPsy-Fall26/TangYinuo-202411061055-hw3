#!/usr/bin/env bash
# Homework 3 deployment helper (Git Bash / macOS / Linux)
# Usage:
#   bash deploy/deploy.sh --dry-run
#   bash deploy/deploy.sh
#   ORG=BNU-EngPsy-Fall26 REPO_NAME=TangYinuo-202411061055-hw3 bash deploy/deploy.sh
# It never writes secrets; only the public project code already in config.js.

set -euo pipefail

REPO_NAME="${REPO_NAME:-TangYinuo-202411061055-hw3}"
ORG="${ORG:-BNU-EngPsy-Fall26}"
BRANCH="${BRANCH:-main}"
COMMIT_MESSAGE="${COMMIT_MESSAGE:-Homework 3: Engineering Psychology learning agent (v3)}"
DRY_RUN=0
SKIP_PAGES=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --repo) REPO_NAME="$2"; shift 2 ;;
    --org) ORG="$2"; shift 2 ;;
    --branch) BRANCH="$2"; shift 2 ;;
    --skip-pages) SKIP_PAGES=1; shift ;;
    -h|--help)
      echo "Usage: bash deploy/deploy.sh [--dry-run] [--repo NAME] [--org ORG] [--branch BRANCH] [--skip-pages]"
      exit 0 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

URL="https://$(echo "$ORG" | tr '[:upper:]' '[:lower:]').github.io/$REPO_NAME/"

echo "=== Homework 3 deploy helper ==="
echo "Project root: $ROOT"
echo "Target repo:  $ORG/$REPO_NAME"
echo "Pages URL:    $URL (after Pages is enabled)"

for f in index.html config.js agent.js chat.js tests.js eval.html README.md; do
  [[ -f "$f" ]] || { echo "Missing required file: $f"; exit 1; }
done

command -v git >/dev/null 2>&1 || { echo "git not found"; exit 1; }

if [[ "$DRY_RUN" == "1" ]]; then
  echo
  echo "[DryRun] Would do:"
  echo "  1. git init (if needed), branch $BRANCH"
  echo "  2. replace README placeholder with $URL"
  echo "  3. git add -A && git commit -m \"$COMMIT_MESSAGE\" (if changes)"
  echo "  4. create/push $ORG/$REPO_NAME with gh (if logged in), else print manual steps"
  [[ "$SKIP_PAGES" == "1" ]] || echo "  5. enable GitHub Pages from $BRANCH / (root)"
  echo "[DryRun] Nothing changed."
  exit 0
fi

# 1. init
if [[ ! -d .git ]]; then
  git init >/dev/null
  git symbolic-ref HEAD "refs/heads/$BRANCH"
  echo "[1/5] git init done (branch $BRANCH)"
else
  echo "[1/5] git repo already exists"
fi

# 2. identity
if [[ -n "${GIT_NAME:-}" && -n "${GIT_EMAIL:-}" ]]; then
  git config user.name "$GIT_NAME"
  git config user.email "$GIT_EMAIL"
  echo "Local git identity set to $GIT_NAME <$GIT_EMAIL>"
fi
NAME="$(git config user.name || true)"
EMAIL="$(git config user.email || true)"
if [[ -z "$NAME" || -z "$EMAIL" ]]; then
  echo "Git identity is not set. Run:"
  echo "  git config --global user.name \"Your Name\""
  echo "  git config --global user.email \"you@example.com\""
  echo "or re-run with GIT_NAME=\"Your Name\" GIT_EMAIL=\"you@example.com\" bash deploy/deploy.sh"
  exit 1
fi

# 3. README link
if grep -q "DEPLOY_URL_PLACEHOLDER" README.md 2>/dev/null; then
  sed -i "s|DEPLOY_URL_PLACEHOLDER|$URL|" README.md
  echo "[2/5] README public link updated"
else
  echo "[2/5] README placeholder not found; left unchanged"
fi

# 4. commit
git add -A
if ! git diff --cached --quiet; then
  git commit -m "$COMMIT_MESSAGE" >/dev/null
  echo "[3/5] commit created: $COMMIT_MESSAGE"
else
  echo "[3/5] nothing to commit"
fi

# 5. repo + push + pages
GH_READY=0
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  GH_READY=1
fi

if [[ "$GH_READY" == "1" ]]; then
  REPO="$ORG/$REPO_NAME"
  if ! gh repo view "$REPO" >/dev/null 2>&1; then
    echo "[4/5] creating public repo $REPO ..."
    gh repo create "$REPO" --public --source=. --remote=origin --push
  else
    echo "[4/5] repo exists; pushing ..."
    if ! git remote get-url origin >/dev/null 2>&1; then
      git remote add origin "https://github.com/$REPO.git"
    fi
    git push -u origin "$BRANCH"
  fi

  if [[ "$SKIP_PAGES" == "0" ]]; then
    echo "[5/5] enabling GitHub Pages ..."
    if ! gh api "repos/$REPO/pages" >/dev/null 2>&1; then
      gh api -X POST "repos/$REPO/pages" -f "source[branch]=$BRANCH" -f "source[path]=/" >/dev/null
    fi
    echo "Pages enabled (or already enabled)."
  else
    echo "[5/5] Pages skipped (--skip-pages)"
  fi

  echo
  echo "Done. Open: $URL"
  echo "First Pages build can take 1-2 minutes; hard-refresh with Ctrl+F5."
else
  echo "[4/5] gh CLI not found or not logged in."
  echo
  echo "Manual steps (2 minutes):"
  echo "  1. Create a PUBLIC repo: https://github.com/organizations/$ORG/repositories/new"
  echo "     name: $REPO_NAME"
  echo "  2. In this folder run:"
  echo "       git remote add origin https://github.com/$ORG/$REPO_NAME.git"
  echo "       git push -u origin $BRANCH"
  echo "  3. Repo Settings -> Pages -> Source: Deploy from a branch -> $BRANCH / (root) -> Save"
  echo "  4. Wait 1-2 min, open $URL"
  echo
  echo "Or install GitHub CLI and login: gh auth login"
fi
