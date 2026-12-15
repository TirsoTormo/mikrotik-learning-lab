# ============================================================
# NAT (SNAT + DNAT) — MikroTik RouterOS v7
# SNAT: sale a internet con la IP publica (masquerade / src-nat)
# DNAT: redirige puertos de la WAN a hosts de la red interna
# Seguro de reimportar: borra las reglas NT- antes de crear.
# ============================================================

:local WanIf "ether1"

# ---------- Limpieza ----------
/ip firewall nat remove [find comment~"^NT-"]

/ip firewall nat

# ---------- SNAT ----------
# IP publica dinamica -> masquerade
add chain=srcnat out-interface=$WanIf action=masquerade \
    comment="NT-snat-masquerade-lan"

# IP publica fija -> descomenta y cambia to-addresses
# add chain=srcnat src-address=192.168.88.0/24 out-interface=$WanIf \
#     action=src-nat to-addresses=203.0.113.10 comment="NT-snat-fija"

# Hairpin NAT: que la LAN llegue a un servidor por la IP publica
add chain=srcnat src-address=192.168.88.0/24 dst-address=192.168.88.0/24 \
    out-interface-list=!WAN action=masquerade comment="NT-snat-hairpin" disabled=yes

# ---------- DNAT (port forwarding) ----------
# Web -> 192.168.88.10
add chain=dstnat in-interface=$WanIf protocol=tcp dst-port=80,443 \
    action=dst-nat to-addresses=192.168.88.10 \
    comment="NT-dnat-web"

# SSH externo 2222 -> 192.168.88.20:22
add chain=dstnat in-interface=$WanIf protocol=tcp dst-port=2222 \
    action=dst-nat to-addresses=192.168.88.20 to-ports=22 \
    comment="NT-dnat-ssh-server"

# Con DNAT hay que permitirlo en forward (si baseline.rsc dropea WAN->LAN):
/ip firewall filter
add chain=forward connection-nat-state=dstnat connection-state=new \
    in-interface=$WanIf action=accept comment="NT-fwd-accept-dstnat" place-before=0
