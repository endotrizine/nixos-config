{ pkgs, ... }:

{
  languages.php = {
    enable = true;
    version = "8.4";

    # xdebug — для nvim-dap ("Listen for Xdebug", порт 9003).
    # redis-расширение добавляется само, когда включён services.redis.
    extensions = [ "xdebug" ];

    ini = ''
      memory_limit = 1G
      xdebug.mode = debug
      xdebug.client_host = 127.0.0.1
      xdebug.client_port = 9003
      ; стучаться в отладчик только по триггеру, иначе каждый запрос
      ; и каждая artisan-команда будут ждать подключения
      ;   CLI:     XDEBUG_TRIGGER=1 php artisan ...
      ;   браузер: расширение "Xdebug helper"
      xdebug.start_with_request = trigger
    '';

    # LSP глобальный (программа nvim в home-manager), не тащим phpactor
    # в каждый проект.
    lsp.enable = false;
  };

  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_24;
    npm.enable = true;

    # typescript-language-server тоже глобальный
    lsp.enable = false;
  };

  # Поднимаются через `devenv up`.
  #
  # .env для этих сервисов:
  #   DB_CONNECTION=pgsql
  #   DB_HOST=127.0.0.1
  #   DB_PORT=5432
  #   DB_DATABASE=laravel
  #   DB_USERNAME=laravel
  #   DB_PASSWORD=secret
  #
  #   REDIS_HOST=127.0.0.1
  #   REDIS_PORT=6379
  #
  #   MAIL_MAILER=smtp
  #   MAIL_HOST=127.0.0.1
  #   MAIL_PORT=1025
  #
  # Mailpit UI: http://127.0.0.1:8025
  #
  # Дефолтный SQLite из свежего Laravel тоже работает — тогда сервисы
  # ниже можно просто выключить.
  services.postgres = {
    enable = true;
    listen_addresses = "127.0.0.1";
    initialDatabases = [
      {
        name = "laravel";
        user = "laravel";
        pass = "secret";
      }
    ];
  };

  services.redis.enable = true;
  services.mailpit.enable = true;

  # `devenv up` — как `composer run dev`, но под управлением devenv.
  processes = {
    serve.exec = "php artisan serve";
    queue.exec = "php artisan queue:listen --tries=1";
    vite.exec = "npm run dev";
  };

  packages = with pkgs; [
    pgcli
  ];

  scripts = {
    setup.exec = ''
      composer install
      [ -f .env ] || cp .env.example .env
      php artisan key:generate --ansi
      npm install
    '';

    build-all.exec = "composer install && npm ci && npm run build";
    test-all.exec = "php artisan test";

    fresh.exec = "php artisan migrate:fresh --seed";

    # vendor/bin/* — из composer require-dev проекта (pint есть в свежем
    # Laravel из коробки). Те же бинарники использует nvim.
    fmt.exec = "vendor/bin/pint";
    stan.exec = "vendor/bin/phpstan analyse";
  };
}
