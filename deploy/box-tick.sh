#!/usr/bin/env bash
# Hourly trigger for JKtranslator/dydx-funds-map (cron on the OCI box).
# Force-pushes one empty commit on top of main to the `refresh-tick` branch; that push starts the
# "Refresh funds map" workflow in GitHub Actions, which reads the chains and commits to main.
# The tick branch is always main + 1 commit, so no history piles up. No addresses or API tokens here:
# the push uses the repo-scoped deploy key (Host github.com-dydx-funds-map in ~/.ssh/config).
set -euo pipefail
DIR="$HOME/dydx-funds-map-tick"
REMOTE="git@github.com-dydx-funds-map:JKtranslator/dydx-funds-map.git"
if [ ! -d "$DIR/.git" ]; then
  git clone -q --depth 1 --branch main "$REMOTE" "$DIR"
  git -C "$DIR" config user.name "kpk-box tick"
  git -C "$DIR" config user.email "tick@kpk-box.invalid"
fi
cd "$DIR"
git fetch -q --depth 1 origin main
git checkout -q -B refresh-tick FETCH_HEAD
git commit -q --allow-empty -m "tick $(date -u +%Y-%m-%dT%H:%MZ)"
git push -q -f origin refresh-tick
echo "$(date -u +%FT%TZ) tick pushed"
