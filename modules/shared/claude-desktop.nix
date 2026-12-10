# Claude Desktop — one switch for every host: `apps.claude-desktop.enable = true;`
#
# - NixOS:  official Linux beta via the `claude-desktop` flake input
#           (poeck/claude-desktop-nix-flake, built against nixpkgs-unstable),
#           plus nix-ld so its bundled Claude Code binary can run.
# - macOS:  official Homebrew cask (self-updating; no Nix package for darwin).
{ config, lib, options, pkgs, inputs, ... }:

let
  cfg = config.apps.claude-desktop;
  isDarwin = options ? homebrew;
in
{
  options.apps.claude-desktop.enable = lib.mkEnableOption "Claude Desktop";

  config = lib.mkIf cfg.enable (
    if isDarwin then {
      homebrew.casks = [ "claude" ];
    } else {
      # The desktop app downloads its own Claude Code binary into
      # ~/.config/Claude/claude-code/<version>/claude, a generic dynamically
      # linked Linux executable. nix-ld provides the dynamic loader + libs
      # NixOS lacks, so that binary (and other FHS binaries) can run.
      programs.nix-ld.enable = true;

      environment.systemPackages = [
        # Electron can't detect a keyring under Hyprland (unknown desktop) and
        # falls back to unencrypted storage, so logins aren't saved. Force the
        # Secret Service backend (gnome-keyring, see modules/desktop/hyprland.nix).
        # Patched into the existing wrapper so the .desktop launcher gets it too.
        (inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop.overrideAttrs (old: {
          preFixup = (old.preFixup or "") + ''
            gappsWrapperArgs+=(--add-flags "--password-store=gnome-libsecret")
          '';
        }))
      ];
    }
  );
}
