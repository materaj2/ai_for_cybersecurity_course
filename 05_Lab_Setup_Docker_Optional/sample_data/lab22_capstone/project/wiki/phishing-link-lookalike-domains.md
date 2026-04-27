# Phishing via look-alike domains

> Seed article. Demonstrates the wiki contract: every claim cites a source,
> cross-links use `[[brackets]]`, and every article ends with `## Gaps`.

---

## What it is

A phishing sub-technique where the attacker registers a domain visually
similar to a legitimate one (`company-corp.com` vs `company.corp`) and
uses it for credential-harvesting pages. Because the domain is attacker-
controlled, SPF / DKIM / DMARC on email sent FROM that domain pass
cleanly — the security signal is the lookalike, not the auth result.

Source: raw/example_closed_ticket_INC-4412.md

## How we've seen it

- Hyphenation of a legitimate name: `company-corp.com` standing in for `company.corp`.
- Homoglyphs in the TLD portion: `compnay[.]com`, `compаny[.]com` (Cyrillic "а").
- Subdomain deception: `company-corp[.]com.handbook-review[.]co` — the
  eye-catching prefix isn't the real registered domain.

Source: raw/example_closed_ticket_INC-4412.md

## Detection signals

1. Domain age under 30 days on the sender or in URLs.
2. SPF+DKIM pass on a sender domain that is NOT on `raw/allowlist.txt`.
3. Subject-line keywords: "updated handbook", "benefits", "payroll",
   "wire transfer", especially with an urgent tone.

Source: raw/example_closed_ticket_INC-4412.md

## Response playbook

1. Quarantine the message batch via the email gateway.
2. Add the sender and URL patterns to the block list.
3. If any recipient clicked, see [[quarantine-release-procedure]] and
   open a P1 incident for credential rotation.
4. Notify the targeted user population (scoped — do NOT broadcast
   enterprise-wide unless the batch is >100 recipients).

## Cross-references

- [[att&ck/initial-access]] — umbrella page.
- [[bec-patterns]] — overlap with business-email-compromise flavors.
- [[dmarc-policy]] — why DMARC alone doesn't catch this.
- ATT&CK: T1566.002 (Spearphishing Link), T1583.001 (Acquire Infrastructure: Domains).

## Gaps

- No quantified baseline for "normal" look-alike volume per week against
  our brand. Action: query `tools/splunk_searches/` for 30-day baseline
  and add here.
- No automated check for new look-alike registrations against our brand.
  Action: evaluate a passive-DNS monitoring service.
- No analysis of whether homoglyph detection catches the Cyrillic case
  above. Action: test against current email gateway rules.
