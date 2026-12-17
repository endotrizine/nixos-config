---@type LazySpec
return {
  -- LSP: Roslyn
  {
    "seblyng/roslyn.nvim",
    ft = "cs",
    opts = {
      broad_search = true,
    },
    config = function(_, opts)
      -- Сервер из nixpkgs (roslyn-ls): бинарь называется
      -- Microsoft.CodeAnalysis.LanguageServer
      vim.lsp.config("roslyn", {
        cmd = {
          "Microsoft.CodeAnalysis.LanguageServer",
          "--logLevel=Information",
          "--extensionLogDirectory=" .. vim.fn.stdpath "log",
          "--stdio",
        },
      })
      require("roslyn").setup(opts)
    end,
  },

  -- DAP: netcoredbg (в mason-nvim-dap называется "coreclr")
  {
    "jay-babu/mason-nvim-dap.nvim",
    opts = { ensure_installed = { "coreclr" } },
  },

  -- Форматтер: csharpier через none-ls
  {
    "jay-babu/mason-null-ls.nvim",
    opts = { ensure_installed = { "csharpier" } },
  },
}
