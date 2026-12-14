<!-- Header -->
<div align="center">

# Networking

![RouterOS](https://img.shields.io/badge/RouterOS-v7-cc0000?style=flat-square)
![Category](https://img.shields.io/badge/category-networking-0075be?style=flat-square)

Scripts for LAN/WAN setup, DHCP, NAT, and routing.

</div>

---

## `lan-wan.rsc` — Basic LAN / WAN Bootstrap

Configures a fresh router in one import. Sets up WAN via DHCP, a local LAN with its own DHCP server, NAT masquerade for internet access, and DNS.

**Default topology:**

```
Internet
   |
[ether1]  ←  WAN  (DHCP client, gets IP from ISP)
   |
[ Router ]
   |
[ether2]  ←  LAN  192.168.10.0/24
              Gateway:    192.168.10.1
              DHCP range: 192.168.10.100 – 192.168.10.200
              Lease time: 1 day
```

---

### What it does (step by step)

| Step | Action |
|------|--------|
| 1 | Adds a DHCP client on `ether1` (WAN) |
| 2 | Removes `ether2` from the default bridge (factory config) |
| 3 | Adds `ether2` to the `LAN` interface list so the firewall allows DNS |
| 4 | Assigns `192.168.10.1/24` to `ether2` |
| 5 | Creates a DHCP pool and server for `.100`–`.200` |
| 6 | Enables the DNS resolver and blocks DNS queries from WAN |
| 7 | Adds a `srcnat masquerade` rule for `ether1` (internet access) |
| 8 | Adds a `forward accept` rule for WAN to LAN traffic |

---

### Installation

> [!TIP]
> Run this on a fresh router or one reset to factory defaults for the cleanest result.

```
/import file-name=lan-wan.rsc
```

Expected output: `Configuracion aplicada`

---

### Customizing before import

Open the file and edit these values at the top to match your setup:

| What | Line to change | Default |
|------|---------------|---------|
| LAN interface | `interface=ether2` | `ether2` |
| LAN subnet | `address="192.168.10.1/24"` | `192.168.10.0/24` |
| DHCP range | `ranges=192.168.10.100-192.168.10.200` | `.100`–`.200` |
| Lease time | `lease-time=1d` | 1 day |

---

### Design notes

- Every command checks whether the configuration already exists before adding it, so the script is **idempotent** — importing it twice produces the same result as importing it once.
- DNS is enabled for the LAN (`allow-remote-requests=yes`) but blocked from WAN via two filter rules (UDP and TCP port 53) to prevent the router from becoming an open resolver.
- The `WAN->LAN` forward rule is inserted before any existing rules (`place-before`) to avoid conflicts with the factory firewall.
