<!-- Header -->
<div align="center">

# Firewall

![RouterOS](https://img.shields.io/badge/RouterOS-v7-cc0000?style=flat-square)
![Category](https://img.shields.io/badge/category-security-orange?style=flat-square)

Scripts for firewall rules, access control, and router hardening.

</div>

---

## `auto-ban.rsc` — Auto-Ban Port Scanners and Brute Force

Automatically bans any IP that port scans the router or tries to brute-force SSH or Winbox.
Uses two detection techniques: **PSD** for scans, **stage address lists** for brute force.

> [!WARNING]
> Add your own IP to `ab-whitelist` before importing or you risk locking yourself out during testing.
> ```
> /ip firewall address-list add list=ab-whitelist address=YOUR.IP comment="my IP"
> ```

```
/import file-name=auto-ban.rsc
```

---

### How port scan detection works (PSD)

RouterOS counts a *weight* for each new TCP connection from the same source:

| Port range | Weight per port hit |
|------------|-------------------|
| 0 – 1023 (low ports) | 3 |
| 1024 – 65535 (high ports) | 1 |

When the total weight reaches **21 within 3 seconds**, the IP is banned.
This means: hitting **7 low ports** OR **21 high ports** OR any mix that adds up to 21 triggers the ban.

A legitimate user never does this. A port scanner always does.

---

### How brute-force detection works (stage lists)

The stage technique tracks how many times an IP has attempted a connection within a time window, using address lists as counters:

```
Attempt 1  →  added to ab-ssh-stage1  (1-minute clock starts)
Attempt 2  →  already in stage1 → added to ab-ssh-stage2
Attempt 3  →  already in stage2 → added to ab-banned (1-day ban)
```

Same logic applies to Winbox on port 8291.
The `add-src-to-address-list` action is non-terminal — the packet keeps moving through the chain, so all three stage rules can fire in sequence for the same packet.

---

### Useful commands

```
# See all currently banned IPs
/ip firewall address-list print where list=ab-banned

# Unban a specific IP
/ip firewall address-list remove [find list=ab-banned address=1.2.3.4]

# Add a trusted IP to the whitelist permanently
/ip firewall address-list add list=ab-whitelist address=1.2.3.4 comment="home"

# Watch bans happen in real time
/log print follow where message~"AB-"

# See how many IPs are currently banned
:put [:len [/ip firewall address-list find list=ab-banned]]
```

---

### Settings (edit at the top of the file before importing)

| Variable | Default | Description |
|----------|---------|-------------|
| `ABBanTime` | `1d` | How long a banned IP stays in the list |
| `ABStageTime` | `1m` | Time window for counting brute-force attempts |
| `ABScanPSD` | `21` | PSD weight threshold to trigger a scan ban |

---

## `baseline.rsc` — Minimum Firewall Every Router Needs

Sets up the essential firewall rules before the router goes online.
Covers four areas: INPUT chain, FORWARD chain, NAT, and service hardening.

> [!TIP]
> Import this right after `lan-wan.rsc`. If you also use `port-knocking.rsc`, import baseline **first** so the established/related accept rules sit above the knock rules.

```
/import file-name=baseline.rsc
```

### What it configures

**INPUT chain** (protects the router itself):

| # | Rule | Why |
|---|------|-----|
| 1 | Accept established, related | Never cut an already-open session |
| 2 | Drop invalid | Discard broken or malformed packets |
| 3 | Accept ICMP (max 50/5 s) | Allow ping and traceroute, rate-limited |
| 4 | Drop excess ICMP | Prevent ping flood |
| 5 | Accept from LAN | Trust the local network |
| 6 | Drop everything from WAN | Nothing from internet reaches the router |

**FORWARD chain** (protects traffic routed through the router):

| # | Rule | Why |
|---|------|-----|
| 1 | FastTrack established, related | Hardware offload for performance |
| 2 | Accept established, related | Let open sessions keep flowing |
| 3 | Drop invalid | Drop malformed forwarded packets |

**NAT:** `srcnat masquerade` on `ether1` so LAN clients reach the internet.

**Service hardening:**
- Disables: `telnet`, `ftp`, `www`, `api`, `api-ssl`
- Restricts SSH and Winbox to `192.168.0.0/16` (LAN only)
- Disables neighbor discovery on WAN
- Disables bandwidth test server

---

### Recommended import order

```
1. /import file-name=lan-wan.rsc       ← sets up LAN interface list
2. /import file-name=baseline.rsc      ← applies firewall baseline
3. /import file-name=port-knocking.rsc ← adds knock rules on top
```

---

## `port-knocking.rsc` — SSH / Winbox Port Knocking

Closes **SSH (22)** and **Winbox (8291)** to everyone by default.
Access is only granted after hitting **3 secret ports in the right order** within a 10-second window.

Ports are **randomly generated** on install and can rotate automatically every week.

### How it works

```
You →  knock port A  →  stage1 (10 s to continue)
You →  knock port B  →  stage2 (10 s to continue)
You →  knock port C  →  knock-allowed (1 hour of access)
```

While your IP is in `knock-allowed`, SSH and Winbox accept it normally.
Everyone else gets dropped before they even see the port is open.

---

### Installation

> [!WARNING]
> If you are connected remotely, run this first or you will lock yourself out:
> ```
> /ip firewall address-list add list=knock-allowed address=YOUR_IP timeout=2h
> ```

**Optional: edit these variables at the top of the file before importing:**

| Variable | Default | Description |
|----------|---------|-------------|
| `PKMgmtPorts` | `22,8291` | Ports to protect (SSH, Winbox) |
| `PKStepTimeout` | `10s` | Time window between each knock |
| `PKAllowTimeout` | `1h` | How long access lasts after a successful sequence |

**Import the script:**
```
/import file-name=port-knocking.rsc
```

**Check the generated sequence:**
```
/log print where message~"Port knocking"
```

Output example: `Port knocking new sequence: 7412 -> 23891 -> 51037`
Write those numbers down — you need them to get in.

---

### Knocking from your machine

**Linux / macOS**
```bash
for p in 7412 23891 51037; do nc -z -w1 ROUTER_IP $p; done
ssh admin@ROUTER_IP
```

**Windows (PowerShell)**
```powershell
foreach ($p in 7412,23891,51037) {
  Test-NetConnection ROUTER_IP -Port $p -WarningAction SilentlyContinue | Out-Null
}
```

**Verify your IP was allowed:**
```
/ip firewall address-list print where list=knock-allowed
```

---

### Rotating the ports

| Method | Command |
|--------|---------|
| Manual | `/system script run pk-rotate` then check the log |
| Weekly (auto) | `/system scheduler enable pk-rotate-weekly` |

> [!NOTE]
> If you enable automatic rotation, make sure you have a way to see the log after each rotation (Telegram bot, email, Netwatch script). If you don't know the new ports you can't connect from outside.

---

### Uninstall

```
/ip firewall filter remove [find comment~"^PK-"]
/system script remove [find name="pk-rotate"]
/system scheduler remove [find name="pk-rotate-weekly"]
/ip firewall address-list remove [find list~"^knock-"]
```

---

### Design notes

- Rules are inserted at position 0 (`place-before=0`) so no existing `accept` rule can jump ahead of them.
- The script is **idempotent**: re-importing it removes the previous installation first, then rebuilds cleanly.
- Knocking is required from LAN too by default. To skip LAN, add an `accept` rule for your local subnet on the management ports before the PK rules.
- Port knocking adds a layer of obscurity — it does **not** replace strong passwords, SSH keys, or disabling unused services (`/ip service`).

---

## `nat.rsc` — SNAT and DNAT

| Type | Chain | Action | Example |
|------|-------|--------|---------|
| SNAT | `srcnat` | `masquerade` / `src-nat` | LAN → internet through the WAN IP |
| DNAT | `dstnat` | `dst-nat` | WAN 80,443 → 192.168.10.10 |
| DNAT | `dstnat` | `dst-nat` + `to-ports` | WAN 2222 → 192.168.10.20:22 |

Edit the variables at the top (interface, LAN and servers), then `/import file-name=nat.rsc`. Rules are tagged `NT-` so it is safe to re-import. Linux equivalent: [`linux/firewall/`](../../linux/firewall/).
