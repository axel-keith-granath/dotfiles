# Arch Linux Dotfiles

## Overview

User-scoped configuration repository for Arch Linux managed with GNU Stow from `~/.dotfiles`. It tracks XDG dotfiles, shell and terminal multiplexer configurations, desktop/browser/mail configuration files, OpenCode agent configuration, and helper scripts using a whitelist `.gitignore`.

## Module Layout

| Module | Stowed target(s) |
| :--- | :--- |
| `firefox` | `~/.config/mozilla/firefox/{installs.ini,profiles.ini}` |
| `git` | `~/.config/git/config` |
| `keepassxc` | `~/.config/keepassxc/keepassxc.ini` |
| `lxqt` | `~/.config/lxqt/*.conf` |
| `openbox` | `~/.config/openbox/{autostart,environment,menu.xml,rc.xml}` |
| `opencode` | `~/.config/opencode/{AGENTS.md,cli.json,opencode.jsonc}`, `~/.config/opencode/{commands,prompts}/*.md` |
| `pcmanfm-qt` | `~/.config/pcmanfm-qt/lxqt/settings.conf` |
| `qterminal` | `~/.config/qterminal.org/qterminal.ini` |
| `scripts` | `~/.local/bin` |
| `skels` | `~/SKEL/*.sh` |
| `ssh` | `~/.ssh/config` |
| `thunderbird` | `~/.config/thunderbird/{installs.ini,profiles.ini}` |
| `tmux` | `~/.config/tmux/tmux.conf`, `~/.config/tmux/scripts/clipboard.sh` |
| `zsh` | `~/.zshenv`, `~/.config/zsh/{.zshenv,.zshrc}`, `~/.config/zsh/conf.d/*.zsh` |

## Configuration

### Stow Linking Strategy

* **Default folding (`stow <module>`):** `scripts` — links `~/.local/bin` directly to `~/.dotfiles/scripts/.local/bin`.
* **`--no-folding` (`stow --no-folding <module>`):** all other modules — symlinks individual files while keeping target directories real so local runtime data remains separate from tracked links.

### Zsh

Login TTY and interactive Xorg shells share a single environment (no `.zprofile`):

1. `~/.zshenv` — sets XDG defaults and `ZDOTDIR="$XDG_CONFIG_HOME/zsh"`, then sources `$ZDOTDIR/.zshenv` so both login and non-login shells load the same environment.
2. `/etc/zsh/zshrc` (`grml-zsh-config`) — provides core interactive shell options (`append_history`, `share_history`, `extended_history`, `histignorespace`, `auto_cd`) and runs `compinit -d "$COMPDUMPFILE"`.
3. `~/.config/zsh/.zshenv` — creates XDG state/data/cache directories and exports `HISTFILE`, `HISTSIZE`, `SAVEHIST`, `COMPDUMPFILE`, `ZSH_COMPDUMP`, `DIRSTACKFILE`, `GRML_COMP_CACHE_DIR`, `GRML_IMPORTANT_COMMANDS`, `EDITOR`, `VISUAL`, `PAGER`, `LESSHISTFILE`, and deduplicated `PATH` with `~/.local/bin` first.
4. `~/.config/zsh/.zshrc` — sources `conf.d/*.zsh` in lexical order:
   * `aliases.zsh` — user aliases placeholder.
   * `completion.zsh` — sets the XDG completion cache path and runs `compinit -d "$COMPDUMPFILE"` if `compdef` is not yet defined.
   * `functions.zsh` — user functions placeholder.
   * `plugins.zsh` — sources `zsh-autosuggestions` and `zsh-autocomplete` when installed.
   * `tmux-autoboot.zsh` — on an interactive TTY with no `$TMUX`, no `NO_TMUX`, and `tmux` installed: starts session `WELCOME` when no tmux server is active, or attaches to a new random session ID in `100–999` (via `shuf`) when a server is already running.

Runtime files are directed to `~/.local/state/zsh`, `~/.local/state/less`, `~/.local/share/zsh`, and `~/.cache/zsh`.

### Tmux

`~/.config/tmux/tmux.conf` and `~/.config/tmux/scripts/clipboard.sh` configure:

* **General:** mouse support, vi keys in copy mode and status prompt, `history-limit 10000`, `escape-time 0`, `focus-events on`, 1-based window/pane indexing, and automatic window renumbering.
* **Session lifecycle:** `destroy-unattached on` closes a session immediately when no client remains attached (including on detach).
* **Terminal and clipboard:** `default-terminal` is `tmux-256color` with truecolor (`Tc`/`RGB`) overrides for `*256color*` terminals, `set-clipboard off`, and `xterm-keys on`. Copy/paste uses `clipboard.sh`, which bridges to `xclip` when `DISPLAY` is set and degrades cleanly on a TTY.
* **Prefix and bindings:** prefix is `Ctrl-Space` (`prefix + C-Space` sends a literal prefix). `prefix + r` reloads the config; `prefix + "` and `prefix + %` split in the current directory; `prefix + c` opens a new window in the current directory; `prefix + h/j/k/l` navigate panes; `prefix + Escape` enters copy mode; `prefix + p` pastes the tmux buffer.
* **Copy mode (vi):** `v` starts selection, `C-v` toggles rectangle selection, `y`/`Y` yank to the tmux buffer and X11 clipboard, `P` pastes from the X11 clipboard, and mouse drag-end yanks when `DISPLAY` and `xclip` are available.

### Git and SSH

