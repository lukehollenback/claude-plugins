---
name: python-standards
description: Python tooling rules: use uv for Python itself, virtual environments, dependencies, scripts and tools, never pip, venv or the system Python. Use before installing Python or a package, creating a project or environment, or running Python code.
---

# Python Standards

## Use `uv` for Everything

`uv` replaces `pip`, `venv`, `pipx`, `pyenv` and the system Python. Docs → https://docs.astral.sh/uv/.

| Task | Command |
|---|---|
| Install or pin a Python version | `uv python install 3.13` → `uv python pin 3.13` |
| Start a project | `uv init` |
| Add or remove a dependency | `uv add httpx`, `uv add --dev pytest`, `uv remove httpx` |
| Create or update the environment | `uv sync` |
| Run anything in the project | `uv run pytest`, `uv run python -m app` |
| Run a one-off tool | `uvx ruff check` |
| A single-file script with dependencies | `uv add --script tool.py httpx` → `uv run tool.py` |

- Never `pip install`, `python -m venv`, or call the system `python3` for project work. If uv is missing, say so and install it (fail fast); don't fall back to pip.
- Commit `pyproject.toml`, `uv.lock` and `.python-version`. Ignore `.venv/` and `__pycache__/`.
- Standalone scripts declare their dependencies inline (PEP 723, written by `uv add --script`) and start with `#!/usr/bin/env -S uv run --script`, so they run anywhere uv is installed.
