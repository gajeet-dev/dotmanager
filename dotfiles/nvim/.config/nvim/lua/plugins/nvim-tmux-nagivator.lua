return {
  "christoomey/vim-tmux-navigator",
  lazy = false,
  init = function()
    vim.g.tmux_navigator_no_mappings = 1
  end,
  config = function()
    local plugins_file = vim.fn.expand("~/.config/herdr/plugins.json")
    if vim.fn.filereadable(plugins_file) == 1 then
      local ok, plugins = pcall(vim.json.decode, table.concat(vim.fn.readfile(plugins_file), "\n"))
      if ok and type(plugins) == "table" then
        for _, plugin in ipairs(plugins) do
          if plugin.plugin_id == "vim-herdr-navigation" and type(plugin.plugin_root) == "string" then
            local path = plugin.plugin_root .. "/editor/nvim.lua"
            if vim.fn.filereadable(path) == 1 then
              dofile(path)
            end
            break
          end
        end
      end
    end
  end,
}
