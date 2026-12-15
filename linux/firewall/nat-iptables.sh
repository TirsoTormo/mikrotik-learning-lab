#!/usr/bin/env bash
# ============================================================
# NAT (SNAT + DNAT) — Linux iptables (version clasica)
# Uso: sudo ./nat-iptables.sh
# ============================================================
set -euo pipefail

WAN=eth0
LAN_NET=192.168.88.0/24

sysctl -w net.ipv4.ip_forward=1 >/dev/null

# Limpia solo la tabla nat
iptables -t nat -F

# SNAT: masquerade (IP dinamica)
iptables -t nat -A POSTROUTING -s "$LAN_NET" -o "$WAN" -j MASQUERADE
# SNAT con IP fija:
# iptables -t nat -A POSTROUTING -s "$LAN_NET" -o "$WAN" -j SNAT --to-source 203.0.113.10

# DNAT: web -> 192.168.88.10
iptables -t nat -A PREROUTING -i "$WAN" -p tcp -m multiport --dports 80,443 \
    -j DNAT --to-destination 192.168.88.10

# DNAT: 2222 -> 192.168.88.20:22
iptables -t nat -A PREROUTING -i "$WAN" -p tcp --dport 2222 \
    -j DNAT --to-destination 192.168.88.20:22

# Permitir el forward de lo redirigido
iptables -A FORWARD -i "$WAN" -m conntrack --ctstate DNAT -j ACCEPT
