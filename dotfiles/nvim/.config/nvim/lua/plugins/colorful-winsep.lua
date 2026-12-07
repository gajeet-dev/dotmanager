return {
  "nvim-zh/colorful-winsep.nvim",
  event = { "WinNew" },
  enabled = false,
  opts = {
    border = "single",
    excluded_ft = { "TelescopePrompt", "mason", "snacks_picker", "snacks_terminal" },
    colors = { "#d79921" },
    animate = {
      enabled = false,
    }
  },
}