* `git/.config/git/config` — sets `init.defaultBranch = default`, `pull.ff = only`, `push.autoSetupRemote = true`, `fetch.prune = true`, and includes `~/.config/git/config.local` if present for machine-local overrides.
* `ssh/.ssh/config` — enables `AddKeysToAgent yes`, `IdentitiesOnly yes`, and `HashKnownHosts yes` for `Host *`, and includes `~/.ssh/config.d/*` if present for per-host overrides.

### OpenCode

`~/.config/opencode/` provides global OpenCode configuration, role prompts, and slash commands:

* `opencode.jsonc` — permission/policy rules, bounded `tool_output` (`400` lines / `16384` bytes), `compaction` (`background: false`, `keep.tokens: 12000`, `buffer: "20%"`, session-model prompt-cache reuse), Gemma overrides for `title`, `summary`, and built-in `explore`, disabled `general`, isolated `build`/`plan`, shared `cleaner`, and five tiered Google Gemini/Gemma namespaces (`lowest`, `low`, `mid`, `high`, `highest`) with tool whitelists on read-only/mechanical subagents, `ask`-gated `*/architect` and next-tier `coder`/`auditor` elevation, and per-role `steps` caps.
* `prompts/*.md` — role prompts (`orchestrator`, `explore`, `reviewer`, `checker`, `mechanic`, `coder`, `auditor`, `architect`, `cleaner`), loaded via `{file:prompts/<role>.md}`.
* `commands/*.md` — `/tier-lowest`, `/tier-low`, `/tier-mid`, `/tier-high`, `/tier-highest` launch `<tier>/orchestrator`; `/finish` invokes `cleaner` for documentation checks, explicit staging/commit, approval-gated `git push`, and a handoff block.
* `AGENTS.md` — global Git, documentation, excluded-path, and agent/tier routing instructions.
* `cli.json` — TUI and terminal UI preferences.

### Scripts and Skels

* `scripts/.local/bin/ssh-create-key` — interactive or flag-driven Ed25519 SSH key generator (`-a 100`) embedding metadata (`user`, `host`, `purpose`, `passphrase`, `created`, `note`) in the filename and key comment.
* `scripts/.local/bin/tty-font-set-interactive.sh` — `fzf` console font picker over `/usr/share/kbd/consolefonts` that previews entries with `file`, updates `FONT=` in `/etc/vconsole.conf`, and restarts `systemd-vconsole-setup.service`.
* `skels/SKEL/find-file-interactive-execute-command.sh` — template `fzf` picker taking a target directory argument with `file` preview and command execution hook.
* `skels/SKEL/find-file-static-path-interactive-execute-command.sh` — template `fzf` picker for a statically configured directory (`$HOME` by default) with an empty-directory guard, `file -L` preview, and command execution hook.

### Browser, Mail, and Desktop Configs

* **Firefox (`firefox`) and Thunderbird (`thunderbird`):** track `installs.ini` and `profiles.ini`, pinning the relative `primary` profile as `Default` with `Locked=1`.
* **KeePassXC (`keepassxc`):** tracks `keepassxc.ini` with browser integration enabled (`[Browser] Enabled=true`).
* **Desktop (`lxqt`, `openbox`, `pcmanfm-qt`, `qterminal`):** tracks LXQt panel/session/shortcut/appearance configs, Openbox templates/keybindings (`autostart`, `environment`, `menu.xml`, `rc.xml`), PCManFM-Qt settings, and QTerminal settings.

## Dependencies & System Requirements

| Module / Feature | Required Packages | Optional Packages |
| :--- | :--- | :--- |
| Core repository / linking | `stow`, `git` | — |
| `zsh` | `zsh`, `grml-zsh-config`, `less`, `vim` | `zsh-autosuggestions`, `zsh-autocomplete` |
| `tmux` | `tmux`, `ncurses`, `coreutils` | `xclip` (Xorg clipboard) |
| `ssh` & `ssh-create-key` | `openssh` | — |
| `tty-font-set-interactive.sh` | `bash`, `fzf`, `kbd`, `systemd`, `file`, `sed`, `grep`, `findutils`, `coreutils` | `sudo` (required when not root) |
| `skels` | `bash`, `fzf`, `file`, `findutils`, `coreutils` | — |
| `opencode` | `opencode` | — |
| `firefox` | `firefox` | — |
| `thunderbird` | `thunderbird` | — |
| `keepassxc` | `keepassxc` | — |
| `lxqt` / `openbox` / `pcmanfm-qt` / `qterminal` | `lxqt`, `openbox`, `pcmanfm-qt`, `qterminal` | — |

## Usage

### Linking Modules

```sh
# Folded module
cd ~/.dotfiles && stow scripts

# Non-folded modules
cd ~/.dotfiles && stow --no-folding firefox git keepassxc lxqt openbox opencode pcmanfm-qt qterminal skels ssh thunderbird tmux zsh

# Check for broken symlinks under $HOME
find "$HOME" -maxdepth 5 -xtype l 2>/dev/null
```

### Shell and Scripts

```sh
# Start Zsh without tmux auto-boot
NO_TMUX=1 zsh

# Show ssh-create-key options
ssh-create-key -H

# Interactively select and apply a TTY console font
tty-font-set-interactive.sh
```

### Tmux Quick Reference

* Prefix: `Ctrl-Space`
* Reload config: `prefix + r`
* Detach (closes session with `destroy-unattached on`): `prefix + d`
* Split panes in cwd: `prefix + "` (horizontal), `prefix + %` (vertical)
* Navigate panes: `prefix + h/j/k/l`
* Copy mode (vi): `prefix + Escape`, select with `v`/`C-v`, yank with `y`/`Y`, paste with `prefix + p` or `P`
