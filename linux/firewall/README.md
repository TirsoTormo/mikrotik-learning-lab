# Linux — Firewall NAT (SNAT / DNAT) with nftables

| File | What it does |
|------|--------------|
| `nat.nft` | SNAT (masquerade) + DNAT (port forwarding) |

## Concepts

| Type | Changes | When | nftables chain | Action |
|------|---------|------|----------------|--------|
| SNAT | **Source** IP | Going out to the internet | `postrouting` (`priority srcnat`) | `masquerade` / `snat to` |
| DNAT | **Destination** IP/port | Publishing an internal service | `prerouting` (`priority dstnat`) | `dnat to` |

## Example rules

| Rule | Incoming | Destination |
|------|----------|-------------|
| Web | WAN tcp 80,443 | 192.168.88.10 |
| SSH | WAN tcp 2222 | 192.168.88.20:22 |
| Outbound | LAN 192.168.88.0/24 | masquerade through `eth0` |

Edit `WAN`, `LAN_NET` and the IPs at the top of the file.

## Usage

```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo nft -f nat.nft
sudo nft list table ip lab_nat
```

If your `forward` chain filters traffic, allow redirected connections with `ct status dnat accept`.
