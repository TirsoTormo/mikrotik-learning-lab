# ============================================================
# Port Knocking for MikroTik RouterOS v7
# - Creates knock rules (3-port sequence)
# - Generates 3 random ports
# - Creates a rotation script + weekly scheduler
# Import with: /import file-name=port-knocking.rsc
# ============================================================

# ---------- Settings (edit before importing) ----------
:global PKMgmtPorts "22,8291"
:global PKStepTimeout "10s"
:global PKAllowTimeout "1h"

# ---------- Remove previous install (safe re-import) ----------
/ip firewall filter remove [find comment~"^PK-"]
/system script remove [find name="pk-rotate"]
/system scheduler remove [find name="pk-rotate-weekly"]

# ---------- Firewall rules (placed at the top of the list) ----------
# Rules are added in reverse order with place-before=0 so they end up
# in the correct order at the very top of the filter table.
/ip firewall filter
add chain=input protocol=tcp dst-port=$PKMgmtPorts action=drop \
    comment="PK-drop" place-before=0
add chain=input protocol=tcp dst-port=$PKMgmtPorts \
    src-address-list=knock-allowed action=accept \
    comment="PK-allow" place-before=0
add chain=input protocol=tcp dst-port=3 connection-state=new \
    src-address-list=knock-stage2 \
    action=add-src-to-address-list address-list=knock-allowed \
    address-list-timeout=$PKAllowTimeout comment="PK-knock3" place-before=0
add chain=input protocol=tcp dst-port=2 connection-state=new \
    src-address-list=knock-stage1 \
    action=add-src-to-address-list address-list=knock-stage2 \
    address-list-timeout=$PKStepTimeout comment="PK-knock2" place-before=0
add chain=input protocol=tcp dst-port=1 connection-state=new \
    action=add-src-to-address-list address-list=knock-stage1 \
    address-list-timeout=$PKStepTimeout comment="PK-knock1" place-before=0

# ---------- Rotation script: generates 3 random ports ----------
/system script add name=pk-rotate policy=read,write,policy,test source={
    # Pick 3 random unprivileged ports
    :local Port1 [:rndnum from=1024 to=65535]
    :local Port2 [:rndnum from=1024 to=65535]
    :local Port3 [:rndnum from=1024 to=65535]

    # Make sure all three are different
    :while (($Port2 = $Port1) || ($Port3 = $Port1) || ($Port3 = $Port2)) do={
        :set Port2 [:rndnum from=1024 to=65535]
        :set Port3 [:rndnum from=1024 to=65535]
    }

    # Apply the new sequence to the knock rules
    :do {
        /ip firewall filter set [find comment="PK-knock1"] dst-port=$Port1
        /ip firewall filter set [find comment="PK-knock2"] dst-port=$Port2
        /ip firewall filter set [find comment="PK-knock3"] dst-port=$Port3
        :log warning ("Port knocking new sequence: " . $Port1 . " -> " . $Port2 . " -> " . $Port3)
    } on-error={
        :log error "pk-rotate: failed to update knock rules"
    }
}

# ---------- Weekly rotation (disabled by default, enable when ready) ----------
/system scheduler add name=pk-rotate-weekly interval=7d \
    on-event="/system script run pk-rotate" disabled=yes \
    comment="PK-rotation"

# ---------- Generate the first random sequence now ----------
/system script run pk-rotate

# Clean up install-time globals
/system script environment remove [find name~"^PK"]

:log info "Port knocking installed. Check sequence: /log print where message~\"Port knocking\""
