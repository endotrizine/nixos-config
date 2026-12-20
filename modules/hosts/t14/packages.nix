{ ... }:
{
  flake.modules.nixos."hosts/t14" =

    { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        steam
      ];
    }
  ;
}
