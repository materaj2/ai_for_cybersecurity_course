# Glossary

> Acronyms, project codenames, internal jargon. Keep it short and factual.
> Claude should NEVER invent terms. If you see an unknown acronym in `raw/`
> that isn't here, add it with a placeholder `<definition needed>` — I'll fill in.

---

## Security acronyms (common)

| Term    | Meaning                                                                 |
|---------|--------------------------------------------------------------------------|
| ATT&CK  | MITRE Adversarial Tactics, Techniques & Common Knowledge framework.      |
| CIS     | Center for Internet Security.                                            |
| CKC     | Lockheed Martin Cyber Kill Chain.                                        |
| CVSS    | Common Vulnerability Scoring System (v3.1 unless stated).                |
| DFIR    | Digital Forensics & Incident Response.                                   |
| EDR     | Endpoint Detection & Response.                                           |
| IOC     | Indicator of Compromise.                                                 |
| ISAC    | Information Sharing & Analysis Center.                                   |
| KEV     | CISA Known Exploited Vulnerabilities catalog.                            |
| MITRE   | MITRE Corporation (publisher of ATT&CK, D3FEND, CWE).                    |
| SIEM    | Security Information & Event Management.                                 |
| SOAR    | Security Orchestration, Automation & Response.                           |
| TTP     | Tactics, Techniques & Procedures.                                        |
| YARA    | Malware pattern-matching rules (Victor M. Alvarez).                      |
| Sigma   | Generic SIEM detection format (sigmahq.io).                              |

## AI / Claude-specific

| Term        | Meaning                                                             |
|-------------|---------------------------------------------------------------------|
| CLAUDE.md   | Project-memory file. Read at every session by Claude Code.          |
| Skill       | Reusable recipe, YAML front-matter + SKILL.md, lives in `.claude/`. |
| Plugin      | External tool/integration — installed via `/manage plugins`.        |
| Plan mode   | Claude Code mode that emits a plan before executing.                |
| /ultraplan  | Multi-agent planning — 3 explore + 1 critique.                      |
| MCP         | Model Context Protocol. "USB for AI" — connects external sources.   |

## Internal codenames (example — replace with your own)

| Codename      | What it is                                                      |
|---------------|-----------------------------------------------------------------|
| Project Falcon | Our Microsoft 365 detection engineering effort (2026).          |
| TKT-####       | Ticket number in our case management system.                    |
| "The Bus"      | Jargon for our central log aggregation pipeline.                |
| "Frontline"    | Jargon for Tier-1 triage rotation.                              |

## Threat-actor shorthand (replace with what your team actually uses)

| Shorthand    | Formal reference                                              |
|--------------|---------------------------------------------------------------|
| APT29        | Cozy Bear / Midnight Blizzard (Mandiant / MS taxonomy).       |
| FIN7         | Carbon Spider / Navigator Group (CrowdStrike taxonomy).       |
| TA569        | Proofpoint's tracker for SocGholish operators.                |

---

## Add-your-own

Reserve this block for your project's unique vocabulary. Claude reads the
whole file on every session, so adding a term here permanently fixes the
"Claude doesn't know what [TEAM-NAME] means" problem.

- `<your term>` — `<definition>`
