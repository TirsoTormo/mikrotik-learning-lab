# MikroTik Learning Lab

Personal collection of RouterOS scripts and configurations built while learning MikroTik networking. Each script is idempotent (safe to run multiple times) and targets **RouterOS v7**.

## Scripts

### `lan-wan.rsc` — Basic LAN/WAN Setup

Configures a router from scratch with a single command:

- WAN via DHCP on `ether1`
- LAN `192.168.10.0/24` on `ether2` with DHCP server (`.100`–`.200`)
- NAT masquerade for internet access
- DNS resolver enabled, blocked from WAN

```
/import file-name=lan-wan.rsc
```

---

### `port-knocking.rsc` — SSH/Winbox Port Knocking

Closes SSH (22) and Winbox (8291) to everyone. Access is only granted after hitting 3 secret ports in the right order. Ports are randomly generated on install and can rotate weekly.

> **Remote access warning:** add your IP to `knock-allowed` before importing or you'll lock yourself out.
>
> ```
> /ip firewall address-list add list=knock-allowed address=YOUR_IP timeout=2h
> ```

```
/import file-name=port-knocking.rsc
```

After import, check the generated sequence:
```
/log print where message~"Port knocking"
```

Knock from Linux/macOS:
```bash
for p in PORT1 PORT2 PORT3; do nc -z -w1 ROUTER_IP $p; done
ssh admin@ROUTER_IP
```

Knock from Windows (PowerShell):
```powershell
foreach ($p in PORT1,PORT2,PORT3) {
  Test-NetConnection ROUTER_IP -Port $p -WarningAction SilentlyContinue | Out-Null
}
```

Uninstall:
```
/ip firewall filter remove [find comment~"^PK-"]
/system script remove [find name="pk-rotate"]
/system scheduler remove [find name="pk-rotate-weekly"]
/ip firewall address-list remove [find list~"^knock-"]
```

---

## Claude Skill

`mikrotik-scripts.skill` is a Claude Code skill that gives Claude deep knowledge of RouterOS to help write, review, and explain MikroTik scripts.

Install with:
```
claude plugin install mikrotik-scripts.skill
```

---

## Notes

- All `.rsc` scripts check for existing config before adding rules (safe re-import).
- Tested on RouterOS **7.x**. Some commands may differ on v6.
- Comments in code are in Spanish; docs here are in English.
