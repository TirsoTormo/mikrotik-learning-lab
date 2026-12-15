# ============================================================
# NAT (SNAT + DNAT) — MikroTik RouterOS v7
# SNAT: LAN goes out to the internet with the public IP (masquerade / src-nat)
# DNAT: forwards WAN ports to hosts on the internal network
# Safe to re-import: removes the NT- rules before creating them.
# ============================================================

:local WanIf "ether1"

# ---------- Cleanup ----------
/ip firewall nat remove [find comment~"^NT-"]

/ip firewall nat

# ---------- SNAT ----------
# Dynamic public IP -> masquerade
add chain=srcnat out-interface=$WanIf action=masquerade \
    comment="NT-snat-masquerade-lan"

# Static public IP -> uncomment and change to-addresses
# add chain=srcnat src-address=192.168.88.0/24 out-interface=$WanIf \
#     action=src-nat to-addresses=203.0.113.10 comment="NT-snat-static"

# Hairpin NAT: lets the LAN reach a server through the public IP
add chain=srcnat src-address=192.168.88.0/24 dst-address=192.168.88.0/24 \
    out-interface-list=!WAN action=masquerade comment="NT-snat-hairpin" disabled=yes

# ---------- DNAT (port forwarding) ----------
# Web -> 192.168.88.10
add chain=dstnat in-interface=$WanIf protocol=tcp dst-port=80,443 \
    action=dst-nat to-addresses=192.168.88.10 \
    comment="NT-dnat-web"

# External SSH 2222 -> 192.168.88.20:22
add chain=dstnat in-interface=$WanIf protocol=tcp dst-port=2222 \
    action=dst-nat to-addresses=192.168.88.20 to-ports=22 \
    comment="NT-dnat-ssh-server"

# DNAT traffic must be allowed in forward (if baseline.rsc drops WAN->LAN):
/ip firewall filter
add chain=forward connection-nat-state=dstnat connection-state=new \
    in-interface=$WanIf action=accept comment="NT-fwd-accept-dstnat" place-before=0
