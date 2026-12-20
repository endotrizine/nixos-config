{ inputs, ... }:
{
  flake.modules.homeManager.common = {
    imports = [
      inputs.nixcord.homeModules.nixcord
    ];

    home.username = "endotrizine";
    home.homeDirectory = "/home/endotrizine";
    home.stateVersion = "25.11";

    programs.home-manager.enable = true;
  };
}
