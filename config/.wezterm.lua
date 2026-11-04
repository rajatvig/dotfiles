-- return {
--     color_scheme = "Dracula (Official)",
--     tab_bar_at_bottom = true,
--     use_fancy_tab_bar = false,
--     window_decorations = "RESIZE"
-- }
-- Pull in the wezterm API
local wezterm = require 'wezterm'

-- This will hold the configuration.
local config = wezterm.config_builder()

-- This is where you actually apply your config choices

-- For example, changing the color scheme:
config.color_scheme = 'Catppuccin Mocha'
config.font = wezterm.font("Iosevka")
config.font_size = 11.0

config.hide_tab_bar_if_only_one_tab = true

-- and finally, return the configuration to wezterm
return config
