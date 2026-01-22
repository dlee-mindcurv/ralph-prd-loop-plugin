# /prd-help - PRD Loop Plugin Help

Display help information for the PRD Loop plugin.

## Usage

```
/prd-help
```

## Instructions

When the user invokes `/prd-help`, display the following help information:

---

## PRD Loop Plugin

A story-driven iteration loop for Claude Code. Works through user stories in a prd.json file until all acceptance criteria are met.

### Commands

| Command | Description |
|---------|-------------|
| `/prd-loop start <path> [--max-iterations N]` | Start iterating through stories |
| `/prd-status` | Show current progress and story status |
| `/prd-cancel` | Stop the loop (preserves progress) |
| `/prd-help` | Show this help message |

### How It Works

1. Create a `prd.json` file with your user stories
2. Run `/prd-loop start ./prd.json` to begin
3. Claude works on each story until acceptance criteria are met
4. When done, Claude outputs `<promise>STORY-ID COMPLETE</promise>`
5. Loop automatically advances to next story by priority
6. Continues until all stories pass or max iterations reached

### prd.json Format

```json
{
  "project": "My Project",
  "stories": [
    {
      "id": "US-001",
      "title": "Feature title",
      "description": "What this feature does",
      "priority": 1,
      "acceptanceCriteria": [
        "Must do X",
        "Should handle Y"
      ],
      "passes": false
    }
  ]
}
```

### Story Fields

- **id**: Unique identifier (e.g., US-001, FEAT-123)
- **title**: Short description of the story
- **description**: Detailed explanation of requirements
- **priority**: Number (lower = higher priority, worked first)
- **acceptanceCriteria**: Array of requirements to satisfy
- **passes**: Boolean, set to true when complete

### Tips

- Start with small, well-defined stories
- Be specific in acceptance criteria
- Use priority to control implementation order
- Run `/prd-status` to check progress anytime
- Progress is saved to prd.json after each story completes
