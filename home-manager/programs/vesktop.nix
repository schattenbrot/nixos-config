{ pkgs, ... }:

{
  home.packages = [ pkgs.vesktop ];

  # Launched via xdg-desktop-autostart.target (pulled in by niri.service).
  xdg.autostart = {
    enable = true;
    entries = [ "${pkgs.vesktop}/share/applications/vesktop.desktop" ];
  };
}
