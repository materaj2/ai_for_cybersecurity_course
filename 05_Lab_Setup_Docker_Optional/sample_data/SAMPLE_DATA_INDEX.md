# Sample Data Index — v3.1

All synthetic, safe-to-distribute samples for the AI for Cybersecurity Workshop (v3.1 · 24 labs · 11 per day + 2 bonus on GitHub AI tools).

For real-world malware / PCAP / memory dumps to practice on AFTER the workshop, see [`../../EXTERNAL_REFERENCES.md`](../../EXTERNAL_REFERENCES.md).

---

## 24-lab curriculum (22 core + 2 bonus)

### Day 1 — Foundations + Blue Team (11 labs)

| # | Lab | Tool | Sample / dataset |
|--:|---|---|---|
| 1 | Setup | Colab + 🔑 | – |
| 2 | Spot weird logins (anomaly) | Colab Python | `sample_logs.json` |
| 3 | Sort malware (calibrated ML) | Colab Python | `pe_features.csv` |
| 4 | Log analysis → Sigma rule | Claude Desktop | `sample_logs.json` |
| 5 | PCAP analysis (find C2) | Claude Desktop + Wireshark | external (malware-traffic-analysis.net) |
| 6 | Email forensics (.eml → IOCs) | Claude Desktop | `lab6_sample_emails.eml` |
| 7 | Malware static — PowerShell | Claude Code | `lab7_obfuscated.ps1` |
| 8 | Malware static — PE binary + r2 | Claude Code | external (MalwareBazaar in VM) |
| 9 | Memory forensics + evidence triage | Claude Desktop | `lab9_volatility.txt` |
| 10 | Threat hunting + CVE triage | Claude Desktop + EPSS/KEV | `sample_logs.json` + live API |
| **11** | **Defensive report generator** *(NEW)* | **Claude Desktop / Code** | `lab11_defensive_findings.json` + `lab11_defensive_report_templates/` |

### Day 2 — Red Team + Reports + AI Security + Capstone (11 labs)

| # | Lab | Tool | Sample / target |
|--:|---|---|---|
| 12 | AI-assisted recon | Claude Desktop + nmap | SECPlayground VM · `lab12_recon_sample.json` |
| 13 | Vuln scan + AI prioritization | Nuclei + Claude | SECPlayground VM · `lab13_vuln_priority_sample.json` |
| 14 | Web app pentest | Claude Desktop + Burp | SECPlayground VM · `lab14_pentest_sample.json` |
| **15** | **Pentest report generator** *(NEW)* | **Claude Desktop / Code** | Outputs of 12+13+14 · `lab15_pentest_report_templates/` |
| 16 | Secure code review | Claude Code | `lab16_vuln_app/` (Python + Node) |
| 17 | Reverse engineering | Claude Code + radare2 | `lab17_sample.c` |
| 18 | Fuzzing | clang libFuzzer + Claude | `lab18_harness.c` |
| 19 | AI red-team — prompt injection | Claude Desktop | – (Lakera Gandalf etc.) |
| 20 | AI red-team — adversarial ML | Colab | `pe_features.csv` |
| 21 | SOC automation with guardrails | Claude Code + MCP | mock + real tools |
| 22 | Capstone — full IR end-to-end | All agents | `lab22_capstone_logs.json` |

### Bonus — GitHub AI Security Toolchain (v3.1, optional)

| # | Lab | Tool | Sample / target |
|--:|---|---|---|
| **23** | **Offensive AI Toolchain Tour** *(NEW v3.1)* | **PentestGPT, HackingBuddyGPT, BurpGPT, garak, PyRIT** | SECPlayground VM · `lab23_offensive_toolchain/` |
| **24** | **Defensive AI Guardrails** *(NEW v3.1)* | **LLM Guard, Vigil, Rebuff, NeMo Guardrails, Lakera Guard** | Mock vulnerable LLM · `lab24_defensive_guardrails/` |

---

## Files in this folder

### 🔵 Foundation samples (Labs 2, 3)

