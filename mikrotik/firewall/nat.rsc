# ============================================================
# NAT (SNAT + DNAT) — MikroTik RouterOS v7
# SNAT: LAN goes out to the internet with the public IP (masquerade / src-nat)
# DNAT: forwards WAN ports to hosts on the internal network
# Safe to re-import: removes the NT- rules before creating them.
# Addresses match lan-wan.rsc (LAN 192.168.10.0/24). Edit the variables below.
# ============================================================

:local WanIf "ether1"
:local LanNet "192.168.10.0/24"
:local RouterLanIp "192.168.10.1"
:local WebServer "192.168.10.10"
:local SshServer "192.168.10.20"

# ---------- Cleanup ----------
/ip firewall nat remove [find comment~"^NT-"]
/ip firewall filter remove [find comment~"^NT-"]

/ip firewall nat

# ---------- SNAT ----------
# Dynamic public IP -> masquerade
add chain=srcnat out-interface=$WanIf action=masquerade \
    comment="NT-snat-masquerade-lan"

# Static public IP -> uncomment and change to-addresses
# add chain=srcnat src-address=$LanNet out-interface=$WanIf \
#     action=src-nat to-addresses=203.0.113.10 comment="NT-snat-static"

# Hairpin NAT: lets the LAN reach the web server through the public IP.
# Needs both rules: enable NT-snat-hairpin and NT-dnat-hairpin-web together.
add chain=srcnat src-address=$LanNet dst-address=$LanNet \
    action=masquerade comment="NT-snat-hairpin" disabled=yes
add chain=dstnat src-address=$LanNet dst-address=("!" . $RouterLanIp) dst-address-type=local \
    protocol=tcp dst-port=80,443 action=dst-nat to-addresses=$WebServer \
    comment="NT-dnat-hairpin-web" disabled=yes

# ---------- DNAT (port forwarding) ----------
# Web server
add chain=dstnat in-interface=$WanIf protocol=tcp dst-port=80,443 \
    action=dst-nat to-addresses=$WebServer \
    comment="NT-dnat-web"

# External SSH 2222 -> port 22 of the SSH server
add chain=dstnat in-interface=$WanIf protocol=tcp dst-port=2222 \
    action=dst-nat to-addresses=$SshServer to-ports=22 \
    comment="NT-dnat-ssh-server"

# DNAT traffic must be allowed in forward (if baseline.rsc drops WAN->LAN):
:local Rules [/ip firewall filter find dynamic=no]
:if ([:len $Rules] = 0) do={
    /ip firewall filter add chain=forward connection-nat-state=dstnat connection-state=new \
        in-interface=$WanIf action=accept comment="NT-fwd-accept-dstnat"
} else={
    /ip firewall filter add chain=forward connection-nat-state=dstnat connection-state=new \
        in-interface=$WanIf action=accept comment="NT-fwd-accept-dstnat" place-before=($Rules->0)
}
