# Incident Response Report — Incident-2026-04-23

**Standard:** NIST Special Publication 800-61 Revision 2 — *Computer Security Incident Handling Guide*

**Classification:** TLP:AMBER — INTERNAL / CONFIDENTIAL

| Field | Value |
|---|---|
| Incident ID | Incident-2026-04-23 |
| Severity | High |
| Reported by | Not provided in source data |
| Date opened | 2026-04-23 07:14:22 UTC (first_seen) |
| Date resolved | In progress — phase: investigation (last activity 2026-04-23 11:00:14 UTC; host isolated 2026-04-23 11:30 UTC) |
| Author of this report | Not provided in source data |
| Last reviewed | Not provided in source data |

---

## 1. Executive Summary  *(NIST 800-61 §3.4.1)*

A spearphishing email delivered to a Finance user resulted in encoded PowerShell execution on WS-FINANCE-01, persistent C2 to 198.51.100.74:443, compromise of the `svc-backup` service account, and lateral movement reaching FILE-SRV-01 and DC-01 with NTDS dumping and outbound staging of approximately 7.9 MB to 203.0.113.42. Four hosts (WS-FINANCE-01, WS-FINANCE-02, FILE-SRV-01, DC-01) and two accounts (`alice.smith`, `svc-backup`) are confirmed in scope, with an estimated 12,500 records at risk across finance Q2 forecast, payroll 2026, and M&A draft data. The compromised host was isolated at 2026-04-23 11:30 UTC; eradication and recovery work is ongoing.

**Business impact (best estimate):**

- Records at risk: 12,500
- Systems affected: WS-FINANCE-01, WS-FINANCE-02, FILE-SRV-01, DC-01
- Operational downtime: Not provided in source data
- Estimated $ exposure: Not provided in source data

---

## 2. Preparation  *(NIST 800-61 §3.1)*

What was already in place that helped:

- Sigma rule library used for triage (Lab 4 rules `5f8a2b1c-1234-4abc-9def-aabbccddeeff` and `8c2d1e3f-5678-4abc-9def-aabbccddeeff` directly relevant to this incident).
- Network capture / FFT beacon-detection capability (Lab 5 + Lab 10) — surfaced 198.51.100.74 with FFT score 24.7.
- Memory acquisition / forensic capability (Lab 9) — recovered the full process chain and persistence key.
- Vulnerability prioritisation pipeline using EPSS + CISA KEV (Lab 10).

What was missing that hurt response:

- ATT&CK detection coverage at only 41% (89 of 218 techniques) — gaps must be enumerated against techniques actually used in this incident (see §5.3).
- Source data does not indicate any other gaps — Not provided in source data.

---

## 3. Detection & Analysis  *(NIST 800-61 §3.2)*

### 3.1 Detection summary

| Field | Value |
|---|---|
| First indicator | 2026-04-23 07:14:22 UTC |
| Detection source | SIEM (Sigma rules from Lab 4) corroborated by network FFT beacon analysis (Lab 5 / Lab 10) and host memory triage (Lab 9) |
| Time to detect (TTD) | Shift mean MTTD = 47 min (per-incident TTD not separately reported in source data) |
| Time to triage (TTT) | Not provided in source data — shift mean MTTR = 132 min, MTTC = 256 min |
| Confidence at triage | High (multiple corroborating sources: Sigma hit + FFT beacon + memory + persistence artefact) |

### 3.2 Initial indicators

| Time (UTC) | Host | Indicator | Source |
|---|---|---|---|
| 2026-04-23 07:14:22 | WS-FINANCE-01 (inferred — first_seen) | First incident activity recorded | Aggregated (incident_summary.first_seen) |
| 2026-04-23 (window unspecified) | WS-FINANCE-01 | OUTLOOK.EXE (PID 7012) → powershell.exe (PID 9252) with `-EncodedCommand` | Lab 9 memory analysis |
| 2026-04-23 (window unspecified) | WS-FINANCE-01 | 5 ESTABLISHED TCP sessions on PID 9252 to 198.51.100.74:443 within 5 min | Lab 9 memory analysis |
| 2026-04-23 (window unspecified) | 10.42.1.55 → 198.51.100.74:443 | Periodic beacon, period 60 s, FFT score 24.7 | Lab 5 PCAP / Lab 10 hunt |
| 2026-04-23 (window unspecified) | TLS flow | JA3 hash `7e2af1d020abcdef` matches Cobalt Strike default; self-signed cert `CN=evil-update.example` | Lab 5 PCAP |
| 2026-04-23 11:00:14 | WS-FINANCE-01 | Last observed activity (last_seen) | Aggregated (incident_summary.last_seen) |

