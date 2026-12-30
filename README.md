# Arch Linux Dotfiles & System Configuration — Status README

> **Environment:** Arch Linux · LXQt / Openbox · Xorg / TTY · `zsh` · `tmux` · `stow`  
> **Branch:** `base-tty-xorg`  
> **Updated:** December 30, 2026

---

## Architecture Decided

| Layer | Tool / Location | Scope | Git / Tracking |
| :--- | :--- | :--- | :--- |
| **User configs (`~`)** | `stow` + Git (`~/.dotfiles/`) | XDG-compliant, secret-free user modules (`firefox`, `git`, `keepassxc`, `lxqt`, `openbox`, `pcmanfm-qt`, `qterminal`, `scripts`, `skels`, `ssh`, `thunderbird`, `tmux`, `zsh`) | Tracked on `base-tty-xorg` via whitelist `.gitignore` (`vault/` excluded) |
| **System configs (`/etc`)** | `/root/.rootfiles/` + `apply-rootfiles.sh` | Stow-like modules copied as real root-owned files via `install -D -m 644 -o root -g root` (e.g., `ssh-hardened/etc/ssh/sshd_config.d/10-key-only.conf`) | Separate root/system layer (root manages its own `.dotfiles`) |
| **Full config overhauls** | `/root/.rootfiles/templates/` | Rare complete rewrites — never auto-applied | Separate root/system layer |
| **Package config updates** | `pacdiff` (`pacman-contrib`) | Reviewing and merging `.pacnew` / `.pacsave` files after `pacman` upgrades | Local only |

* **Root vs. User separation:** Personal user configs live in `~/.dotfiles/`. Root manages its own `.dotfiles`, while targeted `/etc` overrides live in `/root/.rootfiles/` and are applied via `apply-rootfiles.sh` (dry-run by default; `--apply` to install).
* **`etckeeper` & `/etc` symlinking:** Dropped in favor of `install -D` drop-ins and `pacdiff`.

---

## Stow Linking Strategy (`--no-folding` vs. Default Folding)

Stow linking is chosen **per module** depending on whether a target directory should fold into a symlink or stay a real directory containing file-level symlinks:

* **Default folding (`stow <module>`):** Used when folding an entire directory into a symlink is desired—currently observed on `scripts` (`~/.local/bin -> ../.dotfiles/scripts/.local/bin`), so new scripts in `scripts/.local/bin/` are picked up automatically.
* **`--no-folding` (`stow --no-folding <module>`):** Used when target directories must remain real directories holding individual file symlinks alongside runtime data, caches, or untracked local files (e.g., `git` with `~/.config/git/config.local`, `ssh` with `~/.ssh/config.d` and keys, `firefox` with live profiles, or GUI/shell config dirs).

### Current Module Linking Map (Verified in Audit)

* **Folded directory symlink:**
  * `scripts` -> `~/.local/bin`
* **File-level symlinks:**
  * `git` -> `~/.config/git/config` (`~/.config/git/config.local` is an untracked `600` file)
  * `ssh` -> `~/.ssh/config` (`~/.ssh` and `~/.ssh/config.d` are real `700` directories)
  * `zsh` -> `~/.zshenv`, `~/.config/zsh/{.zshenv,.zshrc}`, and `~/.config/zsh/conf.d/*.zsh`
  * `tmux` -> `~/.config/tmux/tmux.conf`
  * `lxqt` -> `~/.config/lxqt/*.conf`
  * `openbox` -> `~/.config/openbox/{autostart,environment,menu.xml,rc.xml}`
  * `pcmanfm-qt` -> `~/.config/pcmanfm-qt/lxqt/settings.conf`
  * `qterminal` -> `~/.config/qterminal.org/qterminal.ini`
  * `keepassxc` -> `~/.config/keepassxc/keepassxc.ini`
  * `firefox` -> `~/.config/mozilla/firefox/{installs.ini,profiles.ini}` (live profiles stay real directories)
  * `thunderbird` -> `~/.config/thunderbird/{installs.ini,profiles.ini}`
  * `skels` -> `~/SKEL/*.sh`
  * `vault` -> `~/.ADMIN/vault_2026_12_17.kdbx` (excluded from Git via whitelist `.gitignore`)

