return {
  {
    "saghen/blink.cmp",
    dependencies = {
      "jdrupal-dev/css-vars.nvim",
    },
    opts = {
      sources = {
        default = {
          "lsp",
          "path",
          "snippets",
          "buffer",
          "css_vars",
        },
        providers = {
          css_vars = {
            name = "CSS Variables",
            module = "css-vars.blink",
          },
        },
      },
    },
  },
}
