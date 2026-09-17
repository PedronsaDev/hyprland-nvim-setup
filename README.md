# Hyprland + Neovim Modular Workstation Setup

Custom, reproducible desktop workstation configuration for Arch Linux / CachyOS.

Features:
- **Hyprland** (modular Lua configuration)
- **Waybar** & **Fuzzel** / **Wofi** application launcher
- **Alacritty** (with **Kitty** & **Foot** support)
- **ZSH** (Oh-My-Zsh + Powerlevel10k + plugins)
- **Neovim** (Modern IDE with Lazy.nvim, LSP, Treesitter, Mason, Rustaceanvim, Crates)
- **Centralized Theme Engine** (`apply_theme.py` syncing colors across all desktop components)
- **Yazi**, **Btop**, **Dunst**, and **Adwaita** cursor

---

## 🚀 Quick Reinstall After OS Reinstallation

If you ever reinstall your OS, you can restore your complete desktop, tools, themes, and configuration using a single terminal command:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/PedronsaDev/hyprland-nvim-setup/main/bootstrap.sh)
```

The bootstrap script will automatically:
1. Ensure `git` and `curl` are installed.
2. Clone this repository into `~/hyprland-nvim-setup`.
3. Run `./install.sh`.

---

## 🛠 Manual Installation

Alternatively, if you prefer running it step by step:

```bash
# 1. Install git if needed
sudo pacman -S --needed --noconfirm git

# 2. Clone your setup repository
git clone https://github.com/PedronsaDev/hyprland-nvim-setup.git ~/hyprland-nvim-setup
cd ~/hyprland-nvim-setup

# 3. Run the installer
./install.sh
```

### Installation Options

```bash
# Symlink dotfiles and apply themes without installing packages:
./install.sh --no-pkg

# Run non-interactively (ideal for scripted reinstalls):
./install.sh -y
```

---

## 📦 What `install.sh` Configures Automatically

| Component | Included Items & Automation |
| :--- | :--- |
| **System Packages** | Hyprland ecosystem, audio stack (`pipewire`, `wireplumber`), Wayland portals, fonts (`Terminess`, `JetBrains Mono`, `Meslo`), tools (`ripgrep`, `fd`, `fzf`, `yazi`, `btop`, `neovim`), apps (`firefox`, `dolphin`, `discord`) |
| **Shell & Terminal** | Oh-My-Zsh, Powerlevel10k prompt, `zsh-autosuggestions`, `zsh-syntax-highlighting`, sets ZSH as default shell |
| **Dotfiles Symlinks** | Symlinks `~/.config/{hypr,waybar,wofi,nvim,alacritty,yazi,dunst,fontconfig,fuzzel,btop,kitty,foot}` and `~/.zshrc`, `~/.p10k.zsh` |
| **Theme Engine** | Runs `apply_theme.py` to regenerate styles and color schemes from `theme.json` |
| **Fonts & Cursor** | Rebuilds font cache (`fc-cache -f`) and sets Adwaita cursor |
| **Neovim Plugins** | Headless bootstrap of all Neovim plugins via `Lazy! sync` |
| **Audio & Daemons** | Starts and enables `pipewire`, `pipewire-pulse`, and `wireplumber` user services |

---

## 📋 Pre-Reinstall Checklist (What to Back Up)

While this repository restores all system configurations and tools, **personal secrets and local data should be backed up separately** before wiping your drive:

1. **SSH Keys (`~/.ssh/`)**:
   - Backup `id_ed25519` / `id_rsa` so you don't lose GitHub or server access.
2. **GPG Keys (`~/.gnupg/`)**:
   - Export private keys if you use commit signing.
3. **Personal Projects & Repositories**:
   - Push all uncommitted code in your development workspaces.
4. **Browser & Passwords**:
   - Make sure Firefox Sync or your password manager (e.g. Bitwarden / 1Password) is synced.
5. **Git Identity**:
   - Remember to set your git user on the new machine:
     ```bash
     git config --global user.name "Your Name"
     git config --global user.email "your.email@example.com"
     ```

---

## 🖥 Display Manager / Login Setup

If you did a minimal Arch install rather than CachyOS Hyprland ISO, enable a login manager such as `greetd` with `tuigreet`:

```bash
# Install greetd and tuigreet
sudo pacman -S --needed greetd greetd-tuigreet

# Configure /etc/greetd/config.toml default_session:
# command = "tuigreet --time --sessions /usr/share/wayland-sessions --cmd Hyprland --remember"

# Enable greetd
sudo systemctl enable greetd.service
```

---

## 🔄 Keeping Your Dotfiles Updated

Whenever you make changes to your configurations (e.g., monitor tweaks, new keybindings, neovim plugins), commit and push them so your backup remains up to date:

```bash
cd ~/hyprland-nvim-setup
git status
git add -A
git commit -m "Update workstation configs"
git push
```
