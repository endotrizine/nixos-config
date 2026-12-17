---@type LazySpec
return {
  "AstroNvim/astrocommunity",

  { import = "astrocommunity.colorscheme.catppuccin" },
  { import = "astrocommunity.utility.noice-nvim" },

  { import = "astrocommunity.pack.rust" },
  { import = "astrocommunity.pack.html-css" }, -- html, cssls, emmet_ls
  { import = "astrocommunity.pack.typescript" },
}
