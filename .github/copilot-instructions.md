# Copilot Instructions

## Project Overview

**AgentSkills** is a unified AI programming workflow skill that dispatches tasks to different AI coding assistants (Codex, OpenCode, Copilot, Cursor Agent, Claude Code). It installs as a Claude Code skill and provides a single `ai` command to route tasks to the appropriate tool.

The only skill in this repo is `skills/ai-dispatch/`, which contains:
- `ai.sh` — primary shell entry point (source this to get `ai` as a shell function)
- `ai-dispatch.py` — Python CLI with tmux session management
- `ai-dispatch.sh` — alternative shell implementation
- `examples/` — example algorithm implementations used for testing the skill

## Testing

No build step required. Python 3.9+ and `pytest` are the only requirements.

```bash
# Run all tests
cd skills/ai-dispatch
python -m pytest examples/ -v

# Run a single test file
python -m pytest examples/test_bubble_sort_pytest.py -v

# Run a single test class
python -m pytest examples/test_bubble_sort_pytest.py::TestBoundaryCases -v

# Run a single test method
python -m pytest examples/test_bubble_sort_pytest.py::TestNormalCases::test_sort_small_list_integers -v

# Run with unittest
python -m unittest examples.test_bubble_sort.TestBubbleSort.test_empty_list
```

## Architecture

### Skill Dispatcher Pattern

`ai.sh` exposes an `ai` function that routes commands to tools based on the first argument:

| Command | Tool | Use Case |
|---------|------|----------|
| `ai codex` / `ai c` | Codex CLI | Research, code review, explanation |
| `ai opencode` / `ai o` | OpenCode CLI | Writing features, bug fixes, refactoring |
| `ai copilot` / `ai cp` | GitHub Copilot CLI | General Copilot queries |
| `ai cursor` / `ai ca` | Cursor Agent | Cursor-specific tasks |
| `ai claude` / `ai cl` | Claude Code CLI | Claude-specific tasks |

### Tmux Session Management

When inside a tmux session, the `ai` command routes to named windows in the `ai-workflow` session:

```
ai-workflow session:
├── 0: main/claude
├── 1: codex
├── 2: opencode
├── 3: copilot   (created on demand)
├── 4: cursor    (created on demand)
└── 5: claude    (created on demand)
```

Navigation shortcuts: `ai gc` (goto-codex), `ai go` (goto-opencode), `ai s` (split pane), `ai ls` (list windows).

Without tmux, commands run directly in the current shell.

### Tool Discovery

Scripts check tools in this order:
1. Hardcoded paths: `$HOME/.npm-global/bin/codex`, `$HOME/.opencode/bin/opencode`, etc.
2. Fall back to `$PATH` via `which`/`shutil.which`
3. Emit warnings (not errors) for missing tools

## Key Conventions

### Python Code Style

- **Python 3.9+ type hints**: Use `list[T]` and `dict[K, V]` directly — not `List[T]` from `typing`
- **Generic functions**: Use `TypeVar` for functions that work on any comparable type
- **Immutability**: Sort functions always copy the input (`arr = items.copy()`) and return a new list — never mutate in place
- **`from __future__ import annotations`**: Used in all Python files for forward reference compatibility

### Test Organization

Tests in `examples/` are grouped into classes by scenario:
- `TestNormalCases` — typical inputs
- `TestBoundaryCases` — empty, single element, two elements
- `TestEdgeCases` — duplicates, already-sorted, reverse-sorted, large inputs
- Additional classes for type-specific behavior (strings, floats, tuples)

### Shell Script Style

- Always `set -e` at the top
- Use `escape_single_quotes()` helper before interpolating user prompts into shell commands
- Check `[ -n "${TMUX:-}" ]` (not `$TMUX`) to detect tmux context

## External Tool Installation

```bash
npm install -g @anthropics/codex
curl -fsSL https://opencode.ai/install | bash
gh extension install github/gh-copilot   # or install standalone copilot
curl -fsSL https://cursor.com/install | bash
curl -fsSL https://claude.ai/install.sh | bash
```
