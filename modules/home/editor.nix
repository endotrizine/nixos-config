{ ... }:
{
  flake.modules.homeManager.common =
    { ... }:
    {
      home.sessionVariables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };
    }
  ;
}
