---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    -- Rust, HTML/CSS и TypeScript приходят из astrocommunity-паков,
    -- C# обслуживает roslyn.nvim (см. csharp.lua).
    servers = { "asm_lsp",
      "css_variables", 
    },
    formatting = {
      format_on_save = {
        enabled = true,
      },
    },
  },
}
