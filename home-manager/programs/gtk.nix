{ pkgs, ... }:

let
  flavor = "mocha";
  accent = "pink";
in
{
  gtk = {
    enable = true;

    theme = {
      name = "catppuccin-${flavor}-${accent}-standard";
      package = pkgs.catppuccin-gtk.override {
        variant = flavor;
        accents = [ accent ];
      };
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.catppuccin-papirus-folders.override {
        inherit flavor accent;
      };
    };

    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    # Don't force the GTK3 theme onto libadwaita/GTK4 apps; they only follow dark mode.
    gtk4.theme = null;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
  };
}
