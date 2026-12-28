# Arch Linux Dotfiles & System Configuration — Status README

> **Environment:** Arch Linux · LXQt / Openbox · Xorg / TTY · `zsh` · `tmux` · `stow`  
> **Branch:** `base-tty-xorg`  
> **Updated:** December 27, 2026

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
  * `zsh` -> `~/.zshenv` and `~/.config/zsh/{.zprofile,.zshenv,.zshrc}`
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

## Completed

* [x] **Removed `etckeeper` / kept `pacdiff` workflow.**
* [x] **Created & stowed `git` module** (`~/.config/git/config` with `pull.ff = only`, `push.autoSetupRemote = true`, `fetch.prune = true`, `init.defaultBranch = default`, plus untracked `~/.config/git/config.local` with `chmod 600`; per-repo whitelisting instead of global `ignore`).
* [x] **Created & stowed `ssh` client module** (`~/.ssh/config` with `AddKeysToAgent yes`, `IdentitiesOnly yes`, `HashKnownHosts yes`, and `Include ~/.ssh/config.d/*`).
* [x] **Created & verified `ssh-create-key`** (`~/.dotfiles/scripts/.local/bin/ssh-create-key`) — interactive + non-interactive Ed25519 (`-a 100`) generator with `-P yes|no` and verbose filename/comment metadata (`user`, `host`, `purpose`, `passphrase`, `created`, `note`).
* [x] **Set up `/root/.rootfiles/` layout** with `apply-rootfiles.sh` (dry-run default, `--apply`, automatic `sshd -t` check) and `ssh-hardened` module (`etc/ssh/sshd_config.d/10-key-only.conf`).
* [x] **Audited `~/.dotfiles` symlinks & stow behavior** (zero broken symlinks; documented `--no-folding` vs. default folding per module).
* [x] **Added whitelist `.gitignore` and committed user dotfiles on branch `base-tty-xorg`.**

---

## Next Steps

- [ ] Commit this `README.md` update on `base-tty-xorg`.
- [ ] Set up GitHub CLI (`gh`) / SSH authentication and push `base-tty-xorg` to the remote repository.
- [ ] Continue `/root/.rootfiles/` rollout: confirm key-based login in `~/.ssh/authorized_keys`, apply `ssh-hardened`, reload `sshd`, and verify in a second terminal before closing the current session.
- [ ] Configure `ssh-agent` across TTY and Xorg + optional SSH commit signing in `~/.config/git/config.local`.
