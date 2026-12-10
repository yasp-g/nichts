# TeamViewer — one switch for every host: `apps.teamviewer.enable = true;`
#
# - NixOS:  nixpkgs `teamviewer` via the NixOS service (daemon + app).
#           Controlling other machines works; being controlled under Hyprland
#           likely doesn't (TeamViewer's Wayland host support targets GNOME/KDE).
# - macOS:  `teamviewer-host` Homebrew cask (no Nix package for darwin).
{ config, lib, options, ... }:

let
  cfg = config.apps.teamviewer;
  isDarwin = options ? homebrew;
in
{
  options.apps.teamviewer.enable = lib.mkEnableOption "TeamViewer";

  config = lib.mkIf cfg.enable (
    if isDarwin then {
      homebrew.casks = [ "teamviewer-host" ];
    } else {
      services.teamviewer.enable = true;
      allowedUnfreePackages = [ "teamviewer" ];
    }
  );
}
