#!/usr/bin/env bash

# ==============================================================================
# Arch Linux / CachyOS Hyprland + Workstation Setup Installer
# Setup: Hyprland, Alacritty, ZSH (OMZ + P10k), Neovim, Wofi, Waybar, Dunst, Yazi
# Note: Excludes tmux components per user setup preferences.
# ==============================================================================

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Identify target user and target HOME directory (handles running with sudo)
if [ -n "$SUDO_USER" ] && [ "$SUDO_USER" != "root" ]; then
    TARGET_USER="$SUDO_USER"
    TARGET_HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
else
    TARGET_USER="${USER:-$(whoami)}"
    TARGET_HOME="$HOME"
fi

CONFIG_DIR="$TARGET_HOME/.config"

SKIP_PACKAGES=false
NON_INTERACTIVE=false

# Parse command line options
for arg in "$@"; do
    case $arg in
        --no-pkg|--skip-packages|--symlink-only)
            SKIP_PACKAGES=true
            shift
            ;;
        -y|--non-interactive)
            NON_INTERACTIVE=true
            shift
            ;;
        -h|--help)
            echo "Usage: ./install.sh [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --no-pkg, --symlink-only   Skip package manager installation and only symlink dotfiles & config"
            echo "  -y, --non-interactive      Run non-interactively without prompt confirmation"
            echo "  -h, --help                 Show this help message"
            exit 0
            ;;
    esac
done

echo "=========================================================="
echo "  Installing Hyprland + Neovim Workstation Setup"
echo "  Source: $DOTFILES_DIR"
echo "=========================================================="

# ------------------------------------------------------------------------------
# 1. Package Installation (Arch / CachyOS)
# ------------------------------------------------------------------------------
if [ "$SKIP_PACKAGES" = false ]; then
    if command -v pacman >/dev/null 2>&1; then
        echo ""
        echo "[1/7] Installing system packages and dependencies..."

        PACKAGES=(
            # Base & Download Tools
            git
            git-lfs
            curl
            wget

            # Hyprland Ecosystem
            hyprland
            hypridle
            hyprlock
            hyprpaper
            hyprshot
            hyprshutdown
            hyprpolkitagent
            xdg-desktop-portal-hyprland
            xdg-desktop-portal-gtk
            cliphist
            wl-clipboard
            playerctl
            brightnessctl
            
            # Audio & Media Support
            pipewire
            pipewire-pulse
            pipewire-alsa
            wireplumber
            pavucontrol

            # Desktop Bar, Menu & Notifications
            waybar
            fuzzel
            wofi
            dunst
            libnotify
            
            # Applications & Wayland Integration
            firefox
            dolphin
            discord
            qt5-wayland
            qt6-wayland

            # Terminal & Shell
            alacritty
            zsh
            yazi
            btop
            
            # Developer Tools & Neovim
            neovim
            tree-sitter-cli
            ripgrep
            fd
            fzf
            gcc
            make
            cmake
            rustup
            nodejs
            npm
            unzip
            python
            python-pynvim
            
            # C# & Unity Engine Development Support
            dotnet-sdk
            mono
            mono-msbuild
            libxml2-legacy

            # Fonts
            ttf-terminus-nerd
            ttf-jetbrains-mono-nerd
            ttf-meslo-nerd
            noto-fonts
            noto-fonts-emoji

            # Bluetooth (Optional/Standard)
            bluez
            bluez-utils

            # Hardware & RGB Control
            openrgb
        )

        echo "Refreshing database and installing required packages via pacman..."
        sudo pacman -Sy --needed --noconfirm "${PACKAGES[@]}"
    else
        echo "[1/7] pacman not found; skipping native package installation."
    fi
else
    echo "[1/7] Skipping package installation (--no-pkg specified)."
fi

# ------------------------------------------------------------------------------
# 2. Setup Default Wallpaper Fallback
# ------------------------------------------------------------------------------
echo ""
echo "[2/7] Configuring wallpaper directory..."
mkdir -p "$TARGET_HOME/Pictures"
if [ ! -f "$TARGET_HOME/Pictures/wall.png" ]; then
    if [ -f "$DOTFILES_DIR/assets/wall.png" ]; then
        cp "$DOTFILES_DIR/assets/wall.png" "$TARGET_HOME/Pictures/wall.png"
        echo "  Copied bundled wallpaper to $TARGET_HOME/Pictures/wall.png"
    elif [ -f "/usr/share/wallpapers/cachyos-wallpapers/DarkStreaks.png" ]; then
        cp "/usr/share/wallpapers/cachyos-wallpapers/DarkStreaks.png" "$TARGET_HOME/Pictures/wall.png"
        echo "  Copied default wallpaper to $TARGET_HOME/Pictures/wall.png"
    elif [ -f "/usr/share/wallpapers/cachyos-wallpapers/Dimensions.png" ]; then
        cp "/usr/share/wallpapers/cachyos-wallpapers/Dimensions.png" "$TARGET_HOME/Pictures/wall.png"
        echo "  Copied default wallpaper to $TARGET_HOME/Pictures/wall.png"
    fi
