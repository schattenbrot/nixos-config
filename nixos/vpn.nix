{ pkgs, ... }:
let
  # NordLynx exit node. The public key is shared across NordVPN's German fleet,
  # so switching servers is usually just an endpoint change. Both rotate
  # eventually -- run `nordvpn-servers` to get current values.
  endpoint = "de1607.nordvpn.com:51820";
  publicKey = "m0tej5P6pYfBivkJc8yRV4KqQXmM81AChLlzlsOSjSs=";

  # Comes from your NordVPN account, never from git or the nix store.
  # See verify.md for how to install it.
  privateKeyFile = "/etc/wireguard/nordlynx.key";

  # Prints the NordLynx private key for an account access token.
  nordvpn-key = pkgs.writeShellApplication {
    name = "nordvpn-key";
    runtimeInputs = with pkgs; [ curl jq ];
    text = ''
      token=''${1:-}
      if [ -z "$token" ]; then
        echo "usage: nordvpn-key <access-token>" >&2
        echo "generate one at nordaccount.com -> Services -> NordVPN -> Manual setup" >&2
        exit 1
      fi

      curl -sf -u "token:$token" \
        https://api.nordvpn.com/v1/users/services/credentials \
        | jq -er .nordlynx_private_key
    '';
  };

  # Prints currently recommended WireGuard servers with load and public key.
  nordvpn-servers = pkgs.writeShellApplication {
    name = "nordvpn-servers";
    runtimeInputs = with pkgs; [ curl jq ];
    text = ''
      country=''${1:-81}  # 81 = Germany

      curl -sfG https://api.nordvpn.com/v1/servers/recommendations \
        --data-urlencode "filters[servers_technologies][identifier]=wireguard_udp" \
        --data-urlencode "filters[country_id]=$country" \
        --data-urlencode "limit=5" \
        | jq -r '.[] | "\(.hostname):51820  load=\(.load)  \(
            [ .technologies[]
              | select(.identifier == "wireguard_udp")
              | .metadata[]
              | select(.name == "public_key")
              | .value
            ] | first
          )"'
    '';
  };
in
{
  environment.systemPackages = [
    pkgs.wireguard-tools
    nordvpn-key
    nordvpn-servers
  ];

  networking.wg-quick.interfaces.nordvpn = {
    address = [ "10.5.0.2/32" ];
    dns = [ "103.86.96.100" "103.86.99.100" ];
    inherit privateKeyFile;

    # Toggle it by hand (see the vpn-on/vpn-off aliases) so games and Steam are
    # not routed through the tunnel unless we ask for it.
    autostart = false;

    peers = [
      {
        inherit publicKey endpoint;
        allowedIPs = [ "0.0.0.0/0" "::/0" ];
        persistentKeepalive = 25;
      }
    ];
  };

  # A 0.0.0.0/0 route through the tunnel makes strict reverse path filtering
  # drop the replies. No-op while the interface is down.
  networking.firewall.checkReversePath = "loose";
}