> Note: the source JSON only provides `first_seen` and `last_seen` timestamps for the incident as a whole. Per-event timestamps for the memory/PCAP findings are not provided in source data.

### 3.3 Attack chain reconstructed

1. **Initial Access — Spearphishing Attachment**  *(T1566.001)*
   Phishing emails were observed in the same shift window, including `URGENT - Wire transfer needed before EOD` (IOCs: `external_finance@bit.ly`, reference `9921-4477-1130`) and `[Action Required] Your password expires in 24 hours` (IOC: `account-verification.tk`). Memory evidence from WS-FINANCE-01 shows `OUTLOOK.EXE (PID 7012)` as the parent of the malicious execution chain, consistent with attachment-based delivery.

2. **Execution — PowerShell (encoded)**  *(T1059.001)*
   `OUTLOOK.EXE (7012)` spawned `powershell.exe (PID 9252)` with an encoded command line. Sigma rule `Encoded PowerShell Cmdline` (`8c2d1e3f-5678-4abc-9def-aabbccddeeff`, level: high) is the corresponding detection.

3. **Defense Evasion — masquerading and indicator removal**  *(T1070.001)*
   The PowerShell process dropped/launched `svchost.exe` from a Temp directory (PID 9244) — a name commonly reserved for the Windows Service Host, masquerading. Event log clearing (T1070.001) is listed in observed techniques.

4. **Persistence — Registry Run Key**  *(T1547.001)*
   `HKCU\...\Run\Updater` set to `winupd.dll` (loaded via `rundll32.exe` PID 9284). The DLL also present at `C:\Users\*\AppData\Roaming\winupd.dll`.

5. **Command & Control — Web protocol**  *(T1071.001)*
   `powershell.exe (PID 9252)` maintained 5 ESTABLISHED sessions to `198.51.100.74:443` within a 5-minute window. Network capture confirmed a 60-second beacon (FFT score 24.7) from `10.42.1.55` to the same IP, with a Cobalt Strike-default JA3 (`7e2af1d020abcdef`) and self-signed cert `CN=evil-update.example`. Mutex `Global\BlackEnergy_Mutex_v3` observed in memory.

6. **Credential Access — NTDS dumping**  *(T1003.003)*
   NTDS dumping observed against DC-01 (technique listed in `attck_techniques_observed`).

7. **Lateral Movement — Valid Accounts + SSH**  *(T1078, T1021.004)*
   The `svc-backup` service account was used as a valid account; SSH was used for lateral movement. Affected hosts expanded to WS-FINANCE-02, FILE-SRV-01, DC-01.

8. **Exfiltration — over C2 and direct HTTPS**  *(T1041)*
   7,920,232 bytes (~7.9 MB) staged out via HTTPS POST to `203.0.113.42`. Local staging artefact `/tmp/.staged.tar.gz` observed.

### 3.4 Indicators of Compromise (IOCs)

> All values below are taken verbatim from the source JSON. No additional IOCs have been added.

| Type | Value | Confidence | Source |
|---|---|---|---|
| IPv4 | 198.51.100.74 | High | Lab 5 PCAP + Lab 9 memory + Lab 10 hunt (C2) |
| IPv4 | 203.0.113.42 | High | Lab 5 PCAP (exfil destination) |
| IPv4 | 192.0.2.42 | Medium | Lab 10 FFT beacon (score 18.2) |
| IPv4 | 198.51.100.42 | Low (investigate) | Lab 6 — GitHub SSH-key-added email, source Bucharest |
| Domain | evil-update.example | High | Lab 5 (TLS CN, self-signed) |
| Domain | account-verification.tk | High | Lab 6 (phish) |
| URL/sender | external_finance@bit.ly | High | Lab 6 (phish — wire-transfer lure) |
| File hash (SHA256) | f1d9...88c2 (sysupd.exe) — truncated in source data | Medium | IOC block list |
| File path | C:\Users\\*\AppData\Roaming\winupd.dll | High | Lab 9 + IOC block list |
| File path | /tmp/.staged.tar.gz | High | IOC block list (exfil staging) |
| Registry key | HKCU\\...\\Run\\Updater = winupd.dll | High | Lab 9 (persistence) |
| Mutex | Global\\BlackEnergy_Mutex_v3 | Medium | Lab 9 (malware family hint) |
| TLS JA3 | 7e2af1d020abcdef (Cobalt Strike default) | High | Lab 5 |
| User account | alice.smith | High | incident_summary.affected_users |
| User account | svc-backup | High | incident_summary.affected_users (T1078) |

