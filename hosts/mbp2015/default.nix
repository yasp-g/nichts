# Host configuration for MacBook Pro 2015 (Intel)
{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ../../modules/nixos
    ../../modules/desktop/hyprland.nix
  ];

  # Boot loader
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
    };
    # Broadcom WiFi
    kernelModules = [ "wl" ];
    extraModulePackages = [ config.boot.kernelPackages.broadcom_sta ];
    # bcma matches the BCM4360 by PCI ID and races wl at boot; if it wins, b43 fails and there is no WiFi
    blacklistedKernelModules = [ "b43" "bcma" "ssb" "brcmsmac" "brcmfmac" ];
  };

  networking.hostName = "mbp2015";

  services.logind.settings.Login = {
    HandlePowerKey = "ignore";
    HandlePowerKeyLongPress = "poweroff";
  };

  # Broadcom WiFi (requires unfree drivers)
  hardware.enableRedistributableFirmware = true;

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # Hardware-specific unfree/insecure packages
  allowedUnfreePackages = [ "broadcom-sta" ];  # add "breitbandmessung" back when re-enabling it in users/jasper/nixos.nix
  allowedInsecurePackages = [ "broadcom-sta" ];  # prefix-matched, survives kernel updates

  # Host-specific packages
  environment.systemPackages = with pkgs; [
    blueman        # Bluetooth manager GUI
    brightnessctl  # laptop brightness
  ];

  # NixOS release version (do not change after install)
  system.stateVersion = "25.11";
}
