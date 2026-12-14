# ============================================================
# DNS Block — MikroTik RouterOS v7
# Blocks advertising and tracking domains at the DNS level by
# redirecting them to 0.0.0.0 (the request never leaves the router).
#
# Works because lan-wan.rsc sets the router as the LAN DNS server.
# Devices on the LAN get the blackhole answer automatically.
#
# Safe to re-import: removes all DNSB- entries before rebuilding.
# To unblock a domain: /ip dns static remove [find comment="DNSB-ads"]
#
# For a full blocklist (100k+ domains) consider running AdGuard Home
# or Pi-hole as a container on the router or on a Raspberry Pi instead.
# ============================================================

# ---------- Cleanup (safe re-import) ----------
/ip dns static remove [find comment~"^DNSB-"]

# ---------- Advertising networks ----------
/ip dns static

add name=doubleclick.net          address=0.0.0.0 comment="DNSB-ads"
add name=googleadservices.com     address=0.0.0.0 comment="DNSB-ads"
add name=googlesyndication.com    address=0.0.0.0 comment="DNSB-ads"
add name=adservice.google.com     address=0.0.0.0 comment="DNSB-ads"
add name=ads.facebook.com         address=0.0.0.0 comment="DNSB-ads"
add name=advertising.amazon.com   address=0.0.0.0 comment="DNSB-ads"
add name=amazonadsystem.com       address=0.0.0.0 comment="DNSB-ads"
add name=adnxs.com                address=0.0.0.0 comment="DNSB-ads"
add name=pubmatic.com             address=0.0.0.0 comment="DNSB-ads"
add name=rubiconproject.com       address=0.0.0.0 comment="DNSB-ads"
add name=openx.net                address=0.0.0.0 comment="DNSB-ads"
add name=moatads.com              address=0.0.0.0 comment="DNSB-ads"
add name=scorecardresearch.com    address=0.0.0.0 comment="DNSB-ads"
add name=taboola.com              address=0.0.0.0 comment="DNSB-ads"
add name=outbrain.com             address=0.0.0.0 comment="DNSB-ads"

# ---------- Tracking and analytics ----------
add name=google-analytics.com     address=0.0.0.0 comment="DNSB-tracking"
add name=googletagmanager.com     address=0.0.0.0 comment="DNSB-tracking"
add name=googletagservices.com    address=0.0.0.0 comment="DNSB-tracking"
add name=hotjar.com               address=0.0.0.0 comment="DNSB-tracking"
add name=mixpanel.com             address=0.0.0.0 comment="DNSB-tracking"
add name=segment.io               address=0.0.0.0 comment="DNSB-tracking"
add name=amplitude.com            address=0.0.0.0 comment="DNSB-tracking"
add name=fullstory.com            address=0.0.0.0 comment="DNSB-tracking"
add name=mouseflow.com            address=0.0.0.0 comment="DNSB-tracking"
add name=crazyegg.com             address=0.0.0.0 comment="DNSB-tracking"
add name=clarity.ms               address=0.0.0.0 comment="DNSB-tracking"

# ---------- Telemetry ----------
add name=telemetry.microsoft.com  address=0.0.0.0 comment="DNSB-telemetry"
add name=vortex.data.microsoft.com address=0.0.0.0 comment="DNSB-telemetry"
add name=settings-win.data.microsoft.com address=0.0.0.0 comment="DNSB-telemetry"

# ---------- How to add more domains ----------
# /ip dns static add name=example.com address=0.0.0.0 comment="DNSB-custom"
#
# To test a blocked domain from a LAN device:
#   nslookup doubleclick.net ROUTER_IP   → should return 0.0.0.0
#
# To see all blocked entries:
#   /ip dns static print where comment~"DNSB"

:local Count [:len [/ip dns static find comment~"^DNSB-"]]
:put ("DNS Block: " . $Count . " domains blocked")
