-- Colours
local colors = {
  light = "#6E738D",
  dark = "#1E2030",
  red = "#ED8796",
  green = "#A6DA95",
  yellow = "#EED49F",
  blue = "#8AADF4",
  magenta = "#C6A0F6",
  cyan = "#91D7E3",
  white = "#CAD3F5"
}

-- Get colours from colorscheme
-- Use as get_hl("Keyword").foreground
local function get_hl(hl_name)
  return vim.api.nvim_get_hl_by_name(hl_name, true)
end

-- Powerline symbols:
--       

-- Convert each mode into text and accent type
-- For each output of vim.api.nvim_get_mode().mode
local modes = {
  ["n"] =   { "NORMAL",         "" },
  ["no"] =  { "NORMAL",         "" },
  ["v"] =   { "VISUAL",         "Visual" },
  ["V"] =   { "VISUAL LINE",    "Visual" },
  [""] =    { "VISUAL BLOCK",   "Visual" },
  ["s"] =   { "SELECT",         "" },
  ["S"] =   { "SELECT LINE",    "" },
  [""] =    { "SELECT BLOCK",   "" },
  ["i"] =   { "INSERT",         "Insert" },
  ["ic"] =  { "INSERT",         "Insert" },
  ["R"] =   { "REPLACE",        "Replace" },
  ["Rv"] =  { "VISUAL REPLACE", "Replace" },
  ["c"] =   { "COMMAND",        "CmdLine" },
  ["cv"] =  { "VIM EX",         "CmdLine" },
  ["ce"] =  { "EX",             "CmdLine" },
  ["r"] =   { "PROMPT",         "" },
  ["rm"] =  { "MOAR",           "" },
  ["r?"] =  { "CONFIRM",        "" },
  ["!"] =   { "SHELL",          "Terminal" },
  ["t"] =   { "TERMINAL",       "Terminal" }
}

-- Format the mode
local function mode()
  local current_mode = vim.api.nvim_get_mode().mode
  return string.format(" %s ", modes[current_mode][1]):upper()
end


-- Set the colours for each mode
local mode_accents = {
  [""] = colors.green,
  Insert = colors.yellow,
  Visual = colors.red, 
  Replace = colors.blue,
  CmdLine = colors.magenta,
  Terminal = colors.cyan,
}

-- Create highlight groups with inversed
for k, x in pairs(mode_accents) do
  vim.api.nvim_set_hl(0, "StatusLine" .. k .. "Accent", { fg = colors.dark, bg = x })
  vim.api.nvim_set_hl(0, "StatusLine" .. k .. "AccentInv", { fg = x, bg = colors.dark })
  vim.api.nvim_set_hl(0, "StatusLine" .. k .. "AccentInv_Git", { fg = x, bg = colors.light })

  vim.api.nvim_set_hl(0, "StatusLine" .. k .. "Accent_Neutral", { fg = colors.light, bg = x })
end

-- Update the background colour for each mode
local function mode_colors(option)
  local current_mode = vim.api.nvim_get_mode().mode

  -- If git is not used, set Inv_Git to just Inv
  local git_info = vim.b.gitsigns_status_dict
  if option == "Inv_Git" and (not git_info or git_info.head == "") then
    option = "Inv"
  end

  return "%#StatusLine" .. modes[current_mode][2] .. "Accent" .. option .. "#"
end


-- Format the filepath
local function filepath()
  -- :~ relative to home directory
  -- :. relative to current directory
  -- :h only head of file name
  return " %f"
end


-- Format the filetype
local function filetype()
  return " %Y "
end


-- Format any flags
local function flags()
  return " %h%r%w "
end


-- Colours for other info
vim.api.nvim_set_hl(0, "StatusLineNeutralAccent", { fg = colors.dark, bg = colors.light })
vim.api.nvim_set_hl(0, "StatusLineNeutralAccentInv", { fg = colors.light, bg = colors.dark })

-- Format line info
local function lineinfo()
  if vim.bo.filetype == "alpha" then
    return ""
  end

  -- %l line number
  -- %c column number
  -- %V virtual column number as -{num}
  return " %l,%c%V "
end

-- Format position (e.g Top/25%/Bot)
local function position()
  if vim.bo.filetype == "alpha" then
    return ""
  end

  -- %P percentage through the file
  return " %P "
end


-- Set colours for vcs
-- GitSignsAdd, GitSignsChange, GitSignsDelete are there by default
vim.api.nvim_set_hl(0, 'GitSigns', { fg = colors.dark, bg = colors.light })
vim.api.nvim_set_hl(0, 'GitSignsInv', { fg = colors.light, bg = colors.dark })

-- Git (requires gitsigns.nvim)
local vcs = function()
  local git_info = vim.b.gitsigns_status_dict

  -- There's nothing lol
  if not git_info or git_info.head == "" then
    return ""
  end

  local added = git_info.added and ("%#GitSigns#+" .. git_info.added .. " ") or ""
  local changed = git_info.changed and ("%#GitSigns#~" .. git_info.changed .. " ") or ""
  local removed = git_info.removed and ("%#GitSigns#-" .. git_info.removed .. " ") or ""

  if git_info.added == 0 then
    added = ""
  end
  if git_info.changed == 0 then
    changed = ""
  end
  if git_info.removed == 0 then
    removed = ""
  end

  return table.concat {
     "%#GitSigns#  ",
     git_info.head,
     " ",
     added,
     changed,
     removed,
     "%#GitSignsInv#%#Normal#"
  }
end
  

-- Build the actual statusline

Statusline = {}

Statusline.nerdtree = function()
  -- Default NERDTree statusline
  return table.concat {
    "%#StatusLineNeutralAccent#",
    " NERDTree ",
    "%#StatusLineNeutralAccentInv#",
    "%#StatusLine# ",
    "%{exists('b:NERDTree')?b:NERDTree.root.path.str():''}",
  }
end

Statusline.active = function()
  if vim.bo.filetype == "nerdtree" then
    return Statusline.nerdtree()
  end

  return table.concat {
    "%#StatusLine#",
    mode_colors(""),
    mode(),
    mode_colors("Inv_Git"),
    "%#Normal#",
    vcs(),
    filepath(),
    flags(),
    "%=%#StatusLineExtra#",
    filetype(),
    "%#StatusLineNeutralAccent#",
    "",
    lineinfo(),
    mode_colors("_Neutral"),
    "",
    mode_colors(""),
    position()
  }
end

function Statusline.inactive()
  -- vim.bo.filetype returns the active buffer's filetype
  -- and does not work for inactive buffers
  -- so we need to execute some inline VimL

  local default_stl = table.concat {
    filepath(),
    flags(),
    "%=%#StatusLineExtra#",
    filetype(),
    lineinfo(),
    position()
  }

  local nerdtree_stl = "exists('b:NERDTree')?b:NERDTree.root.path.str():''"

  -- %{% ... %} evaluate everything inside as Vimscript
  -- ... ? ... : ... inline if/else
  return string.format(
    "%%{%% &filetype!='nerdtree' ? \" %s \" : %s %%}",
    default_stl, nerdtree_stl
  )
end

-- Show the statusline
vim.api.nvim_exec([[
  augroup Statusline
    au!
    au WinEnter,BufEnter * setlocal statusline=%!v:lua.Statusline.active()
    au WinLeave,BufLeave * setlocal statusline=%!v:lua.Statusline.inactive()
    au FileType nerdtree setlocal statusline=%!v:lua.Statusline.active()
  augroup END
]], false)
