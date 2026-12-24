-- highlights
-- See all highlight groups with :highlight
-- Inspect the treesitter group with :InspectTree
-- Inspect the highlight group of current text with :Inspect
-- Inspect a given highlight group with e.g. :hi @markup.strong
-- Change an option of a highlight group with e.g. :hi @markup.strong guifg=Red
-- See :help gui-colors for some example names
-- Also :help highlight-groups

M = {}

vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
  pattern = "*",
  group = vim.api.nvim_create_augroup("DashHighlight", { clear = true }),
  callback = function()
    vim.cmd([[
    syntax match SpecialDashes /[–—]/ display containedin=ALL
    highlight link SpecialDashes Underlined
  ]])
  end,
})

local dark_border = "#770077"
local light_border = "#FFAAFF"
local BRIGHT_GREEN = "#33FF33"

local dark_hls = {
  ["@comment"] = { fg = "#999999" },
  ["@comment.documentation"] = { fg = "#999999" },
  ["@markup.strong"] = { fg = BRIGHT_GREEN },
  ["@markup.strikethrough"] = { fg = "#AA0000" },
  ["@markup.italic"] = { fg = "Orange" },
  DiagnosticUnnecessary = { bg = "#333333" },
  WinSeparator = { bg = dark_border },
  StatusLine = { bg = dark_border },
  StatusLineNC = { bg = dark_border },
  MiniStatuslineModeNormal = { bg = dark_border },
  MiniStatuslineInactive = { bg = dark_border },
  MiniStatuslineFilename = { bg = dark_border },
  LineNr = { fg = "#FF66FF" },
  LineNrAbove = { fg = "#777777" },
  LineNrBelow = { fg = "#777777" },
}

local light_hls = {
  DiagnosticUnnecessary = { bg = "#DDDDDD" },
  WinSeparator = { bg = light_border },
  StatusLine = { bg = light_border },
  StatusLineNC = { bg = light_border },
  MiniStatuslineModeNormal = { bg = light_border },
  MiniStatuslineInactive = { bg = light_border },
  MiniStatuslineFilename = { bg = light_border },
  LineNr = { fg = "#FF00FF" },
  LineNrAbove = { fg = "#777777" },
  LineNrBelow = { fg = "#777777" },
}

local function set_custom_matches()
  vim.fn.matchadd("CheckMark", "✓")
  vim.api.nvim_set_hl(0, "CheckMark", { fg = BRIGHT_GREEN, bold = true })

  vim.fn.matchadd("CrossMark", "✗")
  vim.api.nvim_set_hl(0, "CrossMark", { fg = "Red", bold = true })
end

--- Extend highlight groups with custom colours
local function update_highlight_groups(highlight_groups)
  for name, opts in pairs(highlight_groups) do
    local hl = vim.api.nvim_get_hl(0, { name = name, create = true })
    local hl_new = vim.tbl_extend("force", hl, opts)
    vim.api.nvim_set_hl(0, name, hl_new)
  end

  set_custom_matches()
end

local function set_dark_highlight_groups()
  update_highlight_groups(dark_hls)
end

local function set_light_highlight_groups()
  update_highlight_groups(light_hls)
end

M.set_dark_highlight_groups = set_dark_highlight_groups
M.set_light_highlight_groups = set_light_highlight_groups

return M
