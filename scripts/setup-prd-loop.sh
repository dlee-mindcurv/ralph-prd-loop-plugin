#!/bin/bash
# setup-prd-loop.sh - Initialize PRD loop from prd.json
# Usage: setup-prd-loop.sh <prd_path> [--max-iterations N]

set -e

# Default values
MAX_ITERATIONS=100
PRD_PATH=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --max-iterations)
            MAX_ITERATIONS="$2"
            shift 2
            ;;
        *)
            if [[ -z "$PRD_PATH" ]]; then
                PRD_PATH="$1"
            fi
            shift
            ;;
    esac
done

# Validate PRD path
if [[ -z "$PRD_PATH" ]]; then
    echo "Error: PRD path is required"
    echo "Usage: setup-prd-loop.sh <prd_path> [--max-iterations N]"
    exit 1
fi

# Resolve to absolute path
if [[ ! "$PRD_PATH" = /* ]]; then
    PRD_PATH="$(pwd)/$PRD_PATH"
fi

# Check if file exists
if [[ ! -f "$PRD_PATH" ]]; then
    echo "Error: PRD file not found: $PRD_PATH"
    exit 1
fi

# Validate JSON format
if ! jq empty "$PRD_PATH" 2>/dev/null; then
    echo "Error: Invalid JSON format in $PRD_PATH"
    exit 1
fi

# Check for required structure (stories array)
if ! jq -e '.stories' "$PRD_PATH" >/dev/null 2>&1; then
    echo "Error: PRD file must contain a 'stories' array"
    exit 1
fi

# Count total stories
STORIES_TOTAL=$(jq '.stories | length' "$PRD_PATH")
if [[ "$STORIES_TOTAL" -eq 0 ]]; then
    echo "Error: PRD file contains no stories"
    exit 1
fi

# Find first incomplete story (lowest priority where passes is not true)
NEXT_STORY=$(jq -r '
    .stories
    | map(select(.passes != true))
    | sort_by(.priority // 999)
    | first
    // empty
' "$PRD_PATH")

if [[ -z "$NEXT_STORY" || "$NEXT_STORY" == "null" ]]; then
    echo "All stories are already complete!"
    exit 0
fi

# Extract story details
STORY_ID=$(echo "$NEXT_STORY" | jq -r '.id')
STORY_TITLE=$(echo "$NEXT_STORY" | jq -r '.title')
STORY_DESCRIPTION=$(echo "$NEXT_STORY" | jq -r '.description // ""')
STORY_AC=$(echo "$NEXT_STORY" | jq -r '.acceptanceCriteria // [] | map("- " + .) | join("\n")')

# Count completed stories
STORIES_COMPLETED=$(jq '[.stories[] | select(.passes == true)] | length' "$PRD_PATH")

# Create state directory
STATE_DIR=".claude"
mkdir -p "$STATE_DIR"

# Get current timestamp
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Create state file
STATE_FILE="$STATE_DIR/prd-loop.local.md"

cat > "$STATE_FILE" << EOF
---
active: true
prd_path: "$PRD_PATH"
current_story_id: "$STORY_ID"
iteration: 1
total_iterations: 1
max_iterations: $MAX_ITERATIONS
started_at: "$TIMESTAMP"
stories_completed: $STORIES_COMPLETED
stories_total: $STORIES_TOTAL
---

# Current Story: $STORY_ID - $STORY_TITLE

## Description
$STORY_DESCRIPTION

## Acceptance Criteria
$STORY_AC

## Instructions

Work on implementing this user story. When all acceptance criteria are met and verified:

1. Ensure all tests pass (if applicable)
2. Verify each acceptance criterion is satisfied
3. Output: \`<promise>$STORY_ID COMPLETE</promise>\`

The loop will automatically advance to the next story when you output the promise tag.
EOF

echo "PRD Loop initialized!"
echo ""
echo "Current story: $STORY_ID - $STORY_TITLE"
echo "Progress: $STORIES_COMPLETED/$STORIES_TOTAL stories completed"
echo "Max iterations: $MAX_ITERATIONS"
echo ""
echo "State file created at: $STATE_FILE"
