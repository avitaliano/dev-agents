#!/bin/bash
# Refuses a commit or push that would publish a secret or a private term.
# Private terms live OUTSIDE the repo, one per line, case-insensitive:
#   ${AGENT_PERSONAS_DENYLIST:-~/.config/agent-personas/denylist.txt}
# Fails closed when the denylist is empty or missing, or gitleaks is missing.
set -uo pipefail
root="$(git rev-parse --show-toplevel)"
deny="${AGENT_PERSONAS_DENYLIST:-$HOME/.config/agent-personas/denylist.txt}"
[ -s "$deny" ] || { echo "privacy-check: denylist missing or empty: $deny (fail closed)" >&2; exit 1; }
command -v gitleaks >/dev/null || { echo "privacy-check: gitleaks not installed (fail closed)" >&2; exit 1; }
fail=0
while IFS= read -r term; do
  [ -z "$term" ] && continue; case "$term" in \#*) continue;; esac
  hits=$(cd "$root" && { git grep -lIiF -e "$term" -- . ; git grep --cached -lIiF -e "$term" -- . ; } 2>/dev/null | sort -u)
  [ -n "$hits" ] && { echo "privacy-check: private term found in: $(echo $hits)" >&2; fail=1; }
done < "$deny"
gitleaks dir --no-banner --redact "$root" >/dev/null 2>&1 || { echo "privacy-check: gitleaks found a secret in the tree" >&2; fail=1; }
if git -C "$root" rev-parse -q --verify HEAD >/dev/null; then
  gitleaks git --no-banner --redact "$root" >/dev/null 2>&1 || { echo "privacy-check: gitleaks found a secret in history" >&2; fail=1; }
fi
[ $fail -eq 0 ] && echo "privacy-check: clean"
exit $fail
