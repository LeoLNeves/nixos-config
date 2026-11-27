{ ... }:
let
  domain = "crimebytelab.pt";
  webroot = "/var/www/cbl";
in
{
  networking.firewall.allowedTCPPorts = [ 80 443 ];

  # Create the web folder on virtus, owned by the virtus user so you can edit it
  systemd.tmpfiles.rules = [
    "d ${webroot} 0755 virtus users -"
  ];

  services.caddy = {
    enable = true;
    virtualHosts.${domain}.extraConfig = ''
      root * ${webroot}
      file_server
    '';

  };
}
