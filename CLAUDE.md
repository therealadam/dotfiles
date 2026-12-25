# CLAUDE.md

- Config is single-layer, owned entirely by this repo. Secrets live in `.secrets`, sourced conditionally.
- Dotfiles are symlinked by mise tasks in `mise.toml`. Re-link with `mise run dotfiles:link:all` after changes (`dotfiles:link:bin` for new `bin/` scripts).
- `OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES` is a Ruby-on-macOS workaround.
