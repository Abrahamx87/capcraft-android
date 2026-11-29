#!/usr/bin/env bash
# Publishes a new version: sets it in gradle.properties, commits and pushes (on a branch other than
# espanol it also tags it, which is what starts the release there). The Release
# workflow then builds the signed APK and publishes it; installed apps offer it as an update.
#   src/scripts/new-release.sh 0.0.6-beta
set -euo pipefail

v=${1:?version like 0.0.6-beta or 1.2.3}
re='^([0-9]+)\.([0-9]+)\.([0-9]+)(-[0-9A-Za-z-]+(\.([0-9]+))?)?$'
[[ $v =~ $re ]] || { echo "'$v' is not a version like 1.2.3, 1.2.3-beta or 1.2.3-beta.4" >&2; exit 1; }
pre=99
if [ -n "${BASH_REMATCH[4]}" ]; then pre=${BASH_REMATCH[6]:-1}; fi
code=$(( ((10#${BASH_REMATCH[1]} * 100 + 10#${BASH_REMATCH[2]}) * 100 + 10#${BASH_REMATCH[3]}) * 100 + 10#$pre ))

cd "$(git rev-parse --show-toplevel)"
props=src/crates/capcraft-android/android/gradle.properties
sed -i "s/^capcraft\.version=.*/capcraft.version=$v/; s/^capcraft\.versionCode=.*/capcraft.versionCode=$code/" "$props"
git add "$props"
git commit -m "chore: version $v"
if [ "$(git branch --show-current)" = espanol ]; then
  # the Release workflow sees the new version on this branch and makes the tag and the release itself
  git push origin HEAD
else
  git tag "v$v"
  git push origin HEAD "v$v"
fi
echo "v$v is on its way: the Release workflow builds it and the app offers it as an update."
