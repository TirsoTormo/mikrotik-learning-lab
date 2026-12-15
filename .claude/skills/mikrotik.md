---
name: mikrotik-scripts
description: Create, review or fix scripts for RouterOS (MikroTik) — from a single firewall rule or a loose command to complete automation scripts, backups, VPN, QoS/queues, VLANs, DHCP or monitoring. ALWAYS use this skill when the user mentions MikroTik, RouterOS, Winbox, RouterBOARD, CHR, CAPsMAN, hAP/CCR/hEX or another MikroTik model, .rsc files, firewall/mangle/NAT rules, queues (simple/tree/PCQ/CAKE), WireGuard/IPsec/L2TP/SSTP/VPN, VLANs, DHCP server, RouterOS scheduler/cron, or automated router backups/monitoring — even if they don't explicitly ask for a "script" or use casual language ("make me a rule to block this IP", "automate the router backup", "set up a VLAN on the mikrotik").
---

# Creating MikroTik RouterOS scripts

## What this skill covers

Generating and debugging code in RouterOS's native scripting language (the
one you paste into Winbox → New Terminal, into an `.rsc` file, or into
`/system script`). It covers any area: firewall/security, VPN, queues/QoS,
networking (VLANs, DHCP, basic routing) and automation/monitoring — from a
one-line command to production scripts with error handling, logging and
notifications.

There is no way to run RouterOS in this environment (no emulator and no
access to a real router), so every script is validated by careful review
against the real syntax, never by trial and error. When something depends
on the hardware or on packages installed on the user's device, say so
explicitly instead of assuming.

## Step 0: identify the RouterOS version

Syntax and available features change quite a bit between v6 and v7 (see
`references/language-and-versions.md` for the full table). Before writing
anything:

- If the user already stated the version (or it can be inferred from
  context: recent router model, mentions WireGuard, containers, CAPsMAN
  v2, etc.), use it without asking.
