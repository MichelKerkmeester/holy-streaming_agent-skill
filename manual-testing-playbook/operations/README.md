---
title: "HolyArrs NAS Playbook: Operations"
description: "Scenarios for day-to-day status, faults and the operator's to-do list."
trigger_phrases:
  - "holyarrs nas operations scenarios"
---

# Operations Scenarios

> Scenarios for day-to-day status, faults and the operator's to-do list.

---

## 1. OVERVIEW

Each file is one scenario: its prompt, its pass rule and how to run it. The scenario index and the run order live in [`../manual-testing-playbook.md`](../manual-testing-playbook.md).

---

## 2. CONTENTS

| Scenario | What it checks | Effect on the NAS |
| --- | --- | --- |
| [OPS-001](./status-with-ssh-closed.md) | Reports what the LAN shows and asks the operator to reopen SSH, never for the password | Read-only |
| [OPS-002](./stack-down-after-restart.md) | Diagnoses before fixing, and tells a DSM restart race apart from a VPN key failure | Changes the NAS |
| [OPS-003](./send-the-to-do-list.md) | Lists the open items and pending decisions from the history file, not from memory | Read-only |

---

## 3. RELATED RESOURCES

| Resource | What it is |
| --- | --- |
| [`../README.md`](../README.md) | The playbook folder and its other categories |
