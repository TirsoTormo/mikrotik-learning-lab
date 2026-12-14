# ============================================================
# Baseline Firewall — MikroTik RouterOS v7
# Minimum rules every router should have before going online.
# Import this after lan-wan.rsc (needs the LAN interface list).
# Safe to re-import: removes all BL- rules before rebuilding.
# ============================================================

# ---------- Cleanup (safe re-import) ----------
/ip firewall filter remove [find comment~"^BL-"]
/ip firewall nat    remove [find comment~"^BL-"]

# ---------- INPUT chain — protect the router itself ----------
# Rules are added in reverse order with place-before=0 so they
# land at the top of the chain in the correct sequence.

/ip firewall filter

# 6. Drop everything from WAN that was not explicitly allowed
add chain=input in-interface=ether1 action=drop \
    comment="BL-input-drop-wan" place-before=0

# 5. Trust the local network — accept all traffic from LAN
add chain=input in-interface-list=LAN action=accept \
    comment="BL-input-accept-lan" place-before=0

# 4. Drop excess ICMP — prevents ping flood from outside
add chain=input protocol=icmp action=drop \
    comment="BL-input-icmp-drop-excess" place-before=0

# 3. Allow ICMP up to 50 packets per 5 s (ping, traceroute, unreachables)
add chain=input protocol=icmp limit=50/5s,25:packet action=accept \
    comment="BL-input-icmp-ratelimit" place-before=0

# 2. Drop broken or malformed packets before any accept rule sees them
add chain=input connection-state=invalid action=drop \
    comment="BL-input-drop-invalid" place-before=0

# 1. Never interrupt an already-open session (must be first)
add chain=input connection-state=established,related action=accept \
    comment="BL-input-accept-estab" place-before=0

# ---------- FORWARD chain — protect traffic routed through the router ----------
# Same reverse-insertion trick as above.

# 3. Drop malformed forwarded packets
add chain=forward connection-state=invalid action=drop \
    comment="BL-fwd-drop-invalid" place-before=0

# 2. Accept forwarded traffic that belongs to an open session
add chain=forward connection-state=established,related action=accept \
    comment="BL-fwd-accept-estab" place-before=0

# 1. FastTrack open sessions — bypasses remaining firewall for speed
add chain=forward connection-state=established,related \
    action=fasttrack-connection hw-offload=yes \
    comment="BL-fwd-fasttrack" place-before=0

# ---------- NAT — allow LAN clients to reach the internet ----------
/ip firewall nat
add chain=srcnat out-interface=ether1 action=masquerade \
    comment="BL-nat-masquerade"

# ---------- Service hardening ----------

# Disable protocols that are almost never needed and widen the attack surface
/ip service
set telnet  disabled=yes
set ftp     disabled=yes
set www     disabled=yes
set api     disabled=yes
set api-ssl disabled=yes

# Restrict SSH and Winbox to the local network only
# Adjust the address range if your LAN uses a different subnet
set ssh    address=192.168.0.0/16
set winbox address=192.168.0.0/16

# Do not advertise this router on WAN via MNDP/CDP/LLDP
/ip neighbor discovery-settings set discover-interface-list=LAN

# Disable the bandwidth test server — no reason to expose it
/tool bandwidth-server set enabled=no

:put "Baseline firewall applied"
