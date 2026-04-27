# Threat Intelligence Briefing — TLP:AMBER

**Title:** [REPLACE-ME]
**TLP:** AMBER (share with people in your organisation only — see https://www.first.org/tlp/)
**Author:** [REPLACE-ME]
**Date:** [REPLACE-ME]
**Confidence:** [Low / Moderate / High]
**Distribution:** [your team / ISAC / sector partners]

---

## 1. Bottom line up front (BLUF)

> 2-3 sentences. What's the threat, who is it, what to do.

[REPLACE-ME]

---

## 2. Threat summary

| Field | Value |
|---|---|
| Suspected actor / family | [REPLACE-ME — e.g. "TA505 / Cobalt Strike / unknown ransomware-as-a-service"] |
| First observed | [REPLACE-ME] |
| Last observed | [REPLACE-ME] |
| Industries targeted | [REPLACE-ME] |
| Geographies targeted | [REPLACE-ME] |
| Goal (likely) | [data theft · ransom · espionage · disruption] |
| Sophistication | [Low / Medium / High] |

---

## 3. Tactics, Techniques, Procedures (TTPs)

> Mapped to MITRE ATT&CK. Drawn from Lab 9 (memory), Lab 5 (PCAP), Lab 6 (email).

| Tactic | Technique ID | Description seen in our environment |
|---|---|---|
| Initial Access | T1566.001 | [REPLACE-ME] |
| Execution | T1059.001 | [REPLACE-ME] |
| Persistence | T1547.001 | [REPLACE-ME] |
| Defense Evasion | T1140 | [REPLACE-ME] |
| Credential Access | T1003.003 | [REPLACE-ME] |
| Discovery | T1087 | [REPLACE-ME] |
| Lateral Movement | T1021.004 | [REPLACE-ME] |
| Collection | T1005 | [REPLACE-ME] |
| Command & Control | T1071.001 | [REPLACE-ME] |
| Exfiltration | T1041 | [REPLACE-ME] |

---

## 4. Indicators of Compromise (IOCs)

> Share these with your peers. STIX 2.1 export at the bottom.

### IPv4 addresses

| IP | Role | First seen | Last seen | Confidence |
|---|---|---|---|---|
| [REPLACE-ME] | C2 | | | |
| [REPLACE-ME] | exfil | | | |

### Domains

| Domain | Role | Notes |
|---|---|---|
| [REPLACE-ME] | C2 | |

### File hashes (SHA256)

| Hash | File | Role |
|---|---|---|
| [REPLACE-ME] | [REPLACE-ME] | dropper |

### TLS / network signatures

- JA3: [REPLACE-ME — e.g. 7e2af1d020abcdef → matches Cobalt Strike default profile]
- TLS cert CN: [REPLACE-ME]
- User-agent: [REPLACE-ME]

### Email indicators

- Sender: [REPLACE-ME]
- Subject patterns: [REPLACE-ME]
- Reply-To: [REPLACE-ME]

### Host artefacts

- File path: [REPLACE-ME — e.g. C:\\Users\\*\\AppData\\Roaming\\winupd.dll]
- Mutex: [REPLACE-ME — e.g. Global\\BlackEnergy_Mutex_v3]
- Registry: [REPLACE-ME — e.g. HKCU\\...\\Run\\Updater]

---

## 5. Detection guidance

> Translate the TTPs into rules your team (and partners) can deploy.

### Sigma rules

```yaml
title: [REPLACE-ME]
id: [REPLACE-ME]
status: experimental
description: [REPLACE-ME]
references:
  - this report
logsource:
  product: windows
detection:
  selection:
    [REPLACE-ME — paste from Lab 4]
  condition: selection
falsepositives:
  - [REPLACE-ME]
level: high
```

### Suricata / Zeek

```
# [REPLACE-ME — paste IDS rules]
```

### EDR / SIEM hunting queries

- Splunk: `[REPLACE-ME]`
- Sentinel KQL: `[REPLACE-ME]`
- Elastic: `[REPLACE-ME]`

---

## 6. Recommended actions (in priority order)

1. **[REPLACE-ME — block IOCs at perimeter]**
2. **[REPLACE-ME — deploy Sigma rules to SIEM]**
3. **[REPLACE-ME — patch CVE / config]**
4. **[REPLACE-ME — user awareness — new phish theme]**
5. **[REPLACE-ME — schedule re-hunt for missed activity]**

---

## 7. References

- Internal: incident `[REPLACE-ME — INC-ID]`
- External: [URL — vendor write-up / advisory]
- MITRE ATT&CK page(s): [URL]
- CISA / sector ISAC alerts: [URL]

---

## 8. STIX 2.1 export (machine-readable)

```json
{
  "type": "bundle",
  "id": "bundle--[REPLACE-ME]",
  "objects": [
    {
      "type": "indicator",
      "spec_version": "2.1",
      "id": "indicator--[REPLACE-ME]",
      "pattern": "[network-traffic:dst_ref.value = '198.51.100.74']",
      "labels": ["malicious-activity"],
      "valid_from": "[REPLACE-ME — ISO timestamp]"
    }
  ]
}
```

---

*Generated using Lab 11. Source data: Labs 5 + 6 + 9 + 10. TLP:AMBER — verify recipient appropriateness before sharing.*
