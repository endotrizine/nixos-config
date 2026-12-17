---@type LazySpec
return {
  {
    "mattn/emmet-vim",
    ft = { "html", "css", "scss", "php" },
  },

  { "tpope/vim-sleuth" },

  {
    "m4xshen/hardtime.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {},
  },
}
