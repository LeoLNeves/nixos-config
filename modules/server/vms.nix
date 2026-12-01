{ pkgs, username, ... }:
{
  virtualisation.libvirtd = {
    enable = true;
    qemu.package = pkgs.qemu_kvm;
    onBoot = "start";
    onShutdown = "shutdown";
  };

  users.users.${username}.extraGroups = [ "libvirtd" ];

  environment.sessionVariables.LIBVIRT_DEFAULT_URI = "qemu:///system";

  environment.systemPackages = [ pkgs.qemu-utils ];

  networking.firewall.interfaces."virbr-mgmt" = {
    allowedUDPPorts = [ 53 67 ];
    allowedTCPPorts = [ 53 ];
  };
}
