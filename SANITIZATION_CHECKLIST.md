# Sanitization Checklist

Run through this before every push or screenshot. Delete this file's checked state before copying it into a new repo, or keep it as proof of your process.

## Remove or replace

- [ ] Real names of employees, clients, caregivers, or patients
- [ ] Real company, tenant, or domain names (use `contoso.example` or `lab.local`)
- [ ] Public or internal IP addresses and MAC addresses (use `192.0.2.x` or `10.10.x.x` lab ranges)
- [ ] Email addresses, phone numbers, and street addresses
- [ ] Tenant IDs, subscription IDs, object IDs, and license counts that identify a real org
- [ ] API keys, tokens, passwords, certificates, VPN profiles, and recovery codes
- [ ] Any patient, client, or caregiver data (PHI/PII), including in screenshots and sample files

## Check these places

- [ ] Screenshot edges, browser tabs, bookmarks bar, and notification banners
- [ ] File metadata (author, device name) and image EXIF data
- [ ] Config exports and JSON, which often hold tenant details
- [ ] Git history (a deleted secret still lives in old commits; rotate it and rewrite history, or start a fresh repo)
- [ ] Comments and TODO notes in scripts

## Before publishing

- [ ] I reviewed my employer and client agreements for rules on sharing work
- [ ] I confirmed this repo describes a lab or generalized case study
- [ ] I read the full README once as a stranger
- [ ] I ran a search for my company name, domain, and common names across the repo

If anything is uncertain, leave it out.
