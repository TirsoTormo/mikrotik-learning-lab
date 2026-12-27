# ============================================================
# Auto-Ban: Port Scanners and Brute Force — MikroTik RouterOS v7
#
# Automatically bans IPs that:
#   - Port scan the router (PSD detects hits across 7+ low ports
#     or 21+ high ports within 3 seconds)
#   - Attempt SSH more than 3 times within 1 minute
#   - Attempt Winbox more than 3 times within 1 minute
#
# Address lists created/used:
#   ab-whitelist  — IPs that are never banned (add yours before importing)
#   ab-banned     — currently banned IPs
#   ab-ssh-stage1 — first SSH attempt recorded
#   ab-ssh-stage2 — second SSH attempt recorded
#   ab-wb-stage1  — first Winbox attempt recorded
#   ab-wb-stage2  — second Winbox attempt recorded
#
# Import order: lan-wan.rsc → baseline.rsc → auto-ban.rsc
# Safe to re-import: only removes AB- filter rules, the ban list is kept.
# To clear all bans: /ip firewall address-list remove [find list=ab-banned]
# ============================================================

# ---------- Settings (edit before importing) ----------
:local ABBanTime   "1d"   # how long a banned IP stays in the list
:local ABStageTime "1m"   # window for counting brute-force attempts
:local ABScanPSD    21    # PSD weight threshold (7 low ports OR 21 high ports)

# ---------- Cleanup (safe re-import) ----------
/ip firewall filter remove [find comment~"^AB-"]

# ---------- Whitelist — add your own IPs before importing ----------
# This prevents you from banning yourself during testing.
# /ip firewall address-list add list=ab-whitelist address=YOUR.IP \
#     comment="trusted — never ban"

# ---------- Rules ----------
# Added in reverse order using place-before=0 so they land
# at the top of the INPUT chain in the right sequence.
/ip firewall filter

# [9] Winbox brute force — step 3: third attempt → ban
add chain=input protocol=tcp dst-port=8291 connection-state=new \
    in-interface=ether1 src-address-list=ab-wb-stage2 \
    action=add-src-to-address-list \
    address-list=ab-banned address-list-timeout=$ABBanTime \
    log=yes log-prefix="AB-BAN-WB " \
    comment="AB-wb-ban" place-before=0

# [8] Winbox brute force — step 2: second attempt → track in stage 2
add chain=input protocol=tcp dst-port=8291 connection-state=new \
    in-interface=ether1 src-address-list=ab-wb-stage1 \
    action=add-src-to-address-list \
    address-list=ab-wb-stage2 address-list-timeout=$ABStageTime \
    comment="AB-wb-stage2" place-before=0

# [7] Winbox brute force — step 1: first attempt → track in stage 1
add chain=input protocol=tcp dst-port=8291 connection-state=new \
    in-interface=ether1 \
    action=add-src-to-address-list \
    address-list=ab-wb-stage1 address-list-timeout=$ABStageTime \
    comment="AB-wb-stage1" place-before=0

# [6] SSH brute force — step 3: third attempt → ban
add chain=input protocol=tcp dst-port=22 connection-state=new \
    in-interface=ether1 src-address-list=ab-ssh-stage2 \
    action=add-src-to-address-list \
    address-list=ab-banned address-list-timeout=$ABBanTime \
    log=yes log-prefix="AB-BAN-SSH " \
    comment="AB-ssh-ban" place-before=0

# [5] SSH brute force — step 2: second attempt → track in stage 2
add chain=input protocol=tcp dst-port=22 connection-state=new \
    in-interface=ether1 src-address-list=ab-ssh-stage1 \
    action=add-src-to-address-list \
    address-list=ab-ssh-stage2 address-list-timeout=$ABStageTime \
    comment="AB-ssh-stage2" place-before=0

# [4] SSH brute force — step 1: first attempt → track in stage 1
add chain=input protocol=tcp dst-port=22 connection-state=new \
    in-interface=ether1 \
    action=add-src-to-address-list \
    address-list=ab-ssh-stage1 address-list-timeout=$ABStageTime \
    comment="AB-ssh-stage1" place-before=0

# [3] Port scan detection via PSD
# psd = WeightThreshold, DelayThreshold, LowPortWeight, HighPortWeight
# Low ports (0-1023) = weight 3, high ports (1024-65535) = weight 1
# Triggers when: 7 low ports, or 21 high ports, or any combo reaching 21
add chain=input protocol=tcp in-interface=ether1 \
    psd=$ABScanPSD,3s,3,1 \
    action=add-src-to-address-list \
    address-list=ab-banned address-list-timeout=$ABBanTime \
    log=yes log-prefix="AB-SCAN " \
    comment="AB-detect-portscan" place-before=0

# [2] Drop all traffic from banned IPs
add chain=input src-address-list=ab-banned in-interface=ether1 \
    action=drop log=yes log-prefix="AB-DROP " \
    comment="AB-drop-banned" place-before=0

# [1] Accept whitelisted IPs before any check — they are never banned
add chain=input src-address-list=ab-whitelist action=accept \
    comment="AB-accept-whitelist" place-before=0

:put "Auto-ban rules applied."
:put "Check bans:      /ip firewall address-list print where list=ab-banned"
:put "Unban an IP:     /ip firewall address-list remove [find list=ab-banned address=x.x.x.x]"
:put "Whitelist an IP: /ip firewall address-list add list=ab-whitelist address=x.x.x.x"
