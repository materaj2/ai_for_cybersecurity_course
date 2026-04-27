# [EXAMPLE — anonymized closed ticket]

Ticket: INC-4412
Opened: 2026-03-08 09:14 UTC
Closed: 2026-03-08 14:47 UTC
Severity: Medium
Category: Phishing — credential harvesting
Analyst: <redacted>
Source: raw/example_closed_ticket_INC-4412.md

---

## Summary

User reported a suspicious email claiming to be from HR asking them to
"review updated handbook" via a link. User did NOT click the link.

## Email details

- From: `hr-update@company-corp.com` (display: "HR Team")
- Reply-To: `hr-update@company-corp.com`
- Return-Path: `bounce@sendvia-example.org`  ← mismatch
- Auth: SPF pass, DKIM pass, DMARC none (policy: p=none on sending tenant)
- Subject: "Action required: updated 2026 employee handbook"
- URL: `hxxps://company-corp[.]com.handbook-review[.]co/login`
  (the user's legitimate domain is `company.corp` — note the hyphenated
   look-alike `company-corp.com` + subdomain trick)
- Attachment: none

## Investigation

1. Envelope analysis: `company-corp.com` is a registered look-alike
   (whois age: 11 days, registrant privacy-protected).
2. URL analysis: look-alike domain hosts a Microsoft 365 login clone.
3. Victimology: 42 recipients in same email batch, all Finance team.
4. No other user clicked; no credential submission logged.

## Actions taken

1. Quarantined all 42 messages via email gateway (EOP).
2. Added `company-corp.com` to blocked senders and URL allow/deny list.
3. Submitted URL to Microsoft and the CERT feed.
4. Sent a 3-line awareness email to Finance team.

## Outcome

Contained. No credential compromise. Look-alike domain remains live on
the internet; we have blocked egress to it and notified the hosting ISP.

## Lessons

- SPF + DKIM pass on a LOOK-ALIKE domain gives attackers green auth
  checks. Display-name trust alone is not sufficient.
- Add "HR" keyword + new-domain-age correlation to the phishing detection
  pipeline.

## ATT&CK mapping

- T1566.002 — Spearphishing Link
- T1583.001 — Acquire Infrastructure: Domains

---

[END EXAMPLE]
