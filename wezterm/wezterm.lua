local wezterm = require 'wezterm'
local dir = (wezterm.config_file or ''):match('(.*)[/\\]') or wezterm.config_dir
package.path = dir .. '/?.lua;' .. package.path

local pal = require 'legendary.colors'
local p = pal.p
local config = wezterm.config_builder()

-- ---------------------------------------------------------------- czcionka
-- Press Start 2P to czcionka bitmapowa 8x8 px. Idealnie ostro jest przy rozmiarach dajacych wielokrotnosc 8 px
-- (przy 96 dpi: 6 pt = 8 px, 12 pt = 16 px). Domyslne 9 pt to kompromis; zmien w LEGENDARY_FONT_SIZE.
local PIXEL_FONT = wezterm.font_with_fallback {
  'Press Start 2P',
  'Symbols Nerd Font Mono',
  'Noto Sans Mono',
  'Noto Color Emoji',
}
local READABLE_FONT = wezterm.font_with_fallback {
  'JetBrains Mono', 'Noto Sans Mono', 'DejaVu Sans Mono', 'Symbols Nerd Font Mono', 'Noto Color Emoji',
}
config.font = PIXEL_FONT
config.font_size = tonumber(os.getenv('LEGENDARY_FONT_SIZE') or '') or 9.0
config.line_height = 1.2
config.freetype_load_target = 'Mono'      -- bitmapowe, bez antyaliasingu = pixel-perfect
config.freetype_render_target = 'Mono'
config.custom_block_glyphs = true         -- ramki i bloki rysowane przez WezTerm, nie przez czcionke
config.warn_about_missing_glyphs = false
config.bold_brightens_ansi_colors = 'BrightOnly'

-- ---------------------------------------------------------------- okno
config.colors = pal.colors()
config.window_decorations = 'TITLE | RESIZE'      -- tytul rysuje KWin => dekoracje Aurorae PxDE
config.window_background_opacity = 0.93
config.text_background_opacity = 1.0
config.window_padding = { left = 12, right = 12, top = 8, bottom = 8 }
config.initial_cols = 110
config.initial_rows = 32
config.adjust_window_size_when_changing_font_size = false
config.enable_scroll_bar = true
config.min_scroll_bar_height = '2cell'
config.inactive_pane_hsb = { saturation = 0.75, brightness = 0.6 }
config.window_close_confirmation = 'AlwaysPrompt'
config.skip_close_confirmation_for_processes_named = { 'bash', 'sh', 'zsh', 'fish', 'tmux' }
config.exit_behavior = 'CloseOnCleanExit'
config.enable_wayland = true

-- ---------------------------------------------------------------- kursor i animacje
config.default_cursor_style = 'BlinkingBlock'
config.cursor_blink_rate = 600
config.cursor_blink_ease_in = 'Constant'     -- twarde mrugniecie jak w retro terminalu
config.cursor_blink_ease_out = 'Constant'
config.animation_fps = 60
config.audible_bell = 'Disabled'
config.visual_bell = {
  fade_in_function = 'EaseIn', fade_in_duration_ms = 40,
  fade_out_function = 'EaseOut', fade_out_duration_ms = 120,
}
config.colors.visual_bell = p.violet

-- ---------------------------------------------------------------- zachowanie
config.scrollback_lines = 20000
config.enable_kitty_keyboard = true
config.automatically_reload_config = true
config.check_for_updates = false              -- system atomowy: aktualizacje przez rpm-ostree/flatpak
config.term = 'xterm-256color'
config.selection_word_boundary = ' \t\n{}[]()"\'`,;:│'
config.hyperlink_rules = wezterm.default_hyperlink_rules()
config.quick_select_alphabet = 'asdfqwerzxcvjklmiuopghtybn'

-- ---------------------------------------------------------------- menu uruchamiania
config.launch_menu = {
  { label = 'Powloka',                    args = { os.getenv('SHELL') or 'bash', '-l' } },
  { label = 'Status systemu (rpm-ostree)', args = { 'bash', '-lc', 'rpm-ostree status; echo; read -n1 -p "Enter..."' } },
  { label = 'Aktualizuj system',          args = { 'bash', '-lc', 'rpm-ostree upgrade; echo; read -n1 -p "Enter..."' } },
  { label = 'Toolbox',                    args = { 'toolbox', 'enter' } },
  { label = 'Distrobox',                  args = { 'bash', '-lc', 'distrobox enter' } },
  { label = 'Monitor (btop)',             args = { 'btop' } },
  { label = 'Monitor (top)',              args = { 'top' } },
  { label = 'Edytor konfiguracji WezTerm', args = { os.getenv('EDITOR') or 'nano', wezterm.config_file or '' } },
}

-- ---------------------------------------------------------------- tapeta w tle (przelaczana)
local function wallpaper_path()
  local candidates = {
    wezterm.home_dir .. '/.local/share/wallpapers/PxDE-Nebula/contents/images/1920x1080.png',
    '/usr/share/wallpapers/PxDE-Nebula/contents/images/1920x1080.png',
  }
  for _, f in ipairs(candidates) do
    local fh = io.open(f, 'rb')
    if fh then fh:close(); return f end
  end
  return nil
end

local function background_layers(opacity)
  local layers = { { source = { Color = p.bg0 }, width = '100%', height = '100%', opacity = opacity } }
  local wp = wallpaper_path()
  if wp then
    table.insert(layers, 1, {
      source = { File = wp }, hsb = { brightness = 0.10, saturation = 1.1 },
      attachment = 'Fixed', horizontal_align = 'Center', vertical_align = 'Middle',
      width = 'Cover', height = 'Cover',
    })
    layers[2].opacity = 0.80
  end
  return layers
end

wezterm.on('legendary-toggle-font', function(window, _)
  local o = window:get_config_overrides() or {}
  if o.font then
    o.font, o.font_size, o.freetype_load_target, o.freetype_render_target, o.line_height = nil, nil, nil, nil, nil
  else
    o.font = READABLE_FONT
    o.font_size = 11.0
    o.freetype_load_target = 'Normal'
    o.freetype_render_target = 'Normal'
    o.line_height = 1.0
  end
  window:set_config_overrides(o)
end)

wezterm.on('legendary-toggle-background', function(window, _)
  local o = window:get_config_overrides() or {}
  if o.background then o.background = nil else o.background = background_layers(0.82) end
  window:set_config_overrides(o)
end)

wezterm.on('legendary-toggle-opacity', function(window, _)
  local o = window:get_config_overrides() or {}
  if o.window_background_opacity and o.window_background_opacity >= 1.0 then
    o.window_background_opacity = nil
  else
    o.window_background_opacity = 1.0
  end
  window:set_config_overrides(o)
end)

-- ---------------------------------------------------------------- start: obszar roboczy "legendary"
wezterm.on('gui-startup', function(cmd)
  local _, _, window = wezterm.mux.spawn_window(cmd or {})
  window:gui_window():set_position(120, 80)
end)
config.default_workspace = 'legendary'

require('legendary.keys').apply(config)
require('legendary.tabbar').apply(config)

return config
