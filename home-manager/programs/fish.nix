{ config, pkgs, ... }:

{
  programs.eza.enable = true;
  programs.fish = {
    enable = true;

    shellAliases = {
      ".." = "cd ..";
      "..." = "cd ../..";

      ls = "eza --long --git --icons";
      ll = "eza --long --git -a --icons";
      df = "df -H";

      g = "git";
      v = "vim";

      vpn-on = "sudo systemctl start wg-quick-nordvpn";
      vpn-off = "sudo systemctl stop wg-quick-nordvpn";
      vpn-status = "sudo wg show nordvpn";
    };

    functions = {
      pyon = "echo \"usa usa pyon pyon uwu nya~ <3\"";
    };

    interactiveShellInit = ''
      set fish_greeting
      setenv EDITOR vim
      setenv VISUAL vim
      set -U fish_color_command blue
      set -U fish_color_builtin blue
      set -U fish_color_function blue
    '';
      # eval (ssh-agent -c 2>/dev/null | grep -v '^echo')
      # ssh-add ~/.ssh/github_ed25519 > /dev/null 2>&1

    plugins = [
      # { name = "direnv"; src = pkgs.direnv; }
      { name = "grc"; src = pkgs.fishPlugins.grc.src; }
      { name = "tide"; src = pkgs.fishPlugins.tide.src; }
    ];
  };
}
