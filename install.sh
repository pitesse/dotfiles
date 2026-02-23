#!/bin/bash
# --- 💫 Pitesse's Arch/Hyprland Bootstrap 💫 ---

echo "Installing Yay (AUR Helper)..."
sudo pacman -S --needed base-devel git
git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si && cd .. && rm -rf yay

echo "Installing all dependencies from pkglist..."
yay -S --needed - < pkglist.txt

echo "Applying Dotfiles..."
cp -r .config/* ~/.config/
cp .zshrc ~/

echo "Done! Restart Hyprland to see the magic."