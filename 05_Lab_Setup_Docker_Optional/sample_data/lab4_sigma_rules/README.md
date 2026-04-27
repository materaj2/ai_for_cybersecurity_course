# Lab 4 — Sigma rules + test harness

This folder contains:

- **9 reference Sigma rules** — one per attack family planted in `lab4_webapp_logs.json`. Use as a baseline to compare against rules Claude drafts.
- **`sigma_test.py`** — minimal Python harness that runs Sigma rules directly against the JSON log file (no SIEM needed).

---

## 1 · Lint with sigma-cli (optional but recommended)

Install the official Sigma CLI:

```bash
pip install sigma-cli
```

Lint a single rule:

```bash
sigma check 01_sql_injection.yml
```

Lint every rule in the folder:

```bash
sigma check .
```

You should see each rule pass with no errors.

### Convert a rule to your SIEM's query language

> **Modern sigma-cli requires a `--pipeline` flag OR `--without-pipeline`** for every conversion. The pipeline maps generic Sigma fields (`path`, `method`, `src_ip`) to your SIEM's actual field names. For the workshop log, the field names already match — use `--without-pipeline`.

| Target SIEM | Backend | Convert command (workshop) |
|---|---|---|
| Splunk SPL | `pysigma-backend-splunk` | `sigma convert -t splunk --without-pipeline 01_sql_injection.yml` |
| Elastic ES\|QL | `pysigma-backend-elasticsearch` | `sigma convert -t esql --without-pipeline 01_sql_injection.yml` |
| Microsoft Defender KQL | `pysigma-backend-microsoft365defender` | `sigma convert -t microsoft365defender --without-pipeline 01_sql_injection.yml` |
| QRadar AQL | `pysigma-backend-qradar` | `sigma convert -t qradar --without-pipeline 01_sql_injection.yml` |
| ChainSaw / hayabusa (Windows EVTX hunt) | (built-in) | `chainsaw hunt --sigma .` |

**For production with field renaming, use a real pipeline:**

```bash
sigma list pipelines splunk           # see what's available
sigma convert -t splunk -p splunk_cim 01_sql_injection.yml   # CIM-conformant
```

**Bulk-convert all 9 rules at once:**

```bash
mkdir -p ../sigma_converted
for f in 0*.yml; do
  sigma convert -t splunk --without-pipeline "$f" > "../sigma_converted/${f%.yml}.spl"
done
ls ../sigma_converted/
```

Install the backend you need:

```bash
pip install pysigma-backend-splunk        # for SPL
pip install pysigma-backend-elasticsearch # for ES|QL / Lucene
```

---

## 2 · Test rules against the log (no SIEM needed)

Use the `sigma_test.py` harness in this folder.

### Test ALL rules at once

```bash
cd lab4_sigma_rules
python3 sigma_test.py . ../lab4_webapp_logs.json
```

Expected output:

```
📂 Loading log: ../lab4_webapp_logs.json
   → 9,365 events

🔬 Testing 9 rule(s)...

Rule                                                       Hits  Top source IP(s)
──────────────────────────────────────────────────────────────────────────────────────────
SQL Injection — sqlmap-Like Patterns                         50  185.220.101.42 (50)
Cross-Site Scripting (XSS) Attempt                           35  91.219.236.7 (35)
Path Traversal / LFI Attempt                                 31  5.45.207.30 (25), 203.0.113.150 (3)
Command Injection in Web Parameter                           15  45.227.255.12 (15)
Log4Shell — JNDI Lookup in HTTP Request                       9  198.51.100.99 (9)
Login Brute Force from Single IP                             76  185.142.236.42 (76)
API User Enumeration / IDOR Sweep                           120  203.0.113.99 (120)
Server-Side Request Forgery (SSRF) — Internal Targets         9  203.0.113.150 (9)
File Upload Bypass — Double Extension or Alternate Hand…      8  5.45.207.99 (8)
──────────────────────────────────────────────────────────────────────────────────────────
TOTAL                                                       353
```

### Test ONE rule

```bash
python3 sigma_test.py 01_sql_injection.yml ../lab4_webapp_logs.json
```

This also prints the first 3 example matches so you can sanity-check the rule.

---

## 3 · Recommended student workflow

1. **Lint** every rule Claude generates: `sigma check claude_rule.yml`
2. **Run** it against the log: `python3 sigma_test.py claude_rule.yml ../lab4_webapp_logs.json`
3. **Compare** against the matching reference rule in this folder. Where do they differ?
4. **Tune** — does the Claude rule miss attacks (false negatives)? Catch noise (false positives)?
5. **Convert** the winning rule to your team's SIEM language with `sigma convert -t splunk …`
6. **Ship** as a PR — the YAML, the SPL, and a 3-line note on which planted family it catches.

---

## 4 · Known gaps in the reference rules (teaching opportunities)

The reference rules are intentionally simple — they catch most attacks but have gaps. **These gaps are the lesson.**

| Rule | Catches | Misses | Tighten how |
|---|---:|---:|---|
| Log4Shell (#5) | 9 / 15 | 6 obfuscated `${${::-j}` variants | regex must handle nested `${ }` recursion |
| Brute force (#6) | 76 / 80 | 4 successful logins (status 200) | add OR-clause for "30 fails followed by 1 success" |
| Cmd injection (#4) | 15 / 20 | 5 events using `&&` | extend regex with `&&` operator |
| SSRF (#8) | 9 / 12 | 3 events targeting `localhost:8500` (Consul) | explicitly add `:8500` to internal-port list |

Ask Claude to fix each gap and re-run the harness — the count should go up.

---

## 5 · The 9 attack families and which rule catches each

| # | Rule file | Attack family | Source IP | Planted | Caught |
|--:|---|---|---|---:|---:|
| 1 | `01_sql_injection.yml` | SQL injection (sqlmap) | `185.220.101.42` | 50 | 50 |
| 2 | `02_xss.yml` | XSS | `91.219.236.7` | 35 | 35 |
| 3 | `03_path_traversal.yml` | Path traversal | `5.45.207.30` | 25 | 25 |
| 4 | `04_command_injection.yml` | Command injection | `45.227.255.12` | 20 | 15 |
| 5 | `05_log4shell.yml` | Log4Shell | `198.51.100.99` | 15 | 9 |
| 6 | `06_brute_force_login.yml` | Login brute force | `185.142.236.42` | 80 | 76 |
| 7 | `07_api_enumeration.yml` | API enumeration / IDOR | `203.0.113.99` | 120 | 120 |
| 8 | `08_ssrf.yml` | SSRF | `203.0.113.150` | 12 | 9 |
| 9 | `09_file_upload_bypass.yml` | File upload bypass | `5.45.207.99` | 8 | 8 |
|   | **Total** |  |  | **365** | **347** |

> 95% catch rate with simple rules. The remaining 5% is what students improve in the stretch challenges.

---

## 6 · About the test harness

`sigma_test.py` is a **minimal** Sigma matcher for the workshop — it supports:

- Field equality and modifiers: `|contains`, `|startswith`, `|endswith`, `|re`, `|all`
- Boolean conditions: `selA and selB`, `selA or not filterC`, `1 of selection_*`, `all of selection_*`
- Aggregations: `| count() by field > N` (with optional `timeframe: 5m`)

For production use, **always** convert your Sigma rules with `sigma convert` and run them through your real SIEM. The harness exists so students can verify rules end-to-end without setting up Splunk or Elasticsearch during a 4-hour workshop.

— *AI for Cybersecurity · v3.1 · Lab 4 sigma rules + test harness*