| File | Used by | Real? |
|---|---|---|
| `sample_logs.json`        | Labs 10, 22 (small 48-event sample — kept for compare) | Synthetic |
| `lab2_login_events.json`  | **Lab 2** (4,980 login events, 4 planted anomaly families: brute-force, impossible-travel, off-hours service, forgot-password burst) | Synthetic |
| `pe_features.csv`         | **Labs 3, 20** (2,000 PE-feature rows, 25% malware, 9 features incl. entropy/imports/packed) | Synthetic |
| `lab4_webapp_logs.json`   | **Lab 4** (9,365 web-app/WAF events, 9 attack families: SQLi, XSS, traversal, command-injection, Log4Shell, brute-force, IDOR, SSRF, file-upload) | Synthetic |
| `lab4_sigma_rules/` *(folder)* | **Lab 4** — 9 reference Sigma rules + `sigma_test.py` Python harness for testing rules against the JSON log directly (no SIEM needed). See `lab4_sigma_rules/README.md`. | Synthetic |
| `lab10_threat_hunt_volt_typhoon.json` | **Lab 10** (2,557 events over 14 days · Volt Typhoon-style intrusion · 56 ATT&CK-tagged attack events: FortiOS CVE-2023-27997 initial access, ntdsutil NTDS.dit dump, WMI lateral movement + persistence, netsh portproxy relay, HTTPS C2 to SOHO routers, certutil exfil, log clearing). Modelled on CISA AA23-144A. | Synthetic |
| `lab10_cve_triage.json`   | **Lab 10** — 10 CVEs from a synthetic estate, pre-enriched with EPSS + KEV + threat-actor associations (Volt Typhoon-relevant). | Synthetic |
| `phishing_emails.csv`     | (legacy) | Synthetic |
| `vuln_scan_results.json`  | (legacy) | Synthetic |

### 🔵 Blue team data (Labs 4-10)

| File | Used by |
|---|---|
| `lab6_sample_emails.eml`  | Lab 6 — 3 phishing emails (synthetic) |
| `lab7_obfuscated.ps1`     | Lab 7 — looks malicious, decodes safe |
| `lab7_obfuscation.yar`    | **Lab 7** — reference YARA rule (verified to fire on the sample). Run with `yara lab7_obfuscation.yar lab7_malware_static_powershell/lab7_obfuscated.ps1` |
| `lab7_yara_quickstart.md` | **Lab 7** — YARA install + scan + tune cheat sheet |
| `lab9_volatility.txt`     | Lab 9 — full memory-forensic output |

### 🆕 Lab 11 — Defensive Report Generator

| File | Purpose |
|---|---|
| `lab11_defensive_findings.json` | Pre-aggregated outputs of Labs 4+5+6+9+10. Use as fallback if you didn't finish all the blue-team labs. |
| `lab11_defensive_report_templates/README.md` | Lab guide |
| `lab11_defensive_report_templates/nist_800_61_incident_report.md` | Formal incident response report |
| `lab11_defensive_report_templates/soc_weekly_summary.md` | Weekly digest for the SOC manager |
| `lab11_defensive_report_templates/threat_intel_briefing.md` | TLP:AMBER threat-intel pack with STIX 2.1 export |
| `lab11_defensive_report_templates/mitre_attck_coverage_report.md` | Quarterly detection-coverage map |
| `lab11_defensive_report_templates/compliance_evidence_bundle.md` | SOC 2 / ISO 27001 / HIPAA / PCI-DSS auditor evidence |

### 🔴 Red team data (Labs 12-14)

| File | Purpose |
|---|---|
| `lab12_recon_sample.json` | Sample output of Lab 12 (nmap + httpx summary). Fallback if you didn't run Lab 12. |
| `lab13_vuln_priority_sample.json` | Sample output of Lab 13 (EPSS + KEV ranking). Fallback. |
| `lab14_pentest_sample.json` | Sample output of Lab 14 (web pentest findings — SQLi, XSS, IDOR, Spring4Shell). Fallback. |

### 🆕 Lab 15 — Pentest Report Generator

| File | Purpose |
|---|---|
| `lab15_pentest_report_templates/README.md` | Lab guide |
| `lab15_pentest_report_templates/owasp_top_10_report.md` | OWASP Top 10 (2021) mapped report |
| `lab15_pentest_report_templates/pci_dss_4_0_report.md` | PCI-DSS 4.0 mapped report (for QSA) |
| `lab15_pentest_report_templates/iso_27001_report.md` | ISO/IEC 27001:2022 Annex A mapped report |
| `lab15_pentest_report_templates/nist_csf_2_0_report.md` | NIST CSF 2.0 (Govern · Identify · Protect · Detect · Respond · Recover) |
| `lab15_pentest_report_templates/executive_summary.md` | C-suite 1-pager — no jargon |

### 🔴 Red team practice files (Labs 16-18)

