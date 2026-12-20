# было: system/modules/graphics.nix
{ ... }:
{
  flake.modules.nixos.common =
    { pkgs, ... }:
    {

      fonts.packages = with pkgs; [
        fontconfig
        dejavu_fonts
        liberation_ttf
        nerd-fonts.monaspace
        nerd-fonts.symbols-only
        twemoji-color-font
      ];
    	hardware.graphics = {
      	enable = true;
      	extraPackages = with pkgs; [ libva libva-vdpau-driver libvdpau-va-gl ];
    		enable32Bit = true;
    	};
    }
  ;
}
