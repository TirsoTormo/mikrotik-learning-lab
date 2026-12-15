<!-- Banner -->
<div align="center">

```
███╗   ███╗ ██╗██╗  ██╗██████╗  ██████╗ ████████╗██╗██╗  ██╗
████╗ ████║ ██║██║ ██╔╝██╔══██╗██╔═══██╗╚══██╔══╝██║██║ ██╔╝
██╔████╔██║ ██║█████╔╝ ██████╔╝██║   ██║   ██║   ██║█████╔╝ 
██║╚██╔╝██║ ██║██╔═██╗ ██╔══██╗██║   ██║   ██║   ██║██╔═██╗ 
██║ ╚═╝ ██║ ██║██║  ██╗██║  ██║╚██████╔╝   ██║   ██║██║  ██╗
╚═╝     ╚═╝ ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝    ╚═╝   ╚═╝╚═╝  ╚═╝
              Networking Lab
```

![RouterOS](https://img.shields.io/badge/RouterOS-v7-cc0000?style=flat-square&logo=mikrotik&logoColor=white)
![Scripts](https://img.shields.io/badge/scripts-10-0075be?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-green?style=flat-square)

Personal collection of code and scripts I write while learning networking: **MikroTik RouterOS** and **Linux**.
Includes firewall tables for **SNAT** and **DNAT** on both. Scripts are idempotent where possible.

</div>

---

## Scripts

| Script | Folder | What it does |
|--------|--------|--------------|
| `lan-wan.rsc` | [`mikrotik/networking/`](mikrotik/networking/) | Bootstraps a router with LAN, DHCP, NAT and DNS |
| `static-leases.rsc` | [`mikrotik/networking/`](mikrotik/networking/) | Assigns fixed IPs to devices by MAC address |
| `dns-block.rsc` | [`mikrotik/networking/`](mikrotik/networking/) | Blocks ads and tracking domains at DNS level |
| `ddns-update.rsc` | [`mikrotik/networking/`](mikrotik/networking/) | Updates DuckDNS when the WAN IP changes |
| `baseline.rsc` | [`mikrotik/firewall/`](mikrotik/firewall/) | Minimum firewall every router needs |
| `auto-ban.rsc` | [`mikrotik/firewall/`](mikrotik/firewall/) | Auto-bans port scanners and brute force |
| `port-knocking.rsc` | [`mikrotik/firewall/`](mikrotik/firewall/) | Hides SSH & Winbox behind a knock sequence |
| `nat.rsc` | [`mikrotik/firewall/`](mikrotik/firewall/) | SNAT + DNAT (port forwarding) on RouterOS |
| `nat.nft` | [`linux/firewall/`](linux/firewall/) | SNAT + DNAT with nftables |
| `nat-iptables.sh` | [`linux/firewall/`](linux/firewall/) | SNAT + DNAT with iptables |

---

## Folder structure

```
networking-lab/
├── mikrotik/
│   ├── firewall/
│   ├── networking/
│   └── mikrotik-scripts.skill   ← installable skill package
├── linux/
│   └── firewall/                ← nftables / iptables NAT
└── .claude/skills/mikrotik.md   ← Claude Code skill (RouterOS)
```

---

## Claude Skill

The `.claude/skills/mikrotik.md` file is a **Claude Code skill** that gives Claude deep knowledge of RouterOS scripting — firewall, VPN, QoS, VLANs, DHCP, automation, and more.

To install the packaged version:
```
claude plugin install mikrotik/mikrotik-scripts.skill
```

---

## Notes

- Scripts target **RouterOS v7**. Notes for v6 differences are inline where relevant.
- Inline comments are in Spanish; all documentation here is in English.
- More scripts will be added as new topics are learned.
