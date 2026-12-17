# modules/home/neovim/php.nix
#
# PHP / Laravel для Neovim (LazyVim через pfassina/lazyvim-nix).
#
# Принцип разделения:
#   * ГЛОБАЛЬНО (этот файл): всё, что нужно самому редактору — LSP,
#     форматтеры, DAP-адаптер, tailwind-LSP, treesitter-парсеры, плагины.
#   * В ПРОЕКТЕ (templates/laravel/devenv.nix): php, composer, node,
#     БД/redis/mailpit, vendor/bin/{pint,phpstan,phpunit,pest} и т.п.
#
# Mason в lazyvim-nix отключён, поэтому все бинарники даём через
# programs.lazyvim.extraPackages (они попадают в PATH обёртки nvim).
#
# Файл самостоятелен: опции programs.lazyvim.* мёржатся с neovim/default.nix
# (plugins — attrsOf str, extraPackages/treesitterParsers — listOf, extras —
# submodule). Единственное, что НЕЛЬЗЯ определять в двух местах — это
# config.options (тип str), поэтому выбор PHP LSP сделан через plugin-spec,
# а не через vim.g.lazyvim_php_lsp.
{ ... }:
{
  flake.modules.homeManager.common =
    { pkgs, lib, ... }:
    let
      # ----------------------------------------------------------------
      # Какой PHP LSP использовать: "intelephense" | "phpactor".
      #
      #  intelephense — быстрее, лучше понимает Laravel (на нём же построен
      #                 doc-block генератор laravel.nvim). Пакет unfree
      #                 (allowUnfree в конфиге уже включён). Бесплатная версия
      #                 без rename/implementations; лицензионный ключ кладётся
      #                 в ~/intelephense/licence.txt, больше ничего не нужно.
      #  phpactor     — полностью свободный, есть rename, но медленнее на
      #                 больших проектах и хуже с «магией» Eloquent.
      # ----------------------------------------------------------------
      phpLsp = "intelephense";

      phpLspPackage =
        {
          intelephense = pkgs.intelephense;
          phpactor = pkgs.phpactor;
        }
        .${phpLsp};

      # Mason-овский `php-debug-adapter` — это node + out/phpDebug.js из
      # vscode-расширения xdebug.php-debug. В nixpkgs отдельного бинарника
      # нет, поэтому делаем такую же обёртку. LazyVim (extras.lang.php)
      # ожидает команду именно с этим именем.
      phpDebugAdapter = pkgs.writeShellScriptBin "php-debug-adapter" ''
        exec ${lib.getExe pkgs.nodejs} \
          ${pkgs.vscode-extensions.xdebug.php-debug}/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js \
          "$@"
      '';
    in
    {
      programs.lazyvim = {
        # ==============================================================
        # LAZYVIM EXTRAS
        # ==============================================================
        extras = {
          # phpactor/intelephense, conform(php_cs_fixer), nvim-lint(phpcs),
          # nvim-dap(php), neotest-phpunit + neotest-pest, treesitter `php`.
          lang.php.enable = true;

          # tailwindcss LSP — для Blade/Livewire/Inertia-шаблонов.
          lang.tailwind.enable = true;

          # neotest — нужен extras.lang.php для запуска phpunit/pest из nvim.
          test.core.enable = true;

          # dap.core включён в default.nix
        };

        # ==============================================================
        # PLUGINS
        # ==============================================================
        plugins = {
          # ------------------------------------------------------------
          # LSP: выбранный PHP-сервер
          # ------------------------------------------------------------
          # extras.lang.php включает сервер из vim.g.lazyvim_php_lsp
          # (по умолчанию phpactor). Наш спек грузится позже extras и
          # перекрывает флаги enabled — тот же приём, что у omnisharp/
          # rust_analyzer в default.nix.
          php-lsp = ''
            return {
              {
                "neovim/nvim-lspconfig",
                opts = {
                  servers = {
                    phpactor = {
                      enabled = ${lib.boolToString (phpLsp == "phpactor")},
                    },

                    intelephense = {
                      enabled = ${lib.boolToString (phpLsp == "intelephense")},
                      settings = {
                        intelephense = {
                          telemetry = {
                            enabled = false,
                          },
                          files = {
                            -- Laravel-проекты с большими сгенерированными файлами
                            maxSize = 5000000,
                          },
                        },
                      },
                    },
                  },
                },
              },
            }
          '';

          # ------------------------------------------------------------
          # FORMAT / LINT
          # ------------------------------------------------------------
          # Форматтер: Laravel Pint (vendor/bin/pint из проекта) -> если
          # его нет, глобальный php-cs-fixer. conform сам пропускает
          # недоступные форматтеры благодаря stop_after_first.
          # Blade: blade-formatter (глобально).
          #
          # Линтер: вместо phpcs (PSR-12 шумит на Laravel-коде) — phpstan/
          # larastan, и только если в проекте есть phpstan.neon[.dist].
          # nvim-lint сам берёт vendor/bin/phpstan, если он существует.
          php-format-lint = ''
            return {
              {
                "stevearc/conform.nvim",
                optional = true,

                opts = {
                  formatters_by_ft = {
                    php = {
                      "pint",
                      "php_cs_fixer",
                      stop_after_first = true,
                    },

                    blade = {
                      "blade-formatter",
                    },
                  },
                },
              },

              {
                "mfussenegger/nvim-lint",
                optional = true,

                opts = {
                  linters_by_ft = {
                    php = {
                      "phpstan",
                    },
                  },

                  linters = {
                    phpstan = {
                      condition = function(ctx)
                        return vim.fs.find(
                          { "phpstan.neon", "phpstan.neon.dist" },
                          { path = ctx.filename, upward = true }
                        )[1]
                      end,
                    },
                  },
                },
              },
            }
          '';

          # ------------------------------------------------------------
          # DAP: Xdebug
          # ------------------------------------------------------------
          # Адаптер `php` объявляет extras.lang.php, но конфигураций запуска
          # там нет. Xdebug 3 по умолчанию стучится на порт 9003; в devenv
          # проекта xdebug уже настроен (start_with_request = trigger).
          #
          # CLI:     XDEBUG_TRIGGER=1 php artisan ...
          # Браузер: расширение Xdebug helper (ставит куку XDEBUG_SESSION).
          # Если приложение крутится в Docker/Sail — добавь pathMappings.
          php-dap = ''
            return {
              {
                "mfussenegger/nvim-dap",
                optional = true,

                opts = function()
                  local dap = require("dap")

                  dap.configurations.php = {
                    {
                      type = "php",
                      request = "launch",
                      name = "Listen for Xdebug",
                      port = 9003,
                    },
                  }
                end,
              },
            }
          '';

          # ------------------------------------------------------------
          # LARAVEL
          # ------------------------------------------------------------
          # adalessa/laravel.nvim: artisan/routes/make-пикеры, Tinker,
          # Artisan Hub, умный gf (route()/view()/config()/env()),
          # completion (views, routes, config, env, колонки моделей),
          # virtual text (таблица/колонки у моделей, роуты у контроллеров).
          #
          # В nixpkgs его нет, поэтому lazy.nvim склонирует плагин сам при
          # первом запуске (как и roslyn.nvim/hardtime в default.nix).
          #
          # Префикс клавиш — <leader>P: LazyVim занимает <leader>l (Lazy),
          # поэтому классические <leader>l* из README плагина не используем.
          # Пикер — snacks (дефолтный пикер LazyVim).
          laravel = ''
            return {
              {
                "adalessa/laravel.nvim",

                dependencies = {
                  "MunifTanjim/nui.nvim",
                  "nvim-lua/plenary.nvim",
                  "nvim-neotest/nvim-nio",
                },

                ft = { "php", "blade" },
                event = { "BufEnter composer.json" },

                keys = {
                  { "<leader>Pl", function() Laravel.pickers.laravel() end, desc = "Laravel: picker" },
                  { "<leader>Pa", function() Laravel.pickers.artisan() end, desc = "Laravel: artisan" },
                  { "<leader>Pr", function() Laravel.pickers.routes() end, desc = "Laravel: routes" },
                  { "<leader>Pm", function() Laravel.pickers.make() end, desc = "Laravel: make:*" },
                  { "<leader>Pc", function() Laravel.pickers.commands() end, desc = "Laravel: custom commands" },
                  { "<leader>Po", function() Laravel.pickers.resources() end, desc = "Laravel: resources" },
                  { "<leader>Pt", function() Laravel.commands.run("actions") end, desc = "Laravel: code actions" },
                  { "<leader>Pu", function() Laravel.commands.run("hub") end, desc = "Laravel: artisan hub" },
                  { "<leader>Pp", function() Laravel.commands.run("command_center") end, desc = "Laravel: command center" },
                  { "<leader>Pv", function() Laravel.commands.run("view:finder") end, desc = "Laravel: view finder" },
                  { "<leader>Ph", function() Laravel.run("artisan docs") end, desc = "Laravel: docs" },

                  -- Laravel-aware gf: route()/view()/config()/env()/Inertia::render().
                  -- Вне ресурса Laravel отдаёт обычный gf.
                  {
                    "gf",
                    function()
                      if Laravel.app("gf").cursorOnResource() then
                        return "<cmd>lua Laravel.commands.run('gf')<cr>"
                      end

                      return "gf"
                    end,
                    expr = true,
                    noremap = true,
                    desc = "Laravel: go to resource",
                  },
                },

                opts = {
                  features = {
                    pickers = {
                      provider = "snacks",
                    },
                  },
                },
              },

              -- Группа в which-key
              {
                "folke/which-key.nvim",
                opts = {
                  spec = {
                    { "<leader>P", group = "laravel" },
                  },
                },
              },

              -- Источник completion для blink.cmp только в php/blade.
              -- Плагин умеет регистрировать его сам, но если blink загрузится
              -- позже laravel.nvim — источник пропадает, поэтому объявляем явно.
              {
                "saghen/blink.cmp",
                opts = {
                  sources = {
                    per_filetype = {
                      php = { inherit_defaults = true, "laravel" },
                      blade = { inherit_defaults = true, "laravel" },
                    },

                    providers = {
                      laravel = {
                        name = "Laravel",
                        module = "laravel.extensions.completion.blink",
                        score_offset = 95,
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
        # `php` подтягивает сам extras.lang.php. Остальное для Laravel:
        #   php_only + phpdoc — инъекции в Blade и подсветка docblock'ов
        #   blade             — парсер *.blade.php (filetype blade есть в nvim)
        #   css               — стили/tailwind в Blade и .css
        treesitterParsers = with pkgs.vimPlugins.nvim-treesitter-parsers; [
          php_only
          phpdoc
          blade
          css
        ];

        # ==============================================================
        # TOOLS (PATH обёртки nvim — глобально, вне проектов)
        # ==============================================================
        extraPackages = [
          phpLspPackage

          # Форматтеры
          pkgs.phpPackages.php-cs-fixer # fallback, если в проекте нет pint
          pkgs.blade-formatter # *.blade.php

          # Tailwind LSP (extras.lang.tailwind)
          pkgs.tailwindcss-language-server

          # Xdebug DAP-адаптер
          phpDebugAdapter
        ];
      };

      # Инсталлер `laravel new ...` — нужен ДО появления проектного devenv,
      # поэтому ставим в обычный PATH пользователя, а не в обёртку nvim.
      home.packages = [ pkgs.laravel ];
    };
}
