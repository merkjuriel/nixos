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

-- Powerline symbols:
--       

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
local mode_accent_bgs = {
  Default = colors.green,
  Insert = colors.yellow,
  Visual = colors.red -- TODO: complete this
}


vim.api.nvim_set_hl(0, 'StatusLineAccent', { fg = colors.dark, bg = colors.green })
vim.api.nvim_set_hl(0, 'StatusLineInsertAccent', { fg = colors.dark, bg = colors.yellow })
vim.api.nvim_set_hl(0, 'StatusLineVisualAccent', { fg = colors.dark, bg = colors.red })
vim.api.nvim_set_hl(0, 'StatusLineReplaceAccent', { fg = colors.dark, bg = colors.blue })
vim.api.nvim_set_hl(0, 'StatusLineCmdLineAccent', { fg = colors.dark, bg = colors.magenta })
vim.api.nvim_set_hl(0, 'StatusLineTerminalAccent', { fg = colors.dark, bg = colors.cyan })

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
     "%#GitSigns#  ",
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
    "%#Normal#",
    vcs(),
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
