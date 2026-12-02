#!/usr/bin/env bash
# push_to_github_public.sh — clearfloat-releases -> PUBLIC GitHub repo
# This repo holds ONLY version.json + README (no source code).
# Run in Termux (on the phone) from inside the clearfloat-releases folder:
#   bash push_to_github_public.sh
# The GitHub token is asked invisibly and never put in a URL, file, log.
set -euo pipefail

REPO_NAME="clearfloat-releases"
BRANCH="main"

echo "=== ClearFloat releases -> GitHub (PUBLIC repo: $REPO_NAME) ==="
echo "WARNING: this repo is PUBLIC. It must contain only version.json"
echo "and README.md — never any source code or keystore."
echo ""

printf "Paste your GitHub token (invisible, will not show on screen): "
read -r -s GH_TOKEN
echo ""
if [ -z "$GH_TOKEN" ]; then
  echo "ERROR: token is empty. Aborting."
  exit 1
fi

echo "Checking token..."
USER_JSON="$(curl -s -H "Authorization: token $GH_TOKEN" https://api.github.com/user)"
GH_USER="$(printf '%s' "$USER_JSON" | grep -o '"login": *"[^"]*"' | head -1 | sed 's/.*"login": *"//; s/"//')"
if [ -z "$GH_USER" ]; then
  echo "ERROR: token is invalid. Check the token and try again."
  exit 1
fi
echo "Token OK. GitHub user: $GH_USER"

echo "Creating PUBLIC repo $REPO_NAME if needed..."
curl -s -X POST -H "Authorization: token $GH_TOKEN" \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/user/repos \
  -d "{\"name\":\"$REPO_NAME\",\"private\":false,\"description\":\"ClearFloat public releases — built APK + version.json only, no source code\"}" \
  > /tmp/clearfloat_rel_repo.json || true
rm -f /tmp/clearfloat_rel_repo.json

if [ ! -f "version.json" ] || [ ! -f "README.md" ]; then
  echo "ERROR: run this script from inside the clearfloat-releases folder."
  exit 1
fi
# Safety: refuse if any source code accidentally landed in this folder.
if find . -name "*.kt" -o -name "*.kts" -o -name "AndroidManifest.xml" -o -name "*.keystore" | grep -q .; then
  echo "ERROR: source code or keystore found in this folder. Remove it — this repo must stay APK + version.json only."
  exit 1
fi

if [ ! -d ".git" ]; then
  git init -b "$BRANCH"
fi
git add -A
git commit -m "ClearFloat releases repo v1.2.0 — version.json + README (no source)" || echo "(nothing new to commit)"

ASKPASS="$(mktemp)"
printf '#!/bin/sh\nif [ "$1" = "Username*" ]; then echo "%s"; else echo "$CLEARFLOAT_GH_TOKEN"; fi\n' "$GH_USER" > "$ASKPASS"
chmod 700 "$ASKPASS"
git config --unset credential.helper || true
export CLEARFLOAT_GH_TOKEN="$GH_TOKEN"
export GIT_ASKPASS="$ASKPASS"
trap 'rm -f "$ASKPASS"; unset CLEARFLOAT_GH_TOKEN GH_TOKEN; git config --unset credential.helper 2>/dev/null || true' EXIT

REMOTE_URL="https://github.com/$GH_USER/$REPO_NAME.git"
if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REMOTE_URL"
else
  git remote add origin "$REMOTE_URL"
fi

echo "Pushing to $GH_USER/$REPO_NAME ($BRANCH)..."
git push -u origin "$BRANCH"

echo ""
echo "=== DONE ==="
echo "Public repo: https://github.com/$GH_USER/$REPO_NAME"
echo "The private repo's workflow will publish the APK here as Release 'latest'"
echo "and keep version.json updated automatically."
