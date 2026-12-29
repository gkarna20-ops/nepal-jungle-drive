#!/usr/bin/env bash
set -e
gh auth status >/dev/null 2>&1 || gh auth login
gh auth setup-git
U=$(gh api user -q .login)
git init -b main
git config user.name "Ganesh Das"
git config user.email "$U@users.noreply.github.com"
git add .
git commit -m "Nepal Jungle Drive"
gh repo create nepal-jungle-drive --public --source=. --push
gh api -X POST "repos/$U/nepal-jungle-drive/pages" -f "source[branch]=main" -f "source[path]=/"
echo "2-3 minute pachi: https://$U.github.io/nepal-jungle-drive/"
