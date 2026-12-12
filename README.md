# Pitesse's Gruvbox Arch + Hyprland Dotfiles

Full Gruvbox Dark desktop rice for Arch Linux + Hyprland (Lua config, 0.57+).

## Included Configs
- **Window Manager & Bar:** Hyprland (`hyprland.lua`, window/layer rules, keybinds, Hyprlock, KeyHints `yad` CSS), Waybar, Quickshell, SwayNC, Rofi (+ sub-menus), Wlogout
- **Terminals & Shell:** Kitty, Ghostty, WezTerm, Zsh (`.zshrc` + `robbyrussell-gruvbox` Oh My Zsh theme)
- **Tools & HUDs:** Fastfetch, btop, Cava, MangoHud
- **Toolkits:** GTK3, GTK4, Qt5ct, Qt6ct, xsettingsd
- **Packages:** `pkglist.txt` (`pacman -Qqe`)

## Fresh Arch Install (One-Liner)

```bash
git clone https://github.com/pitesse/dotfiles.git ~/dotfiles && cd ~/dotfiles && ./install.sh
```

To apply **only the configs** (without installing packages via `yay`):

```bash
git clone https://github.com/pitesse/dotfiles.git ~/dotfiles && cd ~/dotfiles && ./install.sh --configs
```

> Existing configs in `~/.config` and `~/.zshrc` are automatically backed up to `~/.dotfiles-backup-<timestamp>` before applying.

## Updating From This Machine

Pull your latest live configs + package list into `~/dotfiles` and push to GitHub:

```bash
cd ~/dotfiles && ./sync.sh --push "Update configs"
```
