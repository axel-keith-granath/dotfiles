# Arch Linux Dotfiles

## Overview

User-scoped configuration repository for Arch Linux managed with GNU Stow from `~/.dotfiles`. It tracks XDG dotfiles, shell and terminal multiplexer configurations, desktop/browser metadata, OpenCode agent configuration, and helper scripts.

A whitelist `.gitignore` tracks only explicitly listed files plus this README. Machine-local runtime state, live browser and mail profiles, local config overrides, SSH private keys, OpenCode credentials (`service.json`), clipboard history (`lxqt-clip.ini`), and password vaults are excluded from Git.

System-level configuration under `/etc` is kept outside this repository in `/root/.rootfiles/` and applied as root-owned files using `apply-rootfiles.sh` (`install -D`; dry-run by default, `--apply` to install). Package configuration merges (`.pacnew`/`.pacsave`) are handled with `pacdiff`.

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

Linking mode is selected per module depending on whether the target directory can fold into a single symlink or must remain a real directory alongside untracked local files:

* **Default folding (`stow <module>`):** `scripts` — `~/.local/bin` links directly to `~/.dotfiles/scripts/.local/bin`, so new scripts are exposed automatically.
* **`--no-folding` (`stow --no-folding <module>`):** all other modules, keeping target directories real so untracked local files remain isolated:
  * `~/.config/git/config.local` (`600`, local include)
  * `~/.ssh` and `~/.ssh/config.d` (`700`, keys and local includes)
  * `~/.config/lxqt/lxqt-clip.ini` (runtime clipboard state)
  * `~/.config/opencode/service.json` (local runtime/credentials)
  * `~/.config/mozilla/firefox/primary` and `~/.config/thunderbird/primary` (live profile directories)

### Zsh

Startup sequence (no `.zprofile`, so login TTY and interactive Xorg shells share one environment):

1. `~/.zshenv` — sets XDG defaults and `ZDOTDIR="$XDG_CONFIG_HOME/zsh"`, then explicitly sources `$ZDOTDIR/.zshenv` because Zsh only reads one `.zshenv` before `ZDOTDIR` changes.
2. `/etc/zsh/zshrc` (`grml-zsh-config`) — runs before `~/.zshrc` for interactive shells. Provides `append_history`, `share_history`, `extended_history`, `histignorespace`, `auto_cd`, and `compinit -d "$COMPDUMPFILE"`. The dotfiles rely on this system config rather than duplicating those options and export `COMPDUMPFILE` beforehand so dumps stay in the XDG cache.
3. `~/.config/zsh/.zshenv` — creates XDG runtime directories (`state/zsh`, `state/less`, `data/zsh`, `cache/zsh/completion`) and sets `HISTFILE`, `HISTSIZE`, `SAVEHIST`, `COMPDUMPFILE`, `ZSH_COMPDUMP`, `DIRSTACKFILE`, `GRML_COMP_CACHE_DIR`, `GRML_IMPORTANT_COMMANDS`, `EDITOR`, `VISUAL`, `PAGER`, `LESSHISTFILE`, and deduplicated `PATH` with `~/.local/bin` first. `$XDG_DATA_HOME/zsh` is required for `zsh-autocomplete`'s recent directory tracking.
4. `~/.config/zsh/.zshrc` — sources `conf.d/*.zsh` in lexical order and unsets the loop variable:
   * `aliases.zsh` — user aliases placeholder.
   * `completion.zsh` — sets the XDG completion cache path and runs `compinit -d "$COMPDUMPFILE"` only if `compdef` is not already loaded by `/etc/zsh/zshrc`.
   * `functions.zsh` — user functions placeholder.
   * `plugins.zsh` — sources `zsh-autosuggestions` followed by `zsh-autocomplete` when installed. Recent directories are stored in `$XDG_DATA_HOME/zsh/chpwd-recent-dirs`.
   * `tmux-autoboot.zsh` — on an interactive TTY with no existing `$TMUX`, no `NO_TMUX`, and `tmux` installed: runs `exec tmux new-session -s WELCOME` if no server is active; otherwise picks an unused random session ID in `100–999` via `shuf` and `exec`s it.

