# btop config is loaded as Home Manager settings so Stylix can set color_theme.
{ ... }:
{
  flake.modules.homeManager.common =
    { ... }:
    {
      programs.btop.enable = true;
      programs.btop.settings = builtins.fromTOML (builtins.readFile ./btop.conf);
    };
}
