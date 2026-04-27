# MITRE ATT&CK Detection Coverage Report — Quarter [REPLACE-ME]

**Audience:** Detection engineering lead · CISO · purple team
**Author:** [REPLACE-ME]
**Quarter:** [Q1/Q2/Q3/Q4 YYYY]
**Framework version:** ATT&CK Enterprise v[XX.X]

---

## 1. Bottom line

| Coverage tier | Count | % |
|---|---:|---:|
| Techniques in environment | [REPLACE-ME] | 100% |
| Techniques covered (alert + block) | [REPLACE-ME] | [%] |
| Techniques covered (alert only) | [REPLACE-ME] | [%] |
| Techniques **not** covered | [REPLACE-ME] | [%] |

**Net coverage:** [REPLACE-ME — e.g. 89/218 = 41%]

**Quarter-over-quarter change:** [+/- N percentage points]

---

## 2. Coverage by tactic

> Use the official tactic order. Show what's covered AND the gaps.

| # | Tactic | Techniques in scope | Covered | % | New rules this quarter |
|---|---|---:|---:|---:|---:|
| 1 | Reconnaissance (TA0043) | [n] | [m] | [%] | [k] |
| 2 | Resource Development (TA0042) | | | | |
| 3 | Initial Access (TA0001) | | | | |
| 4 | Execution (TA0002) | | | | |
| 5 | Persistence (TA0003) | | | | |
| 6 | Privilege Escalation (TA0004) | | | | |
| 7 | Defense Evasion (TA0005) | | | | |
| 8 | Credential Access (TA0006) | | | | |
| 9 | Discovery (TA0007) | | | | |
| 10 | Lateral Movement (TA0008) | | | | |
| 11 | Collection (TA0009) | | | | |
| 12 | Command & Control (TA0011) | | | | |
| 13 | Exfiltration (TA0010) | | | | |
| 14 | Impact (TA0040) | | | | |

---

## 3. Highest-priority gaps

> What's NOT covered that an attacker would actually use against us.
> Drawn from Labs 5 (PCAP), 9 (memory), 10 (hunt) — what attackers DID use this quarter.

| Rank | Technique | Why it matters here | Suggested control |
|---:|---|---|---|
| 1 | T[REPLACE-ME] [name] | [REPLACE-ME — observed in incident XYZ] | [REPLACE-ME — Sigma + EDR signature] |
| 2 | | | |
| 3 | | | |

---

## 4. Coverage detail

### 4.1 Newly covered techniques this quarter

| Technique | Detection rule (Sigma ID) | Status | Notes |
|---|---|---|---|
| T1566.001 | [REPLACE-ME] | live | drawn from Lab 4 |
| T1071.001 | [REPLACE-ME] | live | FFT beacon detector — Lab 10 |

### 4.2 Tuned techniques (false-positive reduction)

| Technique | Rule | FP/day before | FP/day after |
|---|---|---:|---:|
| [REPLACE-ME] | [REPLACE-ME] | [n] | [m] |

### 4.3 Retired techniques (no longer in scope)

| Technique | Reason |
|---|---|
| [REPLACE-ME] | [stack changed / asset retired] |

---

## 5. Top 10 most-fired rules this quarter

| Rule ID | Title | Hits | TP rate | ATT&CK tag |
|---|---|---:|---:|---|
| [REPLACE-ME] | | | | |

---

## 6. Threats observed in our environment vs covered

> Cross-reference what attackers DID use (Labs 5, 9, 10) with what we DETECT.

| Technique observed | Detected? | Notes |
|---|---|---|
| T1566.001 Spearphish | ✓ | rule SIGMA-ID-xxx |
| T1059.001 PowerShell encoded | ✓ | rule SIGMA-ID-yyy |
| T1071.001 C2 over HTTPS | ✓ (FFT) | Lab 10 detector |
| T1547.001 Run-key persistence | ✓ | EDR signature |
| T1003.003 NTDS dump | ✗ | **GAP** — top priority for next quarter |
| T1041 Exfil over C2 | partial | volume-based only — no protocol-aware |

---

## 7. Plan for next quarter

| # | Action | Owner | Target | Cost |
|---|---|---|---|---|
| 1 | Build NTDS-dump detector | Detection eng | end Q[X] | [hrs] |
| 2 | Replace volume-only exfil detector with TLS-aware version | Detection eng | end Q[X] | [hrs] |
| 3 | Roll out EDR to remaining 22% of endpoints | Endpoint team | mid Q[X] | [$] |

---

## 8. Appendix

### A. Tools used to build this report

- Lab 4 — Sigma rule library
- Lab 5 — PCAP findings
- Lab 9 — Memory forensic outputs
- Lab 10 — Threat hunt + EPSS list
- ATT&CK Navigator export: [URL]

### B. Layered ATT&CK Navigator export

> Paste a navigator JSON layer here so it's reproducible. Future-quarter reports diff against this.

```json
{
  "name": "[REPLACE-ME — e.g. Coverage 2026-Q2]",
  "version": "4.5",
  "domain": "enterprise-attack",
  "techniques": [
    {"techniqueID": "T1566.001", "score": 100, "color": "#27ae60"},
    {"techniqueID": "T1071.001", "score": 100, "color": "#27ae60"},
    {"techniqueID": "T1003.003", "score": 0,   "color": "#e74c3c"}
  ]
}
```

Open this in https://mitre-attack.github.io/attack-navigator/ to visualise.

---

*Generated using Lab 11. Updated quarterly. Trend tracked against last 4 quarters.*
