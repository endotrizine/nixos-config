{ ... }:
{
  flake.modules.nixos."hosts/desktop" = {
    networking.hostName = "desktop";
    system.stateVersion = "25.11";

    hardware.cpu.amd.updateMicrocode = true;
    hardware.enableRedistributableFirmware = true;
  };

  flake.modules.homeManager."hosts/desktop" = { };
}
