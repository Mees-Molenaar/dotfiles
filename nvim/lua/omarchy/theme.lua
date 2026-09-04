-- Use Omarchy's currently selected Neovim theme from a non-LazyVim config.
--
-- Omarchy replaces this file whenever `omarchy theme set ...` runs:
--   ~/.local/state/omarchy/current/theme/neovim.lua
-- It returns lazy.nvim plugin specs plus a LazyVim-only entry containing the
-- colorscheme name. This module keeps the real plugin specs and translates the
-- latter into a normal `:colorscheme` call.
local M = {}

local theme_file = vim.fn.expand '~/.local/state/omarchy/current/theme/neovim.lua'

local theme_specs
local colorscheme
local background

local function load_theme()
  if theme_specs then
    return theme_specs, colorscheme, background
  end

  local ok, specs_or_error = pcall(dofile, theme_file)
  if not ok then
    vim.schedule(function()
      vim.notify('Could not load Omarchy theme: ' .. specs_or_error, vim.log.levels.WARN)
    end)
    theme_specs = {}
    return theme_specs
  end

  theme_specs = {}
  for _, spec in ipairs(specs_or_error) do
    if spec[1] == 'LazyVim/LazyVim' then
      -- This spec is metadata for LazyVim. A standalone config handles these
      -- two values itself below.
      colorscheme = spec.opts and spec.opts.colorscheme
      background = spec.opts and spec.opts.background
    else
      -- A colorscheme must be available during startup, before UI plugins draw.
      spec.lazy = false
      spec.priority = spec.priority or 1000
      table.insert(theme_specs, spec)
    end
  end

  return theme_specs, colorscheme, background
end

---Return the current Omarchy theme's regular lazy.nvim plugin specs.
---@return table[]
function M.plugins()
  return load_theme()
end

---Apply the colorscheme selected in Omarchy's generated theme spec.
---Call this immediately after require('lazy').setup(...).
function M.apply()
  load_theme()

  if background then
    vim.o.background = background
  end

  if not colorscheme then
    return
  end

  local ok, err = pcall(vim.cmd.colorscheme, colorscheme)
  if not ok then
    vim.notify(('Could not apply Omarchy colorscheme %q: %s'):format(colorscheme, err), vim.log.levels.WARN)
  end
end

return M
