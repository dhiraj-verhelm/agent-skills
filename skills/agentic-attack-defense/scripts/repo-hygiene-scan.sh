#!/usr/bin/env bash
# repo-hygiene-scan.sh: read-only security hygiene checks for a git repository.
#
# Usage: bash repo-hygiene-scan.sh [path-to-repo]
#
# It never modifies files, never makes network calls, and never prints secret
# values: findings show file and line (and a pattern name), not the matched text.
# It is a first pass for Phase 2 of the agentic-attack-defense skill, not a
# substitute for a full secret scanner or a review.

set -u
export LC_ALL=C.UTF-8

REPO="${1:-.}"
cd "$REPO" 2>/dev/null || { echo "Cannot open $REPO" >&2; exit 2; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "$REPO is not a git repository" >&2; exit 2; }

FOUND=0
section() { printf '\n== %s ==\n' "$1"; }
flag()    { printf '  [!] %s\n' "$1"; FOUND=$((FOUND + 1)); }
ok()      { printf '  [ok] %s\n' "$1"; }

# Tracked files only, NUL-separated, skipping vendored and lock content.
tracked() { git ls-files -z -- . ':!:**/node_modules/**' ':!:**/vendor/**'; }

section "Secret-looking files tracked in git"
hits=$(git ls-files -- '*.env' '.env' '.env.*' '**/.env' '**/.env.*' '*.pem' '*.key' '*.p12' '*.pfx' \
  '*id_rsa*' '*id_ed25519*' '*.tfstate' '*.tfstate.*' '*credentials*.json' '*.keystore' '*.jks' 2>/dev/null \
  | grep -vE '(\.example|\.sample|\.template|\.dist)$' || true)
if [ -n "$hits" ]; then
  while IFS= read -r f; do flag "tracked: $f (do not open it here; check and rotate if real)"; done <<< "$hits"
else
  ok "no secret-looking file names tracked"
fi
sa=$(tracked | xargs -0 grep -H -l --binary-files=without-match '"type": *"service_account"' 2>/dev/null || true)
[ -n "$sa" ] && while IFS= read -r f; do flag "cloud service-account key file: $f"; done <<< "$sa"

section ".gitignore covers env files"
if git check-ignore -q .env 2>/dev/null; then ok ".env is ignored"; else flag ".env is not ignored by .gitignore"; fi

section "Credential patterns in tracked files (location only)"
if command -v gitleaks >/dev/null 2>&1; then
  echo "  gitleaks found: scanning full git history with redaction"
  tmp=$(mktemp)
  gitleaks git --redact --no-banner --report-format csv --report-path "$tmp" . >/dev/null 2>&1
  if [ -s "$tmp" ]; then
    # CSV columns vary by version; print only RuleID, File, StartLine, Commit.
    python3 -I - "$tmp" <<'PY' || true
import csv, sys
rows = list(csv.DictReader(open(sys.argv[1])))
for r in rows:
    print(f"  [!] {r.get('RuleID','?')}: {r.get('File','?')}:{r.get('StartLine','?')} (commit {r.get('Commit','?')[:10]})")
print(f"  {len(rows)} finding(s) in history. Rotate each real key, then remove it.")
PY
    FOUND=$((FOUND + 1))
  else
    ok "gitleaks found nothing in history"
  fi
  rm -f "$tmp"
else
  echo "  gitleaks not installed: falling back to a few patterns on HEAD only (history not scanned)"
  check_pat() { # name regex
    local out
    out=$(tracked | xargs -0 grep -H -nE -I --binary-files=without-match -e "$2" 2>/dev/null | cut -d: -f1,2 | head -50 || true)
    [ -n "$out" ] && while IFS= read -r l; do flag "$1 at $l"; done <<< "$out"
  }
  check_pat "private key block"      '-----BEGIN ([A-Z]+ )?PRIVATE KEY-----'
  check_pat "AWS access key id"      'AKIA[0-9A-Z]{16}'
  check_pat "GitHub token"           'gh[pousr]_[A-Za-z0-9]{36,}'
  check_pat "Slack token"            'xox[abprs]-[A-Za-z0-9-]{10,}'
  check_pat "Google API key"         'AIza[0-9A-Za-z_-]{35}'
  check_pat "Stripe-style live key"  '(sk|rk)_live_[0-9A-Za-z]{16,}'
  check_pat "connection string with password" '[a-z]+://[^/:@[:space:]]+:[^@/[:space:]]{6,}@'
