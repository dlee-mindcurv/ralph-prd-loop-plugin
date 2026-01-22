#!/bin/bash
# stop-hook.sh - Core PRD loop logic
# Runs on Stop hook to check story completion and advance loop

STATE_FILE=".claude/prd-loop.local.md"

# Exit early if no active loop
if [[ ! -f "$STATE_FILE" ]]; then
    exit 0
fi

# Parse state from frontmatter
parse_frontmatter() {
    local key="$1"
    sed -n '/^---$/,/^---$/p' "$STATE_FILE" | grep "^${key}:" | sed "s/^${key}: *//" | tr -d '"'
}

ACTIVE=$(parse_frontmatter "active")
if [[ "$ACTIVE" != "true" ]]; then
    exit 0
fi

PRD_PATH=$(parse_frontmatter "prd_path")
CURRENT_STORY_ID=$(parse_frontmatter "current_story_id")
ITERATION=$(parse_frontmatter "iteration")
TOTAL_ITERATIONS=$(parse_frontmatter "total_iterations")
MAX_ITERATIONS=$(parse_frontmatter "max_iterations")
STORIES_COMPLETED=$(parse_frontmatter "stories_completed")
STORIES_TOTAL=$(parse_frontmatter "stories_total")
STARTED_AT=$(parse_frontmatter "started_at")

# Increment iteration counters
NEW_ITERATION=$((ITERATION + 1))
NEW_TOTAL=$((TOTAL_ITERATIONS + 1))

# Check max iterations
if [[ "$NEW_TOTAL" -gt "$MAX_ITERATIONS" ]]; then
    rm -f "$STATE_FILE"
    echo '{"result": "allow"}' >&2
    echo ""
    echo "PRD Loop stopped: Maximum iterations ($MAX_ITERATIONS) reached."
    echo "Progress: $STORIES_COMPLETED/$STORIES_TOTAL stories completed."
    echo "Current story was: $CURRENT_STORY_ID"
    exit 0
fi

# Read transcript from stdin
TRANSCRIPT=$(cat)

# Extract last assistant message
LAST_ASSISTANT_MSG=$(echo "$TRANSCRIPT" | grep '"type":"assistant"' | tail -1 | jq -r '.message.content // ""' 2>/dev/null)

# Check for promise completion tag
PROMISE_PATTERN="<promise>([A-Za-z0-9_-]+) COMPLETE</promise>"
if echo "$LAST_ASSISTANT_MSG" | grep -qE "$PROMISE_PATTERN"; then
    # Extract story ID from promise
    COMPLETED_STORY_ID=$(echo "$LAST_ASSISTANT_MSG" | grep -oE "$PROMISE_PATTERN" | sed -E 's/<promise>([A-Za-z0-9_-]+) COMPLETE<\/promise>/\1/')

    # Verify it matches current story
    if [[ "$COMPLETED_STORY_ID" == "$CURRENT_STORY_ID" ]]; then
        # Mark story as complete in prd.json
        SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../scripts" && pwd)"
        "$SCRIPT_DIR/mark-story-complete.sh" "$PRD_PATH" "$CURRENT_STORY_ID"

        NEW_COMPLETED=$((STORIES_COMPLETED + 1))

        # Find next incomplete story
        NEXT_STORY=$("$SCRIPT_DIR/get-next-story.sh" "$PRD_PATH")

        if [[ -z "$NEXT_STORY" || "$NEXT_STORY" == "null" ]]; then
            # All stories complete!
            rm -f "$STATE_FILE"
            echo '{"result": "allow"}' >&2
            echo ""
            echo "PRD Loop complete! All $STORIES_TOTAL stories have been implemented."
            echo "Total iterations: $NEW_TOTAL"
            exit 0
        fi

        # Extract next story details
        NEXT_STORY_ID=$(echo "$NEXT_STORY" | jq -r '.id')
        NEXT_STORY_TITLE=$(echo "$NEXT_STORY" | jq -r '.title')
        NEXT_STORY_DESC=$(echo "$NEXT_STORY" | jq -r '.description // ""')
        NEXT_STORY_AC=$(echo "$NEXT_STORY" | jq -r '.acceptanceCriteria // [] | map("- " + .) | join("\n")')

        # Update state file for next story
        cat > "$STATE_FILE" << EOF
