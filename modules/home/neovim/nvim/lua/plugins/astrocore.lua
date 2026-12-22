---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    options = {
      opt = {
        spell = true,
        spelllang = { "en", "ru" },
      },
    },
    mappings = {
      n = {
        ["<S-l>"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["<S-h>"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
      },
    },
    langmap = "ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz,ж\\;;Ж\\:",

    treesitter = {
      highlight = true,
      ensure_installed = {
        "asm", "javascript", "jsdoc", "tsx", "typescript", "css", "html",
        "cpp", "c_sharp", "fsharp",
        "git_config", "gitcommit", "git_rebase", "gitignore", "gitattributes",
        "go", "gomod", "gowork", "gosum",
        "nix", "ninja", "rst", "rust", "ron", "sql", "zig",
      },
    },
  },
}
