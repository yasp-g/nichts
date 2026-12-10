# Cross-platform app switches (NixOS + nix-darwin). Each module exposes
# `apps.<name>.enable` and picks the right install method per platform.
# Hosts import this once and turn apps on individually.
{
  imports = [
    ./claude-desktop.nix
    ./teamviewer.nix
  ];
}
