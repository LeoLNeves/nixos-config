# WireGuard server: private tunnel into virtus for my own devices.
# Tunnel network 10.100.0.0/24 — virtus is 10.100.0.1, each device gets its own address.
#
# virtus' private key is created here on the first start and never leaves this machine.
# Its public key (the devices need it) is shown with:  sudo wg show wg0 public-key
{ ... }:
let
  port = 31820;
in
{
  # The only thing opened to the internet for the tunnel (UDP)
  networking.firewall.allowedUDPPorts = [ port ];

  boot.kernel.sysctl."net.ipv4.ip_forward" = 1; # to create a mesh between phone, virtus, shire and rivendell

  networking.wireguard.interfaces.wg0 = {
    ips = [ "10.100.0.1/24" ];
    listenPort = port;
    privateKeyFile = "/var/secrets/wireguard/wg0.key";
    generatePrivateKeyFile = true;

    peers = [
      {
        # shire (laptop), from ~/wireguard-keys/virtus-vpn.pub on shire
        publicKey = "oapRXyILqC62S3Qp4GSXroFbEo0rjfCYTp98Lv5Bhyo=";
        allowedIPs = [ "10.100.0.2/32" ];
      }
      {
	# phone
	publicKey = "6IVQHTD5W8xyMWUe7eXPPNh1yDQneCiSXI8ue/p4PAQ=";
	allowedIPs = [ "10.100.0.3/32" ];
      }
      {
	# rivendell (home)
	publicKey = "Pqy+jWaG+zMYSwb2D5qrDqm76zXRNMmFyTdhFSAl3GI=";
	allowedIPs = [ "10.100.0.4/32"];
      }
    ];
  };
}
