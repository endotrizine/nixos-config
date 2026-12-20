{ ... }:
{
  flake.modules.homeManager.common =
    { ... }:
    {
      programs.btop.enable = true;
      programs.btop.settings = builtins.fromTOML (builtins.readFile ./btop.conf);
    };
}
