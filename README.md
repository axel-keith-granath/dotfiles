# Arch Linux Dotfiles

> **Environment:** Arch Linux · LXQt / Openbox · Xorg / TTY · `zsh` · `tmux` · `stow`  
> **Branch:** `base-tty-xorg`  
> **Updated:** December 30, 2026

User configuration managed with `stow` from this repository (`~/.dotfiles`). Everything tracked here is user-scoped XDG config, shell/tmux setup, and helper scripts. Machine-local runtime data, profiles, keys, and credentials stay outside Git.

## Repository Layout

| Module | Stowed target(s) |
| :--- | :--- |
| `firefox` | `~/.config/mozilla/firefox/{installs.ini,profiles.ini}` |
| `git` | `~/.config/git/config` |
| `keepassxc` | `~/.config/keepassxc/keepassxc.ini` |
| `lxqt` | `~/.config/lxqt/*.conf` |
| `openbox` | `~/.config/openbox/{autostart,environment,menu.xml,rc.xml}` |
| `pcmanfm-qt` | `~/.config/pcmanfm-qt/lxqt/settings.conf` |
| `qterminal` | `~/.config/qterminal.org/qterminal.ini` |
| `scripts` | `~/.local/bin` |
| `skels` | `~/SKEL/*.sh` |
| `ssh` | `~/.ssh/config` |
| `thunderbird` | `~/.config/thunderbird/{installs.ini,profiles.ini}` |
| `tmux` | `~/.config/tmux/tmux.conf` |
| `zsh` | `~/.zshenv`, `~/.config/zsh/{.zshenv,.zshrc}`, `~/.config/zsh/conf.d/*.zsh` |

A whitelist `.gitignore` tracks only the files above plus this README and agent instructions. Runtime state under `lxqt` (such as `lxqt-clip.ini`), local overrides, browser/mail profile data, SSH keys, and vault files are never tracked.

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
* `~/.config/pcmanfm-qt/lxqt/settings.conf`
* `~/.config/qterminal.org/qterminal.ini`
* `~/.config/keepassxc/keepassxc.ini`
* `~/.config/mozilla/firefox/{installs.ini,profiles.ini}` (live profile `punica` is a real directory)
* `~/.config/thunderbird/{installs.ini,profiles.ini}` (live profile `punica` is a real directory)
* `~/SKEL/*.sh`

## Zsh Configuration

* `~/.zshenv` — minimal bootstrap: sets XDG defaults and `ZDOTDIR="$XDG_CONFIG_HOME/zsh"`, then explicitly sources `$ZDOTDIR/.zshenv` so fresh TTY login and Xorg terminals share one config.
* `~/.config/zsh/.zshenv` — creates XDG state/cache dirs and sets history, completion dump, dirstack, editor/pager, `LESSHISTFILE`, and `PATH` (`~/.local/bin` first).
* `~/.config/zsh/.zshrc` — sources `conf.d/*.zsh` in lexical order.
* `~/.config/zsh/conf.d/`:
  * `aliases.zsh` — user aliases
  * `completion.zsh` — XDG completion cache and `compinit` guard
  * `functions.zsh` — user functions
  * `plugins.zsh` — Arch `zsh-autosuggestions` and `zsh-autocomplete` when installed
  * `tmux-autoboot.zsh` — deterministic auto-boot: `WELCOME` if no tmux server, random `100–999` session otherwise; bypass with `NO_TMUX=1`
* No `.zprofile`; login and interactive/Xorg shells use the same environment.
* Runtime files live under `~/.local/state/zsh`, `~/.local/state/less`, and `~/.cache/zsh`.

## Tmux

* `set -g destroy-unattached on` closes sessions when their terminal/shell ends.
* Prefix is `Ctrl-Space`; reload with `prefix + r`.
* Copy mode keeps the tmux internal buffer in TTY and pipes to `xclip` only when `DISPLAY` is set (Xorg). Wayland is out of scope.
* Vim-style pane navigation (`h/j/k/l`), splits in current directory, base indexes at 1.

## Scripts and Skels

* `scripts/.local/bin/ssh-create-key` — interactive/non-interactive Ed25519 key generator (`-a 100`) with metadata in filename/comment (`user`, `host`, `purpose`, `passphrase`, `created`, `note`).
* `scripts/.local/bin/tty-font-set-interactive.sh` — fzf picker for `/usr/share/kbd/consolefonts`, updates `/etc/vconsole.conf`, and restarts `systemd-vconsole-setup.service`.
* `skels/SKEL/find-file-interactive-execute-command.sh` and `find-file-static-path-interactive-execute-command.sh` — fzf file finders with preview and command execution.

## Browser, Mail, and GUI Configs

* Firefox and Thunderbird track only `installs.ini` and `profiles.ini`, pinning the relative profile `punica` as `Default` with `Locked=1`. Live profile directories are backed up locally and never tracked.
* KeePassXC config sets browser integration (`[Browser] Enabled=true`). Its native messaging manifest under `~/.mozilla/native-messaging-hosts/` is runtime state managed by KeePassXC and Firefox, not a tracked dotfile.
* `pcmanfm-qt` and `qterminal` preferences are tracked; QTerminal window geometry is display-specific.
* Other app config dirs (`~/.config/chromium`, `gtk-3.0`, `htop`, `xed`, `screengrab`, `pavucontrol-qt`, `qps`, `lximage-qt`, etc.) are machine-local and untracked.

## Maintenance Notes

* **Openbox:** `menu.xml` is the stock default with many uninstalled entries; `rc.xml` includes bindings to uninstalled apps and desktops 2–4 while only one desktop is defined; `autostart`/`environment` are comment-only templates.
* **LXQt:** `globalkeyshortcuts.conf` references panel desktop-switch/runner/powermanager actions that should be reconciled with installed plugins; duplicate `Meta+minus` binding pending cleanup.
* **Scripts:** small dependency/usage cleanups pending in `ssh-create-key` and `tty-font-set-interactive.sh`; `skels` static variant has an extra empty-directory guard not yet mirrored in the interactive variant.
* See `AGENTS.md` for agent instructions and the working backlog.
