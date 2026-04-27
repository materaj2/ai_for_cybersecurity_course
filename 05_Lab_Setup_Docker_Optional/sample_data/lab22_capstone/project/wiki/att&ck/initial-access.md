# ATT&CK Tactic: Initial Access (TA0001)

> Umbrella page. Each sub-technique lives in its own article; this page
> summarizes what we have and what's missing.

---

## What's covered in this wiki

- T1566.002 Spearphishing Link — see [[phishing-link-lookalike-domains]].

## What's NOT covered yet

- T1566.001 Spearphishing Attachment — no wiki article yet. Raw material
  to ingest: recent vendor reports on macro-enabled docs, ISO/IMG-based
  delivery.
- T1566.003 Spearphishing via Service — no article. Recent reporting on
  Teams / Slack phishing should be pulled in.
- T1190 Exploit Public-Facing Application — no article. Highest-priority
  gap; we have several advisories in `raw/` that need compilation.
- T1078 Valid Accounts (including .004 Cloud Accounts) — no article.
  This is a frequent first-access vector for us; priority gap.
- T1195 Supply Chain Compromise — no article. Rare but high-impact.
- T1199 Trusted Relationship — no article.

Source: inferred from `wiki/INDEX.md` coverage; raw/ contains materials
for T1078, T1190, T1566.001 but not yet compiled.

## How we detect Initial Access

- Email gateway: upstream phishing filter (see sub-technique pages).
- VPN and SSO logs: impossible-travel, new-device, risky-sign-in signals
  for T1078 candidates.
- WAF and web proxy: T1190 signatures on internet-facing services.

## Response priorities

1. Contain the specific user/device.
2. Rotate credentials if credential theft is plausible.
3. Check lateral-movement indicators — see [[att&ck/lateral-movement]].
4. Write up the incident and feed TTPs into detection engineering.

## Gaps

- Entire sub-technique pages above.
- No cross-reference table mapping "what data source covers which
  sub-technique" — next article to add.
