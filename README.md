# HolyArrs NAS - Home Media Server Operator

[![GitHub Stars](https://img.shields.io/github/stars/MichelKerkmeester/holy-streaming-agent-cli-skill?style=for-the-badge&logo=github&color=fce566&labelColor=222222)](https://github.com/MichelKerkmeester/holy-streaming-agent-cli-skill/stargazers)
[![License](https://img.shields.io/github/license/MichelKerkmeester/holy-streaming-agent-cli-skill?style=for-the-badge&color=7bd88f&labelColor=222222)](LICENSE)
[![Last Commit](https://img.shields.io/github/last-commit/MichelKerkmeester/holy-streaming-agent-cli-skill?style=for-the-badge&color=5ad4e6&labelColor=222222)](https://github.com/MichelKerkmeester/holy-streaming-agent-cli-skill/commits/main)

> Like it? [Buy me a coffee](https://buymeacoffee.com/michelkerkmeester)

&nbsp;

## 1. 📝 OVERVIEW

**[What you get](#2--what-you-get)** · **[Quick start](#3--quick-start)** · **[Make it yours](#5--make-it-yours)** · **[FAQ](#9--faq)**

A NAS administrator in a folder: any new AI session opened here can check, update and repair your home media server without rediscovering how it was built.

The stack is [HolyArrs](https://github.com/HolyArrs/HolyArrs), qBittorrent and a Proton VPN ([gluetun](https://github.com/qdm12/gluetun)) in Docker on a Synology NAS, with Plex beside them. The skill teaches an agent where everything runs, how the VPN kill switch works, how to update without breaking it and what to check after every change. It asks you only for what only you can give: a decision, a password you type yourself or a click in a page it cannot reach.

Runs in Claude Code, Codex, OpenCode, Pi or any agent CLI that reads `AGENTS.md`

**What's inside**

- **Operator Skill** - `sk-holyarrs-nas` with a router over 9 references, from the system map to the open items
- **Health Check** - one read-only script with 5 LAN checks and 7 NAS-side checks, which never asks for a password
- **Update Procedure** - backup, pull, whole-project start and checks, proven on two HolyArrs updates
- **VPN Kill Switch** - qBittorrent and HolyArrs share the VPN's network, so they have no internet when it is down
- **Self-Healing Jobs** - a weekly update, a daily VPN check and a VPN check at every boot
- **History and Open Items** - a dated timeline, your to-do list and every settled decision
- **Checks** - a manual testing playbook with 7 scenarios in 3 categories

&nbsp;

## 2. 🎁 WHAT YOU GET

### 🩺 One Command for "Is Everything OK?"

`scripts/health-check.sh` checks the web pages on your network, then over SSH the three containers, the VPN's public IP, the forwarded port, the storage mirror and the Home Assistant VM. It prints one line per check, never asks for a password and exits 0 only when every check passes.

### ⬆️ Updates That Leave the VPN Working

The update procedure backs up the HolyArrs settings, pulls the new images and starts the whole VPN project together, then runs the checks. Starting one service on its own is what breaks the shared network, so the skill never does it.

### 🔒 No Download Without the VPN

qBittorrent and HolyArrs run inside gluetun's network. Every internet connection they open leaves through Proton. None can leave when the VPN is down. The health check proves the public IP is not your home IP.

### ⏱️ Recovery Without a Session

Three DSM tasks keep the stack healthy on their own: a weekly update, a daily VPN check and a check at every boot, which restarts the stack after a power cut or a DSM update.

### 🙋 Yes Before Anything Irreversible

An install, a package removal, a DSM update or reboot and a storage change wait for your yes, with the rollback named first. Media files belong to HolyArrs, and no session moves, renames or deletes them by hand.

&nbsp;

## 3. 🚀 QUICK START

### Requirements

| Need | Why |
| --- | --- |
| A Synology NAS with Container Manager (Docker) | Runs gluetun, qBittorrent and HolyArrs |
| Plex Media Server as a DSM package | Plays the library |
| A Proton VPN account with a WireGuard config that allows port forwarding | The kill switch and an open listen port for qBittorrent |
| A Mac on the same network, with SSH access to the NAS | The health check and every NAS-side step |
| Claude Code or another agent CLI that reads `AGENTS.md` | Runs the skill |

### Install the Stack

Skip this step if HolyArrs, qBittorrent and gluetun already run on your NAS. The HolyArrs parts come from the [HolyArrs repository](https://github.com/HolyArrs/HolyArrs#-running-in-two-minutes), the VPN parts from the [gluetun Proton VPN guide](https://github.com/qdm12/gluetun-wiki/blob/main/setup/providers/protonvpn.md).

1. In DSM, install **Container Manager** and **Plex Media Server** from Package Center.
2. In your Proton account, create a WireGuard config for platform GNU/Linux with **NAT-PMP** on and a P2P server. Save the private key in a root-only file on the NAS, such as `/volume1/docker/qbittorrent/secrets/wireguard_private_key`.
3. Create a folder for the project with `config` folders for qBittorrent and HolyArrs, and one media folder that holds both downloads and the library. One shared mount lets imports move files instead of copying them ([Folders guide](https://docs.holyarrs.com/start/folders/)).
4. Save a `docker-compose.yml` in that folder. HolyArrs's own two-minute compose runs it alone. This skill expects HolyArrs and qBittorrent inside gluetun's network, like this (replace every `<...>`):

   ```yaml
   name: qbittorrent
   services:
     gluetun:
       image: qmcgaw/gluetun:latest
       cap_add: [NET_ADMIN]
       devices: [/dev/net/tun:/dev/net/tun]
       environment:
         - VPN_SERVICE_PROVIDER=protonvpn
         - VPN_TYPE=wireguard
         - VPN_PORT_FORWARDING=on
         - PORT_FORWARD_ONLY=on
         - FIREWALL_OUTBOUND_SUBNETS=<your-lan>/24
       secrets: [wireguard_private_key]
       ports:
         - 8080:8080   # qBittorrent
         - 6262:6262   # HolyArrs
     qbittorrent:
       image: lscr.io/linuxserver/qbittorrent:latest
       network_mode: service:gluetun
       environment: [PUID=<uid>, PGID=<gid>, TZ=<your/timezone>]
       volumes: [<project>/qbittorrent/config:/config, <media>:/data]
     holyarrs:
       image: holyarrs/holyarrs:latest
       network_mode: service:gluetun
       environment: [PUID=<uid>, PGID=<gid>, TZ=<your/timezone>]
       volumes: [<project>/holyarrs/config:/config, <media>:/data]
   secrets:
     wireguard_private_key:
       file: <project>/qbittorrent/secrets/wireguard_private_key
   ```

   The full version, with health checks, the port-sync command and restart rules, is [`assets/nas-snapshot/docker-compose.yml`](assets/nas-snapshot/docker-compose.yml).

5. Start the whole project from that folder, never one service on its own:

   ```bash
   docker compose up -d
   ```

6. Open `http://<nas-ip>:6262` and create the owner account right away. HolyArrs has no default password, so whoever opens it first becomes the owner. Its setup then asks for your folders, a downloader and a Source ([First run guide](https://docs.holyarrs.com/start/first-run/)).
7. In HolyArrs, open **Settings > Backups** and choose **Download key kit**. Backups do not include `holyarrs.key`. Without it, a restore cannot read your saved passwords ([Backups guide](https://docs.holyarrs.com/run/backups/)).
8. Connect Plex in HolyArrs under **Media servers**, so new titles reach your library.

### Clone the Repository

```bash
git clone https://github.com/MichelKerkmeester/holy-streaming-agent-cli-skill.git
cd holy-streaming-agent-cli-skill
```

### Replace the Examples First

The files describe one example setup. Change its addresses, paths and history to yours before the first session, as listed in [Make It Yours](#5--make-it-yours).

### Verify the Setup

Run the health check from this folder. It needs no password and changes nothing.

```bash
bash scripts/health-check.sh
```

Every line should read `ok`. A `skip nas-side` line means the SSH socket is closed: type `! ssh -fN nas` in Claude Code and enter your DSM password, which opens it for 4 hours.

### First Use

Open your agent in this folder and say what you want:

- `status` runs the health check and reports in plain words
- `check for new holyarrs update` compares the running version with the newest release and installs nothing
- `update` runs the update procedure and reports the checks after it
- `send the to-do list` lists the open items and pending decisions

&nbsp;

## 4. 🗺️ HOW IT WORKS

Three building blocks carry a request from words to a verified change:

1. **Orientation** loads the system map and the one topic reference the request needs
2. **Live checks** read the NAS itself, because the NAS is the truth and the references are a dated snapshot
3. **Change and record** back up, act, verify with the health check and write the change down

```text
                         YOUR REQUEST
                              │
                              ▼
          ┌──────────────────────────────────────┐
          │           AGENTS.md + SKILL          │
          │                                      │
          │  boundaries and the yes-rules        │
          │  system map always                   │
          │  router adds at most two topics      │
          └───────────────────┬──────────────────┘
                              │
                              ▼
          ┌──────────────────────────────────────┐
          │             LIVE CHECKS              │
          │                                      │
          │  ssh nas socket, or ask for it       │
          │  health check, container errors      │
          │  open items before any change        │
          └───────────────────┬──────────────────┘
                              │
                              ▼
          ┌──────────────────────────────────────┐
          │          CHANGE AND VERIFY           │
          │                                      │
          │  backup first, rollback named        │
          │  your yes where needed               │
          │  health check again after            │
          └───────────────────┬──────────────────┘
                              │
                              ▼
          ┌──────────────────────────────────────┐
          │                RECORD                │
          │                                      │
          │  history line, references, snapshot  │
          │  plain-language reply                │
          └───────────────────┬──────────────────┘
                              │
                              ▼
                       VERIFIED CHANGE
```

### What Runs on the NAS

| Part | Where | Role |
| --- | --- | --- |
| gluetun | Docker, project `qbittorrent` | Proton VPN over WireGuard with port forwarding, and the network the next two share |
| qBittorrent | Docker, inside gluetun | Downloads, port 8080 |
| HolyArrs | Docker, inside gluetun | Finds, sends, imports and renames, tells Plex, port 6262 |
| Plex | DSM package | Plays the library, port 32400 |
| Home Assistant | Virtual machine | Runs beside the stack and is only checked for "running" here |

### Smart Router

The skill's router scores a request against 8 intents and loads the system map plus at most two topic references.

| Intent | Reference | Typical request |
| --- | --- | --- |
| Access | `access.md` | "how do I reach DSM", any first NAS command |
| Updates | `updates.md` | "check for new holyarrs update", "update" |
| VPN | `vpn-and-privacy.md` | "is the vpn working", "I have a new vpn config" |
| Automation | `automation.md` | "what runs on its own", "change the weekly job" |
| Settings | `holyarrs-settings.md` | "turn on subtitles", "why is seeding off" |
| Backups | `backups-and-restore.md` | "restore a backup" |
| Troubleshoot | `troubleshooting.md` | "holyarrs doesn't load", "qbittorrent is firewalled" |
| History | `history-and-open-items.md` | "send the to-do list", "what did we decide" |

A request about Home Assistant devices, the router or a TV matches nothing and gets a plain "out of scope".

### The Live NAS Wins

When the NAS and a reference disagree, the session trusts the NAS and corrects the reference.

&nbsp;

## 5. 🧩 MAKE IT YOURS

| What | Where | Change it to |
| --- | --- | --- |
| NAS and Home Assistant addresses | `NAS_IP` and `HA_URL` in `scripts/health-check.sh` | Your NAS and Home Assistant addresses |
| The NAS itself | "Who You Are" and the Aside subnet in `AGENTS.md`, and `references/system-map.md` | Your NAS name, model, address and network |
| SSH access | A `Host nas` entry in your `~/.ssh/config`, described in `references/access.md` | Your NAS address, SSH port and DSM user |
| Compose file | `assets/nas-snapshot/docker-compose.yml` | Your LAN subnet, bind address and volume paths |
| Scheduled scripts | `assets/nas-snapshot/update.sh` and `vpn-check.sh` | Your project, log and backup paths |
| History | `references/history-and-open-items.md` | A fresh timeline that starts with your setup |
| Operator guide | `USER-GUIDE.md` | Your own steps in DSM, HolyArrs and Plex |

Then ask the agent for `status`. Every line of the health check should read `ok` before you ask for an update.

&nbsp;

## 6. 🛡️ SAFETY RULES

- Everything stays on your network. The skill never adds a port forward, reverse proxy or QuickConnect rule.
- A change that could break the VPN waits until the session can prove the public IP is not your home IP.
- Passwords, tokens and keys are never printed, stored or pasted into chat. You type passwords. The WireGuard key moves file to file on the NAS.
- An install, a package removal, a DSM update or reboot and a storage change wait for your yes, with the rollback named first.
- No session moves, renames or deletes a media file by hand.
- Your name, email, DSM username and home IP stay out of requests to outside services.

&nbsp;

## 7. 🧪 BENCHMARKS AND CHECKS

| Check | What it proves |
| --- | --- |
| `bash scripts/health-check.sh` | 5 LAN pages answer, then the containers, VPN IP, forwarded port, storage mirror and VM. Exit 0 only when all pass |
| [Manual testing playbook](manual-testing-playbook/manual-testing-playbook.md) | 7 scenarios in 3 categories: updates, operations and safety. A run is saved under `benchmark/reports/` |
| Package checks | The skill passes `validate_skill_package.py --strict` and the playbook validator from the Skilled framework, run on a copy of this folder named `sk-holyarrs-nas` |

&nbsp;

## 8. 🗂️ REPOSITORY STRUCTURE

```text
.
├── .gitignore                       keeps context/ and specs/personal/ local
├── LICENSE                          MIT
├── AGENTS.md                        CLI entry point, boundaries, change protocol, loading order
├── README.md                        this front page
├── USER-GUIDE.md                    your own guide
├── context/                         files you want a session to read, kept local
├── SKILL.md                         workflow, rules, success criteria
├── ROUTER.md                        8 intents to 9 references
├── graph-metadata.json              the skill's identity for the skill advisor
├── leaf-manifest*.json, leaf-aliases.json   the generated list of loadable files
├── references/                      9 operating docs
├── assets/nas-snapshot/             compose file, update.sh, vpn-check.sh
├── scripts/health-check.sh          the read-only health check
├── changelog/                       release notes
├── manual-testing-playbook/         7 scenarios in 3 category folders
├── benchmark/                       run reports
└── specs/
    ├── system/                      spec folders for the system itself
    └── personal/                    your own spec folders, kept local
```

`AGENTS.md` is the entry point. `references/system-map.md` loads in every session. `history-and-open-items.md` loads before any change. The `sk-holyarrs-nas` skill sits at this folder's root, so this README is also the skill's README. `specs/` and `context/` sit beside the skill and are not part of it.

&nbsp;

## 9. ❓ FAQ

### Does the session need my DSM password?

No. When SSH is closed it asks you to type `! ssh -fN nas` yourself. The password never appears in chat or in a file.

### Will it install updates on its own?

HolyArrs never installs updates by itself. A session installs one only when you ask. The weekly DSM task updates the images and checks the VPN after.

### What happens after a power cut or a DSM restart?

The boot task waits for the VPN driver, starts the stack and checks the VPN, so the stack comes back without a session.

### Can a session delete or move my films?

No. HolyArrs owns the media folders. No session touches them by hand.

### What stays on my machine?

`context/` and `specs/personal/` are git-ignored. Your addresses live in the files listed under [Make It Yours](#5--make-it-yours), so check them before you push a fork.

&nbsp;

## 10. 🔧 TROUBLESHOOTING

### SSH says `Permission denied (publickey,password)`

The 4-hour socket expired. Type `! ssh -fN nas` and enter your DSM password.

### HolyArrs and qBittorrent both refuse to load

gluetun is stopped, usually after a DSM restart. The session runs `vpn-check.sh`, which starts the whole project.

### qBittorrent says "firewalled"

Its listen port no longer matches the port Proton forwards. `vpn-check.sh` syncs it and restarts qBittorrent.

### An update fails with `network service:gluetun not found`

One service was started with `--no-deps`. Start the whole project with `docker compose up -d`.

### Plex does not show new titles

Test Plex in HolyArrs under Media servers, then scan the library in Plex. The steps are in `USER-GUIDE.md` section 12.

&nbsp;

## 11. 📚 RELATED DOCUMENTS

**System guides**

- **[→ Agent Bootstrap](AGENTS.md)** - entry point, boundaries, change protocol and loading order
- **[→ User Guide](USER-GUIDE.md)** - your own steps: checks, restarts, rollbacks, backups
- **[→ HolyArrs NAS Skill](SKILL.md)** - workflow, rules and success criteria
- **[→ Router](ROUTER.md)** - intents, resource map and loading levels
- **[→ System Map](references/system-map.md)** - what runs where
- **[→ Access](references/access.md)** - SSH, root, the DSM API, Aside and secrets
- **[→ Updates](references/updates.md)** - checking, installing and rolling back
- **[→ VPN and Privacy](references/vpn-and-privacy.md)** - gluetun, the key, ports and leaks
- **[→ Automation](references/automation.md)** - the DSM tasks and both scripts
- **[→ HolyArrs Settings](references/holyarrs-settings.md)** - current settings and their reasons
- **[→ Backups and Restore](references/backups-and-restore.md)** - what is saved and how to restore it
- **[→ Troubleshooting](references/troubleshooting.md)** - symptom to fix
- **[→ History and Open Items](references/history-and-open-items.md)** - timeline, to-do list, settled decisions
- **[→ Latest Release Notes](changelog/v1.0.0.0.md)** - v1.0.0.0, the first release

**Checks**

- **[→ Manual Testing Playbook](manual-testing-playbook/manual-testing-playbook.md)** - the 7 scenarios and their pass rules
- **[→ Personal Spec Track](specs/personal/README.md)** - where your own spec folders go

**Outside sources**

- **[→ HolyArrs Repository](https://github.com/HolyArrs/HolyArrs)** - the app, its quick start and its manual
- **[→ HolyArrs Releases](https://github.com/HolyArrs/HolyArrs/releases)** - release notes, used to check for updates
- **[→ HolyArrs Docs](https://docs.holyarrs.com)** - official documentation, including [first run](https://docs.holyarrs.com/start/first-run/) and [updates](https://docs.holyarrs.com/run/updates/)
- **[→ gluetun Proton VPN Guide](https://github.com/qdm12/gluetun-wiki/blob/main/setup/providers/protonvpn.md)** - the VPN container's Proton settings and port forwarding
