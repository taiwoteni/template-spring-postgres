#!/usr/bin/env bash
# One-time setup for a repo made from repo-starter.
# Fills in the placeholders, moves the project README and changelog into place,
# then deletes .template/ and this script.
#
# Interactive:      ./scripts/init.sh
# Non-interactive:  PROJECT_NAME=... DESCRIPTION=... ./scripts/init.sh --yes
#   (also OWNER, REPO, HOLDER, GROUP_ID and JAVA_PACKAGE; anything unset falls back to the defaults below)
set -euo pipefail

self="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

if [ ! -d .template ]; then
  echo "Already initialised: .template/ is gone." >&2
  exit 1
fi

assume_yes=0
[ "${1:-}" = "--yes" ] && assume_yes=1

# Defaults: the folder name, the GitHub remote, and git's user.name.
origin="$(git remote get-url origin 2>/dev/null || true)"
default_repo="$(basename "$PWD")"
default_owner=""
if [[ "$origin" =~ github\.com[:/]([^/]+)/([^/]+)$ ]]; then
  default_owner="${BASH_REMATCH[1]}"
  default_repo="${BASH_REMATCH[2]%.git}" # repo names may contain dots, so strip only a final .git
fi
default_holder="$(git config user.name 2>/dev/null || true)"

ask() { # ask VAR "Prompt" default
  local var="$1" prompt="$2" def="$3" current="${!1:-}"
  if [ -n "$current" ]; then return; fi
  if [ "$assume_yes" -eq 1 ]; then printf -v "$var" '%s' "$def"; return; fi
  local answer
  read -r -p "$prompt${def:+ [$def]}: " answer
  printf -v "$var" '%s' "${answer:-$def}"
}

ask REPO "Repository name" "$default_repo"
ask PROJECT_NAME "Project name (README title)" "$REPO"
ask DESCRIPTION "One-line description" ""
ask OWNER "GitHub owner" "$default_owner"
ask HOLDER "Copyright holder" "$default_holder"
YEAR="$(date +%Y)"

# Java coordinates. A package segment may hold only lowercase letters, digits and underscores.
segment() { local s; s="$(printf '%s' "$1" | tr '[:upper:]-' '[:lower:]_' | tr -cd 'a-z0-9_')"; [[ "$s" =~ ^[0-9] ]] && s="_$s"; printf '%s' "$s"; }
ask GROUP_ID "Maven groupId" "io.github.$(segment "$OWNER")"
ask JAVA_PACKAGE "Java package" "$GROUP_ID.$(segment "$REPO" | tr -d '_')"
if [[ ! "$JAVA_PACKAGE" =~ ^[a-z_][a-z0-9_]*(\.[a-z_][a-z0-9_]*)*$ ]]; then
  echo "'$JAVA_PACKAGE' is not a valid Java package name; nothing changed." >&2
  exit 1
fi

for v in REPO PROJECT_NAME DESCRIPTION OWNER HOLDER; do
  if [ -z "${!v}" ]; then
    echo "$v is empty; nothing changed." >&2
    exit 1
  fi
done
export REPO PROJECT_NAME DESCRIPTION OWNER HOLDER YEAR GROUP_ID JAVA_PACKAGE

# Swap the template's own README and changelog for the project versions.
mv .template/README.md README.md
mv .template/CHANGELOG.md CHANGELOG.md
rmdir .template

# Replace placeholders in every text file. Values are read from the environment,
# so quotes, slashes and ampersands in them are safe.
grep -rIl --exclude-dir=.git --exclude=init.sh -e '{{[A-Z_]*}}' . | while IFS= read -r f; do
  perl -pi -e 's/\{\{(PROJECT_NAME|DESCRIPTION|OWNER|REPO|YEAR|HOLDER)\}\}/$ENV{$1}/g' "$f"
done || true
perl -pi -e 's/^Copyright \(c\) .*/Copyright (c) $ENV{YEAR} $ENV{HOLDER}/' LICENSE

# Move the sample code from dev.starter.service to the project's package and rename the artifact.
for root in src/main/java src/test/java; do
  mv "$root/dev/starter/service" "$root/.pkg-tmp"
  find "$root" -mindepth 1 -type d -empty -delete
  target="$root/${JAVA_PACKAGE//.//}"
  mkdir -p "$(dirname "$target")"
  mv "$root/.pkg-tmp" "$target"
done
grep -rIl --exclude-dir=.git --exclude=init.sh -e 'dev\.starter' -e 'starter-service' . | while IFS= read -r f; do
  perl -pi -e 's/\bdev\.starter\.service\b/$ENV{JAVA_PACKAGE}/g; s/<groupId>dev\.starter<\/groupId>/<groupId>$ENV{GROUP_ID}<\/groupId>/g; s/\bstarter-service\b/$ENV{REPO}/g' "$f"
done || true

leftover="$(grep -rIn --exclude-dir=.git --exclude=init.sh -e '{{[A-Z_]*}}' -e 'dev\.starter' -e 'starter-service' . || true)"
if [ -n "$leftover" ]; then
  echo "Placeholders left behind:" >&2
  echo "$leftover" >&2
  exit 1
fi

rm -- "$self"

cat <<EOF
Done: ${PROJECT_NAME} is set up.

Next:
  pre-commit install        # secret scan before every commit
  make test                 # needs JDK 25 and Docker
  make up
  git add -A && git commit -m "Initialise from repo-starter"
EOF
