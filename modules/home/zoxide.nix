{ ... }:
{
  flake.modules.homeManager.common =
    { ... }:
    {
      programs.zoxide = {
        enable = true;
        enableFishIntegration = true;
      };
    }
  ;
}
