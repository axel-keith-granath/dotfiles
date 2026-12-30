# Arch Linux Dotfiles & System Configuration — Status README

> **Environment:** Arch Linux · LXQt / Openbox · Xorg / TTY · `zsh` · `tmux` · `stow`  
> **Branch:** `base-tty-xorg`  
> **Updated:** December 30, 2026

---

## Architecture Decided

| Layer | Tool / Location | Scope | Git / Tracking |
| :--- | :--- | :--- | :--- |
| **User configs (`~`)** | `stow` + Git (`~/.dotfiles/`) | XDG-compliant, secret-free user modules (`firefox`, `git`, `keepassxc`, `lxqt`, `openbox`, `pcmanfm-qt`, `qterminal`, `scripts`, `skels`, `ssh`, `thunderbird`, `tmux`, `zsh`) | Tracked on `base-tty-xorg` via whitelist `.gitignore` (vaults, keys, and credentials intentionally excluded) |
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
* [x] **Removed KeeShare private key from tracked `keepassxc.ini` and purged it from local Git history; removed deprecated `vault` module.**
* [x] **Added remaining non-sensitive LXQt config files to the `lxqt` module and stowed them** (`lxqt-config-appearance.conf`, `lxqt-config-file-associations.conf`, `lxqt-config-input.conf`, `lxqt-config-locale.conf`). Runtime `lxqt-clip.ini` stays untracked.
* [x] **Documented pending configuration improvements in the backlog below.**

---

## TODO — Configuration Improvements Backlog

> Intended for a future LLM/agent to execute later. Vault and other personal-secret management is intentionally handled outside this repository: do **not** add vault files, `.kdbx` archives, credentials, private keys, or KeeShare identities to Git. Keep `lxqt-clip.ini` and other runtime state untracked. Verify each change and update this section when an item is completed.

### 1. LXQt shortcuts cleanup
- In `lxqt/.config/lxqt/globalkeyshortcuts.conf`:
  - `Ctrl+F1`–`Ctrl+F12` reference `/panel/desktopswitch/desktop_N`, but `lxqt/.config/lxqt/panel.conf` has no `desktopswitch` plugin. Either add that plugin to the panel and stow, or remove/rebind these shortcuts.
  - `Alt+F2` references `/runner/show_hide_dialog`; verify `lxqt-runner` actually runs/autostarts in the session. If not, use an `Exec=lxqt-runner` shortcut or configure the runner properly.
  - Duplicate key: `Meta+minus` is bound twice (`Meta%2Bminus.30` -> task 6 and `Meta%2Bminus.31` -> task 8). Remove or rebind one.
  - `XF86PowerOff`/`XF86Sleep`/`XF86Suspend` use `/powermanager/...`; verify `lxqt-powermanagement` daemon is running.
  - Prefer regenerating with `lxqt-config-globalkeyshortcuts` after fixing panel plugins.

### 2. Openbox cleanup
- `openbox/.config/openbox/menu.xml` is the stock default menu: 46 commands, ~40 missing packages (Thunar, Amarok, Ark, Emacs, GIMP, GNOME/KDE/Xfce/Office apps, etc.). Replace with a small menu of installed apps or generate it from `.desktop` files.
- In `openbox/.config/openbox/rc.xml`:
  - `W-e` executes `kfmclient openProfile filemanagement` (Konqueror), which is not installed. Switch to `pcmanfm-qt` or remove the binding.
  - `W-F1`..`W-F4` switch to desktops 1–4, but `<desktops><number>1</number>` defines only one desktop. Add desktops or remove `W-F2`..`W-F4`.
  - `Clearlooks` and `Symbols Nerd Font` are installed/valid; keep unless changing themes.
- `openbox/.config/openbox/autostart` and `environment` are still stock comment-only templates. Decide whether the Xorg session needs managed autostart/environment entries; document if intentionally left empty.

### 3. Scripts cleanup
- `scripts/.local/bin/ssh-create-key`:
  - Fix usage/behavior mismatch: only `-y` or non-TTY stdin enables non-interactive defaults, but usage says passing any flag skips prompts. Either implement the documented behavior for `-u/-h/-p/-n/-f` or correct the usage text.
  - `-y -P yes` still lets `ssh-keygen` prompt for a passphrase, so it is not fully non-interactive. Document this or add an explicit passphrase/agent flow.
  - Support `~` expansion and parent-directory validation for a custom `-f` path.
  - Run `shellcheck` after changes (install it if needed).
- `scripts/.local/bin/tty-font-set-interactive.sh`:
  - Add `file` to the dependency check; it is used by the fzf preview.
  - Optionally avoid `sudo grep` when only reading `/etc/vconsole.conf`; keep privilege escalation for writes and service restart.

### 4. Skeleton scripts
- Add an empty-directory guard to `skels/SKEL/find-file-interactive-execute-command.sh` to match the static-path variant.

### 5. Browser/mail and local-only configs
- Firefox and Thunderbird track only `installs.ini`/`profiles.ini`. Decide whether to add a minimal `user.js` for Firefox or document preferences/extensions as intentionally machine-local. Never track profile data or lock files.
- Decide whether to add or document as local-only: `~/.config/{chromium,gtk-3.0,htop,xed,screengrab,pavucontrol-qt,qps,lximage-qt}`, `~/.mozilla`, and `~/.config/.thunderbird`.
- `lxqt/.config/lxqt/session.conf` contains hardware-specific touchpad entries; review only if portability to other machines is desired.

### 6. GUI application configs
- Review the existing uncommitted working-tree changes in:
  - `pcmanfm-qt/.config/pcmanfm-qt/lxqt/settings.conf` (`ShowHidden=true`, `Mode=detailed`, `MaxThumbnailFileSize=40960`, `MountOnStartup`/`MountRemovable=false`, `SwitchToNewTab=true`).
  - `qterminal/.config/qterminal.org/qterminal.ini` (window size/state drift `1366x731` -> `1366x721`).
  Commit intentional preferences; revert or ignore incidental geometry changes.
- QTerminal optional cleanup: `BookmarksFile` uses an absolute `/home/punica/...` path (bookmarks disabled), `fontFamily=Monospace` despite JetBrains Mono being installed, and window geometry is display-specific.
- Confirm `lxqt/.config/lxqt/lxqt-clip.ini` remains ignored and never enters the repo; it is runtime clipboard history.

### 7. Security guardrails
- Consider adding a pre-commit secret scan for private keys, KeeShare XML, tokens, and `.kdbx` files before future commits.
- Keep SSH private keys, browser/mail profiles, KeeShare identities, and vaults outside the repository.

---

