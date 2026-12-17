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

    treesitter = {
      highlight = true,
      ensure_installed = {
        "asm",
        "javascript",
        "jsdoc",
        "tsx",
        "typescript",
        "css",
        "html",

        "cpp",
        "c_sharp",
        "fsharp",

        "git_config",
        "gitcommit",
        "git_rebase",
        "gitignore",
        "gitattributes",

        "go",
        "gomod",
        "gowork",
        "gosum",

        "nix",
        "ninja",

        "rst",

        "rust",
        "ron",

        "sql",
        "zig",
      },
    },
  },
}
