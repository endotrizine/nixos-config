---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    -- Rust, HTML/CSS и TypeScript приходят из astrocommunity-паков.
    -- C# обслуживает roslyn.nvim (см. csharp.lua), OmniSharp не нужен.
    servers = { "asm_lsp" },
  },
}
