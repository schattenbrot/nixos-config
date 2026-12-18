{ config, pkgs, lib, ... }:
let
  terminal = "kitty";
  graphicalFileManager = "thunar";
  browser = "firefox";
  menu = "wofi --gtk-dark --show drun";
  passwordManager = "1password --silent";
  wallpaper = "/home/ellychan/Documents/Images/neko_ruby.png";
in
{
  # niri reads ~/.config/niri/config.kdl. Written as raw KDL so no extra
  # home-manager module (niri-flake) is required. The niri package/session
  # itself is enabled system-wide via programs.niri.enable in configuration.nix.
  xdg.configFile."niri/config.kdl".text = ''
    environment {
        XCURSOR_THEME "capitaine-cursors"
        XCURSOR_SIZE "48"
    }

    output "DP-1" {
        mode "3840x2160@240.000"
        position x=0 y=0
        scale 1.0
    }

    output "DP-2" {
        mode "2560x1440@165.000"
        position x=3840 y=0
        scale 1.0
    }

    input {
        keyboard {
            xkb {
                layout "eu"
            }
        }
        mouse {
            accel-speed 0.0
        }
        warp-mouse-to-focus
    }

    layout {
        gaps 5
        preset-column-widths {
            proportion 0.5
            proportion 1.0
        }
        default-column-width { proportion 0.5; }
        focus-ring {
            off
        }
        border {
            width 2
            active-gradient from="#ffeeff" to="#ffbbff" angle=45
            inactive-color "#595959"
        }
    }

    prefer-no-csd

    workspace "discord" {
        open-on-output "DP-2"
    }
    workspace "spotify" {
        open-on-output "DP-2"
    }

    spawn-at-startup "dbus-update-activation-environment" "--systemd" "--all"
    spawn-at-startup "sh" "-c" "awww-daemon & sleep 0.5 && awww img ${wallpaper} --resize fit --transition-type none"
    spawn-at-startup "waybar"
    spawn-at-startup "spotify"
    spawn-at-startup "blueman-applet"
    spawn-at-startup "${browser}"
    spawn-at-startup "${passwordManager}"

    // Startup windows land on the main monitor, except the two that have their
    // own workspace on DP-2. A later rule can't unset open-on-output, so the
    // exclusions have to happen here.
    window-rule {
        match at-startup=true
        exclude app-id="^Spotify$"
        exclude app-id="^vesktop$"
        open-on-output "DP-1"
    }

    window-rule {
        match app-id="^Spotify$"
        open-on-workspace "spotify"
        default-column-width { proportion 1.0; }
    }

    window-rule {
        match app-id="^vesktop$"
        open-on-workspace "discord"
        default-column-width { proportion 1.0; }
        open-maximized false
        open-fullscreen false
        open-maximized-to-edges false
    }

    window-rule {
        match app-id="^awakened-poe-trade$"
        open-floating true
        open-fullscreen false
        open-maximized false
        open-focused false
        draw-border-with-background false
        default-floating-position x=0 y=0 relative-to="top-left"
        default-column-width { proportion 1.0; }
        default-window-height { proportion 1.0; }

        border {
            off
        }

        focus-ring {
            off
        }

        shadow {
            off
        }
    }

    // Path of Exile: fill the screen without real fullscreen, so floating
    // windows (the Awakened PoE Trade overlay) can draw on top of it.
    window-rule {
        match app-id="^steam_app_238960$"
        open-fullscreen false
        open-maximized-to-edges true
    }

    // Nested X server used by `poe-session` (Steam + PoE + APT overlay).
    window-rule {
        match app-id="^org\\.freedesktop\\.Xwayland$"
        open-on-output "DP-1"
        open-fullscreen true
    }

    binds {
        // General
        Mod+Return { spawn "${terminal}"; }
        Mod+Q      { spawn "${terminal}"; }
        Mod+Shift+C { close-window; }
        Mod+E { spawn "${graphicalFileManager}"; }
        Mod+V { toggle-window-floating; }
        Mod+D { spawn "sh" "-c" "${menu}"; }
        Mod+W { spawn "${browser}"; }
        Mod+P { spawn "kitty" "steam"; }
        Mod+Shift+S { spawn "sh" "-c" "grim -g \"$(slurp -d)\" - | wl-copy"; }
        Ctrl+Shift+Space { spawn "1password" "--quick-access"; }

        // Window size
        Mod+Shift+Space { fullscreen-window; }
        Mod+Space { maximize-column; }

        // Move focus / window between columns
        Mod+J { focus-column-right-or-first; }
        Mod+K { focus-column-left-or-last; }
        Mod+Shift+J { move-column-right; }
        Mod+Shift+K { move-column-left; }
        Mod+Shift+Ctrl+J { move-column-to-last; }
        Mod+Shift+Ctrl+K { move-column-to-first; }

        // Monitors (only 2 — one key cycles to the other)
        Mod+M { focus-monitor-next; }
        Mod+Shift+M { move-workspace-to-monitor-next; }

        // Workspaces by index on the focused monitor.
        Mod+1 { focus-workspace 1; }
        Mod+2 { focus-workspace 2; }
        Mod+3 { focus-workspace 3; }
        Mod+4 { focus-workspace 4; }
        Mod+5 { focus-workspace 5; }
        Mod+6 { focus-workspace 6; }
        Mod+7 { focus-workspace 7; }
        Mod+8 { focus-workspace 8; }
        Mod+9 { focus-workspace 9; }

        Mod+Shift+1 { move-window-to-workspace 1; }
        Mod+Shift+2 { move-window-to-workspace 2; }
        Mod+Shift+3 { move-window-to-workspace 3; }
        Mod+Shift+4 { move-window-to-workspace 4; }
        Mod+Shift+5 { move-window-to-workspace 5; }
        Mod+Shift+6 { move-window-to-workspace 6; }
        Mod+Shift+7 { move-window-to-workspace 7; }
        Mod+Shift+8 { move-window-to-workspace 8; }
        Mod+Shift+9 { move-window-to-workspace 9; }

        // Second monitor anchors.
        Mod+Y { focus-workspace "discord"; }
        Mod+U { focus-workspace "spotify"; }
        Mod+Shift+Y { move-window-to-workspace "discord"; }
        Mod+Shift+U { move-window-to-workspace "spotify"; }

        // Step through whatever else is on the focused monitor.
        Mod+H { focus-workspace-up; }
        Mod+L { focus-workspace-down; }
        Mod+Shift+H { move-window-to-workspace-up; }
        Mod+Shift+L { move-window-to-workspace-down; }
        Mod+Ctrl+H { move-workspace-up; }
        Mod+Ctrl+L { move-workspace-down; }
    }
  '';
}
