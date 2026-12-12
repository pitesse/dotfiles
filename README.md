# Gruvbox Arch + Hyprland Dotfiles

A cohesive Gruvbox Dark configuration for Arch Linux and Hyprland (`0.57+` Lua configuration).

![Terminal & Fastfetch](screenshots/terminal.png)

## Screenshots

| Rofi Launcher | System Monitor (`btop`) |
| :---: | :---: |
| ![Rofi Launcher](screenshots/rofi.png) | ![btop System Monitor](screenshots/btop.png) |

| Keybinds Cheat Sheet (`Super + H`) |
| :---: |
| ![KeyHints Cheat Sheet](screenshots/keyhints.png) |

## Included Components

| Category | Applications |
| :--- | :--- |
| **Window Manager** | Hyprland (`hyprland.lua`, window/layer rules, keybinds, Hyprlock, Hypridle, KeyHints CSS) |
| **Bar & Shell UI** | Waybar, Quickshell, SwayNC, Rofi (+ sub-menus), Wlogout |
| **Terminals & Shell** | Kitty, Ghostty, WezTerm, Zsh (`.zshrc` + `robbyrussell-gruvbox` Oh My Zsh theme) |
| **System & HUDs** | Fastfetch, btop, Cava, MangoHud |
| **Toolkits** | GTK 3/4, Qt5ct, Qt6ct, xsettingsd |
| **Packages** | `pkglist.txt` (`pacman -Qqe`) |

## Installation

### Full Bootstrap (Packages + Configs)

Installs `yay`, all packages in `pkglist.txt`, Oh My Zsh with plugins, and applies all configurations:

```bash
git clone https://github.com/pitesse/dotfiles.git ~/dotfiles && cd ~/dotfiles && ./install.sh
```

### Configs Only

Applies only the dotfiles without installing packages:

```bash
git clone https://github.com/pitesse/dotfiles.git ~/dotfiles && cd ~/dotfiles && ./install.sh --configs
```

> Existing files in `~/.config` and `~/.zshrc` are automatically backed up to `~/.dotfiles-backup-<timestamp>` before applying.

## Post-Install Notes

- **Monitors:** Adjust outputs and resolutions in `~/.config/hypr/monitors.lua` and `~/.config/waybar/configs/[TOP] Default`.
- **CPU Temperature Sensor:** Waybar's `temperature` module in `~/.config/waybar/Modules` targets AMD `k10temp` (`/sys/devices/pci0000:00/0000:00:18.3/hwmon`). Update `hwmon-path-abs` if using Intel or a different sensor layout.
