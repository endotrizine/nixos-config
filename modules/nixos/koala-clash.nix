{ ... }:
{
  flake.modules.nixos.common =
    { pkgs, ... }:

    {
      programs.koala-clash.enable = true;
    }
  ;
}
