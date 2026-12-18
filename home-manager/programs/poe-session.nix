{ config, pkgs, lib, ... }:

# `poe-session`: runs Steam + Path of Exile + Awakened PoE Trade inside a
# nested, rootful Xwayland (one fullscreen window in niri) with openbox and
# picom. APT's X11 overlay needs a real X11 window manager (focus switching,
# _NET_ACTIVE_WINDOW, stacking) and a compositor (transparency), which neither
# xwayland-satellite nor gamescope provide.
let
  display = ":5";
  aptAppImage = "${config.home.homeDirectory}/Games/Awakened-PoE-Trade-3.28.103.AppImage";
  steam = "/run/current-system/sw/bin/steam";

  poeSession = pkgs.writeShellApplication {
    name = "poe-session";
    runtimeInputs = with pkgs; [
      xwayland openbox picom setxkbmap appimage-run procps coreutils
    ];
    text = ''
      log=''${XDG_RUNTIME_DIR:-/tmp}/poe-session.log
      exec > >(tee "$log") 2>&1

      if pgrep -x steam >/dev/null; then
        echo "Shutting down the running Steam so it can restart inside the session..."
        ${steam} -shutdown || true
        for _ in $(seq 60); do pgrep -x steam >/dev/null || break; sleep 1; done
        if pgrep -x steam >/dev/null; then
          echo "Steam did not exit; close it and try again." >&2
          exit 1
        fi
      fi

      Xwayland ${display} -fullscreen -geometry 3840x2160 -noreset &
      xw=$!

      cleanup() {
        echo "Cleaning up..."
        DISPLAY=${display} ${steam} -shutdown 2>/dev/null || true
        for _ in $(seq 30); do pgrep -x steam >/dev/null || break; sleep 1; done
        kill "$xw" 2>/dev/null || true
      }
      trap cleanup EXIT

      for _ in $(seq 50); do [ -S /tmp/.X11-unix/X${lib.removePrefix ":" display} ] && break; sleep 0.1; done

      # Everything below talks X11 only, to the nested server.
      export DISPLAY=${display}
      unset WAYLAND_DISPLAY
      export XDG_SESSION_TYPE=x11

      # Xwayland's default keymap lacks a geometry section, which breaks
      # libuiohook's (APT's) key translation.
      setxkbmap -layout eu -model pc105 || true

      openbox &
      picom --backend glx &

      ${steam} -silent steam://rungameid/238960 &

      echo "Waiting for Path of Exile to start..."
      for _ in $(seq 300); do pgrep -f PathOfExileSteam.exe >/dev/null && break; sleep 1; done
      sleep 15

      appimage-run ${aptAppImage} --ozone-platform=x11 &

      while pgrep -f PathOfExileSteam.exe >/dev/null && kill -0 "$xw" 2>/dev/null; do sleep 2; done
      echo "Path of Exile exited."
    '';
  };
in
{
  home.packages = [ poeSession ];

  xdg.desktopEntries.poe-session = {
    name = "Path of Exile (with APT overlay)";
    exec = "${poeSession}/bin/poe-session";
    terminal = false;
    categories = [ "Game" ];
  };
}
