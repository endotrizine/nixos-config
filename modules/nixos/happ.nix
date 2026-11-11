{ ... }:
{
  flake.modules.nixos.common =
    { pkgs, ... }:

    {
      services.happ.enable = true;
    };
}
