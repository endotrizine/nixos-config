# Flake-шаблоны проектов (nix flake init -t <этот-флейк>#<имя>).
#
# Сами файлы шаблонов лежат в ./templates (вне ./modules), иначе import-tree
# попытался бы загрузить templates/*/devenv.nix как flake-parts модуль.
#
#   cd ~/projects/my-app
#   nix flake init -t /etc/nixos#laravel     # или алиас: devenv-laravel
#   devenv allow                             # доверять проекту для автоактивации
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