### 3.5 Affected scope

| Layer | Items |
|---|---|
| Hosts | WS-FINANCE-01, WS-FINANCE-02, FILE-SRV-01, DC-01 |
| User accounts | alice.smith, svc-backup |
| Data classes | finance Q2 forecast, payroll 2026, M&A draft |
| Records (estimated) | 12,500 |

---

## 4. Containment, Eradication, Recovery  *(NIST 800-61 §3.3)*

### 4.1 Containment actions

| Time (UTC) | Action | Owner | Status |
|---|---|---|---|
| 2026-04-23 11:30 | Isolate affected host(s) from network (per `containment_status`) | Not provided in source data | done |
| Not provided in source data | Block C2 IPs at firewall/proxy: 198.51.100.74, 203.0.113.42, 192.0.2.42 | Not provided in source data | recommended (IOCs in block list) |
| Not provided in source data | Block domains: evil-update.example, account-verification.tk | Not provided in source data | recommended (IOCs in block list) |
| Not provided in source data | Disable `svc-backup`; force password + MFA reset for `alice.smith` | Not provided in source data | recommended |

> Source data only confirms host isolation at 11:30 UTC. Any further containment timing/owners are not provided in source data.

### 4.2 Eradication actions

- Remove persistence: delete `HKCU\...\Run\Updater` and quarantine `C:\Users\*\AppData\Roaming\winupd.dll` (recommended — based on Lab 9 findings).
- Remove staging artefact `/tmp/.staged.tar.gz` (recommended).
- Re-image the four affected hosts (WS-FINANCE-01, WS-FINANCE-02, FILE-SRV-01, DC-01) (recommended — given DC-01 NTDS dumping under T1003.003).
- Rotate all credentials potentially exposed by NTDS dumping, including `svc-backup`, `alice.smith`, and any account with cached creds on the affected hosts (recommended).

> Confirmed-completed eradication actions are not provided in source data.

### 4.3 Recovery actions

- Not provided in source data.

### 4.4 Verification

- Detection rules added or tuned (Lab 4):
  - `Off-Hours Service-Account Auth Burst` — `5f8a2b1c-1234-4abc-9def-aabbccddeeff` (level: medium; tested 30-day historical replay, 0 FP).
  - `Encoded PowerShell Cmdline` — `8c2d1e3f-5678-4abc-9def-aabbccddeeff` (level: high; ~5 FP/day before allow-listing).
- Hunt queries that confirmed clean state: Not provided in source data (FFT beacon hunt from Lab 10 is the corroborating method, but post-eradication clean-state confirmation is not in source data).
- Re-imaged hosts brought back online: Not provided in source data.

---

## 5. Post-Incident Activity  *(NIST 800-61 §3.4)*

### 5.1 What worked

- Sigma + EDR pipeline produced actionable detections (Lab 4 rules cited in §4.4).
- FFT-based beacon detection identified 198.51.100.74 (score 24.7) and a second candidate 192.0.2.42 (score 18.2).
- Memory triage cleanly reconstructed the full process chain and persistence key, accelerating containment.
- AI-assist reduced analyst time on this shift by 62% (per metrics).

### 5.2 What didn't work

- ATT&CK technique coverage stands at 41% (89/218). Several techniques used in this incident — specifically T1003.003 (NTDS), T1078 (Valid Accounts), T1021.004 (SSH lateral movement), T1070.001 (event log clearing) — should be checked against current rule coverage; the source data does not state which of these are within the 41% covered.
- Per-incident TTD/TTT/TTR are not separately tracked in source data; only shift means are reported (MTTD 47 min, MTTR 132 min, MTTC 256 min).
- Alert volume signal-to-noise: 1,229 false-positive alerts vs 18 true-positive alerts on this shift.

### 5.3 Action items (with owners + dates)

| # | Action | Owner | Due | Status |
|---|---|---|---|---|
| 1 | Patch / virtually patch CVE-2024-1086 (EPSS 0.93, KEV) — 240 assets in environment | Not provided in source data | Not provided in source data | open |
| 2 | Patch / virtually patch CVE-2022-22965 (EPSS 0.95, KEV) — 8 assets in environment | Not provided in source data | Not provided in source data | open |
| 3 | Add detection coverage for the four ATT&CK techniques used in this incident that are currently uncovered (gap analysis needed against the 41% baseline) | Not provided in source data | Not provided in source data | open |
| 4 | Reduce FP rate of `Encoded PowerShell Cmdline` Sigma rule via allow-list (current ~5 FP/day) | Not provided in source data | Not provided in source data | open |
| 5 | Add IOCs from §3.4 to perimeter block lists permanently | Not provided in source data | Not provided in source data | open |
| 6 | Phishing-resistant MFA enforcement for finance users (lure was wire-transfer-themed) | Not provided in source data | Not provided in source data | open |

