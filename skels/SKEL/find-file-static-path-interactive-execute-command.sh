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

# 1. Validate arguments, dependencies, and static target directory
if [[ $# -ne 0 ]]; then
  usage
fi

if ! command -v fzf >/dev/null 2>&1; then
  die "'fzf' is required but not installed or not in PATH."
fi

# Set your target directory statically here:
target_dir="$HOME"

if [[ ! -d $target_dir ]]; then
  die "'$target_dir' is not a valid directory."
fi

if command -v realpath >/dev/null 2>&1; then
  target_dir=$(realpath -m -- "$target_dir")
else
  target_dir=$(cd -P -- "$target_dir" && pwd -P)
fi

# 2. Collect all files (including hidden dotfiles and symlinks) into an array
# Using find + null delimiters handles spaces, newlines, and special characters safely.
# Note: Use '-type f' for regular files only, or '-type f -o -type l' to include symlinks.
full_paths=()
while IFS= read -r -d '' file_path; do
  # Resolve symlinks to their canonical target path
  if command -v realpath >/dev/null 2>&1; then
    resolved_path=$(realpath -- "$file_path" 2>/dev/null || printf '%s' "$file_path")
  else
    resolved_path=$file_path
  fi
  full_paths+=("$resolved_path")
done < <(find "$target_dir" -maxdepth 1 \( -type f -o -type l \) -print0 | LC_ALL=C sort -z)

if [[ ${#full_paths[@]} -eq 0 ]]; then
  printf 'No files found in "%s".\n' "$target_dir" >&2
  exit 0
fi

# 3. Map filenames -> full paths and build tab-delimited entries for fzf:
#    "<filename>\t<full_path>"
# We hide the full path column in fzf with --with-nth=1 --delimiter=$'\t' so the user
# only sees the trimmed filename, while preserving the exact full path after selection.
fzf_input=""
for path in "${full_paths[@]}"; do
  filename=${path##*/}
  fzf_input+="${filename}"$'\t'"${path}"$'\n'
done

selected=$(
  printf '%s' "${fzf_input%$'\n'}" | fzf \
    --height=40% \
    --layout=reverse \
    --prompt="Select file > " \
    --delimiter=$'\t' \
    --with-nth=1 \
    --preview='file -L {2}' \
    --preview-window=down:3:wrap
) || exit_code=$?

# Handle user cancellation (Esc = 130, Ctrl-C = 130, no match = 1)
exit_code=${exit_code:-0}
if [[ -z $selected ]]; then
  if [[ $exit_code -eq 130 ]]; then
    printf 'Selection cancelled.\n' >&2
    exit 0
  fi
  die "fzf exited with status $exit_code."
fi

# 4. Extract chosen filename and full path
chosen_filename=${selected%%$'\t'*}
chosen_full_path=${selected#*$'\t'}

# 5. Execute your command using the full path and/or filename
# Always quote variables so paths with spaces or special characters don't break word splitting.
printf 'Selected filename: %s\n' "$chosen_filename"
printf 'Full path:        %s\n' "$chosen_full_path"

# Example command(s) — replace with your actual command:
# open_or_inspect "$chosen_full_path" "$chosen_filename"
# wc -l -- "$chosen_full_path"
