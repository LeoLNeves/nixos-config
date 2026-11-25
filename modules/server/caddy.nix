{ ... }:
let
  domain = "virtus.rnl.tecnico.ulisboa.pt";
in
{
  networking.firewall.allowedTCPPorts = [ 80 443 ];

  services.caddy = {
    enable = true;
    virtualHosts.${domain}.extraConfig = ''
      root * ${./site}
      file_server
    '';
  };
}
