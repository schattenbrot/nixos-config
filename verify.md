# Verify NordVPN (WireGuard)

Steps to check the VPN actually works after adding `nixos/vpn.nix`.

## 1. Rebuild

```
sudo nixos-rebuild switch
```

Must build cleanly. Nothing about your network changes yet — the interface does not
autostart.

```
systemctl status wg-quick-nordvpn
```

Expect `loaded` and `inactive (dead)`. That means the unit exists and is not starting on
its own.

## 2. Install the private key (one time)

1. Generate an access token: [nordaccount.com](https://my.nordaccount.com) → Services →
   NordVPN → Manual setup → *Set up NordVPN manually* → generate new token.
2. Install it:

```
nordvpn-key <token> | sudo install -Dm600 /dev/stdin /etc/wireguard/nordlynx.key
```

The key lives outside this repo, so nothing secret is ever committed. It survives rebuilds
and only needs redoing if you regenerate your credentials.

## 3. Note your normal IP

With the VPN **off**:

```
curl https://api.nordvpn.com/v1/helpers/ips/insights
```

Expect `"protected": false` and your own ISP / city.

## 4. Connect

Open a new shell (so the aliases exist), then:

```
vpn-on
vpn-status
```

`vpn-status` should show a peer with a **recent handshake** and non-zero transfer.

## 5. Check the traffic is actually tunnelled

```
curl https://api.nordvpn.com/v1/helpers/ips/insights
```

Expect `"protected": true` and `"country": "Germany"` — a different IP than step 3.

DNS should also go through NordVPN:

```
resolvectl status      # or: cat /etc/resolv.conf
```

Expect `103.86.96.100` while connected.

## 6. Disconnect

```
vpn-off
```

Re-run the `insights` call — you should be back to the IP from step 3. Confirm normal
browsing and Steam still work.

## Troubleshooting

**No handshake in step 4.** The pinned server or its key has rotated. Get current ones:

```
nordvpn-servers        # Germany; pass another country id as an argument
```

Then update `endpoint` and `publicKey` at the top of `nixos/vpn.nix` and rebuild.

**`nordvpn-key` fails.** The token is wrong or expired — generate a new one.
