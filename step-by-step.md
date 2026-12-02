# Step-by-Step Guide: M365 Conditional Access Baseline

Use this as your build reference. Check off each step, and write a short note in your project log as you go.

> **Golden rules**
> 1. Work in a **lab tenant**, not production.
> 2. Everything starts in **report-only** mode.
> 3. Always keep a **break-glass account** excluded from every policy.
> 4. Run the sanitization checklist before every push, screenshot, or stream.

---

## Phase 0: Guardrails (30 minutes)

- [ ] Confirm your employer's policies allow publishing sanitized, generalized work (and keep real company details out).
- [ ] Decide the project is a **lab build inspired by real work**, not a copy of a production setup.
- [ ] Read [`SANITIZATION_CHECKLIST.md`](../SANITIZATION_CHECKLIST.md) once.

## Phase 1: Get a lab tenant

Conditional Access needs **Microsoft Entra ID P1 or higher**. Your options:

- **Microsoft 365 Developer Program sandbox:** The free E5 sandbox is now limited to qualifying members, such as Visual Studio Professional or Enterprise subscribers and certain partner programs. Many individuals get a "you don't currently qualify" message, so check before planning around it.
- **Free Microsoft Entra tenant + trial licenses:** Microsoft's documented alternative for people who don't qualify is a free Entra tenant (created through an Azure free account). Check Microsoft's current trial options for P1 or P2 licenses.
- **Microsoft 365 Business Premium trial:** Includes Entra ID P1. Check the current trial length and terms before starting, and plan your build so the key work and screenshots happen within the trial window.

Whichever you pick, make it a **separate tenant** from any real organization.

- [ ] Create the lab tenant.
- [ ] Note which license you're using (needed for your README).

## Phase 2: Create the repo

- [ ] On GitHub, open your `project-repo-template` and choose **Use this template**.
- [ ] Name the new repo `m365-security-baseline` and make it public.
- [ ] Clone it:
  ```powershell
  git clone https://github.com/IFMC77/m365-security-baseline.git
  cd m365-security-baseline
  ```
- [ ] Copy in the files from this starter (README, scripts, docs), then commit:
  ```powershell
  git add .
  git commit -m "Add project scaffold and baseline scripts"
  git push
  ```

## Phase 3: Build the lab

In the Entra admin center for your lab tenant:

- [ ] Create **3 test users** (for example, a standard user, a traveler, and an admin).
- [ ] Create **2 emergency-access (break-glass) accounts**, cloud-only, with long random passwords stored in a password manager (never in the repo).
- [ ] Create a security group named something like `CA-BreakGlass-Exclusions` and add both accounts.
- [ ] Copy the group's **Object ID**. Keep it out of screenshots and the repo.
- [ ] Register at least one test user for MFA.

## Phase 4: Prepare PowerShell

- [ ] Use **PowerShell 7**.
- [ ] Install the modules:
  ```powershell
  Install-Module Microsoft.Graph.Authentication -Scope CurrentUser
  Install-Module Microsoft.Graph.Identity.SignIns -Scope CurrentUser
  ```
- [ ] Open [`scripts/Deploy-CABaseline.ps1`](../scripts/Deploy-CABaseline.ps1) and **read it top to bottom.** Be able to explain each block. This is where your coding skill grows.

## Phase 5: Deploy in report-only mode

- [ ] Preview first (creates nothing):
  ```powershell
  .\scripts\Deploy-CABaseline.ps1 -BreakGlassGroupId <your-group-object-id> -WhatIf
  ```
- [ ] Run it for real (still report-only):
  ```powershell
  .\scripts\Deploy-CABaseline.ps1 -BreakGlassGroupId <your-group-object-id>
  ```
- [ ] In the Entra admin center, open **Conditional Access > Policies** and confirm all three show **Report-only**.
- [ ] Commit your progress:
  ```powershell
  git switch -c add-deploy-script-notes
  git add .
  git commit -m "Document report-only deployment in lab"
  git push -u origin add-deploy-script-notes
  ```
  Then open a pull request and merge it.

## Phase 6: Test and observe

- [ ] Sign in as each test user and generate activity (browser, Office app, a sign-in through a VPN to another country if you can).
- [ ] Review the results in **Sign-in logs**, and use the **Conditional Access** and **Report-only** details on each sign-in event.
- [ ] Also check **Conditional Access > Insights and reporting** and the **What If** tool.
- [ ] Keep notes in a table: *action, expected result, actual report-only result.*
- [ ] Wait at least a few days if you can before deciding to enforce anything, so you see real patterns.

## Phase 7: Document it

- [ ] Capture screenshots (policy list, one policy's settings, a report-only sign-in result). Crop and blur tenant names, IDs, and emails.
- [ ] Make a simple flow diagram and save it as `docs/diagrams/diagram.png`.
- [ ] Fill in **Results** and **Lessons learned** in the README with what you actually saw.

## Phase 8 (optional): Enforce one policy in the lab

- [ ] Choose the lowest-risk policy (legacy authentication block).
- [ ] Confirm the break-glass group is excluded and you have a second admin session open.
- [ ] Switch the policy from **Report-only** to **On** in the portal, test, and record what happened.

## Phase 9: Export and publish

- [ ] Run the export script:
  ```powershell
  .\scripts\Export-CAPolicies.ps1
  ```
- [ ] Open every file in `policies/` and read it. Remove anything that looks company-specific.
- [ ] Confirm `exports/` is **not** tracked by Git (it's in `.gitignore`).
- [ ] Commit through a branch and pull request.
- [ ] Update the status in your profile README from *In progress* to *Complete*, and pin the repo.

---

## If you ever use this approach at work

- Never deploy straight into production. Use change control and tell your team first.
- Keep policies in report-only for at least a week or two so you can see who and what they would affect.
- Exclude break-glass accounts and review service accounts before enforcing.
- Have a rollback plan: know exactly how to turn each policy off.

## Streaming tips for this project

- Hide the browser address bar, tenant name, and account menu.
- Don't show the break-glass group ID, passwords, or MFA setup screens.
- Use your OBS panic scene if anything sensitive appears.

## Coding skills you'll practice

- Reading and explaining a real PowerShell script
- Parameters, validation, and `-WhatIf`
- Working with hashtables and JSON-style objects
- Error handling and safe defaults
- Git branches, commits, and pull requests
