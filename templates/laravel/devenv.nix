{ pkgs, ... }:

{
  languages.php = {
    enable = true;
    version = "8.4";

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

    lsp.enable = false;
  };

  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_24;
    npm.enable = true;

    lsp.enable = false;
  };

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

    fmt.exec = "vendor/bin/pint";
    stan.exec = "vendor/bin/phpstan analyse";
  };
}
