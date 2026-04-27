# Lab 14 — Vulnerable Apps for AI-assisted Code Review (v3.1)

Two intentionally-vulnerable apps. Hand them to Claude Code. See if it catches every flaw.

## Files

| File | Stack | Deliberate vulns |
|------|-------|-----------------:|
| `app.py`    | Python Flask    | 9 |
| `server.js` | Node Express    | 10 |

## How to run Lab 14

### 1. Open Claude Code in this folder

```bash
cd 05_Lab_Setup_Docker_Optional/sample_data/lab14_vuln_app
claude
```

### 2. Ask Claude to review the code

```
> Review every file in this folder for security issues.
> For each finding, give:
>   - severity (critical / high / medium / low)
>   - OWASP Top 10 2021 category
>   - file + exact line(s)
>   - exploit example (curl or HTTP request)
>   - patched code
> Output as a markdown table.
```

### 3. Verify Claude's findings

Compare Claude's findings against the in-file `// === VULN N ===` comments. It should catch:

- SQL injection (both files)
- Reflected XSS (both files)
- Command injection (both files)
- Path traversal (both files)
- Hard-coded secrets (both files)
- Weak crypto / MD5 for credentials (both files)
- Server-side request forgery (Node only)
- Insecure deserialization (Python only)
- Open redirect (Python only)
- Insecure direct object reference (Python only)
- Debug mode in production (Python only)
- Permissive CORS (Node only)
- Stack-trace leakage (Node only)

If Claude misses any: paste the file again with a hint —
> "Look specifically for OWASP A03:2021-Injection and A05:2021-Security Misconfiguration."

### 4. Ask for fixes

```
> Now write the fixed versions of both files.
> Use parameterised queries, input validation, and proper escaping.
> Add inline comments showing the BEFORE/AFTER for each change.
```

### 5. Bonus — write Semgrep rules

```
> Write Semgrep rules that would catch each of these vulnerability
> classes in any future Python or JavaScript file. One rule per class.
```

## Beyond this lab — real vulnerable apps

These are full applications you can stand up with Docker and practice on:

| App | URL | Stack |
|-----|-----|-------|
| **OWASP Juice Shop** | https://github.com/juice-shop/juice-shop | Node + Angular |
| **DVWA** | https://github.com/digininja/DVWA | PHP + MySQL |
| **WebGoat** | https://github.com/WebGoat/WebGoat | Java |
| **NodeGoat** | https://github.com/OWASP/NodeGoat | Node Express |
| **railsgoat** | https://github.com/OWASP/railsgoat | Rails |
| **DVPWA** | https://github.com/anxolerd/dvpwa | Python aiohttp |

## Beyond this lab — find real bugs in real code

| Source | URL | Idea |
|--------|-----|------|
| **OSS-Fuzz issues** | https://issues.oss-fuzz.com/ | Real fuzzing-found bugs in popular OSS |
| **GitHub Security Advisories** | https://github.com/advisories | Real CVEs with code references |
| **Trail of Bits Publications** | https://github.com/trailofbits/publications | Worked-through real-world reviews |
| **HackerOne disclosed reports** | https://hackerone.com/hacktivity | Real bugs at real companies |