---
active: true
prd_path: "$PRD_PATH"
current_story_id: "$NEXT_STORY_ID"
iteration: 1
total_iterations: $NEW_TOTAL
max_iterations: $MAX_ITERATIONS
started_at: "$STARTED_AT"
stories_completed: $NEW_COMPLETED
stories_total: $STORIES_TOTAL
---

# Current Story: $NEXT_STORY_ID - $NEXT_STORY_TITLE

## Description
$NEXT_STORY_DESC

## Acceptance Criteria
$NEXT_STORY_AC

## Instructions

Work on implementing this user story. When all acceptance criteria are met and verified:

1. Ensure all tests pass (if applicable)
2. Verify each acceptance criterion is satisfied
3. Output: \`<promise>$NEXT_STORY_ID COMPLETE</promise>\`

The loop will automatically advance to the next story when you output the promise tag.
EOF

        # Block exit and provide next story prompt
        PROMPT="Story $CURRENT_STORY_ID completed! ($NEW_COMPLETED/$STORIES_TOTAL stories done)

Now working on: $NEXT_STORY_ID - $NEXT_STORY_TITLE

## Description
$NEXT_STORY_DESC

## Acceptance Criteria
$NEXT_STORY_AC

## Instructions
Implement this story. When done, output: \`<promise>$NEXT_STORY_ID COMPLETE</promise>\`"

        # Output JSON response to block and provide new prompt
        jq -n --arg prompt "$PROMPT" '{"result": "block", "reason": "Advancing to next story", "prompt": $prompt}' >&2
        exit 0
    fi
fi

# Story not complete - update iteration and continue
cat > "$STATE_FILE" << EOF
---
active: true
prd_path: "$PRD_PATH"
current_story_id: "$CURRENT_STORY_ID"
iteration: $NEW_ITERATION
total_iterations: $NEW_TOTAL
max_iterations: $MAX_ITERATIONS
started_at: "$STARTED_AT"
stories_completed: $STORIES_COMPLETED
stories_total: $STORIES_TOTAL
---
EOF

# Append current story content
STORY=$(jq -r --arg id "$CURRENT_STORY_ID" '.stories[] | select(.id == $id)' "$PRD_PATH")
STORY_TITLE=$(echo "$STORY" | jq -r '.title')
STORY_DESC=$(echo "$STORY" | jq -r '.description // ""')
STORY_AC=$(echo "$STORY" | jq -r '.acceptanceCriteria // [] | map("- " + .) | join("\n")')

cat >> "$STATE_FILE" << EOF

# Current Story: $CURRENT_STORY_ID - $STORY_TITLE

## Description
$STORY_DESC

## Acceptance Criteria
$STORY_AC

## Instructions

Work on implementing this user story. When all acceptance criteria are met and verified:

1. Ensure all tests pass (if applicable)
2. Verify each acceptance criterion is satisfied
3. Output: \`<promise>$CURRENT_STORY_ID COMPLETE</promise>\`

The loop will automatically advance to the next story when you output the promise tag.
EOF

# Block exit and continue with current story
PROMPT="Continue working on story $CURRENT_STORY_ID (iteration $NEW_ITERATION, total: $NEW_TOTAL/$MAX_ITERATIONS).

When all acceptance criteria are met, output: \`<promise>$CURRENT_STORY_ID COMPLETE</promise>\`"

jq -n --arg prompt "$PROMPT" '{"result": "block", "reason": "Story not yet complete", "prompt": $prompt}' >&2
exit 0
