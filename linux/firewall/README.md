# Linux — Firewall NAT (SNAT / DNAT)

| Fichero | Herramienta | Qué hace |
|---------|-------------|----------|
| `nat.nft` | nftables | SNAT (masquerade) + DNAT (port forwarding) |
| `nat-iptables.sh` | iptables | Lo mismo en versión clásica |

## Tabla de conceptos

| Tipo | Cambia | Cuándo | nftables | iptables |
|------|--------|--------|----------|----------|
| SNAT | IP **origen** | Salida a internet | `postrouting` + `snat to` / `masquerade` | `-t nat POSTROUTING` |
| DNAT | IP/puerto **destino** | Publicar un servicio interno | `prerouting` + `dnat to` | `-t nat PREROUTING` |

## Reglas de ejemplo

| Regla | Entrada | Destino |
|-------|---------|---------|
| Web | WAN tcp 80,443 | 192.168.88.10 |
| SSH | WAN tcp 2222 | 192.168.88.20:22 |
| Salida | LAN 192.168.88.0/24 | masquerade por `eth0` |

Edita `WAN`, `LAN_NET` y las IPs al principio de cada fichero.

## Uso

```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo nft -f nat.nft
sudo nft list table ip lab_nat
```
