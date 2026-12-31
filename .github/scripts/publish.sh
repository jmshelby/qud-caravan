#!/usr/bin/env bash
# Changes the gh-pages branch, which GitHub Pages serves.
#   publish.sh site DIR         replace the live site with DIR, keeping open PRs' previews
#   publish.sh preview N DIR    replace PR N's preview with DIR
#   publish.sh remove N         delete PR N's preview
# Runs can overlap: when another one pushes first, this starts again from its result.
set -euo pipefail

mode=$1
case $mode in
  site) src=$(realpath "$2"); msg="Deploy ${GITHUB_SHA::7}" ;;
  preview) n=$2; src=$(realpath "$3"); msg="Preview PR $n" ;;
  remove) n=$2; msg="Remove preview of PR $n" ;;
  *) echo "unknown mode: $mode" >&2; exit 2 ;;
esac
if [ "$mode" != site ] && ! [[ $n =~ ^[0-9]+$ ]]; then echo "bad PR number" >&2; exit 2; fi

remote=${PUBLISH_REMOTE:-https://x-access-token:${GH_TOKEN}@github.com/${GITHUB_REPOSITORY}.git}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
git init -q -b gh-pages
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git remote add origin "$remote"

for try in 1 2 3 4 5 6; do
  # Only a branch that isn't there yet may start empty. Any other failure must not wipe the site.
  heads=$(git ls-remote --heads origin gh-pages)
  if [ -n "$heads" ]; then
    git fetch -q --depth=1 origin gh-pages
    git reset -q --hard FETCH_HEAD
  elif [ "$mode" = remove ]; then
    exit 0
  fi
  case $mode in
    site)
      find . -mindepth 1 -maxdepth 1 ! -name .git ! -name pr-preview ! -name CNAME -exec rm -rf {} +
      cp -R "$src/." .
      # Drop previews of closed PRs. If GitHub can't say, keep them.
      for d in pr-preview/pr-*/; do
        [ -d "$d" ] || continue
        num=$(basename "$d"); num=${num#pr-}
        state=$(gh api "repos/$GITHUB_REPOSITORY/pulls/$num" --jq .state 2>/dev/null || echo unknown)
        if [ "$state" = closed ]; then rm -rf "$d"; fi
      done
      touch .nojekyll ;;
    preview)
      rm -rf "pr-preview/pr-$n"; mkdir -p "pr-preview/pr-$n"
      cp -R "$src/." "pr-preview/pr-$n/"
      rm -f "pr-preview/pr-$n/CNAME"   # names the live site's domain; only counts at the top
      touch .nojekyll ;;
    remove)
      rm -rf "pr-preview/pr-$n" ;;
  esac
  git add -A
  if git diff --cached --quiet; then echo "nothing to change"; exit 0; fi
  git commit -q -m "$msg"
  if git push -q origin gh-pages; then echo "$msg: done"; exit 0; fi
  echo "gh-pages moved on, trying again ($try)"
  sleep $((RANDOM % 4 + try))
done
echo "could not push to gh-pages" >&2
exit 1
