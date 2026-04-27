# Compliance Evidence Bundle — [REPLACE-ME — SOC 2 / ISO 27001 / HIPAA / PCI-DSS]

**Audit period:** [REPLACE-ME] to [REPLACE-ME]
**Author:** [REPLACE-ME]
**Reviewed by:** [REPLACE-ME — compliance officer]
**Distribution:** internal + auditor

---

## 1. Scope

| Item | Value |
|---|---|
| Audit framework | [SOC 2 Type II / ISO 27001:2022 / HIPAA Security Rule / PCI-DSS 4.0] |
| Period covered | [REPLACE-ME] |
| Systems in scope | [REPLACE-ME] |
| Auditor | [REPLACE-ME] |
| Compliance lead | [REPLACE-ME] |

---

## 2. Control evidence — by framework

> Pick the columns that match your audit. Delete the rest.

### 2.1 SOC 2 Trust Services Criteria

| TSC | Control objective | Evidence (links to lab outputs) | Status |
|---|---|---|---|
| CC6.1 | Logical access controls | Lab 4 Sigma rules + Lab 9 auth-anomaly detection | ✓ |
| CC6.6 | Logical access — privileged | EDR + privileged-account alerting | ✓ |
| CC6.7 | Restrict transmission | TLS 1.2+ enforced; ATT&CK detections — Lab 5 | ✓ |
| CC7.1 | Detect security events | Sigma rules from Lab 4; EVTX coverage from Lab 10 | ✓ |
| CC7.2 | Monitor + respond | Weekly summaries from Lab 11 SOC report; IR runbook | ✓ |
| CC7.3 | Evaluate impact | This week's incident reports from Lab 11 | ✓ |
| CC7.4 | Eradicate threats | Containment actions logged in incident reports | ✓ |

### 2.2 ISO/IEC 27001:2022 Annex A

| Control | Title | Evidence | Status |
|---|---|---|---|
| A.5.7 | Threat intelligence | Threat-intel briefings (Lab 11 template) | ✓ |
| A.5.10 | Acceptable use | AUP signed by all staff | ✓ |
| A.5.23 | Cloud service security | CSP shared-responsibility map | ✓ |
| A.5.25 | Assessment of info-sec events | Triage criteria — incident reports (Lab 11) | ✓ |
| A.5.26 | Response to info-sec incidents | NIST 800-61 IR template (Lab 11) | ✓ |
| A.5.27 | Learning from incidents | Post-incident review section | ✓ |
| A.5.28 | Collection of evidence | Memory dump + PCAP retention (Lab 5, 9) | ✓ |
| A.6.7 | Remote working | Remote-work policy + VPN logs | ✓ |
| A.8.7 | Protection against malware | EDR + Sigma + adversarial-ML defences (Lab 20) | ✓ |
| A.8.8 | Vuln management | EPSS + KEV monthly review (Lab 10, Lab 13) | ✓ |
| A.8.16 | Monitoring activities | Detection coverage report (Lab 11 template) | ✓ |
| A.8.20 | Network security | Firewall rules + IDS — Lab 5 detections | ✓ |
| A.8.24 | Use of cryptography | TLS audit (Lab 13 finding) | partial |
| A.8.28 | Secure coding | Lab 16 vuln-app review + Semgrep rules | ✓ |

### 2.3 PCI-DSS 4.0

| Req | Title | Evidence | Status |
|---|---|---|---|
| 1.4.1 | Network segmentation | Network diagram + port scan (Lab 12) | ✓ |
| 4.2.1 | Strong crypto in transit | TLS 1.2+ enforced — Lab 13 finding | partial — finding-007 |
| 6.2.4 | Code review for injection | Lab 16 vuln-app review + Semgrep | ✓ |
| 6.3.3 | Patch management | EPSS + KEV review (Lab 10, 13) | ✓ |
| 7.2.1 | Access control matrix | RBAC policy + Lab 14 IDOR test | partial — finding-003 |
| 8.3.1 | Strong authentication | MFA enforced; cred-stuffing alerts (Lab 4) | ✓ |
| 10.2 | Audit-log content | EVTX coverage + retention policy | ✓ |
| 10.4.2 | Log review | Weekly summary (Lab 11) | ✓ |
| 11.4.1 | Pentest annually | Lab 14 + 15 outputs | ✓ |
| 12.10 | Incident response plan | NIST 800-61 IR template (Lab 11) | ✓ |

### 2.4 HIPAA Security Rule (45 CFR §164.308–§164.312)

| Citation | Standard | Evidence | Status |
|---|---|---|---|
| §164.308(a)(1)(ii)(B) | Risk management | Quarterly coverage report (Lab 11) | ✓ |
| §164.308(a)(5)(ii)(C) | Login monitoring | Failed-auth detection (Lab 4) | ✓ |
| §164.308(a)(6)(ii)   | Response & reporting | NIST 800-61 IR template | ✓ |
| §164.308(a)(7)(ii)(B) | Disaster recovery | Backup + restore drill log | ✓ |
| §164.312(a)(2)(iv)   | Encryption + decryption | TLS audit | partial |
| §164.312(b)          | Audit controls | EVTX coverage | ✓ |
| §164.312(d)          | Person/entity authentication | MFA | ✓ |
| §164.312(e)(1)       | Transmission security | TLS 1.2+, mutual TLS where required | ✓ |

---

## 3. Open items / gaps

> Be honest. The auditor will find them anyway. Better to surface + show plan.

| # | Gap | Source finding | Remediation plan | Target date |
|---|---|---|---|---|
| 1 | TLS configuration uses 3DES cipher on /443 | Lab 13 finding-010 | Disable 3DES; deploy Mozilla intermediate config | [date] |
| 2 | IDOR in /user/{id} endpoint | Lab 14 finding-003 | Server-side ownership check | [date] |
| 3 | EDR not deployed to legacy finance servers (3 hosts) | Lab 11 metrics | Roll out by [date] | [date] |
| 4 | NTDS dump detection missing | Lab 11 ATT&CK coverage | Build detector | [date] |

---

## 4. Continuous improvement

| Cycle | Activity | Frequency |
|---|---|---|
| Weekly | Lab 11 SOC weekly summary | every Friday |
| Monthly | EPSS + KEV patch review | first Monday |
| Quarterly | ATT&CK coverage report (Lab 11) | end of quarter |
| Annually | Pentest (Lab 12-14) + report (Lab 15) | Q3 |
| Annually | This compliance bundle refresh | Q1 |

---

## 5. Auditor sign-off

| Role | Name | Signature | Date |
|---|---|---|---|
| Compliance officer | | | |
| Information security manager | | | |
| External auditor | | | |

---

*Generated using Lab 11. Pulls evidence from Labs 4, 5, 6, 9, 10, 11. Don't ship without compliance officer review.*
