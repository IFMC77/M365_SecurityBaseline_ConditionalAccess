# M365 Security Baseline (Conditional Access)

> **One-line summary:** A documented, scripted baseline of three Microsoft Entra Conditional Access policies (block legacy authentication, block unexpected countries, require compliant devices), built and tested in report-only mode in a lab tenant.

![Status](https://img.shields.io/badge/status-in%20progress-orange?style=flat-square)
![Type](https://img.shields.io/badge/type-lab%20build-blue?style=flat-square)

**Track:** Systems administration &nbsp;|&nbsp; **Environment:** Lab tenant, based on real-world administration experience (sanitized)

---

## 1. Problem

Small organizations running Microsoft 365 often rely on passwords alone and leave older sign-in methods open. Legacy protocols can't use multifactor authentication, so attackers can bypass it, and sign-ins from unexpected countries or unmanaged devices go unchecked. A small IT team needs a short, safe baseline that closes the biggest gaps without locking anyone out.

## 2. Constraints

- **Budget:** Included licensing only (Conditional Access requires Microsoft Entra ID P1, which Microsoft 365 Business Premium includes).
- **People:** One admin, a small user base.
- **Risk:** A bad policy can lock out every user, including admins. Every change starts in report-only mode with a break-glass exclusion.
- **Compliance:** Healthcare-adjacent environment, so the design favors least exposure and clear documentation.

## 3. Approach

| Decision | Options considered | Why I chose this |
|---|---|---|
| Rollout mode | Enforce immediately / Report-only first | Report-only shows what *would* happen before anyone is blocked |
| Country control | Block a list of bad countries / Allow only expected countries | An allow list is shorter, easier to audit, and blocks unknown countries by default |
| Device control | Require MFA only / Require compliant devices | Compliant-device checks add protection for company data on unmanaged devices |
| Deployment | Click through the portal / Script with Microsoft Graph PowerShell | Scripts are repeatable, reviewable, and show up in version control |
| Lockout protection | Exclude individual admins / Exclude a break-glass group | A group is easier to manage and audit |

## 4. Architecture / Design

![Policy flow diagram](docs/diagrams/diagram.png)

*Add a simple diagram: a user signs in, Conditional Access evaluates (legacy auth? country? device compliant?), and the result is allow, block, or report-only log.*

## 5. Implementation

1. Create a lab tenant and test users, plus a break-glass group.
2. Install Microsoft Graph PowerShell and connect with the least privileges needed.
3. Run [`scripts/Deploy-CABaseline.ps1`](scripts/Deploy-CABaseline.ps1) with `-WhatIf`, then for real in report-only mode.
4. Generate test sign-ins and review the report-only results.
5. Export and sanitize the policies with [`scripts/Export-CAPolicies.ps1`](scripts/Export-CAPolicies.ps1).

Full walkthrough: [`docs/step-by-step.md`](docs/step-by-step.md)

## 6. How to reproduce

**Requirements:** A lab Microsoft Entra tenant with Entra ID P1 or higher, PowerShell 7, and an account allowed to manage Conditional Access.

```powershell
Install-Module Microsoft.Graph.Authentication, Microsoft.Graph.Identity.SignIns -Scope CurrentUser
.\scripts\Deploy-CABaseline.ps1 -BreakGlassGroupId <group-object-id> -WhatIf
```

## 7. Results

*Fill this in with your real lab observations.*

| Policy | Mode | What the report-only logs showed |
|---|---|---|
| CA001 Block legacy authentication | Report-only | [e.g., test legacy sign-in would have been blocked] |
| CA002 Block outside allowed countries | Report-only | [e.g., VPN sign-in from another country flagged] |
| CA003 Require compliant device | Report-only | [e.g., unmanaged browser session flagged] |

## 8. Lessons learned

- **What worked:** [...]
- **What I'd change:** [...]
- **What I'd do next:** [e.g., add MFA-for-admins policy, add pilot groups, add monitoring]

## 9. Sanitization note

This repository uses a lab tenant. All names, IDs, and data are fictional or replaced with placeholders. See [`SANITIZATION_CHECKLIST.md`](SANITIZATION_CHECKLIST.md).

---

*Built by [Ian Canales](https://github.com/IFMC77)*
