# ============================================================
# DDNS Update — MikroTik RouterOS v7
# Checks the current WAN IP and updates DuckDNS if it changed.
# Runs via scheduler every 5 minutes (created automatically).
#
# Requires: a free account at https://www.duckdns.org
# Safe to re-import: recreates the scheduler, keeps the last IP.
#
# Note: if your ISP uses CGNAT your WAN IP is private (10.x / 100.64.x)
# and cannot be published — DuckDNS will reject it. Contact your ISP
# or use a VPS as a tunnel endpoint instead.
# ============================================================

# ---------- Settings (edit before importing) ----------
:local DDNSDomain  "your-subdomain"   # subdomain on duckdns.org (without .duckdns.org)
:local DDNSToken   "your-token"       # token from duckdns.org/account
:local DDNSIface   "ether1"           # WAN interface

# ---------- Get current WAN IP ----------
:local WanAddr ""
:do {
    :set WanAddr [/ip address get [find interface=$DDNSIface dynamic=no] address]
} on-error={
    :log error "DDNS: could not read IP from $DDNSIface — aborting"
    :error "no IP on $DDNSIface"
}

# Strip the prefix length (/24) to get just the IP
:local WanIP [:pick $WanAddr 0 [:find $WanAddr "/"]]

# ---------- Compare with last known IP ----------
# :global persists between scheduler runs (resets on reboot, that's fine)
:global DDNSLastIP

:if ($DDNSLastIP = $WanIP) do={
    :log info ("DDNS: IP unchanged (" . $WanIP . "), skipping update")
} else={
    :do {
        # DuckDNS update endpoint
        /tool fetch \
            url=("https://www.duckdns.org/update?domains=" . $DDNSDomain . \
                 "&token=" . $DDNSToken . "&ip=" . $WanIP) \
            mode=https output=none
        :set DDNSLastIP $WanIP
        :log info ("DDNS: Updated " . $DDNSDomain . ".duckdns.org -> " . $WanIP)
    } on-error={
        :log error ("DDNS: Update failed — check domain and token settings")
    }
}

# ---------- Scheduler — run this script every 5 minutes ----------
# (only created once; safe to re-import)
:if ([:len [/system scheduler find name=ddns-update]] = 0) do={
    /system scheduler add name=ddns-update interval=5m \
        on-event="/system script run ddns-update" \
        comment="Checks WAN IP and updates DuckDNS if it changed"
    :log info "DDNS: Scheduler created (every 5 minutes)"
}

# ---------- Self-register as a system script (for the scheduler) ----------
:if ([:len [/system script find name=ddns-update]] = 0) do={
    /system script add name=ddns-update policy=read,write,test \
        source=[/file get [find name=ddns-update.rsc] contents] \
        comment="DDNS update — DuckDNS"
    :log info "DDNS: Script registered. Run manually: /system script run ddns-update"
}

# ---------- Alternative: No-IP ----------
# Replace the /tool fetch line above with:
# /tool fetch \
#     url=("https://USERNAME:PASSWORD@dynupdate.no-ip.com/nic/update?hostname=" \
#          . $DDNSDomain . "&myip=" . $WanIP) \
#     mode=https output=none

:put ("DDNS: current WAN IP is " . $WanIP)
