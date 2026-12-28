# Hyprland desktop environment
{ config, lib, pkgs, ... }:

{
  # Hyprland compositor
  programs.hyprland.enable = true;

  # XDG portal for screen sharing, file dialogs, etc.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  };

  # Audio via PipeWire
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Display manager
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd start-hyprland";  # 0.53+: watchdog launcher (bare Hyprland warns)
        user = "greeter";
      };
    };
  };

  # Secret storage (freedesktop Secret Service) for apps that save logins:
  # Claude Desktop, VS Code, Chromium-based apps, etc. Unlocked with the
  # login password via greetd PAM; seahorse is the GUI to inspect it.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;

  # OpenGL for Hyprland
  hardware.graphics.enable = true;

  # Fonts (Nerd Font for waybar icons)
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # Hyprland packages
  environment.systemPackages = with pkgs; [
    grim               # screenshot
    hypridle           # idle management
    hyprlock           # screen locking
    mako               # notifications
    networkmanagerapplet
    slurp              # region selection
    awww               # animated wallpaper daemon (renamed from swww in 26.05)
    waybar             # status bar
    wl-clipboard       # clipboard
    wofi               # app launcher
    thunar             # file manager (moved out of xfce.* in 26.05)
    yazi               # terminal file manager
  ];
}
