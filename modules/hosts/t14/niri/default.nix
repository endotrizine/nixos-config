# На T14 остаётся отдельный KDL-конфиг; его цвета берутся из общей темы.
{ ... }:
{
  flake.modules.homeManager."hosts/t14" =
    { config, lib, ... }:
    let
      colors = config.lib.stylix.colors.withHashtag;
      source = builtins.readFile ./config.kdl;
    in
    {
      xdg.configFile."niri/config.kdl".text = lib.mkForce (builtins.replaceStrings
        [
          "urgent-color \"#cba6f7\""
          "#cba6f7"
          "#6c7086"
          "#45475a"
        ]
        [
          "urgent-color \"${colors.base08}\""
          colors.base0D
          colors.base03
          colors.base02
        ]
        source);
    };
}
