{ ... }:
{
  flake.modules.nixos."hosts/desktop" =
    { config, pkgs, ... }:
    {
      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        modesetting.enable = true;
        open = true;
        nvidiaSettings = true;
        package = config.boot.kernelPackages.nvidiaPackages.stable;
        powerManagement.enable = false;
        powerManagement.finegrained = false;
      };

      hardware.graphics.enable32Bit = true;
    }
  ;
}
