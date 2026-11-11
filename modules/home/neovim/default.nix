# modules/home/neovim/default.nix
{ ... }:
{
  flake.modules.homeManager.common =
    { pkgs, ... }:
    {
      programs.lazyvim = {
        enable = true;

        # Не включаем lang.dotnet:
        # используем Roslyn вместо OmniSharp.
        extras.dap.core.enable = true;

        # Настройки Neovim
        config.options = ''
          vim.opt.spell = true
          vim.opt.spelllang = { "en", "ru" }
        '';

        plugins = {
          # ============================================================
          # THEME
          # ============================================================

          catppuccin = ''
            return {
              {
                "LazyVim/LazyVim",
                opts = {
                  colorscheme = "catppuccin",
                },
              },
              {
                "catppuccin/nvim",
                name = "catppuccin",
                opts = {
                  flavour = "mocha",
                  transparent_background = true,
                },
              },
            }
          '';

          # ============================================================
          # COMPLETION
          # ============================================================

          blink = ''
            return {
              {
                "saghen/blink.cmp",
                opts = {
                  keymap = {
                    preset = "super-tab",
                  },
                },
              },
            }
          '';

          # ============================================================
          # EDITOR
          # ============================================================

          sleuth = ''
            return {
              {
                "tpope/vim-sleuth",
              },
            }
          '';

          hardtime = ''
            return {
              {
                "m4xshen/hardtime.nvim",
                dependencies = {
                  "MunifTanjim/nui.nvim",
                },
                opts = {},
              },
            }
          '';

          # ============================================================
          # LSP: RUST
          # ============================================================

          rustaceanvim = ''
            return {
              {
                "mrcjkb/rustaceanvim",
                version = "^5",
                lazy = false,

                init = function()
                  vim.g.rustaceanvim = {
                    server = {
                      default_settings = {
                        ["rust-analyzer"] = {
                          diagnostics = {
                            enable = true,
                          },
                        },
                      },
                    },
                  }
                end,
              },
            }
          '';

          # Отключаем rust_analyzer из стандартного lspconfig,
          # поскольку им управляет rustaceanvim.
          rust-lsp = ''
            return {
              {
                "neovim/nvim-lspconfig",
                opts = {
                  servers = {
                    rust_analyzer = {
                      enabled = false,
                    },
                  },
                },
              },
            }
          '';

          # ============================================================
          # LSP: C / C++ / ASSEMBLY
          # ============================================================

          asm = ''
            return {
              {
                "neovim/nvim-lspconfig",
                opts = {
                  servers = {
                    asm_lsp = {
                      filetypes = {
                        "asm",
                        "vmasm",
                        "s",
                        "S",
                      },
                    },
                  },
                },
              },
            }
          '';

          # ============================================================
          # LSP: C#
          # ============================================================

          roslyn = ''
            return {
              {
                "seblyng/roslyn.nvim",
                ft = {
                  "cs",
                  "razor",
                },
                opts = {
                  broad_search = true,
                },
              },
            }
          '';

          # Отключаем OmniSharp.
          # C# обслуживает исключительно Roslyn.
          csharp-lsp = ''
            return {
              {
                "neovim/nvim-lspconfig",
                opts = {
                  servers = {
                    omnisharp = {
                      enabled = false,
                    },
                  },
                },
              },
            }
          '';

          # ============================================================
          # DAP: C#
          # ============================================================

          dap-cs = ''
            return {
              {
                "mfussenegger/nvim-dap",
                optional = true,

                opts = function()
                  local dap = require("dap")

                  dap.adapters.netcoredbg = {
                    type = "executable",
                    command = vim.fn.exepath("netcoredbg"),
                    args = {
                      "--interpreter=vscode",
                    },
                    options = {
                      detached = false,
                    },
                  }

                  dap.configurations.cs = {
                    {
                      type = "netcoredbg",
                      name = "Launch (build + pick dll)",
                      request = "launch",

                      program = function()
                        vim.cmd("write")
                        vim.fn.system("dotnet build")

                        return vim.fn.input(
                          "Path to dll: ",
                          vim.fn.getcwd() .. "/bin/Debug/",
                          "file"
                        )
                      end,

                      cwd = "''${workspaceFolder}",
                    },

                    {
                      type = "netcoredbg",
                      name = "Attach to process",
                      request = "attach",
                      processId = require("dap.utils").pick_process,
                      cwd = "''${workspaceFolder}",
                    },
                  }
                end,
              },
            }
          '';

          # ============================================================
          # FORMATTER: C#
          # ============================================================

          csharpier = ''
            return {
              {
                "stevearc/conform.nvim",
                optional = true,

                opts = {
                  formatters_by_ft = {
                    cs = {
                      "csharpier",
                    },
                  },
                },
              },
            }
          '';

          # ============================================================
          # NOICE
          # ============================================================

          noice = ''
            return {
              {
                "folke/noice.nvim",

                opts = {
                  views = {
                    cmdline_popup = {
                      position = {
                        row = 5,
                        col = "50%",
                      },

                      size = {
                        width = "40%",
                        height = "auto",
                      },
                    },

                    hover = {
                      position = {
                        row = 2,
                        col = 0,
                        anchor = "NW",
                      },

                      size = {
                        max_width = 45,
                        max_height = 10,
                      },

                      border = {
                        style = "rounded",
                      },
                    },
                  },
                },
              },
            }
          '';
        };

        # ==============================================================
        # TREESITTER
        # ==============================================================

        treesitterParsers = with pkgs.vimPlugins.nvim-treesitter-parsers; [
          asm

          cpp
          c_sharp
          fsharp

          git_config
          gitcommit
          git_rebase
          gitignore
          gitattributes

          go
          gomod
          gowork
          gosum

          nix
          ninja

          rst

          rust
          ron

          sql
          html
          zig
        ];

        # ==============================================================
        # SYSTEM PACKAGES
        # ==============================================================

        extraPackages = with pkgs; [
          statix

          # C# / .NET
          netcoredbg
          csharpier

          # Assembly
          asm-lsp
        ];
      };
    };
}
