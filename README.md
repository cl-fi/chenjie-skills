# Chenjie Skills

Extracted and customized skills from [`mattpocock/skills`](https://github.com/mattpocock/skills), focused on grilling and durable research.

## Included Skills

### Productivity

- `grill-me` - user-invoked entry point for a grilling session.
- `grilling` - reusable model-invoked grilling workflow used by `grill-me` and `grill-with-docs`.

### Engineering

- `grill-with-docs` - user-invoked grilling entry point that also uses domain modeling.
- `domain-modeling` - supporting skill for glossary and ADR work.
- `research` - user-invoked durable research workflow.

## Invocation Notes

- `research` has been changed to user-invoked only with `disable-model-invocation: true`.
- The original grill architecture is preserved: `grill-me` remains separate from `grilling`, and `grill-with-docs` still composes `grilling` with `domain-modeling`.
- `domain-modeling` includes its supporting `ADR-FORMAT.md` and `CONTEXT-FORMAT.md` files.

## Local Install

Run the installer and choose a scope from the menu:

```bash
./scripts/link-skills.sh
```

The interactive menu offers:

- `global` - available across projects in Codex and Claude Code.
- `project` - available only inside one project.

For scripts or non-interactive use, pass the scope explicitly.

Install globally:

```bash
./scripts/link-skills.sh --scope global
```

Install into one project only:

```bash
./scripts/link-skills.sh --scope project --project-dir /path/to/project
```

Global installation links each skill into:

- `$HOME/.agents/skills` for Codex and other Agent Skills-compatible harnesses.
- `$HOME/.claude/skills` for Claude Code.

Project-level installation links each skill into:

- `<project-dir>/.agents/skills` for Codex and other Agent Skills-compatible harnesses.
- `<project-dir>/.claude/skills` for Claude Code.

It only creates or updates symlinks. If a destination already contains a real file or directory with the same skill name, the script skips it instead of deleting anything.
