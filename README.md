# [Project Name]

> **One-line summary:** [What this project does or proves, in one sentence.]

![Status](https://img.shields.io/badge/status-in%20progress-orange?style=flat-square)
![Type](https://img.shields.io/badge/type-lab%20%7C%20case%20study-blue?style=flat-square)

**Track:** [Sysadmin / Consulting / Project management] &nbsp;|&nbsp; **Environment:** [Lab / Sanitized real-world case study]

---

## 1. Problem

[What was broken, missing, risky, or inefficient? Who was affected? Keep it to 3-5 sentences.]

## 2. Constraints

- **Budget:** [e.g., low-cost or free tools only]
- **People:** [e.g., 1 admin, ~15 users]
- **Compliance or security:** [e.g., healthcare-adjacent, must avoid exposing sensitive data]
- **Time:** [e.g., two weeks, after-hours changes only]

## 3. Approach

[What you decided to do and why. Include at least one option you considered and rejected.]

| Decision | Options considered | Why I chose this |
|---|---|---|
| [e.g., Policy scope] | [A, B, C] | [Reason] |

## 4. Architecture / Design

![Diagram](docs/diagrams/diagram.png)

[Short explanation of the diagram. Label systems generically (e.g., "Domain Controller," "Firewall") and remove real IPs and names.]

## 5. Implementation

1. [Step one, with the key command or setting]
2. [Step two]
3. [Step three]

Key files:
- [`scripts/Example-Script.ps1`](scripts/Example-Script.ps1): [what it does]
- [`docs/`](docs/): [what's inside]

## 6. How to reproduce

**Requirements:** [tools, versions, accounts]

```powershell
# Example
git clone https://github.com/IFMC77/[repo-name].git
cd [repo-name]
.\scripts\Example-Script.ps1 -InputPath .\sample-data.csv -WhatIf
```

## 7. Results

| Measure | Before | After |
|---|---|---|
| [e.g., Manual onboarding time] | [30 min] | [5 min] |
| [e.g., Legacy auth sign-ins] | [Allowed] | [Blocked] |

[One or two sentences interpreting the results. Use real numbers where you have them, and say "estimated" where you don't.]

## 8. Lessons learned

- **What worked:** [...]
- **What I'd change:** [...]
- **What I'd do next:** [...]

## 9. Sanitization note

All names, addresses, tenant details, and data in this repository are fictional or generalized. See [`SANITIZATION_CHECKLIST.md`](SANITIZATION_CHECKLIST.md).

---

*Built by [Ian Canales](https://github.com/IFMC77)*
