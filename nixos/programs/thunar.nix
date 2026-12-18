{ pkgs, ... }:

{
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };

  # Thunar settings are stored in xfconf.
  programs.xfconf.enable = true;

  # Trash, mounting drives/phones, network shares.
  services.gvfs.enable = true;
  # Thumbnails for images/videos.
  services.tumbler.enable = true;

  # Needed so GTK apps can read the dark-mode preference set by home-manager.
  programs.dconf.enable = true;

  # Archive backend for thunar-archive-plugin.
  environment.systemPackages = [ pkgs.file-roller ];
}
