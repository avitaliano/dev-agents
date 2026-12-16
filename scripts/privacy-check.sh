#!/bin/bash
# Refuses a commit or push that would publish a secret or a private term.
# Private terms live OUTSIDE the repo, one per line, case-insensitive:
#   ${AGENT_PERSONAS_DENYLIST:-~/.config/agent-personas/denylist.txt}
# Allowed lines live OUTSIDE the repo too, one exact line per entry; a hit on a
# line that equals an allowed line is ignored, every other hit still fails:
#   ${AGENT_PERSONAS_ALLOWLIST:-~/.config/agent-personas/allow.txt}
# Checks tracked files, the index and commit messages against the denylist, and that
# every author and committer is an approved identity (allow-file lines "identity: Name <email>").
# Fails closed when the denylist is empty or missing, or gitleaks is missing.
set -uo pipefail
root="$(git rev-parse --show-toplevel)"
deny="${AGENT_PERSONAS_DENYLIST:-$HOME/.config/agent-personas/denylist.txt}"
allow="${AGENT_PERSONAS_ALLOWLIST:-$HOME/.config/agent-personas/allow.txt}"
[ -s "$deny" ] || { echo "privacy-check: denylist missing or empty: $deny (fail closed)" >&2; exit 1; }
[ -f "$allow" ] || allow=/dev/null
command -v gitleaks >/dev/null || { echo "privacy-check: gitleaks not installed (fail closed)" >&2; exit 1; }
cd "$root" || exit 1

# Reads lines on stdin; prints those containing the term that are not an allowed line.
unallowed_hits() { grep -iF -e "$1" | grep -vxF -f "$allow"; }

fail=0
while IFS= read -r term; do
  [ -z "$term" ] && continue; case "$term" in \#*) continue;; esac
  hits=""
  while IFS= read -r file; do
    [ -n "$file" ] && [ -n "$(unallowed_hits "$term" < "$file")" ] && hits="$hits $file"
  done < <(git grep -lIiF -e "$term" -- . 2>/dev/null)
  while IFS= read -r file; do
    [ -n "$file" ] && [ -n "$(git show ":$file" | unallowed_hits "$term")" ] && hits="$hits $file(staged)"
  done < <(git grep --cached -lIiF -e "$term" -- . 2>/dev/null)
  [ -n "$hits" ] && { echo "privacy-check: private term found in:$hits" >&2; fail=1; }
  if git rev-parse -q --verify HEAD >/dev/null; then
    [ -n "$(git log --all --format='%B' | unallowed_hits "$term")" ] &&
      { echo "privacy-check: private term found in a commit message" >&2; fail=1; }
  fi
done < "$deny"

# Every author and committer must exactly equal an approved identity, listed in
# the allow file as 'identity: Name <email>'. Names and emails skip the denylist.
if git rev-parse -q --verify HEAD >/dev/null; then
  approved="$(sed -n 's/^identity: //p' "$allow")"
  while IFS= read -r who; do
    printf '%s\n' "$approved" | grep -qxF -e "$who" ||
      { echo "privacy-check: a commit author or committer is not an approved identity" >&2; fail=1; }
  done < <(git log --all --format='%an <%ae>%n%cn <%ce>' | sort -u)
fi

gitleaks dir --no-banner --redact "$root" >/dev/null 2>&1 || { echo "privacy-check: gitleaks found a secret in the tree" >&2; fail=1; }
if git rev-parse -q --verify HEAD >/dev/null; then
  gitleaks git --no-banner --redact "$root" >/dev/null 2>&1 || { echo "privacy-check: gitleaks found a secret in history" >&2; fail=1; }
fi
[ $fail -eq 0 ] && echo "privacy-check: clean"
exit $fail
