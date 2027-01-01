# Arch Linux Dotfiles

> **Environment:** Arch Linux · LXQt / Openbox · Xorg / TTY · `zsh` · `tmux` · `stow`  
> **Branch:** `base-tty-xorg`  
> **Updated:** December 31, 2026

User configuration managed with `stow` from this repository (`~/.dotfiles`). Everything tracked here is user-scoped XDG config, shell/tmux setup, and helper scripts. Machine-local runtime data, profiles, keys, and credentials stay outside Git.

## Repository Layout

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
| `tmux` | `~/.config/tmux/tmux.conf`, `~/.config/tmux/scripts/` |
| `zsh` | `~/.zshenv`, `~/.config/zsh/{.zshenv,.zshrc}`, `~/.config/zsh/conf.d/*.zsh` |

A whitelist `.gitignore` tracks only the files above plus this README. Runtime/local state under `lxqt` (`lxqt-clip.ini`) and `opencode` (`service.json`), local overrides, browser/mail profile data, SSH keys, and vault files are never tracked.

## System Configuration

Machine/system configs are kept separate from this user repository in `/root/.rootfiles/`, applied as root-owned files with `apply-rootfiles.sh` (`install -D`; dry-run by default, `--apply` to install). `.pacnew`/`.pacsave` files are handled with `pacdiff`.

## Stow Linking Strategy

Linking is chosen per module depending on whether a target directory should fold into a single symlink or hold individual file symlinks alongside runtime data:

* **Default folding (`stow <module>`):** `scripts` — `~/.local/bin` is a symlink to `scripts/.local/bin`, so new scripts are picked up automatically.
* **`--no-folding`:** all other modules, so target directories remain real directories that can hold untracked local files (e.g. `~/.config/git/config.local`, `~/.ssh/config.d`, live Firefox/Thunderbird profiles, runtime LXQt state).

Current symlink layout:

* `~/.local/bin` -> `../.dotfiles/scripts/.local/bin`
* `~/.zshenv`, `~/.config/zsh/.zshenv`, `~/.config/zsh/.zshrc`, `~/.config/zsh/conf.d/*.zsh`
* `~/.config/tmux/tmux.conf`
* `~/.config/git/config` (`~/.config/git/config.local` remains an untracked `600` local include)
* `~/.ssh/config` (`~/.ssh` and `~/.ssh/config.d` remain real `700` directories)
* `~/.config/lxqt/*.conf` (runtime `lxqt-clip.ini` untracked)
* `~/.config/openbox/{autostart,environment,menu.xml,rc.xml}`
* `~/.config/opencode/{AGENTS.md,cli.json,opencode.jsonc}`, `~/.config/opencode/{commands,prompts}/*.md` (runtime `service.json` untracked)
* `~/.config/pcmanfm-qt/lxqt/settings.conf`
* `~/.config/qterminal.org/qterminal.ini`
* `~/.config/keepassxc/keepassxc.ini`
* `~/.config/mozilla/firefox/{installs.ini,profiles.ini}` (live profile `punica` is a real directory)
* `~/.config/thunderbird/{installs.ini,profiles.ini}` (live profile `punica` is a real directory)
* `~/SKEL/*.sh`

## Zsh Configuration

Dependencies: `zsh` (tested 5.9.3), `grml-zsh-config` (provides `/etc/zsh/zshrc`), `less` (`PAGER`/`LESSHISTFILE`), `vim` (`EDITOR`/`VISUAL`), and optionally `zsh-autosuggestions` and `zsh-autocomplete` (sourced when installed).

Startup sequence:

