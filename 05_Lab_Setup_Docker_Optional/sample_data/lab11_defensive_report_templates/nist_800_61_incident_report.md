# Incident Response Report — [REPLACE-ME: incident_id]

**Standard:** NIST Special Publication 800-61 Revision 2 — *Computer Security Incident Handling Guide*

**Classification:** [INTERNAL · CONFIDENTIAL · TLP:AMBER]

| Field | Value |
|---|---|
| Incident ID | [REPLACE-ME] |
| Severity | [Low · Medium · High · Critical] |
| Reported by | [REPLACE-ME] |
| Date opened | [REPLACE-ME] |
| Date resolved | [REPLACE-ME or "in progress"] |
| Author of this report | [your name] |
| Last reviewed | [REPLACE-ME] |

---

## 1. Executive Summary  *(NIST 800-61 §3.4.1)*

> 3 sentences. Read by your CFO / general counsel — no jargon.

[REPLACE-ME — what happened, who was affected, and what you've done so far]

**Business impact (best estimate):**

- Records at risk: [REPLACE-ME]
- Systems affected: [REPLACE-ME]
- Operational downtime: [REPLACE-ME]
- Estimated $ exposure: [REPLACE-ME]

---

## 2. Preparation  *(NIST 800-61 §3.1)*

What was already in place that helped:

- [REPLACE-ME — e.g. EDR rolled out, IR runbook, Sigma rule library]

What was missing that hurt response:

- [REPLACE-ME — e.g. no centralised auth log, missing host EDR coverage]

---

## 3. Detection & Analysis  *(NIST 800-61 §3.2)*

### 3.1 Detection summary

| Field | Value |
|---|---|
| First indicator | [timestamp] |
| Detection source | [SIEM rule / EDR / user report / threat hunt] |
| Time to detect (TTD) | [minutes] |
| Time to triage (TTT) | [minutes] |
| Confidence at triage | [high / med / low] |

### 3.2 Initial indicators

> Cite specific data — timestamp, host, user, event ID.

| Time | Host | Indicator | Source |
|---|---|---|---|
| [REPLACE-ME] | [REPLACE-ME] | [REPLACE-ME] | [REPLACE-ME] |

### 3.3 Attack chain reconstructed

> Walk the reader through the attack from first contact to current state.
> Tag each step with MITRE ATT&CK technique IDs.

1. **[Phase — e.g. Initial Access]**  *(T1566.001)*
   [REPLACE-ME — what happened, with timestamp + host]

2. **[Phase — e.g. Execution]**  *(T1059.001)*
   [REPLACE-ME]

3. **[Phase — e.g. Command & Control]**  *(T1071.001)*
   [REPLACE-ME]

4. **[Phase — e.g. Privilege Escalation / Credential Access]**  *(Txxxx)*
   [REPLACE-ME]

5. **[Phase — e.g. Lateral Movement]**  *(Txxxx)*
   [REPLACE-ME]

6. **[Phase — e.g. Exfiltration]**  *(T1041)*
   [REPLACE-ME]

### 3.4 Indicators of Compromise (IOCs)

| Type | Value | Confidence | Source |
|---|---|---|---|
| IPv4 | [REPLACE-ME] | [high/med/low] | [REPLACE-ME] |
| Domain | [REPLACE-ME] | | |
| File hash (SHA256) | [REPLACE-ME] | | |
| File path | [REPLACE-ME] | | |
| User account | [REPLACE-ME] | | |

### 3.5 Affected scope

| Layer | Items |
|---|---|
| Hosts | [REPLACE-ME] |
| User accounts | [REPLACE-ME] |
| Data classes | [REPLACE-ME — e.g. payroll, M&A draft, customer PII] |
| Records (estimated) | [REPLACE-ME] |

---

## 4. Containment, Eradication, Recovery  *(NIST 800-61 §3.3)*

### 4.1 Containment actions

| Time | Action | Owner | Status |
|---|---|---|---|
| [REPLACE-ME] | Isolate affected hosts from network | SOC | done |
| [REPLACE-ME] | Disable compromised accounts | IAM | done |
| [REPLACE-ME] | Block C2 IPs at firewall | NetSec | done |

### 4.2 Eradication actions

- [REPLACE-ME — remove persistence (registry / scheduled tasks / WMI)]
- [REPLACE-ME — re-image affected hosts]
- [REPLACE-ME — rotate keys / certs / passwords]

### 4.3 Recovery actions

- [REPLACE-ME — restore from clean backups]
- [REPLACE-ME — verify integrity of restored data]
- [REPLACE-ME — re-enable accounts after MFA reset]

### 4.4 Verification

- Detection rules added or tuned: [REPLACE-ME — Sigma IDs from Lab 4]
- Hunt queries that confirmed clean state: [REPLACE-ME]
- Re-imaged hosts brought back online: [REPLACE-ME]

---

## 5. Post-Incident Activity  *(NIST 800-61 §3.4)*

### 5.1 What worked

- [REPLACE-ME]

### 5.2 What didn't work

- [REPLACE-ME]

### 5.3 Action items (with owners + dates)

| # | Action | Owner | Due | Status |
|---|---|---|---|---|
| 1 | [REPLACE-ME] | | | |
| 2 | [REPLACE-ME] | | | |
| 3 | [REPLACE-ME] | | | |

### 5.4 Lessons learned

- [REPLACE-ME — process / tooling / training gaps]

### 5.5 Estimated cost

| Category | Estimate |
|---|---|
| Analyst hours | [REPLACE-ME] |
| Vendor / consultant cost | [REPLACE-ME] |
| Lost productivity | [REPLACE-ME] |
| Notifications / legal | [REPLACE-ME] |
| **Total** | [REPLACE-ME] |

---

## 6. Appendix

### A. Detection rules deployed

```yaml
# Paste Sigma rules from Lab 4 here
```

### B. Hunt queries

```spl
# Paste Splunk / SPL queries from Lab 10 here
```

### C. Process tree (memory analysis)

```
# Paste process tree from Lab 9 here
```

### D. Network artefacts (PCAP)

[REPLACE-ME — beacon period, JA3 hash, exfil destination from Lab 5]

### E. Reviewer sign-off

| Role | Name | Signature | Date |
|---|---|---|---|
| Incident commander | | | |
| SOC manager | | | |
| Legal / compliance | | | |

---

*Generated using AI assist, Lab 11. Verified by [REPLACE-ME]. All timestamps in UTC.*
