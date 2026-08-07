---
name: python-conventions
description: Package management and project setup conventions for Python work. Use when writing, editing, or setting up Python code or projects.
---

- Use uv for everything (uv add, uv run, etc).
- Do not use old-fashioned package management methods like poetry, pip, or easy_install.
- Make sure there is a pyproject.toml file in the project root. If there isn't one, create it with `uv init`.
