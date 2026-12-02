---
title: "HolyArrs NAS History and Open Items"
description: "Dated timeline of every change to the NAS media setup since the HolyArrs install, the decisions behind them, and the open items and pending decisions that belong to the operator."
trigger_phrases:
  - "holyarrs to do list"
  - "what is still open on the nas"
  - "what changed on the nas"
  - "holyarrs history"
importance_tier: normal
contextType: general
version: 1.0.0.0
---

# HolyArrs NAS History and Open Items

Append to the timeline after every session that changes the NAS. Tick or remove an open item only on evidence or the operator's word.

---

## 1. OVERVIEW

### Purpose

Holds the decisions already made, so they stay made, and the to-do list that belongs to the operator.

### When to Use

Read at the start of a session to know what is pending. Send the open items when the operator asks for "the to-do list".

---

## 2. OPEN ITEMS FOR THE OPERATOR

| # | Item | Then the session does |
|---|---|---|
| 1 | Revoke the old Proton WireGuard config **NAS-NL-819** in the Proton account | Delete `secrets/wireguard_private_key.old-nl819` on the NAS |
| 2 | Set up the DSM firewall (Control Panel, Security, Firewall). DSM reports it enabled, profile `default`. The shell cannot apply rules (error 1103) | On "firewall done", verify that LAN, Plex, HolyArrs, qBittorrent, Home Assistant and SSH still work, and read the rules back |
| 3 | Change the DSM password (treated as exposed since 2026-11-16) | Nothing; the SSH socket uses the new one at the next login |
| 4 | Two-factor sign-in on DSM, and check it on HolyArrs | Verify on `/settings/sign-in` |
| 5 | Save the HolyArrs key kit and the Home Assistant emergency kit in Proton Pass | Nothing |
| 6 | Empty the Mac Trash (it held a downloaded VPN config) | Nothing |
| 7 | Usenet: Eweka plus NZBGeek, best bought around Black Friday (27 Nov) | Install SABnzbd **inside** the VPN project (operator's choice), add it to HolyArrs, and turn on "Remove after import" |

---

## 3. DECISIONS WAITING ON THE OPERATOR

| Decision | Recommendation |
|---|---|
| btrfs snapshots on Volume 1 | Yes |
| Alerts channel for HolyArrs | ntfy |
| Trailers off | The operator's taste |
| New shows: all seasons or latest only | Now all seasons |
| Fill the missing episodes in existing shows (294 counted) | Turn on "Search for missing", or search shows one by one |
| Remove Antivirus Essential and Universal Search (SynoFinder) | Both are optional for a Plex-and-HolyArrs NAS |
| Copy off the NAS (Hyper Backup to USB or cloud) | Yes, at least the settings archives |
| Remove the temporary sudoers file `/etc/sudoers.d/claude-temp` now, or after the items above | Keep it until the firewall, snapshots and alerts are done, then remove it and prove it with `sudo -n true` failing |
| Remove the leftover DSM task `Index` (id 5, fails nightly since Synology Drive was removed) | Remove |

---

## 4. TIMELINE

| Date | Change |
|---|---|
| 2026-11-16 | HolyArrs 1.1.4 installed in Docker. Library adopted without moving files. Plex linked. qBittorrent added behind gluetun (Proton). Weekly update job and runbook written |
| 2026-11-17 | Volume 2 merged into a mirrored, encrypted Volume 1. Media, Plex and containers moved first and checked file by file. Plex reinstalled on Volume 1 with every count kept |
| 2026-11-17 | Seeding stops at once, and HolyArrs removes finished torrents and their copies |
| 2026-11-17 | HolyArrs moved into gluetun's network (the proxy approach failed, since HolyArrs ignores HTTP_PROXY). The old HolyArrs compose project was retired |
| 2026-11-17 | Power recovery on, QuickConnect off. Firewall attempt rolled back (error 1103). 15 unused packages removed, plus leftovers |
| 2026-11-17 | HolyArrs tuning: free-space warning 50 GB, rename on, subtitles along, search when added, Plex watchlist requests, Count this install off |
| 2026-11-18 | HolyArrs 1.2.0. Four more packages removed. VPN MTU 1320 fix. New Proton key HolyArrs-BE-41. `vpn-check.sh` daily at 05:30 |
| 2026-11-22 | DSM auto-update restart left all three containers stopped (tun not ready at boot). Not noticed until 2026-11-24 |
| 2026-11-24 | `vpn-check.sh` now starts a stopped VPN project. Boot-up task added. HolyArrs 1.3.0. This skill and system created, and the spec track moved into it |
| 2026-11-25 | HolyArrs 1.3.0 -> 1.3.1 (plugin events, plugin developer mode and test versions, an opt-in Cover art changed alert). All checks passed. The pre-update settings archive is now 2.3 GB because it includes HolyArrs's own `backups/` (1.2 GB) and `artwork/` (1 GB) |
| 2026-11-25 | Deleted on request: `settings-pre-1.2.0` (220 MB), `settings-pre-1.3.0` (1.1 GB) and `plex-appdata-2026-11-17.tgz` (860 MB). Kept: weekly settings archives, `settings-pre-1.3.1`, HolyArrs's own backups |
| 2026-11-28 | The skill moved from `sk-holyarrs-nas/` to this folder's root, with one README. Nothing on the NAS changed. Packet `004-skill-at-folder-root` |
| 2026-11-28 | HolyArrs 1.3.1 -> 1.3.6 (manual import, file checks before import, a fix for Sources through Gluetun, a new plugin signing key). YTS is now a built-in site but was not added as a Source. All checks passed. Pre-update archive `settings-pre-1.3.6` is 2.4 GB |
| 2026-11-28 | YTS added as a third Source on request (built-in, movies only, priority 50) |
| 2026-11-29 | YTS removed on request after weighing its downsides: heavily compressed copies, original audio only and closely watched swarms. Do not suggest it again unless the operator asks. Knaben and TorrentsCSV stay the only Sources |
| 2026-11-29 | The skill-root metadata files the move left behind were rebuilt, and the agent router learned about a skill at the system root. Nothing on the NAS changed |
| 2026-11-30 | HolyArrs 1.3.6 -> 1.3.11 (Sources through Gluetun fixed again, seeder counts as trackers see them, an opt-in qBittorrent category move, left off). The whole-project start also recreated gluetun, so qBittorrent came up firewalled; `vpn-check.sh` restarted it and it connected on the new forwarded port 64233. All checks passed. Pre-update archive `settings-pre-1.3.11` is 2.5 GB |
| 2026-11-30 | Deleted on request: `settings-pre-1.3.1` (2.2 GB) and `settings-pre-1.3.6` (2.4 GB). Kept: the four weekly settings archives, `settings-pre-1.3.11`, HolyArrs's own backups. The backups folder went from 9.3 GB to 4.8 GB |
| 2026-12-02 | `README.md` rewritten as a public front page for `holy-streaming-agent-cli-skill`, naming nothing of this network. `specs/` is now tracked by this folder's repository, with `specs/personal/` git-ignored and an empty `specs/system/` track. `AGENTS.md` no longer names the home folder. Nothing committed or pushed, nothing on the NAS changed. Packet `specs/personal/holyarrs/005-external-style-readme` |
| 2026-12-02 | `README.md` now links the HolyArrs and gluetun repositories and has an install guide taken from the HolyArrs README and the gluetun Proton guide, with a placeholder compose file. Nothing on the NAS changed |
| 2026-12-02 | A fresh writer reworded `README.md`, `USER-GUIDE.md` and `specs/personal/README.md` against the Human Voice Rules and the house front pages. Facts, commands and links unchanged, and every validator still reports 0 issues. Nothing on the NAS changed |
| 2026-12-02 | `changelog/v1.0.0.0.md` now says "the Synology NAS" instead of naming the NAS model. Nothing on the NAS changed |
| 2026-12-02 | The `CLAUDE.md` link is gone on the operator's word. Agents read `AGENTS.md` directly, and the README and playbook say so. Nothing on the NAS changed |

Full step-by-step logs are in the spec track: `specs/personal/holyarrs/`. The packet [`003-nas-operations-skill`](../specs/personal/holyarrs/003-nas-operations-skill/) records the post-mirror changes.

---

## 5. SETTLED, DO NOT REOPEN WITHOUT A NEW FACT

- Metadata stays on "HolyArrs server" (operator kept it on the recommendation).
- SABnzbd goes inside the VPN, not beside it.
- qBittorrent already adds public trackers by itself. No tracker list is needed.
- The UGREEN NAS comparison and SSD-versus-HDD questions were answered: the DS224+ stays. A bigger SSD only adds space once both mirror drives are that size.
- Proton's Netherlands P2P servers are fine. The speed limit is the NAS CPU, not the server.
