local wezterm = require 'wezterm'
local p = require('legendary.colors').p

local M = {}

local function basename(s)
  if not s then return '' end
  s = tostring(s):gsub('[/\\]+$', '')
  return s:match('([^/\\]+)$') or s
end

local function cwd_of(pane)
  local ok, cwd = pcall(function() return pane:get_current_working_dir() end)
  if not ok or not cwd then return nil end
  if type(cwd) == 'userdata' or type(cwd) == 'table' then return cwd.file_path end
  return (tostring(cwd):gsub('^file://[^/]*', ''))
end

local function pill(bg, fg, text)
  return {
    { Background = { Color = bg } }, { Foreground = { Color = fg } }, { Attribute = { Intensity = 'Bold' } },
    { Text = ' ' .. text .. ' ' },
    { Attribute = { Intensity = 'Normal' } }, { Background = { Color = p.bg0 } }, { Text = ' ' },
  }
end

local function append(dst, src) for _, v in ipairs(src) do table.insert(dst, v) end end

function M.apply(config)
  config.use_fancy_tab_bar = false
  config.tab_bar_at_bottom = true
  config.hide_tab_bar_if_only_one_tab = false
  config.tab_max_width = 28
  config.show_tab_index_in_tab_bar = false
  config.show_new_tab_button_in_tab_bar = true
  config.switch_to_last_active_tab_when_closing_tab = true

  wezterm.on('format-tab-title', function(tab, _, _, _, hover, max_width)
    local bg, fg = p.bg2, p.sub
    if tab.is_active then bg, fg = p.violet, p.bg0
    elseif hover then bg, fg = p.bg3, p.text end

    local pane = tab.active_pane
    local title = tab.tab_title
    if not title or #title == 0 then
      local c = cwd_of(pane)
      title = pane.title
      if c and (title == 'bash' or title == 'zsh' or title == 'fish' or title == 'sh') then
        title = title .. ' ' .. basename(c)
      end
    end
    local flag = ''
    if not tab.is_active and pane.has_unseen_output then flag = ' *' end
    local text = (tab.tab_index + 1) .. ' ' .. title .. flag
    text = wezterm.truncate_right(text, math.max(max_width - 2, 4))

    return {
      { Background = { Color = p.bg0 } }, { Text = ' ' },
      { Background = { Color = bg } }, { Foreground = { Color = fg } },
      { Text = ' ' .. text .. ' ' },
    }
  end)

  wezterm.on('update-status', function(window, pane)
    local left = {}
    append(left, pill(p.violet, p.bg0, 'LEGENDARYOS'))
    append(left, pill(p.bg3, p.cyan, window:active_workspace()))

    local mode = window:active_key_table()
    if mode == 'resize_pane' then append(left, pill(p.warn, p.bg0, 'RESIZE'))
    elseif mode == 'copy_mode' then append(left, pill(p.cyan, p.bg0, 'COPY'))
    elseif mode == 'search_mode' then append(left, pill(p.cyan, p.bg0, 'SEARCH'))
    elseif window:leader_is_active() then append(left, pill(p.magenta, p.bg0, 'LEADER')) end
    window:set_left_status(wezterm.format(left))

    local right = {}
    local c = cwd_of(pane)
    if c then append(right, pill(p.bg2, p.sub, basename(c))) end

    local ok, batt = pcall(wezterm.battery_info)
    if ok and batt and batt[1] then
      local pct = math.floor(batt[1].state_of_charge * 100 + 0.5)
      local col = pct <= 15 and p.bad or (pct <= 40 and p.warn or p.ok)
      append(right, pill(p.bg2, col, pct .. '%'))
    end
    append(right, pill(p.bg3, p.text, wezterm.strftime('%H:%M')))
    window:set_right_status(wezterm.format(right))
  end)
end

return M