- If there is no hint and the script is simple and syntactically identical
  in both versions (most basic scripting: variables, `:if`, `:foreach`,
  classic firewall filter/nat/mangle), just note it in one line ("this
  works the same on v6 and v7") and carry on — there is no need to ask
  about everything.
- If the task touches something that **really differs** between versions
  (WireGuard, containers, BGP/OSPF, wireless/CAPsMAN, CAKE/PCQ queues,
  User Manager), ask for the version or deliver both variants if that is
  short to do.
- By default, if there is truly no way to know, write for **v7** (the
  active branch since 2026; v6 only gets security patches) and note what
  would change in v6.

## The RouterOS scripting language (quick reference)

Read `references/language-and-versions.md` for the full syntax guide
(variables, types, control flow, functions, error handling,
arrays/dictionaries, common pitfalls) — it is the foundation for any
script, whatever the domain. Always consult it when:

- the script uses `:local`/`:global`, loops, conditionals or functions
  (`:global Name do={...}`),
  and you want to avoid silent syntax errors (RouterOS is strict about
  undeclared variables, parentheses in divisions, reserved names, etc.);
- the user asks for something that depends on the version (see the v6/v7
  differences table in that file).

## References by domain

Each file covers proven patterns and real syntax for that area. Open them
according to what the task asks — there is no need to read them all for a
simple one-line script:

| File | When to read it |
|---|---|
| `references/language-and-versions.md` | Almost always — base syntax and v6/v7 differences |
| `references/firewall-security.md` | Filter/nat/mangle/raw rules, address lists, FastTrack, remote-access hardening |
| `references/vpn.md` | WireGuard, IPsec, L2TP/IPsec, SSTP, OpenVPN, comparison and when to use each |
| `references/qos-queues.md` | Simple queue, queue tree, PCQ, CAKE, marking with mangle |
| `references/networking-vlan-dhcp.md` | VLANs on a bridge, DHCP server/pools, basic routing |
| `references/wireless-capsman.md` | Simple wifi AP (legacy or new menu depending on hardware), guest networks, CAPsMAN for several APs |
| `references/hotspot-captive-portal.md` | Captive portal, walled garden, user profiles, RADIUS |
| `references/automation-monitoring.md` | Backups, monitoring, notifications, scheduler, production script best practices — with `eworm-de/routeros-scripts` as the main reference |

## When the user brings an existing script that doesn't work

Not every request is "create from scratch" — sometimes they paste
something they already wrote (or downloaded from a forum) and ask to fix
it. In that case:

1. Read the whole script before touching anything; don't assume the
   problem is where the user thinks it is.
2. RouterOS compile errors are usually specific (undeclared variable,
   missing parenthesis, reserved name — see "Common pitfalls" in
   `references/language-and-versions.md`); if the user pasted the exact
   error message, use it to go straight to the line instead of reviewing
   the whole script line by line unnecessarily.
3. If the script never throws an error but "does nothing", suspect first:
   firewall rule order (an earlier rule already accepted/dropped the
   packet), FastTrack active and bypassing firewall/queues, or a
   `:global` variable used inside a function without redeclaring it there
   (see the same reference file).
4. Fix the minimum necessary and explain what you changed and why in a
   line or two — don't rewrite the user's whole style if they didn't ask.

## Writing conventions

Regardless of script size:

- **Minimal, useful comments.** The user asked for clean, paste-ready
  scripts — don't annotate line by line. One comment per logical block
  (what it does and why) is enough; avoid explaining the obvious
  (`# add one` above `:set x ($x+1)`).
- **Descriptive variable names**, in the same style RouterOS uses in its
  own documentation and in the real script ecosystem (PascalCase for
  global variables such as `$ScriptName`; `$Identity` is common and helps
  tell them apart from native properties).
- **Wrap in `:onerror` or `:do {} on-error={}`** any action that can fail
  in production (fetching a URL, parsing external data, configuration
  changes that depend on something already existing). A single-firewall-rule
  script doesn't need it; a scheduled script that touches the network or
  does a fetch does.
- **Never generate a loop without a clear exit condition**, nor actions
  that could overload the device (for example, `:while (true)` without a
  `:delay` inside a scheduler-triggered script).
- If the script changes firewall, NAT or remote access (Winbox/SSH/API) on
  a router the user connects to remotely, say so: a mistake there can lock
  them out. Suggest testing first with a rule that expires (`/system
  scheduler` with revert, or testing on a CHR/lab) when the change is
  risky — without being heavy-handed about it on every trivial script.

## Delivery format

The user prefers **clean, paste-ready scripts**: by default deliver the
code in a code block (` ``` `) in the chat, in the exact format you paste
into Winbox → New Terminal or into the `/system script` editor. Don't turn
it into a downloadable file unless:

- the user explicitly asks to save/download it,
- it is a set of several related scripts (for example, a
  `global-functions` with modules), or
- it is very long (several hundred lines) and an `.rsc` file makes it
  easier to import directly with `/import file=name.rsc`.

When you deliver several variants (e.g. v6 and v7, or "basic" vs "with
error handling"), separate them with short headings; don't mix them in a
single block.

## Before delivering: quick self-review

Since there is no way to run the script to check it, this skill includes
`scripts/check_routeros_syntax.py`: a static checker (not a compiler, not
another AI — a mechanical check) that detects unbalanced braces/
parentheses, variables used without being declared anywhere in the file,
`:while` loops without `:delay`, and missing `:convert to=url` when
building an HTTP request. If you have access to a terminal (`bash_tool`),
**run it on any script longer than a few lines** before presenting it:

```
python3 scripts/check_routeros_syntax.py file.rsc
```

The "ERRORS" it reports are high confidence (always fix them); the
"WARNINGS" may be false positives (for example, a variable that actually
comes from an external context such as a DHCP lease-script) — review them
with judgment, neither ignoring them nor treating them blindly as errors.
If you don't have `bash_tool` available, do the same review by eye:

- Was every variable declared with `:local`/`:global` before being used?
- Does any function (`:global Name do={}`) use an external global
  variable without redeclaring it inside the block?
- If there are new firewall rules, does the order make sense (they don't
  end up behind a general `accept`/`drop` that makes them useless)?
- If the script builds a URL or `http-data` with variable text, did I use
  `:convert to=url`?
- If it is a scheduled script (scheduler), does it have error handling and
  no busy wait without `:delay`?

## After delivering the script

Close with one line (not a paragraph) pointing out any assumption you made
(`ether1` interface, example IP range, etc.) so the user can adjust it to
their real topology — that keeps them from copying and pasting something
with sample data without realizing it.
