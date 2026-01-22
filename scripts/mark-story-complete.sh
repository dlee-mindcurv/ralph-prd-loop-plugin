#!/bin/bash
# mark-story-complete.sh - Update prd.json when story passes
# Usage: mark-story-complete.sh <prd_path> <story_id>

set -e

PRD_PATH="$1"
STORY_ID="$2"

if [[ -z "$PRD_PATH" || -z "$STORY_ID" ]]; then
    echo "Usage: mark-story-complete.sh <prd_path> <story_id>" >&2
    exit 1
fi

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Update the story in prd.json
jq --arg id "$STORY_ID" --arg ts "$TIMESTAMP" '
    .stories = [.stories[] |
        if .id == $id then
            . + {passes: true, completedAt: $ts}
        else
            .
        end
    ]
' "$PRD_PATH" > "${PRD_PATH}.tmp" && mv "${PRD_PATH}.tmp" "$PRD_PATH"

echo "Marked story $STORY_ID as complete"
