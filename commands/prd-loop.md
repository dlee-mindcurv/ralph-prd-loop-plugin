# /prd-loop - Start PRD Loop

Start iterating through user stories in a prd.json file.

## Usage

```
/prd-loop start <path-to-prd.json> [--max-iterations N]
```

## Arguments

- `path`: Path to prd.json file (required)
- `--max-iterations N`: Maximum total iterations before stopping (default: 100)

## Instructions

When the user invokes `/prd-loop`, execute the setup script to initialize the loop:

1. Run the setup script with the provided arguments:
   ```bash
   bash $CLAUDE_PLUGIN_DIR/scripts/setup-prd-loop.sh <path> [--max-iterations N]
   ```

2. If setup succeeds, read the state file at `.claude/prd-loop.local.md` to get the current story details.

3. Begin working on the first story immediately. Follow the instructions in the state file.

4. When you complete a story (all acceptance criteria met), output:
   ```
   <promise>STORY-ID COMPLETE</promise>
   ```

The stop hook will automatically detect completion and advance to the next story.

## prd.json Format

The prd.json file should have this structure:

```json
{
  "project": "Project Name",
  "stories": [
    {
      "id": "US-001",
      "title": "Story Title",
      "description": "What this story accomplishes",
      "priority": 1,
      "acceptanceCriteria": [
        "Criterion 1",
        "Criterion 2"
      ],
      "passes": false
    }
  ]
}
```

- `id`: Unique story identifier (used in promise tag)
- `priority`: Lower numbers = higher priority (worked on first)
- `passes`: Set to true when story is complete
- `acceptanceCriteria`: List of requirements that must be met
