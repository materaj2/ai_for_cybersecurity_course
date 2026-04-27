# Lab 11 — Defensive Report Generator (v3.1)

**Workflow:** read your previous-lab outputs → ask Claude to fill a chosen template → review + ship.

## Inputs (read by Lab 11)

You'll have produced these in earlier blue-team labs:

| Source lab | Output you stored | Used for |
|---|---|---|
| Lab 4  | Sigma rule YAML        | Detection-coverage section |
| Lab 5  | PCAP findings JSON     | C2 + exfil section |
| Lab 6  | Phishing email verdicts | User-targeted threat section |
| Lab 9  | Memory forensics output | Process tree + persistence |
| Lab 10 | FFT beacons + EPSS list | Threat hunt + patch priority |

If you didn't finish all of them, fall back to **`lab11_defensive_findings.json`** — a pre-aggregated bundle.

## Five report templates ship with this lab

Pick the one your audience needs.

| File | When to use |
|---|---|
| `nist_800_61_incident_report.md` | Formal incident response report. Audit-ready. Default for most regulated orgs. |
| `soc_weekly_summary.md` | Stakeholder-friendly weekly digest for the SOC manager / IT director. |
| `threat_intel_briefing.md` | Threat-actor + IOC pack for sharing with peers (ISACs, partners). |
| `mitre_attck_coverage_report.md` | Detection-engineering coverage map. Use quarterly to plan rule investment. |
| `compliance_evidence_bundle.md` | SOC 2 / ISO 27001 / HIPAA audit evidence — control-by-control. |

## How to run Lab 11

### Option A — Claude Desktop (drag-and-drop)

1. Open **Claude Desktop** (or claude.ai web).
2. **Drag in two things:**
   - `lab11_defensive_findings.json`
   - The template file you want (e.g. `nist_800_61_incident_report.md`)
3. **Prompt:**
   ```
   Using the data in lab11_defensive_findings.json, fill out the
   [REPLACE-ME] placeholders in the attached NIST SP 800-61 template.
   Cite specific timestamps + IOCs. Don't invent anything not in the data.
   Output a complete markdown file I can paste into Confluence.
   ```
4. Read Claude's draft. Fix dates/numbers/names. Send to manager.

### Option B — Claude Code (file-based, scriptable)

```bash
cd 05_Lab_Setup_Docker_Optional/sample_data/lab11_defensive_report_templates
claude
> Read ../lab11_defensive_findings.json. Fill out
> nist_800_61_incident_report.md and write the result to
> ../../outputs/incident_report_2026-04-23.md
```

Claude Code can also do this in batch (one report per audience).

### Option C — Antigravity / OpenRouter

Same idea, different agent. Any LLM that can read files + write markdown will work.
Use OpenRouter with Claude Sonnet, GPT-4, or Gemini for cost flexibility.

## Verify before shipping

1. Open the generated report.
2. Search-and-replace any remaining `[REPLACE-ME]` or `[TBD]`.
3. Check every timestamp matches `lab11_defensive_findings.json`.
4. Check every IOC is in the source data — Claude does NOT invent any.
5. Read the executive summary — does it match what your manager needs to know?

## What to take home

- Report writing is the slowest part of incident response. Cutting it from 4 hrs to 30 min is a real productivity win.
- The templates are not gospel — adapt to your team's format.
- Fork these into your own private repo. Keep one for each report standard.
- For ongoing IR cases, keep findings.json in your case folder. Re-run the report at each phase change.

## Beyond this lab

- **NIST SP 800-61 r2** (free official IR guide): https://csrc.nist.gov/publications/detail/sp/800-61/rev-2/final
- **MITRE ATT&CK Navigator** (visualise coverage): https://mitre-attack.github.io/attack-navigator/
- **DFIR Report writeups**: https://thedfirreport.com/ (study the structure)
- **SANS DFIR cheat-sheets**: https://www.sans.org/posters/

— *AI for Cybersecurity Workshop · v3.1*
