# modules/home/neovim/default.nix
{ ... }:
{
  flake.modules.homeManager.common =
    { pkgs, ... }:
    {
      programs.neovim = {
        enable = true;

        # init.lua от home-manager не пишем в ~/.config/nvim:
        # каталог целиком берётся из ./nvim
        sideloadInitLua = true;

        extraPackages = with pkgs; [
          # Нужно самому AstroNvim и Mason
          git
          nodejs
          curl
          unzip
          gcc
          gnumake
          tree-sitter
          ripgrep
          fd

          # Rust: rustaceanvim берёт rust-analyzer из PATH
          rust-analyzer

          # C#: roslyn.nvim запускает сервер из nixpkgs
          roslyn-ls

          css-variables-language-server
        ];
      };

      xdg.configFile."nvim".source = ./nvim;
    };
}