fi

# Ensure hyprpaper.conf points to current TARGET_HOME
if [ -f "$DOTFILES_DIR/config/hypr/utilities/hyprpaper.conf" ]; then
    sed -i "s|/home/[^/]*/Pictures|${TARGET_HOME}/Pictures|g" "$DOTFILES_DIR/config/hypr/utilities/hyprpaper.conf"
fi

# ------------------------------------------------------------------------------
# 3. Setup Shell Environment (Oh-My-Zsh, Powerlevel10k, Plugins)
# ------------------------------------------------------------------------------
echo ""
echo "[3/7] Setting up ZSH environment (Oh-My-Zsh & Powerlevel10k)..."

# Install Oh-My-Zsh if not present
if [ ! -d "$TARGET_HOME/.oh-my-zsh" ]; then
    echo "  Cloning Oh-My-Zsh..."
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$TARGET_HOME/.oh-my-zsh"
fi

# Install Powerlevel10k theme
if [ ! -d "$TARGET_HOME/powerlevel10k" ]; then
    echo "  Cloning Powerlevel10k theme..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$TARGET_HOME/powerlevel10k"
fi

# Install zsh-autosuggestions
ZSH_CUSTOM="${ZSH_CUSTOM:-$TARGET_HOME/.oh-my-zsh/custom}"
mkdir -p "$ZSH_CUSTOM/plugins"

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    echo "  Cloning zsh-autosuggestions..."
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

# Install zsh-syntax-highlighting
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    echo "  Cloning zsh-syntax-highlighting..."
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# Switch default shell to zsh if needed
if [ "$SHELL" != "$(which zsh 2>/dev/null)" ] && command -v zsh >/dev/null 2>&1; then
    if [ -t 0 ] && [ "$NON_INTERACTIVE" = false ]; then
        echo "  Changing default shell to zsh..."
        chsh -s "$(which zsh)" "$TARGET_USER" || true
    else
        echo "  Note: To set zsh as your default login shell, run: chsh -s $(which zsh)"
    fi
fi

# ------------------------------------------------------------------------------
# 4. Symlink Dotfiles & Config Folders
# ------------------------------------------------------------------------------
echo ""
echo "[4/7] Symlinking Dotfiles and Configs..."
mkdir -p "$CONFIG_DIR"

# Symlink Zsh configuration
echo "  Symlinking .zshrc and .p10k.zsh..."
if [ -f "$TARGET_HOME/.zshrc" ] && [ ! -L "$TARGET_HOME/.zshrc" ]; then
    mv "$TARGET_HOME/.zshrc" "$TARGET_HOME/.zshrc.bak"
fi
ln -sf "$DOTFILES_DIR/zshrc" "$TARGET_HOME/.zshrc"

if [ -f "$DOTFILES_DIR/p10k.zsh" ]; then
    if [ -f "$TARGET_HOME/.p10k.zsh" ] && [ ! -L "$TARGET_HOME/.p10k.zsh" ]; then
        mv "$TARGET_HOME/.p10k.zsh" "$TARGET_HOME/.p10k.zsh.bak"
    fi
    ln -sf "$DOTFILES_DIR/p10k.zsh" "$TARGET_HOME/.p10k.zsh"
fi

# Symlink .config folders (Hyprland, Waybar, Wofi, Neovim, Alacritty, Dunst, Yazi, Fontconfig, Fuzzel, Btop, Kitty, Foot, Wayscriber, Clangd)
FOLDERS=("hypr" "waybar" "wofi" "nvim" "alacritty" "yazi" "dunst" "fontconfig" "fuzzel" "btop" "kitty" "foot" "wayscriber" "clangd")

for folder in "${FOLDERS[@]}"; do
    if [ -d "$DOTFILES_DIR/config/$folder" ]; then
        echo "  Symlinking ~/.config/$folder..."
        
        if [ -e "$CONFIG_DIR/$folder" ] && [ ! -L "$CONFIG_DIR/$folder" ]; then
            echo "    Backing up existing $CONFIG_DIR/$folder to $CONFIG_DIR/${folder}.bak"
            rm -rf "$CONFIG_DIR/${folder}.bak"
            mv "$CONFIG_DIR/$folder" "$CONFIG_DIR/${folder}.bak"
        elif [ -L "$CONFIG_DIR/$folder" ]; then
            rm -f "$CONFIG_DIR/$folder"
        fi
        
        ln -sfn "$DOTFILES_DIR/config/$folder" "$CONFIG_DIR/$folder"
    fi
done

# Ensure helper scripts have execute permissions
if [ -d "$DOTFILES_DIR/config/hypr/scripts" ]; then
    chmod +x "$DOTFILES_DIR/config/hypr/scripts/"*.sh 2>/dev/null || true
fi

