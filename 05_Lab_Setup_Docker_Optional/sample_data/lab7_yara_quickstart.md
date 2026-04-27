# Lab 7 — YARA quick-start

YARA is the de-facto language for matching files against attacker patterns. In Lab 7 you'll use it three ways:

1. **Run the reference rule** against the lab sample (verify the rule actually fires)
2. **Ask Claude to draft your own** rule, paste it, run it, compare
3. **Scan a folder** of multiple PowerShell files (real production workflow)

---

## 1 · Install YARA

| OS | Command |
|---|---|
| macOS | `brew install yara` |
| Ubuntu / Debian / Colab | `apt-get install -y yara` |
| Python wrapper (in any environment) | `pip install yara-python` |
| Windows | Download release binary from `github.com/VirusTotal/yara/releases` |

Verify install:

```bash
yara --version
# → 4.5.x
```

---

## 2 · Run the reference rule against the lab sample

```bash
cd 05_Lab_Setup_Docker_Optional/sample_data

yara lab7_obfuscation.yar lab7_malware_static_powershell/lab7_obfuscated.ps1
```

Expected output:

```
PowerShell_Obfuscation_Multi_Technique lab7_malware_static_powershell/lab7_obfuscated.ps1
```

The rule name on the left = the file path on the right means **the rule fired** on this file. That's what you want for a known-bad sample.

### Verbose mode — see WHICH strings matched

```bash
yara -s lab7_obfuscation.yar lab7_malware_static_powershell/lab7_obfuscated.ps1
```

`-s` prints the actual offsets and matched strings. Use this when tuning a rule.

### Show which meta fields tagged

```bash
yara -m lab7_obfuscation.yar lab7_malware_static_powershell/lab7_obfuscated.ps1
```

---

## 3 · Test a Claude-drafted rule

After Claude generates a YARA rule in chat, paste the `rule { … }` block into a new file `claude_rule.yar` and run it:

```bash
yara claude_rule.yar lab7_malware_static_powershell/lab7_obfuscated.ps1
```

If nothing prints → the rule **didn't match**. Common causes:

| Symptom | Fix |
|---|---|
| `error: invalid escape sequence` | Use `/regex/` not `"…"` for regex strings |
| `error: undefined string` | A name in `condition:` doesn't appear in `strings:` — typo |
| Rule compiles but doesn't fire | The script's content doesn't match — run with `-s` to debug |
| Hits everything (false-positive on benign files) | Tighten regex anchors or add `condition: filesize < 200KB and …` |

---

## 4 · Scan a folder of files

```bash
# Recursive scan — catches every match in every file
yara -r lab7_obfuscation.yar /path/to/sample/folder/

# Show ONLY filenames that match
yara -r --print-not-satisfied=no lab7_obfuscation.yar /path/to/folder/ | awk '{print $2}'

# Scan with multiple rule files at once
yara -r rules/*.yar /path/to/folder/
```

---

## 5 · Compile rules ahead of time (faster on big folders)

```bash
yarac lab7_obfuscation.yar lab7_obfuscation.yarc
yara lab7_obfuscation.yarc /path/to/folder/
```

`yarac` produces a binary that loads in milliseconds vs ~100ms per text-rule load.

---

## 6 · Common YARA patterns to remember

| Pattern | What it matches |
|---|---|
| `$x = "literal"` | Exact ASCII string |
| `$x = "literal" wide` | UTF-16LE (Windows-style) |
| `$x = "literal" nocase` | Case-insensitive |
| `$x = { 4D 5A 90 00 }` | Hex bytes (PE header here) |
| `$x = /regex/` | PCRE-style regex |
| `condition: any of them` | At least one string matched |
| `condition: 3 of ($a*)` | At least 3 strings starting with `$a` |
| `condition: filesize < 1MB and $x` | Size guard + match |
| `condition: pe.imports("kernel32.dll", "VirtualAlloc")` | PE-import check (needs `import "pe"` at top) |

---

## 7 · Drop your output into Claude for triage

After scanning a folder, paste the YARA hits back into Claude Desktop:

```
You are a malware analyst. Below are YARA hits from a folder scan.
For each hit:

  1. Confirm the family by reading the file (NEVER execute it)
  2. Extract IOCs (URLs, file paths, registry keys)
  3. Suggest a Sigma rule that catches the *behaviour* the YARA rule catches statically
  4. Map to MITRE ATT&CK

YARA HITS:
<paste here>
```

Claude reads, you verify, the detection pack ships.

---

*Lab 7 · v3.1 · YARA quick reference*
