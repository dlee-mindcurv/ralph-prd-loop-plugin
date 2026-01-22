# Ralph PRD Loop Plugin for Claude Code

A story-driven iteration loop plugin for Claude Code. Automatically works through user stories defined in a `prd.json` file until all acceptance criteria are met.

## Features

- Iterates through user stories by priority
- Tracks completion via acceptance criteria
- Automatically advances to next story when current one passes
- Preserves progress in prd.json
- Configurable iteration limits

## Installation

1. Clone or copy this plugin to your desired location:
   ```bash
   git clone <repo-url> ~/Documents/ralph-prd-loop-plugin
   ```

2. Add the plugin to your Claude Code settings. In `.claude/settings.json`:
   ```json
   {
     "plugins": [
       "~/Documents/ralph-prd-loop-plugin"
     ]
   }
   ```

3. Restart Claude Code to load the plugin.

## Usage

### Create a prd.json file

```json
{
  "project": "My Awesome Project",
  "stories": [
    {
      "id": "US-001",
      "title": "User Authentication",
      "description": "Implement login and logout functionality",
      "priority": 1,
      "acceptanceCriteria": [
        "Users can log in with email and password",
        "Users can log out",
        "Invalid credentials show error message"
      ],
      "passes": false
    },
    {
      "id": "US-002",
      "title": "User Profile Page",
      "description": "Create a profile page showing user information",
      "priority": 2,
      "acceptanceCriteria": [
        "Profile page displays user name and email",
        "Users can edit their display name"
      ],
      "passes": false
    }
  ]
}
```

### Start the loop

```
/prd-loop start ./prd.json --max-iterations 50
```

Claude will begin working on the first incomplete story (lowest priority number).

### Check progress

```
/prd-status
```

Shows current story, completion progress, and iteration counts.

### Cancel the loop

```
/prd-cancel
```

Stops the loop while preserving all progress in prd.json.

## How It Works

1. **Initialization**: `/prd-loop start` reads prd.json and finds the first incomplete story
2. **Working**: Claude implements the story following acceptance criteria
3. **Completion**: When done, Claude outputs `<promise>STORY-ID COMPLETE</promise>`
4. **Advancement**: The stop hook detects completion, updates prd.json, and loads the next story
5. **Termination**: Loop ends when all stories pass or max iterations reached

## Story Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | Yes | Unique identifier (e.g., US-001) |
| `title` | string | Yes | Short description |
| `description` | string | No | Detailed requirements |
| `priority` | number | No | Lower = higher priority (default: 999) |
| `acceptanceCriteria` | array | No | List of requirements |
| `passes` | boolean | No | Set to true when complete |
| `completedAt` | string | Auto | ISO timestamp when completed |

## State File

The plugin maintains state in `.claude/prd-loop.local.md`:

```yaml
---
active: true
prd_path: "./prd.json"
current_story_id: "US-002"
iteration: 3
total_iterations: 15
max_iterations: 100
started_at: "2026-01-22T10:30:00Z"
stories_completed: 1
stories_total: 5
---
```

This file is automatically managed and should be added to `.gitignore`.

## Commands Reference

| Command | Description |
|---------|-------------|
| `/prd-loop start <path> [--max-iterations N]` | Start the loop |
| `/prd-status` | Show current status |
| `/prd-cancel` | Cancel the loop |
| `/prd-help` | Show help |

## Comparison with ralph-wiggum

| Aspect | ralph-wiggum | prd-loop |
|--------|--------------|----------|
| Prompt source | Single prompt repeated | Per-story from prd.json |
| Completion signal | `<promise>TEXT</promise>` | `<promise>US-XXX COMPLETE</promise>` |
| Progress tracking | Iteration counter | Story passes + current ID |
| Termination | Max iterations or promise | All stories pass OR max iterations |

## License

MIT
