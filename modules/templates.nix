{ ... }:
{
  flake.templates.laravel = {
    path = ../templates/laravel;
    description = "Laravel: devenv с PHP 8.4 + xdebug, Node, Postgres, Redis, Mailpit";
    welcomeText = ''
      Добавлены devenv.nix и devenv.yaml.

      Дальше:
        devenv allow   # доверить проект (автоактивация через `devenv hook`)
        setup          # composer install, .env, key:generate, npm install
        devenv up      # serve + queue + vite + postgres + redis + mailpit

      Добавь в .gitignore проекта:  .devenv*  и  devenv.local.nix
    '';
  };
}
