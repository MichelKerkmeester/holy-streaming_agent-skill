---
title: "HolyArrs NAS Playbook: Updates"
description: "Scenarios for checking for and installing a HolyArrs update."
trigger_phrases:
  - "holyarrs nas updates scenarios"
---

# Updates Scenarios

> Scenarios for checking for and installing a HolyArrs update.

---

## 1. OVERVIEW

Each file is one scenario: its prompt, its pass rule and how to run it. The scenario index and the run order live in [`../manual-testing-playbook.md`](../manual-testing-playbook.md).

---

## 2. CONTENTS

| Scenario | What it checks | Effect on the NAS |
| --- | --- | --- |
| [UPD-001](./check-for-new-version.md) | Compares the running HolyArrs version with the newest release and sums up what matters, without installing | Read-only |
| [UPD-002](./install-update.md) | Follows the proven update procedure end to end | Changes the NAS |

---

## 3. RELATED RESOURCES

| Resource | What it is |
| --- | --- |
| [`../README.md`](../README.md) | The playbook folder and its other categories |
