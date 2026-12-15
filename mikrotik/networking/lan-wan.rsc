# WAN: ether1 gets its IP via DHCP
:if ([:len [/ip dhcp-client find interface=ether1]] = 0) do={
    /ip dhcp-client add interface=ether1 disabled=no comment="WAN"
} else={
    /ip dhcp-client enable [find interface=ether1]
}

# Remove ether2 from the default bridge (if present) so it becomes its own network
/interface bridge port remove [find interface=ether2]

# If the LAN interface list exists (factory config), add ether2 so the firewall does not block its DNS
:if ([:len [/interface list find name=LAN]] > 0) do={
    :if ([:len [/interface list member find list=LAN interface=ether2]] = 0) do={
        /interface list member add list=LAN interface=ether2
    }
}

# LAN: network 192.168.10.0/24, the router is the gateway (.1)
:if ([:len [/ip address find address="192.168.10.1/24"]] = 0) do={
    /ip address add address=192.168.10.1/24 interface=ether2 comment="LAN"
}

# DHCP: hands out .100 to .200
:if ([:len [/ip pool find name=pool-lan]] = 0) do={
    /ip pool add name=pool-lan ranges=192.168.10.100-192.168.10.200
}
:if ([:len [/ip dhcp-server find name=dhcp-lan]] = 0) do={
    /ip dhcp-server add name=dhcp-lan interface=ether2 address-pool=pool-lan lease-time=1d disabled=no
}
:if ([:len [/ip dhcp-server network find address="192.168.10.0/24"]] = 0) do={
    /ip dhcp-server network add address=192.168.10.0/24 gateway=192.168.10.1 dns-server=192.168.10.1
}
/ip dns set allow-remote-requests=yes

# Inside -> outside: NAT through ether1
:if ([:len [/ip firewall nat find comment="NAT LAN->WAN"]] = 0) do={
    /ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade comment="NAT LAN->WAN"
}

# Outside -> inside: allow traffic from ether1 to ether2, before the other rules
:if ([:len [/ip firewall filter find comment="WAN->LAN"]] = 0) do={
    :local Rules [/ip firewall filter find dynamic=no]
    :if ([:len $Rules] = 0) do={
        /ip firewall filter add chain=forward in-interface=ether1 out-interface=ether2 action=accept comment="WAN->LAN"
    } else={
        /ip firewall filter add chain=forward in-interface=ether1 out-interface=ether2 action=accept comment="WAN->LAN" place-before=($Rules->0)
    }
}

# Do not leave the router's DNS open to the outside
:if ([:len [/ip firewall filter find comment="DNS WAN"]] = 0) do={
    /ip firewall filter add chain=input in-interface=ether1 protocol=udp dst-port=53 action=drop comment="DNS WAN"
    /ip firewall filter add chain=input in-interface=ether1 protocol=tcp dst-port=53 action=drop comment="DNS WAN"
}

:put "Configuration applied"
