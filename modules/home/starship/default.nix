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