---

## Zsh Configuration Layout (TTY / Xorg Parity)

* **`~/.zshenv`** (minimal home bootstrap): establishes `XDG_*` defaults and `ZDOTDIR="$XDG_CONFIG_HOME/zsh"`, then explicitly sources `$ZDOTDIR/.zshenv`. Zsh evaluates only one `.zshenv` at startup and does not re-read it after `ZDOTDIR` changes, so this keeps fresh TTY login (`ZDOTDIR` unset) and Xorg terminal / child shell (`ZDOTDIR` inherited) on the same XDG config.
* **`~/.config/zsh/.zshenv`** (XDG environment config): creates XDG state/cache dirs and sets history, completion dump, dirstack, editor/pager, `LESSHISTFILE`, and `PATH`.
* **`~/.config/zsh/.zshrc`**: minimal interactive sequence sourcing `~/.config/zsh/conf.d/*.zsh` in lexical order.
* **`~/.config/zsh/conf.d/`**:
  * `aliases.zsh` — user aliases
  * `completion.zsh` — XDG completion cache and `compinit` guard
  * `functions.zsh` — user functions
  * `plugins.zsh` — Arch `zsh-autosuggestions` / `zsh-autocomplete`
  * `tmux-autoboot.zsh` — deterministic Tmux auto-boot (`WELCOME` or random `100–999`; bypass with `NO_TMUX=1`)
* **No `.zprofile`:** login-only file is intentionally absent so TTY login and Xorg terminal sessions use the same env/interactive config.
* **Runtime paths:** history/dirstack in `~/.local/state/zsh`, less history in `~/.local/state/less`, completion cache/dump in `~/.cache/zsh`; nothing runtime-generated under `~/.config/zsh`.

---

## Tmux TTY / Xorg Behavior

* `destroy-unattached on` closes each session when its terminal/shell ends.
* Copy bindings keep the Tmux internal buffer in both TTY and Xorg; Xorg also pipes to `xclip` when `DISPLAY` is set. Wayland is out of scope.
* Config reload (`prefix + r`) reloads `~/.config/tmux/tmux.conf` (stow symlink into `~/.dotfiles/tmux/`).

---

## Completed

* [x] **Removed `etckeeper` / kept `pacdiff` workflow.**
* [x] **Created & stowed `git` module** (`~/.config/git/config` with `pull.ff = only`, `push.autoSetupRemote = true`, `fetch.prune = true`, `init.defaultBranch = default`, plus untracked `~/.config/git/config.local` with `chmod 600`; per-repo whitelisting instead of global `ignore`).
* [x] **Created & stowed `ssh` client module** (`~/.ssh/config` with `AddKeysToAgent yes`, `IdentitiesOnly yes`, `HashKnownHosts yes`, and `Include ~/.ssh/config.d/*`).
* [x] **Created & verified `ssh-create-key`** (`~/.dotfiles/scripts/.local/bin/ssh-create-key`) — interactive + non-interactive Ed25519 (`-a 100`) generator with `-P yes|no` and verbose filename/comment metadata (`user`, `host`, `purpose`, `passphrase`, `created`, `note`).
* [x] **Set up `/root/.rootfiles/` layout** with `apply-rootfiles.sh` (dry-run default, `--apply`, automatic `sshd -t` check) and `ssh-hardened` module (`etc/ssh/sshd_config.d/10-key-only.conf`).
* [x] **Audited `~/.dotfiles` symlinks & stow behavior** (zero broken symlinks; documented `--no-folding` vs. default folding per module).
* [x] **Added whitelist `.gitignore` and committed user dotfiles on branch `base-tty-xorg`.**
* [x] **Consolidated Zsh XDG layout** with single home bootstrap, XDG env config, `conf.d/*.zsh` fragments, and TTY/Xorg parity.
* [x] **Aligned Tmux with TTY/Xorg scope** (`destroy-unattached on`, Xorg-only `xclip` copy bindings, no Wayland or dead plugin paths).

---

