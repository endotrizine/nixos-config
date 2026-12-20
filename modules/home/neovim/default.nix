{ ... }:
{
  flake.modules.homeManager.common =
    { pkgs, ... }:
    {
      programs.neovim = {
        enable = true;

        sideloadInitLua = true;

        extraPackages = with pkgs; [
          git
          nodejs
          curl
          unzip
          gcc
          gnumake
          tree-sitter
          ripgrep
          fd

          rust-analyzer

          roslyn-ls

          css-variables-language-server
        ];
      };

      xdg.configFile."nvim".source = ./nvim;
    };
}
