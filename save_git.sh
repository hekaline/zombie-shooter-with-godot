#!/usr/bin/env bash
set -e

GIT_USER_NAME="hekaline"
GIT_USER_EMAIL="swlee2282@gmail.com"
DEFAULT_MSG="wip: save godot progress"
COMMIT_MSG="${1:-$DEFAULT_MSG}"

git rev-parse --is-inside-work-tree >/dev/null 2>&1

git config user.name "$GIT_USER_NAME"
git config user.email "$GIT_USER_EMAIL"

git status -s
git add .

if git diff --cached --quiet; then
  echo "커밋할 변경 사항이 없습니다."
  exit 0
fi

git commit -m "$COMMIT_MSG"
git push origin HEAD
