#!/usr/bin/env bash
set -euo pipefail

# Syncs live Gruvbox Arch/Hyprland configs from $HOME into this repo.
# Usage: ./sync.sh [--push ["commit message"]]

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CONFIG_DIRS=(
    hypr
    waybar
    rofi
    swaync
    wlogout
    kitty
    ghostty
    wezterm
    btop
    cava
    fastfetch
    quickshell
    MangoHud
    bat
    lazygit
    mpv
    gtk-3.0
    gtk-4.0
    qt5ct
    qt6ct
    xsettingsd
)

echo "==> Syncing ~/.config directories..."
mkdir -p "$REPO_DIR/.config"
for dir in "${CONFIG_DIRS[@]}"; do
    if [[ -d "$HOME/.config/$dir" ]]; then
        rm -rf "$REPO_DIR/.config/$dir"
        cp -a "$HOME/.config/$dir" "$REPO_DIR/.config/$dir"
    fi
done

# Strip runtime/backup artifacts
rm -f "$REPO_DIR/.config/hypr/.initial_startup_done" \
      "$REPO_DIR/.config/hypr/hyprland.lua.bak" \
      "$REPO_DIR/.config/btop/btop.log"

# Replace hardcoded user home paths with portable placeholder
for f in "$REPO_DIR/.config/qt5ct/qt5ct.conf" \
         "$REPO_DIR/.config/qt6ct/qt6ct.conf" \
         "$REPO_DIR/.config/MangoHud/MangoHud.conf"; do
    if [[ -f "$f" ]]; then
        sed -i "s|$HOME|__HOME__|g" "$f"
    fi
done

echo "==> Syncing Zsh config & Gruvbox theme..."
cp -a "$HOME/.zshrc" "$REPO_DIR/.zshrc"
mkdir -p "$REPO_DIR/.oh-my-zsh/custom/themes"
if [[ -f "$HOME/.oh-my-zsh/custom/themes/robbyrussell-gruvbox.zsh-theme" ]]; then
    cp -a "$HOME/.oh-my-zsh/custom/themes/robbyrussell-gruvbox.zsh-theme" \
          "$REPO_DIR/.oh-my-zsh/custom/themes/robbyrussell-gruvbox.zsh-theme"
fi

if command -v pacman >/dev/null 2>&1; then
    echo "==> Updating pkglist.txt..."
    pacman -Qqe > "$REPO_DIR/pkglist.txt"
fi

cd "$REPO_DIR"
git status -s

if [[ "${1:-}" == "--push" ]]; then
    MSG="${2:-Update Gruvbox Arch/Hyprland dotfiles}"
    git add -A
    if git diff --cached --quiet; then
        echo "==> No changes to commit."
    else
        git commit -m "$MSG"
        git push
        echo "==> Pushed to GitHub."
    fi
fi
