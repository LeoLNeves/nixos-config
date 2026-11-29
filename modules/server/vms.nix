{ pkgs, username, ... }:
{
  virtualisation.libvirtd = {
    enable = true;
    qemu.package = pkgs.qemu_kvm;
    onBoot = "start";  
    onShutdown = "shutdown";
  };

  users.users.${username}.extraGroups = [ "libvirtd" ];
}
