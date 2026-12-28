# shire: personal laptop
{ ... }:
{
  imports = [
    ./hardware.nix
    ./networking.nix
    ./ist-vpn.nix
    ./virtus-vpn.nix
    ../../modules/common
    ../../modules/desktop
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ]; # To Build ARM software

  # The NixOS version this machine was first installed with. Don't change it.
  system.stateVersion = "25.05";
}