fi

section "CI actions pinned to a commit SHA"
wf=$(git ls-files -- '.github/workflows/*.yml' '.github/workflows/*.yaml' 2>/dev/null)
if [ -z "$wf" ]; then
  echo "  no GitHub workflows"
else
  unpinned=$(printf '%s\n' "$wf" | tr '\n' '\0' | xargs -0 grep -H -nE '^\s*-?\s*uses:\s*' 2>/dev/null \
    | grep -vE 'uses:\s*["'\'']?(\./|docker://)' | grep -vE '@[0-9a-f]{40}' | cut -d: -f1,2 || true)
  if [ -n "$unpinned" ]; then
    while IFS= read -r l; do flag "action pinned by tag, not SHA: $l"; done <<< "$unpinned"
  else
    ok "all actions pinned by SHA"
  fi
  prt=$(printf '%s\n' "$wf" | tr '\n' '\0' | xargs -0 grep -H -lE 'pull_request_target' 2>/dev/null || true)
  [ -n "$prt" ] && while IFS= read -r f; do flag "pull_request_target used in $f (check it never runs fork code with secrets)"; done <<< "$prt"
fi

section "Container images pinned by digest"
imgs=$(git ls-files -- '*Dockerfile*' '*.dockerfile' '*compose*.yml' '*compose*.yaml' '*.k8s.yaml' 2>/dev/null)
if [ -z "$imgs" ]; then
  echo "  no Dockerfiles or compose files"
else
  bad=$(printf '%s\n' "$imgs" | tr '\n' '\0' | xargs -0 grep -H -nE '^\s*(FROM|image:)\s' 2>/dev/null \
    | grep -v '@sha256:' | grep -viE 'FROM\s+scratch|\sAS\s' | cut -d: -f1,2 || true)
  if [ -n "$bad" ]; then
    while IFS= read -r l; do flag "image not pinned by digest: $l"; done <<< "$bad"
  else
    ok "all images pinned by digest"
  fi
fi

section "Lockfiles present"
check_lock() { # manifest lockfile-alternatives...
  local m="$1"; shift
  git ls-files --error-unmatch "$m" >/dev/null 2>&1 || return 0
  for l in "$@"; do git ls-files --error-unmatch "$l" >/dev/null 2>&1 && { ok "$m has $l"; return 0; }; done
  flag "$m has no committed lockfile ($*)"
}
check_lock package.json package-lock.json pnpm-lock.yaml yarn.lock bun.lockb bun.lock
check_lock pyproject.toml poetry.lock uv.lock pdm.lock requirements.txt
check_lock Gemfile Gemfile.lock
check_lock go.mod go.sum
check_lock Cargo.toml Cargo.lock
check_lock composer.json composer.lock

section "Remote scripts piped to a shell"
pipe=$(tracked | xargs -0 grep -H -nE -I '(curl|wget)[^|#]*\|\s*(sudo\s+)?(ba|z)?sh\b' 2>/dev/null | cut -d: -f1,2 | head -50 || true)
if [ -n "$pipe" ]; then
  while IFS= read -r l; do flag "download piped to shell: $l (pin and verify a checksum instead)"; done <<< "$pipe"
else
  ok "none found"
fi

section "AI agent configuration in the repo"
cfg=$(git ls-files -- '.mcp.json' '**/.mcp.json' '**/mcp.json' '.claude/settings*.json' '.cursor/**' '.vscode/mcp.json' 2>/dev/null || true)
if [ -n "$cfg" ]; then
  while IFS= read -r f; do printf '  [i] %s (review which servers and commands it allows)\n' "$f"; done <<< "$cfg"
else
  echo "  none tracked"
fi

section "Invisible or bidirectional Unicode in tracked text files"
# Zero-width and bidi control characters can hide instructions from human
# reviewers while models and compilers still read them.
inv=$(tracked | xargs -0 grep -H -lP -I '[\x{200B}-\x{200F}\x{202A}-\x{202E}\x{2060}-\x{2064}\x{2066}-\x{2069}\x{FEFF}]' 2>/dev/null | head -50 || true)
if [ -n "$inv" ]; then
  while IFS= read -r f; do flag "invisible/bidi characters in $f (inspect; may be hidden instructions)"; done <<< "$inv"
else
  ok "none found"
fi

printf '\n%d item(s) flagged. Each needs a human look; a flag is not proof of a leak.\n' "$FOUND"
exit 0
