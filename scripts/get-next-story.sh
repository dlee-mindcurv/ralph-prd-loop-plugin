#!/bin/bash
# get-next-story.sh - Find next incomplete story by priority
# Usage: get-next-story.sh <prd_path>

PRD_PATH="$1"

if [[ -z "$PRD_PATH" ]]; then
    echo "Usage: get-next-story.sh <prd_path>" >&2
    exit 1
fi

jq -r '
    .stories
    | map(select(.passes != true))
    | sort_by(.priority // 999)
    | first
    // empty
' "$PRD_PATH"
