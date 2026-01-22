# /prd-cancel - Cancel PRD Loop

Stop the active PRD loop while preserving progress in prd.json.

## Usage

```
/prd-cancel
```

## Instructions

When the user invokes `/prd-cancel`:

1. Check if the state file exists at `.claude/prd-loop.local.md`

2. If no state file exists, report that no PRD loop is active.

3. If state file exists:
   - Read the current state (story ID, progress, iterations)
   - Delete the state file: `rm .claude/prd-loop.local.md`
   - Report cancellation with summary:

```
PRD Loop cancelled.

Progress preserved in prd.json:
- Stories completed: 2/5
- Current story was: US-003 - Implement user settings
- Total iterations: 15

To resume later, run: /prd-loop start <path-to-prd.json>
```

Note: Progress is automatically saved to prd.json whenever a story is completed, so cancelling does not lose any completed work.
