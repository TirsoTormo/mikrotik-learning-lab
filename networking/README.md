<!-- Header -->
<div align="center">

# Networking

![RouterOS](https://img.shields.io/badge/RouterOS-v7-cc0000?style=flat-square)
![Category](https://img.shields.io/badge/category-networking-0075be?style=flat-square)

Scripts for LAN/WAN setup, DHCP, NAT, DNS, and routing.

</div>

---

## `static-leases.rsc` — Fixed IPs by MAC Address

Assigns a permanent IP to each device without touching the device itself.
The router always hands the same IP to the same MAC, regardless of when it connects.

> [!TIP]
> Edit the MAC addresses and IPs in the file before importing.
> Use IPs outside the DHCP pool to avoid conflicts — the pool is `.100`–`.200`, so static leases work best in the `.2`–`.99` range.

```
/import file-name=static-leases.rsc
```

**How to find a device's MAC:**
```
/ip dhcp-server lease print
```
Connect the device first, then run the command — it appears in the lease list.

**After importing:**
```
/ip dhcp-server lease print where dynamic=no
```

---

## `dns-block.rsc` — Block Ads and Tracking at DNS Level

Redirects advertising and tracking domains to `0.0.0.0` using RouterOS static DNS.
Every device on the LAN gets the block automatically — no software needed on each device.

```
/import file-name=dns-block.rsc
```

Blocks **~30 domains** across three categories:

| Category | Examples |
|----------|---------|
| Advertising | doubleclick.net, googlesyndication.com, taboola.com |
| Tracking | google-analytics.com, hotjar.com, mixpanel.com |
| Telemetry | telemetry.microsoft.com, vortex.data.microsoft.com |

**Test that a domain is blocked (from any LAN device):**
```bash
nslookup doubleclick.net 192.168.10.1   # should return 0.0.0.0
```

**Add a custom domain:**
```
/ip dns static add name=example.com address=0.0.0.0 comment="DNSB-custom"
```

**See all blocked domains:**
```
/ip dns static print where comment~"DNSB"
```

> [!NOTE]
> For a full blocklist (100 000+ domains) consider running **AdGuard Home** as a container on the router or on a Raspberry Pi. This script is a lightweight alternative for the most common offenders.

---

## `ddns-update.rsc` — Dynamic DNS (DuckDNS)

Updates a DuckDNS hostname with the current WAN IP whenever it changes.
Runs automatically every 5 minutes via a scheduler created by the script.

**Before importing**, edit the two settings at the top:

| Variable | What to put |
|----------|------------|
| `DDNSDomain` | Your subdomain on duckdns.org (e.g. `my-router`) |
| `DDNSToken` | Your token from duckdns.org/account |

```
/import file-name=ddns-update.rsc
```

The script registers itself as `/system script ddns-update` and creates a 5-minute scheduler automatically. After importing, verify:
```
/system scheduler print where name=ddns-update
/log print where message~"DDNS"
```

> [!WARNING]
> If your ISP uses **CGNAT**, your WAN IP is private (10.x or 100.64.x) and cannot be published. DuckDNS will reject the update. Contact your ISP to request a public IP, or check `/ip address print` on `ether1` — if it shows a private range, you have CGNAT.

**Alternative provider (No-IP):** a commented-out example is included at the bottom of the script.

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
