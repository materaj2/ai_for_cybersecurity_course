# Threat Model — SOC Second Brain

**Version:** 0.1  
**Owner:** [YOUR NAME]  
**Review cadence:** every 90 days

---

## What this repo contains (scope)

- Anonymized incident notes (names, IPs, hostnames redacted).
- Publicly available threat intelligence (CISA, vendor blog posts).
- Personal scratch notes, conference takeaways, reading lists.
- AI-generated summaries, briefings, and wiki articles.
- Prompt templates and Skills.

## What this repo MUST NOT contain (strict exclusions)

1. **Credentials of any kind.** Passwords, API keys, private keys, tokens,
   session cookies, seed phrases, recovery codes. If you see one during
   ingest, stop and surface it.
2. **PII of employees, customers, or third parties.** Names, emails, phone
   numbers, home addresses, national ID numbers, financial account numbers.
3. **Live production data.** Log lines with real hostnames, live session
   tokens, screenshots of production dashboards showing real identifiers.
4. **Attorney-client privileged material.** Communications marked legal hold
   or litigation-related.
5. **Regulated data classes.** PHI (HIPAA), payment card data (PCI), CJIS,
   FERPA, or any data under a regional data-residency obligation.
6. **Malware samples or exploit code.** Reference them by hash, CVE, or
   YARA rule. Do not keep binaries in `raw/`.

## Redaction patterns

Use these placeholders when saving material to `raw/`:

| Real value                | Placeholder                 |
|---------------------------|-----------------------------|
| Employee name             | `Analyst-1`, `Engineer-2`   |
| Internal hostname         | `HOST-INT-01`               |
| Internal IP               | `10.0.0.NN` or `IP-INT-01`  |
| External IP (non-public)  | `IP-EXT-01`                 |
| Email address             | `user@example.corp`         |
| Ticket ID                 | `TKT-0001`, `TKT-0002`      |
| Account / tenant ID       | `TENANT-01`                 |
| Customer name             | `Customer-Alpha`            |

Public IOCs (malicious domains, known-bad IPs from blocklists) do not need
redaction — they are already public.

## Trust boundaries

| Zone              | Who writes | Who reads | Notes                               |
|-------------------|------------|-----------|-------------------------------------|
| `raw/`            | Me         | Claude    | Immutable source material.          |
| `wiki/`           | Claude     | Me        | AI may update in place.             |
| `outputs/`        | Claude, me | Me, team  | Exports that leave the repo.        |
| `.claude/skills/` | Me         | Claude    | Version-controlled, code-reviewed.  |

## Adversary model

The repo assumes Claude is a **cooperative but fallible** agent. It does NOT
assume Claude is adversarial. However:

- Claude may hallucinate — every claim in `wiki/` requires a `Source:` line.
- Claude may follow prompt injection from adversarial content in `raw/` —
  see `@docs/tooling-stack.md` for how we mitigate.
- Claude must NEVER execute code from `raw/` material verbatim.

## Review triggers

Re-read and update this file when:

- You add a new data class to `raw/` (e.g., pcap excerpts for the first time).
- You add a new Skill that could call external APIs.
- Your employer changes its data-handling policy.
- You switch between personal, work-issued, and customer-facing repos.
