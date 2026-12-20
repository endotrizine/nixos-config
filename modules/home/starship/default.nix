# Starship config is loaded as Home Manager settings so Stylix can merge
# the active Base16 palette without writing over a generated TOML file.
{ ... }:
{
  flake.modules.homeManager.common =
    { ... }:
    {
      programs.starship.enable = true;
      programs.starship.enableFishIntegration = true;
      programs.starship.settings = builtins.fromTOML (builtins.readFile ./starship.toml);
    };
}
