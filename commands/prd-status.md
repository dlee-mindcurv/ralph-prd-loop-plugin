# /prd-status - Show PRD Loop Status

Display the current status of the PRD loop including story progress and iteration counts.

## Usage

```
/prd-status
```

## Instructions

When the user invokes `/prd-status`:

1. Check if the state file exists at `.claude/prd-loop.local.md`

2. If no state file exists, report that no PRD loop is active.

3. If state file exists, read it and extract:
   - Current story ID and title
   - Stories completed vs total
   - Current iteration for this story
   - Total iterations across all stories
   - Max iterations limit
   - Started timestamp

4. Also read the prd.json file (path from state) to show all stories with their status:
   - Completed stories (passes: true)
   - Current story (in progress)
   - Pending stories (not yet started)

5. Display a formatted status report like:

```
PRD Loop Status
===============
Active: Yes
Started: 2026-01-22T10:30:00Z

Progress: 2/5 stories completed
Current: US-003 - Implement user settings
Iteration: 3 (total: 15/100)

Stories:
  [x] US-001 - User authentication (completed)
  [x] US-002 - Dashboard layout (completed)
  [>] US-003 - Implement user settings (current)
  [ ] US-004 - Export functionality (pending)
  [ ] US-005 - Admin panel (pending)
```
