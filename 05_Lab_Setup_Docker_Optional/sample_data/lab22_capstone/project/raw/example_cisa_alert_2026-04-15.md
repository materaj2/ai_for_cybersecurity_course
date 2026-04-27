# [EXAMPLE — not a real CISA alert]

Source: https://www.cisa.gov/news-events/alerts/2026/04/15/example
Fetched: 2026-04-15 via tools/fetch_cisa.sh
Verified real by analyst: NO — this is a teaching example only.

---

## Summary

CISA, in coordination with the FBI, is releasing a joint Cybersecurity
Advisory to disseminate observed tactics, techniques, and procedures (TTPs)
and indicators of compromise (IOCs) associated with the "Example-Threat"
intrusion activity against U.S. water and wastewater sector critical
infrastructure.

## Technical details

Example-Threat actors have been observed:

- Conducting Valid-Accounts (T1078.004) abuse against internet-facing VPN
  concentrators.
- Deploying a custom web shell on SharePoint servers vulnerable to
  CVE-2026-EXAMPLE.
- Using Impacket-based secretsdump.py against domain controllers (T1003.006).
- Exfiltrating via a legitimate cloud-storage service over HTTPS (T1567.002).

## IOCs

- Domains: examplec2[.]com, examplec2-backup[.]net
- IPs: 203.0.113.10, 198.51.100.42
- Hashes (SHA-256):
  - e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
  - 5feceb66ffc86f38d952786c6d696c79c2dbc239dd4e91b46729d73a27fb57e9

## Recommended mitigations

1. Patch CVE-2026-EXAMPLE immediately (see vendor advisory).
2. Apply MFA to all VPN concentrators.
3. Restrict secretsdump.py-style LSASS access via credential-guard and
   LSA-protection.
4. Block outbound to the listed C2 domains at the egress proxy.

## References

- MITRE ATT&CK: T1078.004, T1003.006, T1567.002
- Vendor advisory: https://vendor.example/advisory/cve-2026-example

---

[END EXAMPLE]
