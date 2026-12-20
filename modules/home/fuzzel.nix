{ ... }:
{
  flake.modules.homeManager.common =
    { ... }:
    {
      programs.fuzzel = {
        enable = true;
      };
    }
  ;
}
