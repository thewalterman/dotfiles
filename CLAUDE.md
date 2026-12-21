# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A [chezmoi](https://www.chezmoi.io/) dotfiles repository for a DevOps/Kubernetes-focused development environment running on Debian/Ubuntu. Chezmoi maps files using naming conventions: `dot_` prefix → `.` in home, `dot_config/` → `~/.config/`.

## Applying changes

```bash
# Apply all dotfiles to home directory
chezmoi apply

# Preview changes before applying
chezmoi diff

# Apply a single file
chezmoi apply ~/.config/fish/config.fish

# Update mise and all managed tools
mise run full-upgrade
```

## Checks

```bash
shellcheck run_onchange_after_setup-herdr.sh
chezmoi execute-template < dot_gitconfig.tmpl   # render a template with current chezmoi data
```

## Bootstrap a new machine

```bash
# 1. Run bootstrap (system packages, Docker, FiraCode Nerd Fonts, mise, Claude Code, Fish) — `install.sh` in this repo
wget -qO- https://raw.githubusercontent.com/thewalterman/dotfiles/main/install.sh | bash
# 2. Reboot, then apply dotfiles (requires an SSH key authorized on GitHub)
mise x chezmoi -- chezmoi init --apply git@github.com:thewalterman/dotfiles.git
# 3. Install all mise-managed tools
mise install
# 4. Open nvim and wait for lazy.nvim to install plugins
nvim
```

## Architecture

### File naming (chezmoi conventions)

- `dot_foo` → `~/.foo`
- `dot_config/bar/` → `~/.config/bar/`
- `*.tmpl` → processed as Go templates before deployment (e.g. `dot_gitconfig.tmpl` injects email/name from chezmoi data)
- `create_foo` → written only if the target doesn't exist yet; later edits in the repo do not propagate to existing machines

### Runtime tool management

All CLI tools and runtimes (neovim, kubectl, helm, k9s, lazygit, yazi, node, java, ast-grep, tree-sitter, starship, navi, herdr, etc.) are managed by **mise** (`dot_config/mise/config.toml`), mostly set to `"latest"`. Pinned exceptions: `helm = "3"`, `kubectl = "1.36"`, `node = "24"`, `java = "temurin-17"`. Do not assume system-installed versions.

### Shell startup chain

Fish (`dot_config/fish/config.fish`) initializes aliases/abbreviations, then mise → starship → fzf → zoxide (`--cmd cd`, so `cd` is zoxide) → navi widget. Bash (`dot_bashrc`) is the fallback: mise → starship → zoxide → fzf, no navi widget. `dot_profile` (login shells) sources `.bashrc` and prepends `~/bin` and `~/.local/bin` to `PATH`.

### Key configs

| File | Purpose |
| ------ | --------- |
| `dot_config/fish/config.fish` | Fish shell with abbreviations for git, docker, k8s, helm, flux |
| `dot_config/mise/config.toml` | Dev tools (mostly `latest`, a few pinned), env (`EDITOR`, `KUBE_EDITOR`), `full-upgrade` task |
| `dot_config/starship.toml` | Starship prompt config (kubernetes context in right prompt, per-language symbols) |
| `dot_config/nvim/` | LazyVim-based Neovim with custom plugins |
| `dot_config/k9s/` | K9s with custom hotkeys, aliases, skins, debug plugin |
| `dot_config/ghostty/config.ghostty` | Ghostty terminal with FiraCode Nerd Font, Dark Pastel theme, `dot_config/wallpaper/matrix.jpg` background, `ssh-env`/`sudo` shell integration; the first terminal opens Herdr via `initial-command` |
| `dot_config/navi/` | Navi cheatsheet config + custom cheats (`docker`, `flux`, `helm`, `k8s`), fzf/fish-wired |
| `dot_config/herdr/config.toml` | Herdr (terminal multiplexer for coding agents) config: tokyo-night theme, prefix `Ctrl+b`, popups for lazygit/lazydocker/k9s |
| `run_onchange_after_setup-herdr.sh` | Herdr setup: `mise install herdr`, installs missing herdr plugins (e.g. `ChmaraX/herdr-nvim`) via `herdr plugin install`, runs `herdr integration install claude` (hook script + `SessionStart` entry in `~/.claude/settings.json`), regenerates `~/.claude/skills/herdr/SKILL.md` from `herdr --skill`. Re-runs only when the script changes — add plugins to its `plugins` array |
| `dot_gitconfig.tmpl` | Templated git config (email/name from chezmoi data or defaults) |
| `dot_claude/CLAUDE.md` | Global Claude Code config — deploys to `~/.claude/CLAUDE.md` |
| `dot_claude/create_settings.json` | Claude Code `settings.json` (permissions, auto-mode deny rules, plugins). `create_` — only seeds a missing `~/.claude/settings.json`; herdr setup also writes to that file |
| `dot_claude/agents/` | Custom Claude Code subagent definitions — deploys to `~/.claude/agents/` |
| `dot_claude/skills/` | Custom Claude Code skills — deploys to `~/.claude/skills/` |

