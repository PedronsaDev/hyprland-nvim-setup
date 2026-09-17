#!/usr/bin/env bash

# ==============================================================================
# One-Line Workstation Bootstrap Script
# Usage:
#   bash <(curl -fsSL https://raw.githubusercontent.com/PedronsaDev/hyprland-nvim-setup/main/bootstrap.sh)
# ==============================================================================

set -e

REPO_URL="https://github.com/PedronsaDev/hyprland-nvim-setup.git"

# Determine target user and target home directory
if [ -n "$SUDO_USER" ] && [ "$SUDO_USER" != "root" ]; then
    TARGET_USER="$SUDO_USER"
    TARGET_HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
else
    TARGET_USER="${USER:-$(whoami)}"
    TARGET_HOME="${HOME:-/home/$TARGET_USER}"
fi

DOTFILES_TARGET="$TARGET_HOME/hyprland-nvim-setup"

echo "=========================================================="
echo "  Hyprland + Neovim Setup Bootstrap"
echo "  Target User: $TARGET_USER"
echo "  Target Dir:  $DOTFILES_TARGET"
echo "=========================================================="

# Ensure git and curl are available
if ! command -v git >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
    echo "[bootstrap] Installing git and curl..."
    if command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --needed --noconfirm git curl
    else
        echo "[bootstrap] Error: pacman not found. Please install git and curl manually."
        exit 1
    fi
fi

# Clone or update repository
if [ -d "$DOTFILES_TARGET/.git" ]; then
    echo "[bootstrap] Existing repository detected at $DOTFILES_TARGET. Pulling latest..."
    cd "$DOTFILES_TARGET"
    git pull --ff-only || echo "[bootstrap] Warning: git pull failed, using current files."
else
    echo "[bootstrap] Cloning setup repository..."
    rm -rf "$DOTFILES_TARGET"
    git clone "$REPO_URL" "$DOTFILES_TARGET"
    chown -R "$TARGET_USER:" "$DOTFILES_TARGET" 2>/dev/null || true
fi

cd "$DOTFILES_TARGET"
chmod +x install.sh

echo "[bootstrap] Starting full installation..."
# Run installer as target user if run as sudo
if [ "$TARGET_USER" != "$(whoami)" ]; then
    sudo -u "$TARGET_USER" bash "$DOTFILES_TARGET/install.sh" "$@"
else
    bash "$DOTFILES_TARGET/install.sh" "$@"
fi
