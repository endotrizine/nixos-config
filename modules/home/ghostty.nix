{ ... }:
{
  flake.modules.homeManager.common =
    { ... }:
    {
      programs.ghostty = {
        enable = true;
        settings = {
          font-family = "Monaspice Ne NFM";
          font-size = 11;

          cursor-style = "bar";
          cursor-style-blink = false;

          window-padding-x = 5;
          window-padding-y = 5;
          command = "fish";

          confirm-close-surface = false;

        };
      };
    }
  ;
}
