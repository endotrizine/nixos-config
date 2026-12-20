local theme = vim.env.ENDOTRIZINE_THEME or "gruvbox"
local isGruvbox = theme == "gruvbox"
local isCatppuccin = theme == "catppuccin"

return {
  {
    "AstroNvim/astroui",
    opts = {
      colorscheme = isGruvbox and "gruvbox" or "catppuccin-nvim",
    },
  },
  {
    "ellisonleao/gruvbox.nvim",
    enabled = isGruvbox,
    lazy = false,
    priority = 1000,
    opts = {},
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    enabled = isCatppuccin,
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true,
    },
  },
}
