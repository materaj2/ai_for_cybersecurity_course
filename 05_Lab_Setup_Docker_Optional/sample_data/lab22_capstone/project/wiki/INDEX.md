# Wiki Index

> The single entry point to this Second Brain. Every topic in `wiki/`
> appears here with a one-line description. Update this file EVERY time
> you add, rename, or retire a topic.

---

## Tactics (MITRE ATT&CK umbrella pages)

- [[att&ck/initial-access]] — How adversaries get in (phishing, exploits, valid accounts).
- [[att&ck/credential-access]] — Techniques for stealing passwords, tokens, Kerberos tickets.
- [[att&ck/lateral-movement]] — How adversaries move host-to-host after the first foothold.
- [[att&ck/exfiltration]] — Data egress techniques and detection seams.

## Techniques, deep dives

- [[phishing-link-lookalike-domains]] — Look-alike domain phishing, including the INC-4412 case study.
- [[kerberoasting]] — T1558.003, how it works, how to detect it.
- [[bec-patterns]] — Business Email Compromise common signatures.

## Detection engineering

- [[sigma-style-guide]] — House rules for writing Sigma rules in this repo.
- [[detection-as-code]] — Git-based detection lifecycle: draft → review → deploy.

## Ops and governance

- [[dmarc-policy]] — DMARC alignment rules for our sending domains.
- [[quarantine-release-procedure]] — Who can release from quarantine and when.
- [[patch-cadence]] — Default patch windows and exceptions.
- [[waf-rules]] — WAF rule change-management process.

## Process

- [[how-claude-should-work-here]] — AI collaboration rules, cross-reference to CLAUDE.md.

---

## Conventions

- File names are lowercase-hyphen-case.
- Sub-tactics live under `wiki/att&ck/<tactic>.md`.
- Every claim in an article cites a source via `Source: raw/<file>`.
- Unsourced claims are not allowed — delete them or find a source.
- Every article ends with `## Gaps` listing what is NOT yet known.

---

## Meta

- `_suspicious.md` — items flagged as potential prompt injection. Not
  linked to anything else. Analyst reviews during the monthly health
  check.
- `_quarantine/` — raw/ material the analyst decided is too adversarial
  to leave accessible to the compile step.