### Neovim plugins (LazyVim base)

Custom additions live in `dot_config/nvim/lua/plugins/`. Key plugins: bufferline (Shift+arrows), smart-splits (Alt+arrows), nvim-spider, snacks (picker with hidden files), tokyonight (transparent), herdr-nvim (sidebar/file-picker integration when running inside Herdr), nvim-numbertoggle, markdown (markdownlint with MD013 disabled). `lua/config/options.lua` disables snacks animations, enables wrap, sets spelllang `en`/`it`.

### Fish abbreviations pattern

Abbreviations use `abbr -a name 'expansion'`. Many use `--set-cursor='%'` for cursor positioning mid-command — the `%` is replaced by the cursor position at expansion (e.g. `gc` expands to `git commit -m ''` with cursor inside quotes).

### Fish functions

Custom functions live in `dot_config/fish/functions/`:

- `y` — Yazi file browser with CWD integration (changes shell directory on exit)
- `fcd` — fzf directory picker (uses `fd` + `eza` preview) that `cd`s into the selection
- `fkube` — Kubernetes fuzzy-select utilities

### Claude Code agents

`dot_claude/agents/` contains subagent definitions (name/description/model in each file's own frontmatter) that deploy to `~/.claude/agents/`.

### Claude Code skills

`dot_claude/skills/` contains skill definitions (name/description in each file's own frontmatter) that deploy to `~/.claude/skills/`. Each skill expects its underlying tool (`terraform`, `infracost`, `trivy`, `kube-score`, `gitleaks`, `shellcheck`) on `PATH` via mise and tells the user to `mise use -g <tool>` if missing — none of these are in the default `dot_config/mise/config.toml` tool set.

### Chezmoi ignore

`.chezmoiignore` lists files in the repo that chezmoi does NOT deploy: `README.md`, `CLAUDE.md`, `install.sh`. These are meta files only; `install.sh` is the bootstrap script, fetched raw from GitHub (see README.md).

### Chezmoi template data

Template variables (`.email`, `.name`, `.username`, `.signingkey`) are sourced from `~/.config/chezmoi/chezmoi.toml` (not tracked in this repo). View or edit with `chezmoi edit-config`. Defaults are hardcoded in `dot_gitconfig.tmpl` as fallbacks (`.signingkey` has none: if set, it also enables `commit.gpgsign`).

### Ghostty pane/tab keybindings

Custom bindings only; list all active ones with `ghostty +list-keybinds`.

| Binding | Action |
| --------- | -------- |
| Ctrl+Shift+{ / } | Move tab left/right |
| Ctrl+Shift+" | Split pane right |
| Ctrl+Shift+_ | Split pane down |
| Ctrl+Shift+arrows | Focus Ghostty split in that direction; passed through to Herdr (same binding) when there is no split to focus |
| Ctrl+Tab / Ctrl+Shift+Tab | Next/previous Ghostty tab; passed through to Herdr (same binding) when there is only one tab |
