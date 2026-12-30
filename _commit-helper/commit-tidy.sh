#!/bin/sh
# Deletes the files that are now empty, then commits the tidy-up.
set -e
cd "$(dirname "$0")/.."
git reset -q
# only delete a file if it is still just the one-line placeholder
grep -rl "The commit script deletes this file" "Street Fluent" | while IFS= read -r f; do
  if [ "$(grep -c . "$f")" = "1" ]; then rm "$f"; fi
done
git add -A "Street Fluent"
git commit -q -m "Tidy up: share card views, move logic out of views, remove unused code" -m "One card stack and deck layout for the three flashcard screens, one card
queue, bookmark saving in BookmarkStore, one video launcher for Home and
Videos. Small files merged and unused code removed.

Co-Authored-By: Claude Sonnet 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_017NK3LqDMapQtrGFxEw8Jdr"
git log --oneline -2
git status --short