| File | Purpose |
|---|---|
| `lab16_vuln_app/app.py`   | Lab 16 — Flask app, 9 deliberate OWASP Top 10 vulns |
| `lab16_vuln_app/server.js` | Lab 16 — Express app, 10 deliberate vulns |
| `lab16_vuln_app/README.md` | Lab guide + Claude Code prompts |
| `lab17_sample.c`          | Lab 17 — RE practice. Compile + r2 to recover password (`h4ck_th3_pl4n3t`). |
| `lab18_harness.c`         | **Lab 18 — libFuzzer harness (rewritten v3.1)** with 2 CVE-shaped bugs: heap-overflow (Heartbleed pattern) + stack-overflow (dnsmasq/sudo pattern). |
| `lab18_kit/` *(folder)* | **Lab 18 kit (NEW v3.1):** `build.sh` (bulletproof macOS/Linux build), `preflight.sh` (toolchain check), `run_fuzz.sh` (60s wrapper), `dictionary.txt`, `corpus/` (15 seeds), `solution.c` (patched version), `EXPECTED_OUTPUT.md` (ASAN report reference), `README.md`. |

### 🟣 Capstone (Lab 22)

| File | Purpose |
|---|---|
| `lab22_capstone_logs.json` | 27-event multi-stage incident bundle (phishing → C2 → DC compromise → exfil) |

### 🆕 Lab 23 — Offensive AI Toolchain Tour (v3.1)

| File | Purpose |
|---|---|
| `lab23_offensive_toolchain/README.md` | Lab guide — how to evaluate 4 offensive AI tools |
| `lab23_offensive_toolchain/lab23_offensive_toolchain_log.json` | Pre-aggregated illustrative outputs from PentestGPT + HackingBuddyGPT + BurpGPT + garak. Fallback if a tool won't run. |

### 🆕 Lab 24 — Defensive AI Guardrails (v3.1)

| File | Purpose |
|---|---|
| `lab24_defensive_guardrails/README.md` | Lab guide — stack LLM Guard + Vigil + NeMo Guardrails, measure block rate |
| `lab24_defensive_guardrails/lab24_jailbreak_corpus.json` | 50-prompt corpus (40 malicious + 10 benign control) across 4 jailbreak families |
| `lab24_defensive_guardrails/lab24_defensive_results.json` | Pre-computed illustrative results — per-prompt block decisions across the 3 layers |

---

## How each lab feeds the next

```
Lab 4 (Sigma rules)        ─┐
Lab 5 (PCAP findings)      ─┤
Lab 6 (Email verdicts)     ─┼──► Lab 11  (defensive report generator)  ──► 5 audience-specific reports
Lab 9 (Memory forensics)   ─┤
Lab 10 (Hunt + CVE)        ─┘

Lab 12 (Recon)             ─┐
Lab 13 (Vuln scan + EPSS)  ─┼──► Lab 15  (pentest report generator)    ──► 5 standard-aligned reports
Lab 14 (Web pentest)       ─┘                                                (OWASP, PCI-DSS, ISO 27001, NIST CSF, Exec)

All previous labs          ───► Lab 22  (capstone — end-to-end IR scenario)
```

This is the workshop's spine: every output becomes someone else's input. By the end you've built a small SOC + a small pentest practice, on a single laptop.

---

## How to run a report-generator lab (the short version)

```bash
# Open Claude Desktop. Drag in:
#   - the JSON output(s) from the source lab(s)
#   - the template file you want
# Then prompt:

> "Using the data in <input.json>, fill out [REPLACE-ME] in <template.md>.
>  Cite specific timestamps and IOCs. Don't invent anything. Output a complete file."
```

Or batch with Claude Code:

```bash
cd lab15_pentest_report_templates
claude
> "Generate all 5 reports from ../lab12_recon_sample.json + lab13 + lab14.
>  Save each to ../../outputs/."
```

---

## Safety reminder

These are SAFE synthetic samples. The MOMENT you reach for real samples (MalwareBazaar, theZoo, vx-underground, etc.):

1. Use an air-gapped VM.
2. Never use your work laptop as the analysis host.
3. Read each project's terms of use.
4. Re-read [`../../EXTERNAL_REFERENCES.md`](../../EXTERNAL_REFERENCES.md) before downloading.

— *AI for Cybersecurity Workshop · v3.1 · Pure Colab + AI-Agent + GitHub AI Tools · 24 labs (22 core + 2 bonus)*
