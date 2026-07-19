#!/usr/bin/env bash
set -euo pipefail

UPSTREAM_REPO="${UPSTREAM_REPO:-zen-browser/desktop}"
ARCHES="${ARCHES:-x86_64 aarch64}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCES_FILE="${SOURCES_FILE:-$REPO_ROOT/sources.json}"
URL_TEMPLATE="https://github.com/$UPSTREAM_REPO/releases/download/%s/zen.linux-%s.tar.xz"

log() { printf '%s\n' "$*" >&2; }

emit() { [ -n "${GITHUB_OUTPUT:-}" ] && printf '%s=%s\n' "$1" "$2" >> "$GITHUB_OUTPUT" || true; }

gh_api() {
  local -a hdr=(-H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28")
  [ -n "${GH_TOKEN:-}" ] && hdr+=(-H "Authorization: Bearer $GH_TOKEN")
  curl -fsSL "${hdr[@]}" "https://api.github.com/$1"
}

sri_of_url() {
  local url="$1" tries=6 delay=10 i out
  for i in $(seq 1 "$tries"); do
    if out="$(nix store prefetch-file --json --hash-type sha256 "$url" 2>/dev/null)"; then
      printf '%s\n' "$out" | jq -r '.hash'
      return 0
    fi
    log "prefetch attempt $i/$tries failed; retrying in ${delay}s"
    sleep "$delay"
  done
  log "ERROR: could not prefetch $url"
  return 1
}

latest="$(gh_api "repos/$UPSTREAM_REPO/releases/latest" | jq -r '.tag_name')"
[ -n "$latest" ] && [ "$latest" != "null" ] || { log "ERROR: could not resolve latest tag"; exit 1; }
current="$([ -f "$SOURCES_FILE" ] && jq -r '.version // ""' "$SOURCES_FILE" || echo "")"
log "upstream latest: $latest | pinned: ${current:-<none>}"

if [ "$latest" = "$current" ]; then
  emit changed false
  exit 0
fi

emit changed true
emit commit_message "zen-browser: ${current:-init} -> $latest"

tmp="$(mktemp)"
[ -f "$SOURCES_FILE" ] && cp "$SOURCES_FILE" "$tmp" || echo '{}' > "$tmp"
jq --arg v "$latest" '.version = $v' "$tmp" > "$tmp.n" && mv "$tmp.n" "$tmp"
for arch in $ARCHES; do
  url="$(printf "$URL_TEMPLATE" "$latest" "$arch")"
  log "prefetching $arch"
  hash="$(sri_of_url "$url")"
  jq --arg a "$arch" --arg h "$hash" '.hashes[$a] = $h' "$tmp" > "$tmp.n" && mv "$tmp.n" "$tmp"
done
mv "$tmp" "$SOURCES_FILE"
log "wrote $SOURCES_FILE"
cat "$SOURCES_FILE" >&2
