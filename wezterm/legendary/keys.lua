local wezterm = require 'wezterm'
local act = wezterm.action

local M = {}

local function leader(key, action, mods)
  return { key = key, mods = mods and ('LEADER|' .. mods) or 'LEADER', action = action }
end

function M.apply(config)
  config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1500 }

  local keys = {
    -- ---- panele
    leader('|', act.SplitHorizontal { domain = 'CurrentPaneDomain' }, 'SHIFT'),
    leader('\\', act.SplitHorizontal { domain = 'CurrentPaneDomain' }),
    leader('-', act.SplitVertical { domain = 'CurrentPaneDomain' }),
    leader('x', act.CloseCurrentPane { confirm = true }),
    leader('z', act.TogglePaneZoomState),
    leader('q', act.PaneSelect { mode = 'Activate' }),
    leader('Q', act.PaneSelect { mode = 'SwapWithActive' }, 'SHIFT'),
    leader('h', act.ActivatePaneDirection 'Left'),
    leader('j', act.ActivatePaneDirection 'Down'),
    leader('k', act.ActivatePaneDirection 'Up'),
    leader('l', act.ActivatePaneDirection 'Right'),
    leader('LeftArrow',  act.ActivatePaneDirection 'Left'),
    leader('DownArrow',  act.ActivatePaneDirection 'Down'),
    leader('UpArrow',    act.ActivatePaneDirection 'Up'),
    leader('RightArrow', act.ActivatePaneDirection 'Right'),
    leader('r', act.ActivateKeyTable { name = 'resize_pane', one_shot = false, timeout_milliseconds = 4000 }),

    -- ---- karty
    leader('c', act.SpawnTab 'CurrentPaneDomain'),
    leader('n', act.ActivateTabRelative(1)),
    leader('p', act.ActivateTabRelative(-1)),
    leader('&', act.CloseCurrentTab { confirm = true }, 'SHIFT'),
    leader(',', act.PromptInputLine {
      description = wezterm.format { { Foreground = { Color = '#4cc9ff' } }, { Text = 'Nazwa karty:' } },
      action = wezterm.action_callback(function(window, _, line)
        if line then window:active_tab():set_title(line) end
      end),
    }),
    { key = 'Tab', mods = 'CTRL', action = act.ActivateTabRelative(1) },
    { key = 'Tab', mods = 'CTRL|SHIFT', action = act.ActivateTabRelative(-1) },
    { key = 't', mods = 'CTRL|SHIFT', action = act.SpawnTab 'CurrentPaneDomain' },
    { key = 'n', mods = 'CTRL|SHIFT', action = act.SpawnWindow },
    { key = 'PageUp',   mods = 'CTRL|SHIFT', action = act.MoveTabRelative(-1) },
    { key = 'PageDown', mods = 'CTRL|SHIFT', action = act.MoveTabRelative(1) },

    -- ---- obszary robocze i menu
    leader('w', act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' }),
    leader('m', act.ShowLauncherArgs { flags = 'FUZZY|LAUNCH_MENU_ITEMS' }),
    leader('W', act.PromptInputLine {
      description = wezterm.format { { Foreground = { Color = '#4cc9ff' } }, { Text = 'Nowy obszar roboczy:' } },
      action = wezterm.action_callback(function(window, pane, line)
        if line and #line > 0 then
          window:perform_action(act.SwitchToWorkspace { name = line }, pane)
        end
      end),
    }, 'SHIFT'),
    { key = 'e', mods = 'CTRL|SHIFT', action = act.ShowLauncherArgs { flags = 'FUZZY|LAUNCH_MENU_ITEMS' } },

    -- ---- tryb kopiowania / szukanie / szybki wybor
    leader('[', act.ActivateCopyMode),
    leader('/', act.Search { CaseInSensitiveString = '' }),
    leader('Space', act.QuickSelect),
    { key = 'c', mods = 'CTRL|SHIFT', action = act.CopyTo 'Clipboard' },
    { key = 'v', mods = 'CTRL|SHIFT', action = act.PasteFrom 'Clipboard' },
    { key = 'Insert', mods = 'SHIFT', action = act.PasteFrom 'PrimarySelection' },
    { key = 'f', mods = 'CTRL|SHIFT', action = act.Search { CaseInSensitiveString = '' } },
    { key = 'k', mods = 'CTRL|SHIFT', action = act.ClearScrollback 'ScrollbackAndViewport' },

    -- ---- wyglad
    { key = '+', mods = 'CTRL', action = act.IncreaseFontSize },
    { key = '=', mods = 'CTRL', action = act.IncreaseFontSize },
    { key = '-', mods = 'CTRL', action = act.DecreaseFontSize },
    { key = '0', mods = 'CTRL', action = act.ResetFontSize },
    { key = 'F11', action = act.ToggleFullScreen },
    leader('f', act.EmitEvent 'legendary-toggle-font'),
    leader('b', act.EmitEvent 'legendary-toggle-background'),
    leader('o', act.EmitEvent 'legendary-toggle-opacity'),
    leader('R', act.ReloadConfiguration, 'SHIFT'),

    -- ---- literalny CTRL+A
    leader('a', act.SendKey { key = 'a', mods = 'CTRL' }, 'CTRL'),
    leader('a', act.SendKey { key = 'a', mods = 'CTRL' }),
  }

  for i = 1, 9 do
    table.insert(keys, leader(tostring(i), act.ActivateTab(i - 1)))
    table.insert(keys, { key = tostring(i), mods = 'ALT', action = act.ActivateTab(i - 1) })
  end
  config.keys = keys

  config.key_tables = {
    resize_pane = {
      { key = 'h', action = act.AdjustPaneSize { 'Left', 3 } },
      { key = 'j', action = act.AdjustPaneSize { 'Down', 3 } },
      { key = 'k', action = act.AdjustPaneSize { 'Up', 3 } },
      { key = 'l', action = act.AdjustPaneSize { 'Right', 3 } },
      { key = 'LeftArrow',  action = act.AdjustPaneSize { 'Left', 3 } },
      { key = 'DownArrow',  action = act.AdjustPaneSize { 'Down', 3 } },
      { key = 'UpArrow',    action = act.AdjustPaneSize { 'Up', 3 } },
      { key = 'RightArrow', action = act.AdjustPaneSize { 'Right', 3 } },
      { key = 'Escape', action = 'PopKeyTable' },
      { key = 'Enter',  action = 'PopKeyTable' },
    },
  }

  config.mouse_bindings = {
    { event = { Down = { streak = 1, button = 'Right' } }, mods = 'NONE', action = act.PasteFrom 'Clipboard' },
    { event = { Up = { streak = 1, button = 'Left' } }, mods = 'CTRL', action = act.OpenLinkAtMouseCursor },
  }
end

return M
