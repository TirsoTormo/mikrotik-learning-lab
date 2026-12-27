# ============================================================
# Static DHCP Leases — MikroTik RouterOS v7
# Assigns fixed IPs to devices by MAC address so they always
# get the same IP without changing anything on the device itself.
#
# Edit the device list below before importing.
# Safe to re-import: skips any lease that already exists.
#
# How to find a device's MAC address:
#   - After it connects to the LAN, run:
#     /ip dhcp-server lease print
#   - Or check the device itself (Settings > WiFi / Network > MAC address)
#
# IP range suggestion (outside the DHCP pool to avoid conflicts):
#   DHCP pool:    192.168.10.100 – 192.168.10.200  (from lan-wan.rsc)
#   Static range: 192.168.10.2   – 192.168.10.99   ← use these for static
# ============================================================

# ---------- Your devices — edit this section ----------
# Duplicate the block below for each device.
# Replace the MAC and IP with real values.

# Desktop / main PC
:if ([:len [/ip dhcp-server lease find mac-address="AA:BB:CC:DD:EE:01"]] = 0) do={
    /ip dhcp-server lease add \
        mac-address="AA:BB:CC:DD:EE:01" \
        address=192.168.10.10 \
        server=dhcp-lan \
        comment="main-pc"
    :log info "Static lease added: main-pc -> 192.168.10.10"
}

# NAS / file server
:if ([:len [/ip dhcp-server lease find mac-address="AA:BB:CC:DD:EE:02"]] = 0) do={
    /ip dhcp-server lease add \
        mac-address="AA:BB:CC:DD:EE:02" \
        address=192.168.10.20 \
        server=dhcp-lan \
        comment="nas"
    :log info "Static lease added: nas -> 192.168.10.20"
}

# Raspberry Pi / home server
:if ([:len [/ip dhcp-server lease find mac-address="AA:BB:CC:DD:EE:03"]] = 0) do={
    /ip dhcp-server lease add \
        mac-address="AA:BB:CC:DD:EE:03" \
        address=192.168.10.30 \
        server=dhcp-lan \
        comment="raspberry-pi"
    :log info "Static lease added: raspberry-pi -> 192.168.10.30"
}

# Printer
:if ([:len [/ip dhcp-server lease find mac-address="AA:BB:CC:DD:EE:04"]] = 0) do={
    /ip dhcp-server lease add \
        mac-address="AA:BB:CC:DD:EE:04" \
        address=192.168.10.40 \
        server=dhcp-lan \
        comment="printer"
    :log info "Static lease added: printer -> 192.168.10.40"
}

# ---------- Verify result ----------
:local Count [:len [/ip dhcp-server lease find server=dhcp-lan dynamic=no]]
:put ("Static leases configured: " . $Count . " entries")
:put "Run '/ip dhcp-server lease print' to see all leases"
