local M = {}

M.p = {
  bg0 = '#0b0720', bg1 = '#120a2e', bg2 = '#1a1040', bg3 = '#241658', bg4 = '#33207a',
  line = '#4a2fa0', violet = '#9b4dff', magenta = '#d63cff', blue = '#4a5cff', cyan = '#4cc9ff',
  text = '#ece4ff', sub = '#a99fd0', muted = '#6c5fa0',
  ok = '#5dff9f', warn = '#ffd23f', bad = '#ff4f8b',
}

function M.colors()
  local p = M.p
  return {
    foreground = p.text,
    background = p.bg0,
    cursor_bg = p.cyan,
    cursor_fg = p.bg0,
    cursor_border = p.cyan,
    selection_fg = p.text,
    selection_bg = p.line,
    scrollbar_thumb = p.bg4,
    split = p.line,
    compose_cursor = p.warn,

    ansi    = { p.bg2, p.bad, p.ok, p.warn, p.blue, p.magenta, p.cyan, p.sub },
    brights = { p.line, '#ff80aa', '#96ffc3', '#ffe482', '#7d8cff', '#e682ff', '#8cdfff', p.text },

    tab_bar = {
      background = p.bg0,
      active_tab       = { bg_color = p.violet, fg_color = p.bg0, intensity = 'Bold' },
      inactive_tab     = { bg_color = p.bg2,    fg_color = p.sub },
      inactive_tab_hover = { bg_color = p.bg3,  fg_color = p.text },
      new_tab          = { bg_color = p.bg1,    fg_color = p.sub },
      new_tab_hover    = { bg_color = p.magenta, fg_color = p.bg0 },
    },

    copy_mode_active_highlight_bg   = { Color = p.cyan },
    copy_mode_active_highlight_fg   = { Color = p.bg0 },
    copy_mode_inactive_highlight_bg = { Color = p.line },
    copy_mode_inactive_highlight_fg = { Color = p.text },
    quick_select_label_bg = { Color = p.magenta },
    quick_select_label_fg = { Color = p.bg0 },
    quick_select_match_bg = { Color = p.bg4 },
    quick_select_match_fg = { Color = p.text },
  }
end

return M