# Symlink Unity script editor helper
if [ -f "$DOTFILES_DIR/scripts/unity-nvim" ]; then
    echo "  Symlinking Unity Neovim launcher (~/.local/bin/unity-nvim)..."
    mkdir -p "$TARGET_HOME/.local/bin"
    chmod +x "$DOTFILES_DIR/scripts/unity-nvim"
    ln -sf "$DOTFILES_DIR/scripts/unity-nvim" "$TARGET_HOME/.local/bin/unity-nvim"
fi

# Symlink Wayscriber toggle helper
if [ -f "$DOTFILES_DIR/scripts/wayscriber-toggle" ]; then
    echo "  Symlinking Wayscriber toggle helper (~/.local/bin/wayscriber-toggle)..."
    mkdir -p "$TARGET_HOME/.local/bin"
    chmod +x "$DOTFILES_DIR/scripts/wayscriber-toggle"
    ln -sf "$DOTFILES_DIR/scripts/wayscriber-toggle" "$TARGET_HOME/.local/bin/wayscriber-toggle"
fi

# Symlink centralized theme engine
echo "  Symlinking Theme Engine..."
ln -sf "$DOTFILES_DIR/config/theme.json" "$CONFIG_DIR/theme.json"
ln -sf "$DOTFILES_DIR/config/apply_theme.py" "$CONFIG_DIR/apply_theme.py"

# Configure default black cursor theme (Adwaita)
mkdir -p "$TARGET_HOME/.icons/default"
cat << 'EOF' > "$TARGET_HOME/.icons/default/index.theme"
[Icon Theme]
Name=Default
Comment=Default Cursor Theme
Inherits=Adwaita
EOF

# ------------------------------------------------------------------------------
# 5. Apply Centralized Theme & Fonts
# ------------------------------------------------------------------------------
echo ""
echo "[5/7] Applying Theme Engine and Font Cache..."
if [ -f "$CONFIG_DIR/apply_theme.py" ]; then
    chmod +x "$CONFIG_DIR/apply_theme.py"
    python3 "$CONFIG_DIR/apply_theme.py"
fi

if command -v fc-cache >/dev/null 2>&1; then
    echo "  Refreshing font cache..."
    fc-cache -f >/dev/null 2>&1 || true
fi

# Install .NET tools for C# and Unity support
if command -v dotnet >/dev/null 2>&1; then
    echo "  Installing/Updating .NET development tools (roslyn-language-server, csharpier, EasyDotnet)..."
    dotnet tool install -g roslyn-language-server --prerelease 2>/dev/null || dotnet tool update -g roslyn-language-server --prerelease 2>/dev/null || true
    dotnet tool install -g csharpier 2>/dev/null || dotnet tool update -g csharpier 2>/dev/null || true
    dotnet tool install -g EasyDotnet 2>/dev/null || dotnet tool update -g EasyDotnet 2>/dev/null || true
fi

# ------------------------------------------------------------------------------
# 6. Bootstrap Neovim Plugins
# ------------------------------------------------------------------------------
echo ""
echo "[6/7] Bootstrapping Neovim Plugins (Lazy.nvim)..."
if command -v nvim >/dev/null 2>&1; then
    echo "  Syncing Neovim plugins headlessly..."
    nvim --headless "+Lazy! sync" +qa || true
    echo "  Neovim plugins synchronized."
    # Ensure blink.cmp has high-performance Rust SIMD fuzzy matching binary
    BLINK_TARGET="$TARGET_HOME/.local/share/nvim/lazy/blink.cmp/target/release"
    if [ -d "$TARGET_HOME/.local/share/nvim/lazy/blink.cmp" ] && [ ! -f "$BLINK_TARGET/libblink_cmp_fuzzy.so" ]; then
        echo "  Downloading native Rust SIMD binary for blink.cmp..."
        mkdir -p "$BLINK_TARGET"
        curl -fsSL -o "$BLINK_TARGET/libblink_cmp_fuzzy.so" "https://github.com/Saghen/blink.cmp/releases/download/v1.10.2/x86_64-unknown-linux-gnu.so" 2>/dev/null || true
        chmod +x "$BLINK_TARGET/libblink_cmp_fuzzy.so" 2>/dev/null || true
    fi
else
    echo "  Neovim not yet installed; skipping headless plugin bootstrap."
fi

# ------------------------------------------------------------------------------
# 7. System & User Services
# ------------------------------------------------------------------------------
echo ""
echo "[7/7] Verifying User Audio & System Daemons..."
if command -v systemctl >/dev/null 2>&1; then
    if [ "$TARGET_USER" = "$(whoami)" ]; then
        systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null || true
        systemctl --user enable --now wayscriber 2>/dev/null || true
    fi
fi

echo ""
echo "=========================================================="
echo "  Installation Complete! 🚀"
echo "  Your Hyprland + Alacritty + Zsh + Neovim environment is ready."
echo "=========================================================="
