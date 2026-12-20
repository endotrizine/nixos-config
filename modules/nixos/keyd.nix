{ ... }:
{
  flake.modules.nixos.common =
    { ... }:
    {
    	services.keyd = {
      enable = true; # TODO
      keyboards = {
        default = {
          ids = [ "*" ]; 

          settings = {
            main = {
              capslock = "overload(nav, esc)";
            };
            nav = {
              h = "left";
              j = "down";
              k = "up";
              l = "right";
              w = "C-right";
              b = "C-left";
              u = "home";
              o = "end";
            };
          };
        };
      };
    };}
  ;
}
