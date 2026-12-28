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
    "discord-unwrapped"  # 26.11: Linux discord is an FHS wrapper around this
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

  # Per-process bandwidth monitors, wrapped with packet-capture capabilities so they run without sudo.
  # nethogs is the one wired to Waybar: bandwhich always enables promiscuous mode, and on the
  # Broadcom `wl` driver that shows other stations' traffic but drops this machine's own.
  programs.bandwhich.enable = true;
  security.wrappers.nethogs = {
    owner = "root";
    group = "root";
    capabilities = "cap_net_admin,cap_net_raw,cap_dac_read_search,cap_sys_ptrace+ep";
    source = "${pkgs.nethogs}/bin/nethogs";
  };

  # User account
  users.users.jasper = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
  };
}
