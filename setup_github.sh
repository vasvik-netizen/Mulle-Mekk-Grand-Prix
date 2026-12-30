#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="${1:-mulle-mekk-grand-prix}"
VISIBILITY="${2:---private}"

git init -b main
if command -v git-lfs >/dev/null 2>&1; then
  git lfs install
fi
git add .
git commit -m "chore(T0.1-T0.4): initialize audited Godot 4.3+ Mulle Mekk project v2"

if command -v gh >/dev/null 2>&1; then
  gh repo create "$REPO_NAME" "$VISIBILITY" --source=. --remote=origin --push
  echo "Ferdig! Pushet til GitHub som $REPO_NAME."
else
  echo "GitHub CLI (gh) ikke funnet. Opprett et tomt repo på github.com og kjør:"
  echo "  git remote add origin https://github.com/<BRUKER>/${REPO_NAME}.git"
  echo "  git push -u origin main"
fi
