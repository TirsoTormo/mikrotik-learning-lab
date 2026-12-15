# Linux — Firewall NAT (SNAT / DNAT) con nftables

| Fichero | Qué hace |
|---------|----------|
| `nat.nft` | SNAT (masquerade) + DNAT (port forwarding) |

## Tabla de conceptos

| Tipo | Cambia | Cuándo | Cadena nftables | Acción |
|------|--------|--------|-----------------|--------|
| SNAT | IP **origen** | Salida a internet | `postrouting` (`priority srcnat`) | `masquerade` / `snat to` |
| DNAT | IP/puerto **destino** | Publicar un servicio interno | `prerouting` (`priority dstnat`) | `dnat to` |

## Reglas de ejemplo

| Regla | Entrada | Destino |
|-------|---------|---------|
| Web | WAN tcp 80,443 | 192.168.88.10 |
| SSH | WAN tcp 2222 | 192.168.88.20:22 |
| Salida | LAN 192.168.88.0/24 | masquerade por `eth0` |

Edita `WAN`, `LAN_NET` y las IPs al principio del fichero.

## Uso

```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo nft -f nat.nft
sudo nft list table ip lab_nat
```

Si tu cadena `forward` filtra, permite lo redirigido con `ct status dnat accept`.
