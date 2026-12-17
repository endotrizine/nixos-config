---@type LazySpec
return {
  -- LSP: Roslyn (Mason сам подключит реестр Crashdummyy, если установлен roslyn.nvim)
  {
    "seblyng/roslyn.nvim",
    ft = { "cs", "razor" },
    opts = {
      broad_search = true,
    },
  },

  -- DAP: netcoredbg (в mason-nvim-dap он называется "coreclr")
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
