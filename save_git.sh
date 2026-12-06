#!/usr/bin/env bash
set -e

GIT_USER_NAME="hekaline"
GIT_USER_EMAIL="swlee2282@gmail.com"
DEFAULT_MSG="wip: save godot progress"

git rev-parse --is-inside-work-tree >/dev/null 2>&1

git config user.name "$GIT_USER_NAME"
git config user.email "$GIT_USER_EMAIL"

git status -s
git add .

if git diff --cached --quiet; then
  echo "No changes to commit."
  exit 0
fi

if [ -n "$1" ]; then
  COMMIT_MSG="$1"
else
  read -r -p "Commit message (Press Enter for default [${DEFAULT_MSG}]): " INPUT_MSG
  COMMIT_MSG="${INPUT_MSG:-$DEFAULT_MSG}"
fi

git commit -m "$COMMIT_MSG"
git push origin HEAD
