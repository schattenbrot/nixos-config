{ config, pkgs, ... }:

let
  unstable = import <nixos-unstable> { config = config.nixpkgs.config; };
in
{
  programs.t3code = {
    enable = true;
    package = unstable.t3code;
    mutableUserSettings = true; # Allow setting overrides via the T3 web/app GUI
  };
}
