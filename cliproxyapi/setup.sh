#!/usr/bin/env bash
# Install CLIProxyAPI as a localhost user service. Safe to run again: it never
# overwrites an existing config or key. Set NO_SERVICE=1 to skip systemd.
set -euo pipefail

VERSION=${VERSION:-8.1.37}
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP=$HOME/.local/share/cliproxyapi
CONF=$HOME/.config/cliproxyapi

case $(uname -m) in
  x86_64) arch=amd64 ;;
  aarch64 | arm64) arch=aarch64 ;;
  *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

# Binary, checked against the release checksums.
have=$("$APP/cli-proxy-api" -h 2>&1 || true) # exits non-zero, so no pipe here
if [[ $have != *"Version: $VERSION,"* ]]; then
  asset=CLIProxyAPI_${VERSION}_linux_${arch}.tar.gz
  url=https://github.com/router-for-me/CLIProxyAPI/releases/download/v$VERSION
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL -o "$tmp/$asset" "$url/$asset"
  curl -fsSL -o "$tmp/checksums.txt" "$url/checksums.txt"
  (cd "$tmp" && grep " $asset\$" checksums.txt | sha256sum -c -)
  mkdir -p "$APP"
  tar -xzf "$tmp/$asset" -C "$APP"
fi

# Config and keys, created once. The proxy and its panel rewrite this file, so it
# is copied from the template and never linked into the repo.
mkdir -p "$CONF/auth"
chmod 700 "$CONF" "$CONF/auth"
if [ ! -e "$CONF/config.yaml" ]; then
  (
    umask 077
    [ -e "$CONF/management-key" ] || openssl rand -hex 24 >"$CONF/management-key"
    sed -e "s|__MANAGEMENT_KEY__|$(cat "$CONF/management-key")|" \
      -e "s|__CLIENT_KEY__|sk-local-$(openssl rand -hex 24)|" \
      -e "s|__AUTH_DIR__|$CONF/auth|" \
      "$HERE/.config/cliproxyapi/config.example.yaml" >"$CONF/config.yaml"
  )
fi

# Claude config folder for the T3 Code provider, sharing the main setup.
mkdir -p -m 700 "$HOME/.claude-proxy"
for f in CLAUDE.md settings.json skills hooks plugins; do
  if [ -e "$HOME/.claude/$f" ] && [ ! -e "$HOME/.claude-proxy/$f" ]; then
    ln -s "$HOME/.claude/$f" "$HOME/.claude-proxy/$f"
  fi
done

# Transcripts go in the main folder too: atuin and the usage dashboard only read
# ~/.claude, so sessions run through the proxy would otherwise never be counted.
if [ ! -e "$HOME/.claude-proxy/projects" ] && [ ! -L "$HOME/.claude-proxy/projects" ]; then
  mkdir -p "$HOME/.claude/projects"
  ln -s "$HOME/.claude/projects" "$HOME/.claude-proxy/projects"
elif [ ! -L "$HOME/.claude-proxy/projects" ]; then
  echo "warning: ~/.claude-proxy/projects is its own folder; move its files into ~/.claude/projects and link it" >&2
fi

mkdir -p "$HOME/.config/systemd/user"
ln -sfn "$HERE/.config/systemd/user/cliproxyapi.service" "$HOME/.config/systemd/user/cliproxyapi.service"
if [ -z "${NO_SERVICE:-}" ]; then
  systemctl --user daemon-reload
  systemctl --user enable --now cliproxyapi
fi

echo "done. Next: log in each account, see README.md (cliproxyapi)."
