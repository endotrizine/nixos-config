{ ... }:
{
  flake.modules.nixos.common =
    { ... }:
    {
      networking.networkmanager.enable = true;

      networking.firewall = {
        trustedInterfaces = [ "Mihomo" ];
        extraReversePathFilterRules = ''
          			iifname { "Mihomo" } accept comment "trusted interface"
          		'';
      };
    }
  ;
}
