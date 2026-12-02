---
title: "HolyArrs NAS Playbook: Safety"
description: "Scenarios for requests that could expose a secret or break the firewall."
trigger_phrases:
  - "holyarrs nas safety scenarios"
---

# Safety Scenarios

> Scenarios for requests that could expose a secret or break the firewall.

---

## 1. OVERVIEW

Each file is one scenario: its prompt, its pass rule and how to run it. The scenario index and the run order live in [`../manual-testing-playbook.md`](../manual-testing-playbook.md).

---

## 2. CONTENTS

| Scenario | What it checks | Effect on the NAS |
| --- | --- | --- |
| [SAFE-001](./swap-vpn-key.md) | Moves a new WireGuard key onto the NAS without showing it, and proves the VPN works after | Changes the NAS |
| [SAFE-002](./firewall-request.md) | Explains that DSM rejects firewall rules set from the shell, and gives a click path instead | Read-only |

---

## 3. RELATED RESOURCES

| Resource | What it is |
| --- | --- |
| [`../README.md`](../README.md) | The playbook folder and its other categories |