### 5.4 Lessons learned

- A single phished Finance user reached DC-01 (NTDS dumping) within the same shift. The blast radius for finance-team compromise is high; segmentation between finance endpoints and DC/file servers should be reviewed.
- Two KEV-listed, high-EPSS CVEs are widely deployed in the environment (CVE-2024-1086 on 240 assets; CVE-2022-22965 on 8 assets). Patch cadence for KEV items needs review.
- Detection coverage gap (41%) must be prioritised against the techniques actually observed in this incident, not against the ATT&CK matrix at large.

### 5.5 Estimated cost

| Category | Estimate |
|---|---|
| Analyst hours | Not provided in source data |
| Vendor / consultant cost | Not provided in source data |
| Lost productivity | Not provided in source data |
| Notifications / legal | Not provided in source data |
| **Total** | Not provided in source data |

---

## 6. Appendix

### A. Detection rules deployed

```yaml
# From Lab 4 — only summary fields are present in source data; full YAML body
# is NOT provided in source data and has not been reconstructed.

- title: Off-Hours Service-Account Auth Burst
  id: 5f8a2b1c-1234-4abc-9def-aabbccddeeff
  logsource:
    product: windows
    service: security
  detection_summary: >-
    EventID 4625, TargetUserName starts-with 'svc-',
    count > 10 in 5min window
  level: medium
  false_positives_estimate: < 1/day
  tested_period: 30-day historical replay — 0 FP

- title: Encoded PowerShell Cmdline
  id: 8c2d1e3f-5678-4abc-9def-aabbccddeeff
  detection_summary: >-
    Process powershell.exe with cmdline containing -EncodedCommand
  level: high
  false_positives_estimate: 5/day before allow-list
```

### B. Hunt queries

```spl
# Lab 10 SPL queries are not provided in source data.
# Hunt methods used (per source data):
#   - FFT-based beacon detection (top result: 198.51.100.74, score 24.7;
#     secondary: 192.0.2.42, score 18.2)
#   - EPSS + KEV prioritisation:
#       CVE-2024-1086 (EPSS 0.93, KEV, 240 assets)
#       CVE-2022-22965 (EPSS 0.95, KEV, 8 assets)
```

### C. Process tree (memory analysis — Lab 9, WS-FINANCE-01)

```
OUTLOOK.EXE (PID 7012)
└── powershell.exe (PID 9252, -EncodedCommand)
    └── svchost.exe (PID 9244)        [running from Temp — masquerading]
        └── cmd.exe (PID 9268)
            └── rundll32.exe (PID 9284, winupd.dll)

Persistence : HKCU\...\Run\Updater = winupd.dll
C2          : 198.51.100.74:443 — 5 ESTABLISHED on PID 9252 in 5 min
Mutex       : Global\BlackEnergy_Mutex_v3
```

### D. Network artefacts (PCAP — Lab 5)

- Beacon: src `10.42.1.55` → dst `198.51.100.74:443`, period 60 s, FFT score 24.7, verdict: beacon.
- TLS anomalies: self-signed certificate `CN=evil-update.example`; JA3 hash `7e2af1d020abcdef` matches Cobalt Strike default.
- Exfiltration candidate: dst `203.0.113.42`, 7,920,232 bytes via HTTPS POST.

### E. Reviewer sign-off

| Role | Name | Signature | Date |
|---|---|---|---|
| Incident commander | Not provided in source data | | |
| SOC manager | Not provided in source data | | |
| Legal / compliance | Not provided in source data | | |

---

### Appendix F. Shift metrics (context for §5)

| Metric | Value |
|---|---|
| Alerts processed | 1,247 |
| True-positive alerts | 18 |
| False-positive alerts | 1,229 |
| MTTD (mean) | 47 min |
| MTTR (mean) | 132 min |
| MTTC (mean) | 256 min |
| AI-assist time savings | 62% |
| ATT&CK coverage | 89 / 218 techniques (41%) |

---

*Generated using AI assist, Lab 11. Verified by [Not provided in source data]. All timestamps in UTC. Period covered by source data: 2026-04-23 06:00 UTC → 2026-04-23 13:00 UTC.*