1. `~/.zshenv` — minimal bootstrap: establishes XDG defaults and `ZDOTDIR="$XDG_CONFIG_HOME/zsh"`, then explicitly sources `$ZDOTDIR/.zshenv` so fresh TTY login and Xorg terminals load the same environment (Zsh only reads one `.zshenv` before `ZDOTDIR` changes).
2. `/etc/zsh/zshrc` (`grml-zsh-config`) — interactive shells run this system file before `~/.zshrc`. It supplies `append_history`, `share_history`, `extended_history`, `histignorespace`, `auto_cd`, and initializes the completion system with `compinit -d "$COMPDUMPFILE"`. The dotfiles intentionally rely on `grml-zsh-config` for these options instead of duplicating them, and export `COMPDUMPFILE` beforehand so the dump goes to the XDG cache.
3. `~/.config/zsh/.zshenv` — creates the XDG runtime directories (`state/zsh`, `state/less`, `data/zsh`, `cache/zsh/completion`) and sets `HISTFILE`/`HISTSIZE`/`SAVEHIST`, `COMPDUMPFILE`/`ZSH_COMPDUMP`, `DIRSTACKFILE`, `GRML_COMP_CACHE_DIR`/`GRML_IMPORTANT_COMMANDS`, `EDITOR`/`VISUAL`, `PAGER`, `LESSHISTFILE`, and `PATH` with `~/.local/bin` first (deduplicated). `$XDG_DATA_HOME/zsh` must exist for zsh-autocomplete's `chpwd_recent_filehandler` file.
4. `~/.config/zsh/.zshrc` — sources `conf.d/*.zsh` in lexical order and unsets the loop variable:
   * `aliases.zsh` — user aliases (currently empty placeholder).
   * `completion.zsh` — sets the XDG completion cache path and runs `compinit -d "$COMPDUMPFILE"` only if `compdef` is missing (normally already loaded by `/etc/zsh/zshrc`).
   * `functions.zsh` — user functions (currently empty placeholder).
   * `plugins.zsh` — sources `zsh-autosuggestions` then `zsh-autocomplete` when installed. zsh-autocomplete integrates with autosuggestions and tracks recent directories in `$XDG_DATA_HOME/zsh/chpwd-recent-dirs`.
   * `tmux-autoboot.zsh` — on an interactive shell with TTY stdin/stdout, no existing `$TMUX`, no `NO_TMUX`, and `tmux` installed: if no tmux server is running, `exec tmux new-session -s WELCOME`; otherwise picks a random unused session ID in `100–999` (using `shuf`, retrying while `has-session` succeeds) and `exec`s it. Set `NO_TMUX=1` to bypass auto-boot.
5. No `.zprofile`; login and interactive/Xorg shells share the same environment.

Runtime files live under `~/.local/state/zsh` (`history`, `dirs`, `important_commands`), `~/.local/state/less/history`, `~/.local/state/zsh-autocomplete/log`, `~/.local/share/zsh/chpwd-recent-dirs`, and `~/.cache/zsh` (`zcompdump-$ZSH_VERSION`, `completion`, `compcache`).

## Tmux

Dependencies: `tmux` (tested 3.8a), `ncurses` (`tmux-256color` terminfo), `coreutils` (`shuf` for auto-boot session IDs), and optionally `xclip` for Xorg clipboard.

`~/.config/tmux/tmux.conf` behavior:

* General: mouse enabled, vi keys in copy mode and status prompt, history limit 10000, escape-time 0, focus-events on, base window/pane indexes at 1, renumber windows on close.
* `set -g destroy-unattached on` closes a session as soon as no client is attached (not only when its terminal/shell ends): detaching (`prefix + d`) and `tmux new-session -d` destroy the session immediately. Combined with `tmux-autoboot.zsh`, detaching in a TTY exits tmux to the login shell, and the random-session branch only applies when another tmux client/server is still attached.
* Terminal/clipboard: `default-terminal` is `tmux-256color` with truecolor (`Tc`/`RGB`) overrides for `*256color*` terminals; `set-clipboard off` keeps selection in tmux's internal buffer; `xterm-keys on` forwards extended keys to Zsh.
* Prefix is `Ctrl-Space`; `prefix + C-Space` sends a literal prefix to the pane; `prefix + r` reloads `~/.config/tmux/tmux.conf` and displays a confirmation message.
* Keybindings: `prefix + "` / `prefix + %` split down/right in the current pane directory; `prefix + h/j/k/l` navigate panes (vim style); `prefix + c` opens a new window in the current directory; `prefix + Escape` enters copy mode (replaces default `prefix + [`); `prefix + p` pastes the tmux buffer (replaces default previous-window).
* Copy mode (vi): `v` begins selection, `C-v` toggles rectangle selection, `y` and `Y` yank to both the tmux internal buffer and the system clipboard (via `~/.config/tmux/scripts/clipboard.sh`), `P` fetches from the system clipboard, and mouse drag-end automatically yanks to the tmux internal buffer + system clipboard (if `DISPLAY` is set and `xclip` is available). In a TTY, the clipboard integration is skipped; Wayland is out of scope. Other default tmux bindings remain available (e.g. `q`, `x`, `z`, `{`, `}`).

