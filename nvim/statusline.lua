-- Convert each mode into text
-- For each output of vim.api.nvim_get_mode().mode
local modes = {
  ["n"] = "NORMAL",
  ["no"] = "NORMAL",
  ["v"] = "VISUAL",
  ["V"] = "VISUAL LINE",
  [""] = "VISUAL BLOCK",
  ["s"] = "SELECT",
  ["S"] = "SELECT LINE",
  [""] = "SELECT BLOCK",
  ["i"] = "INSERT",
  ["ic"] = "INSERT",
  ["R"] = "REPLACE",
  ["Rv"] = "VISUAL REPLACE",
  ["c"] = "COMMAND",
  ["cv"] = "VIM EX",
  ["ce"] = "EX",
  ["r"] = "PROMPT",
  ["rm"] = "MOAR",
  ["r?"] = "CONFIRM",
  ["!"] = "SHELL",
  ["t"] = "TERMINAL",
}

-- Format the mode
local function mode()
  local current_mode = vim.api.nvim_get_mode().mode
  return string.format(" %s ", modes[current_mode]):upper()
end


-- Set the colours for each mode
local fg_dark = "#1E2030"
vim.api.nvim_set_hl(0, 'StatusLineAccent', { fg = fg_dark, bg = "#A6DA95" })
vim.api.nvim_set_hl(0, 'StatusLineInsertAccent', { fg = fg_dark, bg = "#EED49F" })
vim.api.nvim_set_hl(0, 'StatusLineVisualAccent', { fg = fg_dark, bg = "#ED8796" })
vim.api.nvim_set_hl(0, 'StatusLineReplaceAccent', { fg = fg_dark, bg = "#8AADF4" })
vim.api.nvim_set_hl(0, 'StatusLineCmdLineAccent', { fg = fg_dark, bg = "#C6A0F6" })
vim.api.nvim_set_hl(0, 'StatusLineTerminalAccent', { fg = fg_dark, bg = "#91D7E3" })

-- Update the background colour for each mode
local function update_mode_colors()
  local current_mode = vim.api.nvim_get_mode().mode
  local mode_color = "%#StatusLineAccent#"
  if current_mode == "n" then
      mode_color = "%#StatuslineAccent#"
  elseif current_mode == "i" or current_mode == "ic" then
      mode_color = "%#StatuslineInsertAccent#"
  elseif current_mode == "v" or current_mode == "V" or current_mode == "" then
      mode_color = "%#StatuslineVisualAccent#"
  elseif current_mode == "R" then
      mode_color = "%#StatuslineReplaceAccent#"
  elseif current_mode == "c" then
      mode_color = "%#StatuslineCmdLineAccent#"
  elseif current_mode == "t" then
      mode_color = "%#StatuslineTerminalAccent#"
  end
  return mode_color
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


-- Format line info
local function lineinfo()
  if vim.bo.filetype == "alpha" then
    return ""
  end

  -- %P percentage through the file
  -- %l line number
  -- %c column number
  -- %V virtual column number as -{num}
  return " %l,%c%V    %P "
end


-- Build the actual statusline

Statusline = {}

function Statusline.nerdtree()
  -- Default NERDTree statusline
  return "%{exists('b:NERDTree')?b:NERDTree.root.path.str():''}"
end

Statusline.active  = function()
  if vim.bo.filetype == "nerdtree" then
    return Statusline.nerdtree()
  end

  return table.concat {
    "%#Statusline#",
    update_mode_colors(),
    mode(),
    "%#Normal#",
    filepath(),
    flags(),
    "%=%#StatusLineExtra#",
    filetype(),
    lineinfo(),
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
    lineinfo()
  }

  local nerdtree_stl = "exists('b:NERDTree')?b:NERDTree.root.path.str():''"

  -- %{% ... %} evaluate everything inside as VimL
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
  augroup END
]], false)
