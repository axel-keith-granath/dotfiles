#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

usage() {
  printf 'Usage: %s\n' "${0##*/}" >&2
  exit 1
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

run_privileged() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  else
    command -v sudo >/dev/null 2>&1 || die "'sudo' is required to modify /etc/vconsole.conf and restart systemd-vconsole-setup.service."
    sudo -- "$@"
  fi
}

# 1. Validate arguments and dependencies
if [[ $# -ne 0 ]]; then
  usage
fi

for cmd in fzf sed systemctl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    die "'$cmd' is required but not installed or not in PATH."
  fi
done

target_dir="/usr/share/kbd/consolefonts"
vconsole_file="/etc/vconsole.conf"

if [[ ! -d $target_dir ]]; then
  die "'$target_dir' is not a valid directory."
fi

if command -v realpath >/dev/null 2>&1; then
  target_dir=$(realpath -m -- "$target_dir")
else
  target_dir=$(cd -P -- "$target_dir" && pwd -P)
fi

# 2. Collect console font files (including symlinks) into an array
full_paths=()
while IFS= read -r -d '' file_path; do
  if command -v realpath >/dev/null 2>&1; then
    resolved_path=$(realpath -- "$file_path" 2>/dev/null || printf '%s' "$file_path")
  else
    resolved_path=$file_path
  fi
  full_paths+=("$resolved_path")
done < <(find "$target_dir" -maxdepth 1 \( -type f -o -type l \) -print0 | LC_ALL=C sort -z)

if [[ ${#full_paths[@]} -eq 0 ]]; then
  die "No console fonts found in '$target_dir'."
fi

# 3. Build "<filename>\t<full_path>" entries for fzf
fzf_input=""
for path in "${full_paths[@]}"; do
  filename=${path##*/}
  fzf_input+="${filename}"$'\t'"${path}"$'\n'
done

selected=$(
  printf '%s' "${fzf_input%$'\n'}" | fzf \
    --height=40% \
    --layout=reverse \
    --prompt="Select TTY font > " \
    --delimiter=$'\t' \
    --with-nth=1 \
    --preview='file -L {2}' \
    --preview-window=down:3:wrap
) || exit_code=$?

exit_code=${exit_code:-0}
if [[ -z $selected ]]; then
  if [[ $exit_code -eq 130 ]]; then
    printf 'Selection cancelled.\n' >&2
    exit 0
  fi
  die "fzf exited with status $exit_code."
fi

# 4. Extract chosen filename, full path, and vconsole FONT value
chosen_filename=${selected%%$'\t'*}
chosen_full_path=${selected#*$'\t'}

# vconsole.conf FONT= expects the font name without compression/PSF extensions
# (e.g., gr737c-8x7.psfu.gz -> gr737c-8x7)
font_name=$chosen_filename
for ext in .psfu.gz .psf.gz .psfu .psf .gz; do
  font_name=${font_name%"$ext"}
done

# Escape '&', '\', and '|' for safe replacement in sed using '|' delimiter
escaped_font_name=$(printf '%s' "$font_name" | sed -e 's/[&\|]/\\&/g')

printf 'Selected filename: %s\n' "$chosen_filename"
printf 'Full path:        %s\n' "$chosen_full_path"
printf 'vconsole FONT:    %s\n' "$font_name"

# 5. Create or update FONT= in /etc/vconsole.conf using sed
if [[ ! -f $vconsole_file ]]; then
  run_privileged install -m 0644 /dev/null "$vconsole_file"
fi

if run_privileged grep -qE '^[[:space:]]*FONT=' "$vconsole_file"; then
  run_privileged sed -i -E "s|^[[:space:]]*FONT=.*|FONT=${escaped_font_name}|" "$vconsole_file"
else
  printf 'FONT=%s\n' "$font_name" | run_privileged tee -a "$vconsole_file" >/dev/null
fi

# 6. Reload / restart virtual console service
run_privileged systemctl restart systemd-vconsole-setup.service
printf 'Updated %s and restarted systemd-vconsole-setup.service.\n' "$vconsole_file"
