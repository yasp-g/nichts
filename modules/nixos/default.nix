# NixOS system configuration (mbp2015 and future Linux hosts)
{ config, lib, pkgs, ... }:

{
  imports = [
    ../nixpkgs.nix
    ../shared
  ];

  apps.claude-desktop.enable = true;
  apps.teamviewer.enable = true;

  # Automatic garbage collection (weekly, keep 7 days)
  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    settings = {
      auto-optimise-store = true;
      experimental-features = [ "nix-command" "flakes" ];
    };
  };

  # Unfree packages needed on NixOS hosts
  allowedUnfreePackages = [
    "claude-code"
    "discord"
    "keymapp"
    "obsidian"
    "vscode"
  ];
  # Sudo — cache credentials for 15 minutes
  security.sudo.extraConfig = ''
    Defaults timestamp_timeout=15
  '';

  # Timezone
  time.timeZone = "Europe/Berlin";

  # Networking
  networking.networkmanager.enable = true;

  # Per-process bandwidth monitor; the module grants it packet-capture capabilities so it runs without sudo
  programs.bandwhich.enable = true;

  # User account
  users.users.jasper = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
  };
}
