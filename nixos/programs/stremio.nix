{ pkgs, ... }:

let
  vlsubcom = pkgs.fetchurl {
    url = "https://github.com/opensubtitles/vlsub-opensubtitles-com/releases/download/v1.2.9/vlsubcom.lua";
    hash = "sha256-76JjND4h2aaybHqYylOpwInjTX8jf0F0GAtECEdInvM=";
  };

  cleanVlc = pkgs.symlinkJoin {
    name = "vlc-clean";
    paths = [ pkgs.vlc ];

    nativeBuildInputs = [ pkgs.makeWrapper ];

    postBuild = ''
      wrapProgram "$out/bin/vlc" \
        --unset VLC_PLUGIN_PATH \
        --unset VLC_DATA_PATH \
        --unset LD_LIBRARY_PATH
    '';
  };
in
{
  environment.systemPackages = [
    pkgs.stremio-linux-shell
    cleanVlc
  ];

  home-manager.users.ellychan.home.file = {
    ".local/share/vlc/lua/extensions/vlsubcom.lua".source = vlsubcom;
  };
}