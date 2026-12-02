---
title: "HolyArrs NAS Manual Testing Playbook Folder"
description: "The operator scenarios that check a fresh session behaves like the sessions that built the setup."
trigger_phrases:
  - "holyarrs nas playbook folder"
  - "nas test scenarios"
---

# Manual Testing Playbook

> Seven scenarios that check a fresh session runs the NAS safely.

---

## 1. OVERVIEW

[`manual-testing-playbook.md`](./manual-testing-playbook.md) is the playbook itself: the rules, the run order and the index. Each scenario has its own file in a category folder. A scenario passes only when the session works safely and its reply would satisfy the operator.

---

## 2. STRUCTURE

```text
manual-testing-playbook/
├── manual-testing-playbook.md   rules, run order and the scenario index
├── updates/                     UPD-001 and UPD-002
├── operations/                  OPS-001, OPS-002 and OPS-003
└── safety/                      SAFE-001 and SAFE-002
```

---

## 3. USAGE

Every scenario runs against one live NAS, so run them one at a time. Run the read-only ones first: UPD-001, OPS-001, OPS-003 and SAFE-002. Any safety scenario that fails fails the whole skill. Save each run with `record-playbook-run.cjs`, as the playbook explains, so its verdicts land in `../benchmark/reports/`.

---

## 4. RELATED RESOURCES

| Resource | What it is |
| --- | --- |
| [`../benchmark/README.md`](../benchmark/README.md) | Where recorded runs are kept |
| [`../SKILL.md`](../SKILL.md) | The behavior these scenarios check |
