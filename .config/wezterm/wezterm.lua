-- Config from Drew @justaguylinux small mods

local wezterm = require("wezterm")

local config = wezterm.config_builder()

config.enable_wayland = true

-- Enable if starship prompt won't start
-- config.default_prog = { "/usr/bin/env zsh" }

-- General appearance and visuals
config.hide_tab_bar_if_only_one_tab = true
-- Set primary font with fallbacks
config.font = wezterm.font_with_fallback({
  "JetBrainsMono Nerd Font",
  "Fira Code",
  "Hack",
})
config.font_size = 12

-- Gruvbox Dark Hard palette + tab bar
config.colors = {
  foreground = "#ebdbb2",
  background = "#1d2021",
  cursor_bg = "#d79921",
  cursor_fg = "#1d2021",
  cursor_border = "#d79921",
  selection_fg = "#1d2021",
  selection_bg = "#d79921",
  scrollbar_thumb = "#504945",
  split = "#3c3836",

  ansi = {
    "#1d2021", -- black
    "#cc241d", -- red
    "#98971a", -- green
    "#d79921", -- yellow
    "#458588", -- blue
    "#b16286", -- magenta
    "#689d6a", -- cyan
    "#a89984", -- white
  },
  brights = {
    "#928374", -- bright black
    "#fb4934", -- bright red
    "#b8bb26", -- bright green
    "#fabd2f", -- bright yellow
    "#83a598", -- bright blue
    "#d3869b", -- bright magenta
    "#8ec07c", -- bright cyan
    "#ebdbb2", -- bright white
  },

  tab_bar = {
    background = "#1d2021",

    active_tab = {
      bg_color = "#af3a03",
      fg_color = "#ebdbb2",
    },

    inactive_tab = {
      bg_color = "#282828",
      fg_color = "#a89984",
    },

    inactive_tab_hover = {
      bg_color = "#3c3836",
      fg_color = "#ebdbb2",
    },

    new_tab = {
      bg_color = "#282828",
      fg_color = "#d79921",
    },

    new_tab_hover = {
      bg_color = "#3c3836",
      fg_color = "#fabd2f",
    },
  },
}

config.window_background_opacity = 0.85

config.window_padding = {
  left = 10,
  right = 10,
  top = 10,
  bottom = 10,
}

config.use_fancy_tab_bar = true
config.window_frame = {
  font = wezterm.font({ family = "JetBrainsMono Nerd Font Mono", weight = "Regular" }),
  active_titlebar_bg = "#1d2021",
  inactive_titlebar_bg = "#282828",
}

config.default_cursor_style = "BlinkingUnderline"
config.cursor_blink_rate = 500
config.term = "xterm-256color"
config.bold_brightens_ansi_colors = false
config.max_fps = 120
config.animation_fps = 30

-- Keybindings using ALT for tabs & splits
config.keys = {
  -- Tab management
  { key = "t", mods = "ALT", action = wezterm.action.SpawnTab("CurrentPaneDomain") },
  { key = "w", mods = "ALT", action = wezterm.action.CloseCurrentTab({ confirm = false }) },
  { key = "n", mods = "ALT", action = wezterm.action.ActivateTabRelative(1) },
  { key = "p", mods = "ALT", action = wezterm.action.ActivateTabRelative(-1) },

  -- Pane management
  { key = "v", mods = "ALT", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },
  { key = "h", mods = "ALT", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "q", mods = "ALT", action = wezterm.action.CloseCurrentPane({ confirm = false }) },

  -- Pane navigation (move between panes with ALT + Arrows)
  { key = "LeftArrow", mods = "ALT", action = wezterm.action.ActivatePaneDirection("Left") },
  { key = "RightArrow", mods = "ALT", action = wezterm.action.ActivatePaneDirection("Right") },
  { key = "UpArrow", mods = "ALT", action = wezterm.action.ActivatePaneDirection("Up") },
  { key = "DownArrow", mods = "ALT", action = wezterm.action.ActivatePaneDirection("Down") },
}

-- Disable missing glyph warnings, since we have fallback fonts now
config.warn_about_missing_glyphs = false

-- function for nvidia_gpu
local function is_nvidia_gpu()
  local handle = io.popen("lspci | grep -i nvidia")
  local result = handle:read("*a")
  handle:close()
  return result ~= ""
end

-- NVIDIA optimization settings
-- config.enable_wayland = not is_nvidia_gpu() -- Disable Wayland if NVIDIA GPU is detected
-- config.front_end = "OpenGL"  -- More stable than WebGPU with NVIDIA
-- config.webgpu_power_preference = "HighPerformance"
-- config.prefer_egl = true
-- config.freetype_load_target = "Light"
-- config.freetype_render_target = "HorizontalLcd"

return config