Runtime files live under `~/.local/state/zsh` (`history`, `dirs`, `important_commands`), `~/.local/state/less/history`, `~/.local/state/zsh-autocomplete/log`, `~/.local/share/zsh/chpwd-recent-dirs`, and `~/.cache/zsh` (`zcompdump-$ZSH_VERSION`, `completion`, `compcache`).

### Tmux

`~/.config/tmux/tmux.conf` configures:

* **General:** mouse support, vi keys in copy mode and status prompt, `history-limit 10000`, `escape-time 0`, `focus-events on`, 1-based window/pane indexing, and automatic window renumbering on close.
* **Session lifecycle:** `destroy-unattached on` closes a session immediately when no client remains attached (including after `prefix + d` or `tmux new-session -d`). Combined with `tmux-autoboot.zsh`, detaching in a TTY exits back to the login shell; the random-session branch only triggers while another tmux server/client is running.
* **Terminal and clipboard:** `default-terminal` is `tmux-256color` with truecolor (`Tc`/`RGB`) overrides for `*256color*` terminals, `set-clipboard off`, and `xterm-keys on` for extended key forwarding.
* **Prefix and keybindings:** prefix is `Ctrl-Space` (`prefix + C-Space` sends a literal prefix). `prefix + r` reloads `~/.config/tmux/tmux.conf` with a confirmation message. `prefix + "` and `prefix + %` split down/right in the current pane directory; `prefix + c` opens a new window in the current directory; `prefix + h/j/k/l` navigate panes; `prefix + Escape` enters copy mode (replacing `prefix + [`); `prefix + p` pastes the tmux buffer (replacing previous-window).
* **Copy mode (vi):** `v` starts selection, `C-v` toggles rectangle selection, `y` and `Y` yank to the internal buffer and system clipboard (via `~/.config/tmux/scripts/clipboard.sh`), `P` pastes from the system clipboard, and mouse drag-end yanks to both when `DISPLAY` is set and `xclip` is available. Clipboard integration is skipped on a plain TTY; Wayland is out of scope.

### OpenCode

`~/.config/opencode/` contains global OpenCode configuration, role prompts, and slash commands:

* `opencode.jsonc` — permission/policy guardrails, bounded `tool_output` (`400` lines / `16384` bytes), `compaction` (`background: false`, `keep.tokens: 12000`, `buffer: "20%"`, prompt-cache reuse), free Gemma overrides for `title`, `summary`, and built-in `explore`, disabled built-in `general`, isolated `build`/`plan` agents, shared `cleaner` agent, and five tiered Google Gemini/Gemma namespaces (`lowest`, `low`, `mid`, `high`, `highest`) with default-deny tool whitelists on read-only/mechanical subagents, `ask`-gated `*/architect` and next-tier `coder`/`auditor` elevation, and explicit `steps` caps. `default_agent` is omitted so plain `opencode` keeps built-in `build`/`plan`.
* `prompts/*.md` — single source of truth for the nine role prompts (`orchestrator`, `explore`, `reviewer`, `checker`, `mechanic`, `coder`, `auditor`, `architect`, `cleaner`), loaded into `opencode.jsonc` via `{file:prompts/<role>.md}`.
* `commands/*.md` — `/tier-lowest`, `/tier-low`, `/tier-mid`, `/tier-high`, and `/tier-highest` launch `<tier>/orchestrator`; `/finish` runs `cleaner` inline for documentation updates, explicit staging/commit, approval-gated `git push`, and a handoff summary.
* `AGENTS.md` — global Git, documentation, excluded-path, and agent/tier routing rules.
* `cli.json` — TUI/terminal preferences. `service.json` remains local and untracked.

### Scripts and Skels

* `scripts/.local/bin/ssh-create-key` — interactive/non-interactive Ed25519 SSH key generator (`-a 100`) embedding metadata (`user`, `host`, `purpose`, `passphrase`, `created`, `note`) in filename and comment.
* `scripts/.local/bin/tty-font-set-interactive.sh` — `fzf` picker over `/usr/share/kbd/consolefonts` that updates `/etc/vconsole.conf` and restarts `systemd-vconsole-setup.service`.
* `skels/SKEL/find-file-interactive-execute-command.sh` and `skels/SKEL/find-file-static-path-interactive-execute-command.sh` — `fzf` file finders with preview and command execution.

