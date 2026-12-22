#!/usr/bin/env bash
# Replaces the pages in the GitHub Wiki tab with the ones in docs/wiki.
# Shows what will change and asks before pushing.
set -euo pipefail

cd "$(dirname "$0")/.."
origin=$(git remote get-url origin)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git -c core.protectNTFS=false clone --quiet --no-checkout "${origin%.git}.wiki.git" "$tmp/wiki"
wiki() { git -C "$tmp/wiki" -c core.protectNTFS=false "$@"; }

# Start from an empty index so pages that no longer exist are removed.
wiki read-tree --empty
cp -R docs/wiki/. "$tmp/wiki/"
# Wiki links have no .md on the end.
for page in "$tmp"/wiki/*.md; do
    sed -E 's/\]\(([A-Za-z_-]+)\.md(#[^)]*)?\)/](\1\2)/g' "$page" > "$tmp/page"
    cp "$tmp/page" "$page"
done
wiki add -A

if wiki diff --cached --quiet; then
    echo "The wiki is already up to date."
    exit 0
fi
wiki diff --cached --stat
read -rp "Publish these changes? [y/N] " answer
[[ $answer == [yY] ]] || { echo "Nothing published."; exit 0; }
wiki commit --quiet -m "Update wiki from docs/wiki"
wiki push --quiet origin HEAD
echo "Published."
