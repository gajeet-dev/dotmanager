-- Bootstrap lazy.nvim

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out,                            "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

-- Applies whatever `dotmanager theme set` last wrote to current-theme.lua,
-- defaulting to "gruvbox-dark" if current-theme.lua hasn't been written yet.
-- Like Hyprland's own config, this is read once at startup -- an
-- already-open session doesn't pick up a later theme switch; reopen nvim
-- to get it (see core/theme_appliers/nvim_theme.py).
local ok, current_theme = pcall(require, "config.current-theme")
require("config.theme").apply(ok and current_theme or "gruvbox-dark")
