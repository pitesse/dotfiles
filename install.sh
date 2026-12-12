#!/usr/bin/env bash
set -euo pipefail

# --- Pitesse's Gruvbox Arch / Hyprland Bootstrap ---
# Usage:
#   ./install.sh            # Full install (yay + packages + Oh My Zsh + dotfiles)
#   ./install.sh --configs  # Apply dotfiles only (skip package installation)

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIGS_ONLY=false
if [[ "${1:-}" == "--configs" ]]; then
    CONFIGS_ONLY=true
fi

if [[ "$CONFIGS_ONLY" == false ]]; then
    echo "==> Ensuring base-devel and git are installed..."
    sudo pacman -S --needed base-devel git

    if ! command -v yay >/dev/null 2>&1; then
        echo "==> Installing yay (AUR helper)..."
        TMP_YAY="$(mktemp -d)"
        git clone https://aur.archlinux.org/yay-bin.git "$TMP_YAY/yay-bin"
        (cd "$TMP_YAY/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$TMP_YAY"
    fi

    if [[ -f "$REPO_DIR/pkglist.txt" ]]; then
        echo "==> Installing packages from pkglist.txt..."
        yay -S --needed - < "$REPO_DIR/pkglist.txt"
    fi

    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        echo "==> Installing Oh My Zsh..."
        RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
            sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
    fi

    ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
        git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
    fi
    if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
        git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
    fi
fi

BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
echo "==> Backing up existing configs to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR/.config" "$HOME/.config"

for dir in "$REPO_DIR"/.config/*; do
    name="$(basename "$dir")"
    if [[ -e "$HOME/.config/$name" ]]; then
        cp -a "$HOME/.config/$name" "$BACKUP_DIR/.config/$name"
    fi
done
[[ -f "$HOME/.zshrc" ]] && cp -a "$HOME/.zshrc" "$BACKUP_DIR/.zshrc"

echo "==> Applying dotfiles..."
cp -a "$REPO_DIR"/.config/* "$HOME/.config/"
cp -a "$REPO_DIR/.zshrc" "$HOME/.zshrc"

# Expand portable home placeholders for the current user
for f in "$HOME/.config/qt5ct/qt5ct.conf" \
         "$HOME/.config/qt6ct/qt6ct.conf" \
         "$HOME/.config/MangoHud/MangoHud.conf"; do
    if [[ -f "$f" ]]; then
        sed -i "s|__HOME__|$HOME|g" "$f"
    fi
done

if [[ -f "$REPO_DIR/.oh-my-zsh/custom/themes/robbyrussell-gruvbox.zsh-theme" ]]; then
    mkdir -p "$HOME/.oh-my-zsh/custom/themes"
    cp -a "$REPO_DIR/.oh-my-zsh/custom/themes/robbyrussell-gruvbox.zsh-theme" \
          "$HOME/.oh-my-zsh/custom/themes/robbyrussell-gruvbox.zsh-theme"
fi

echo "==> Ensuring Hyprland scripts are executable..."
chmod +x "$HOME/.config/hypr/scripts"/*.sh \
         "$HOME/.config/hypr/UserScripts"/*.sh \
         "$HOME/.config/hypr/initial-boot.sh" 2>/dev/null || true

if command -v gsettings >/dev/null 2>&1; then
    echo "==> Applying Gruvbox GTK theme & JetBrainsMono font via gsettings..."
    gsettings set org.gnome.desktop.interface gtk-theme 'Gruvbox-Material-Dark-HIDPI' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'Gruvbox-Plus-Dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface font-name 'JetBrainsMono Nerd Font 10' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 10' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
fi

if [[ "$SHELL" != "$(command -v zsh 2>/dev/null || true)" ]] && command -v zsh >/dev/null 2>&1; then
    echo "==> Tip: Set Zsh as your default shell with: chsh -s $(command -v zsh)"
fi

if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    echo "==> Reloading Hyprland..."
    hyprctl reload || true
fi

echo "==> Done! Log out and back in (or start Hyprland) to apply everything."
