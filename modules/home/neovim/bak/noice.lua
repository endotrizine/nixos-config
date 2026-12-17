---@type LazySpec
return {
  "folke/noice.nvim",
  opts = {
    views = {
      cmdline_popup = {
        position = { row = 5, col = "50%" },
        size = { width = "40%", height = "auto" },
      },
      hover = {
        position = { row = 2, col = 0, anchor = "NW" },
        size = { max_width = 45, max_height = 10 },
        border = { style = "rounded" },
      },
    },
  },
}