### Browser, Mail, and GUI Configs

* **Firefox and Thunderbird:** track only `installs.ini` and `profiles.ini`, pinning the relative `primary` profile as `Default` with `Locked=1`. Live profile directories stay local and untracked.
* **KeePassXC:** enables browser integration (`[Browser] Enabled=true`). Native messaging manifests under `~/.mozilla/native-messaging-hosts/` are runtime state managed by KeePassXC and Firefox, not tracked dotfiles.
* **Desktop apps:** `lxqt`, `openbox`, `pcmanfm-qt`, and `qterminal` preferences are tracked. QTerminal window geometry is display-specific.
* **Local-only app configs:** directories such as `~/.config/chromium`, `gtk-3.0`, `htop`, `xed`, `screengrab`, `pavucontrol-qt`, `qps`, and `lximage-qt` remain machine-local and untracked.

## Dependencies & System Requirements

| Module / Feature | Required Packages | Optional Packages |
| :--- | :--- | :--- |
| Core repository / linking | `stow`, `git` | — |
| `zsh` | `zsh`, `grml-zsh-config`, `less`, `vim` | `zsh-autosuggestions`, `zsh-autocomplete` |
| `tmux` | `tmux`, `ncurses`, `coreutils` | `xclip` (Xorg clipboard) |
| `ssh` & `ssh-create-key` | `openssh` | — |
| `tty-font-set-interactive.sh` | `fzf`, `kbd`, `systemd` | `sudo` (writes/service restart) |
| `skels` | `fzf`, `coreutils` | — |
| `opencode` | `opencode` | — |
| `firefox` | `firefox` | — |
| `thunderbird` | `thunderbird` | — |
| `keepassxc` | `keepassxc` | — |
| `lxqt` / `openbox` / `pcmanfm-qt` / `qterminal` | `lxqt`, `openbox`, `pcmanfm-qt`, `qterminal` | — |
| System config management (external) | `pacman-contrib` (`pacdiff`) | — |

## Usage & Maintenance

### Common Commands

```sh
# Link folded module
cd ~/.dotfiles && stow scripts

# Link all other modules without folding
cd ~/.dotfiles && stow --no-folding firefox git keepassxc lxqt openbox opencode pcmanfm-qt qterminal skels ssh thunderbird tmux zsh

# Bypass tmux auto-boot for a single shell session
NO_TMUX=1 zsh

# Verify no broken symlinks exist under $HOME
find "$HOME" -maxdepth 5 -xtype l 2>/dev/null
```

### Tmux Quick Reference

* Prefix: `Ctrl-Space`
* Reload config: `prefix + r`
* Detach (destroys session when `destroy-unattached on`): `prefix + d`
* Split panes (cwd): `prefix + "` (horizontal), `prefix + %` (vertical)
* Navigate panes: `prefix + h/j/k/l`
* Copy mode (vi): `prefix + Escape`, select with `v`/`C-v`, yank with `y`/`Y`, paste with `prefix + p` or `P`

### Current Maintenance Notes

* **Openbox:** `menu.xml` is the stock default with entries for uninstalled apps; `rc.xml` binds uninstalled apps and desktops 2–4 while only one desktop is defined; `autostart` and `environment` are comment-only templates.
* **LXQt:** `globalkeyshortcuts.conf` references panel desktop-switch, runner, and power-manager actions to reconcile with installed plugins; duplicate `Meta+minus` binding remains to be cleaned up.
* **Scripts and Skels:** minor dependency/usage cleanups remain in `ssh-create-key` and `tty-font-set-interactive.sh`; the empty-directory guard in `find-file-static-path-interactive-execute-command.sh` is not yet mirrored in `find-file-interactive-execute-command.sh`.
* **QTerminal:** review hardcoded path/font/geometry settings for portability across machines and displays.