## OpenCode

`~/.config/opencode/` keeps OpenCode's global configuration, prompts, and slash commands:

* `opencode.jsonc` — permission/policy guardrails, tightened `tool_output` (`400` lines / `16384` bytes) and `compaction` (`background: false`, `keep.tokens: 12000`, `buffer: "20%"`, session-model prompt-cache reuse), free Gemma overrides for `title`, `summary`, and built-in `explore` (`gemma-4-26b-a4b-it#none`), disabled built-in `general`, `build`/`plan` isolated from tier subagents, shared rigid `cleaner` (updates `README.md`/`AGENTS.md`, auto-stages/commits explicit paths, asks before `git push`), and 5 coherent Google Gemini/Gemma tier namespaces (`lowest`, `low`, `mid`, `high`, `highest`) with default-deny tool whitelists on read-only/mechanical subagents, `ask`-gated `*/architect` and next-tier `coder`/`auditor` elevation, and explicit `steps` caps across all roles. `default_agent` is omitted so plain `opencode` keeps built-in `build`/`plan`.
* `prompts/*.md` — single source of truth for the 9 role prompts (`orchestrator`, `explore`, `reviewer`, `checker`, `mechanic`, `coder`, `auditor`, `architect`, `cleaner`), loaded into `opencode.jsonc` via `{file:prompts/<role>.md}`.
* `commands/*.md` — `/tier-lowest`, `/tier-low`, `/tier-mid`, `/tier-high`, `/tier-highest` launch the corresponding `<tier>/orchestrator` (model/variant resolved from `opencode.jsonc`); `/finish` runs `cleaner` inline for docs, explicit staging/commit, approval-gated `git push`, and a handoff block.
* `AGENTS.md` — global Git, docs, excluded-path, and agent/tier routing instructions.
* `cli.json` — TUI/terminal preferences. `service.json` remains local and untracked.

## Scripts and Skels

* `scripts/.local/bin/ssh-create-key` — interactive/non-interactive Ed25519 key generator (`-a 100`) with metadata in filename/comment (`user`, `host`, `purpose`, `passphrase`, `created`, `note`).
* `scripts/.local/bin/tty-font-set-interactive.sh` — fzf picker for `/usr/share/kbd/consolefonts`, updates `/etc/vconsole.conf`, and restarts `systemd-vconsole-setup.service`.
* `skels/SKEL/find-file-interactive-execute-command.sh` and `find-file-static-path-interactive-execute-command.sh` — fzf file finders with preview and command execution.

## Browser, Mail, and GUI Configs

* Firefox and Thunderbird track only `installs.ini` and `profiles.ini`, pinning the relative profile `primary` as `Default` with `Locked=1`. Live profile directories are backed up locally and never tracked.
* KeePassXC config sets browser integration (`[Browser] Enabled=true`). Its native messaging manifest under `~/.mozilla/native-messaging-hosts/` is runtime state managed by KeePassXC and Firefox, not a tracked dotfile.
* `pcmanfm-qt` and `qterminal` preferences are tracked; QTerminal window geometry is display-specific.
* Other app config dirs (`~/.config/chromium`, `gtk-3.0`, `htop`, `xed`, `screengrab`, `pavucontrol-qt`, `qps`, `lximage-qt`, etc.) are machine-local and untracked.

## Maintenance Notes

* **Openbox:** `menu.xml` is the stock default with many uninstalled entries; `rc.xml` includes bindings to uninstalled apps and desktops 2–4 while only one desktop is defined; `autostart`/`environment` are comment-only templates.
* **LXQt:** `globalkeyshortcuts.conf` references panel desktop-switch/runner/powermanager actions that should be reconciled with installed plugins; duplicate `Meta+minus` binding pending cleanup.
* **Scripts:** small dependency/usage cleanups pending in `ssh-create-key` and `tty-font-set-interactive.sh`; `skels` static variant has an extra empty-directory guard not yet mirrored in the interactive variant.
