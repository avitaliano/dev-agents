#!/usr/bin/env bash
# Install the generic personas into the Claude Code agents directory.
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target_dir="${CLAUDE_AGENTS_DIR:-$HOME/.claude/agents}"

shopt -s nullglob
files=("$repo_dir"/agents/*.md)
if [ ${#files[@]} -eq 0 ]; then
  echo "No personas found in $repo_dir/agents" >&2
  exit 1
fi

mkdir -p "$target_dir"

for source_file in "${files[@]}"; do
  name="$(basename "$source_file")"
  target_file="$target_dir/$name"
  if [ -f "$target_file" ] && ! cmp -s "$source_file" "$target_file"; then
    echo "warning: $name differs from the installed copy; saving $name.bak" >&2
    cp "$target_file" "$target_file.bak"
  fi
  cp "$source_file" "$target_file"
  echo "installed $name"
done

echo "Installed ${#files[@]} persona(s) into $target_dir"
