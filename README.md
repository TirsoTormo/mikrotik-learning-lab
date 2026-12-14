<!-- Banner -->
<div align="center">

```
███╗   ███╗ ██╗██╗  ██╗██████╗  ██████╗ ████████╗██╗██╗  ██╗
████╗ ████║ ██║██║ ██╔╝██╔══██╗██╔═══██╗╚══██╔══╝██║██║ ██╔╝
██╔████╔██║ ██║█████╔╝ ██████╔╝██║   ██║   ██║   ██║█████╔╝ 
██║╚██╔╝██║ ██║██╔═██╗ ██╔══██╗██║   ██║   ██║   ██║██╔═██╗ 
██║ ╚═╝ ██║ ██║██║  ██╗██║  ██║╚██████╔╝   ██║   ██║██║  ██╗
╚═╝     ╚═╝ ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝    ╚═╝   ╚═╝╚═╝  ╚═╝
              RouterOS Learning Lab
```

![RouterOS](https://img.shields.io/badge/RouterOS-v7-cc0000?style=flat-square&logo=mikrotik&logoColor=white)
![Scripts](https://img.shields.io/badge/scripts-7-0075be?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-green?style=flat-square)

Personal collection of RouterOS scripts built while learning MikroTik.
Every script is **idempotent** — safe to import multiple times.

</div>

---

## Scripts

| Script | Folder | What it does |
|--------|--------|--------------|
| `lan-wan.rsc` | [`networking/`](networking/) | Bootstraps a router with LAN, DHCP, NAT and DNS |
| `static-leases.rsc` | [`networking/`](networking/) | Assigns fixed IPs to devices by MAC address |
| `dns-block.rsc` | [`networking/`](networking/) | Blocks ads and tracking domains at DNS level |
| `ddns-update.rsc` | [`networking/`](networking/) | Updates DuckDNS when the WAN IP changes |
| `baseline.rsc` | [`firewall/`](firewall/) | Minimum firewall every router needs (INPUT, FORWARD, hardening) |
| `auto-ban.rsc` | [`firewall/`](firewall/) | Auto-bans port scanners (PSD) and SSH/Winbox brute force |
| `port-knocking.rsc` | [`firewall/`](firewall/) | Hides SSH & Winbox behind a 3-port knock sequence |

---

## Folder structure

```
mikrotik-learning-lab/
├── firewall/
│   ├── port-knocking.rsc
│   └── README.md
├── networking/
│   ├── lan-wan.rsc
│   └── README.md
├── .claude/
│   └── skills/
│       └── mikrotik.md      ← Claude Code skill (RouterOS scripting)
└── mikrotik-scripts.skill   ← installable skill package
```

---

## Claude Skill

The `.claude/skills/mikrotik.md` file is a **Claude Code skill** that gives Claude deep knowledge of RouterOS scripting — firewall, VPN, QoS, VLANs, DHCP, automation, and more.

To install the packaged version:
```
claude plugin install mikrotik-scripts.skill
```

---

## Notes

- Scripts target **RouterOS v7**. Notes for v6 differences are inline where relevant.
- Inline comments are in Spanish; all documentation here is in English.
- More scripts will be added as new topics are learned.
