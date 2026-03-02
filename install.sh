#!/usr/bin/env bash
# tikr installer — downloads a pre-compiled binary from GitHub Releases
# Usage: curl -fsSL https://raw.githubusercontent.com/mdruuu/tikr-cli/main/scripts/install.sh | bash

set -euo pipefail

REPO="mdruuu/tikr-releases"
BINARY="tikr"
INSTALL_DIR="$HOME/.local/bin"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

info()    { printf "  \033[34m•\033[0m %s\n" "$*"; }
success() { printf "  \033[32m✓\033[0m %s\n" "$*"; }
warn()    { printf "  \033[33m!\033[0m %s\n" "$*"; }
error()   { printf "  \033[31m✗\033[0m %s\n" "$*" >&2; exit 1; }

# ---------------------------------------------------------------------------
# Detect OS and architecture
# ---------------------------------------------------------------------------

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

case "$OS" in
  darwin) OS="darwin" ;;
  linux)  OS="linux"  ;;
  *)      error "Unsupported OS: $OS" ;;
esac

case "$ARCH" in
  x86_64)          ARCH="x64"   ;;
  arm64|aarch64)   ARCH="arm64" ;;
  *)               error "Unsupported architecture: $ARCH" ;;
esac

ASSET="${BINARY}-${OS}-${ARCH}"

# ---------------------------------------------------------------------------
# Get latest release tag
# ---------------------------------------------------------------------------

info "Fetching latest release..."
LATEST=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
  | grep '"tag_name"' | head -1 | cut -d'"' -f4)

if [ -z "$LATEST" ]; then
  error "Could not determine latest release. Check https://github.com/${REPO}/releases"
fi

info "Latest: $LATEST"

# ---------------------------------------------------------------------------
# Download binary
# ---------------------------------------------------------------------------

URL="https://github.com/${REPO}/releases/download/${LATEST}/${ASSET}"
TMP=$(mktemp)

info "Downloading ${ASSET}..."
if ! curl -fsSL "$URL" -o "$TMP"; then
  error "Download failed: $URL"
fi

# ---------------------------------------------------------------------------
# Install
# ---------------------------------------------------------------------------

mkdir -p "$INSTALL_DIR"
mv "$TMP" "$INSTALL_DIR/$BINARY"
chmod +x "$INSTALL_DIR/$BINARY"

success "Installed $BINARY to $INSTALL_DIR"

# ---------------------------------------------------------------------------
# PATH hint
# ---------------------------------------------------------------------------

if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
  warn "'$INSTALL_DIR' is not in your PATH."
  warn "Add this to your shell profile (~/.zshrc or ~/.bashrc):"
  printf "\n    export PATH=\"\$HOME/.local/bin:\$PATH\"\n\n"
fi

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------

printf "\n"
printf "  \033[32mtikr installed!\033[0m\n\n"
printf "  Step 1: Save your credentials\n"
printf "    \$ tikr setup\n\n"
printf "  Step 2: Try a command\n"
printf "    \$ tikr price AAPL\n\n"
