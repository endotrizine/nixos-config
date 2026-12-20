{ ... }:
{
  flake.modules.homeManager."hosts/t14" =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        prismlauncher
      ];
    };
}
