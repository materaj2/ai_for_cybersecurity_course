# 04_Lab_Setup_Colab — Pure Colab path (primary for v3.1)

This is the **default runtime** for the AI for Cybersecurity workshop.
No Docker, no WSL, no local Python install. Everything runs in Google
Colab's free CPU runtime.

If your cohort cannot use Colab (corporate IT block, air-gapped venue),
use `05_Lab_Setup_Docker_Optional/` instead — the curriculum is identical.

---

## What you (as a student) actually need

1. A Google account that can open https://colab.research.google.com
2. A Claude account at https://claude.ai (free tier is fine)
3. One of:
   - An **Anthropic** or **OpenAI** API key, **or**
   - The Colab Secret `USE_MOCK_LLM=true` (mock responses ship with every lab)
4. A Chrome or Firefox browser
5. ~5 minutes to run the pre-flight in `/00_Start_Here/STUDENT_QUICK_START.md`

Everything else — notebooks, sample data, install commands — lives inside
the notebooks and runs via `!pip install ...` or `!apt install ...` when
you execute the first cell.

---

## Drive folder layout students create on Day 1

```
My Drive/
└── aicybersec/
    ├── notebooks/     ← copies of the 12 lab notebooks (or GitHub clone)
    ├── sample_data/   ← pe_features.csv, phishing_emails.csv,
    │                   sample_logs.json, vuln_scan_results.json
    ├── outputs/       ← anything the labs write (plots, JSON reports)
    └── capstone/      ← capstone_logs.json for Lab 8
```

The Lab 1 smoke-test cell creates this tree automatically on first run.

---

## Colab Secrets the notebooks expect

| Name | Purpose | Used by |
|------|---------|---------|
| `ANTHROPIC_API_KEY` | Claude API access | Labs 4, 6, 7, 9 (prompt-first labs) |
| `OPENAI_API_KEY`    | OpenAI fallback | Same as above, auto-detected |
| `USE_MOCK_LLM`      | Value = `true`. Runs labs against baked-in mock responses. | All prompt-first labs |
| `LAB3_USE_SMALL_DATASET` | Value = `true` if your runtime hits OOM on Lab 3 or 11. | Labs 3, 11 |
| `LAB9_MAX_PAYLOADS` | Cap how many injection payloads fire. Default 50. | Lab 9 |
| `LAB12_FUZZ_SECONDS` | Wall-clock budget per fuzz target. Default 60s. | Lab 12 |

How to add: **key icon in Colab left sidebar → Add new secret → name + value → toggle Notebook access ON**.

---

## Sample data source

The four `.csv` / `.json` files that feed Labs 2, 3, 4, 6, 11 live in
`../05_Lab_Setup_Docker_Optional/sample_data/` (they're shared between
both runtime paths). Lab 1 copies them into your Drive folder on first run.

If you want to seed the Drive folder manually before class:

1. Download the files from `05_Lab_Setup_Docker_Optional/sample_data/`.
2. Upload them into `My Drive/aicybersec/sample_data/`.

The instructor may provide a shared Drive link that does this for you.

---

## Runtime target

- **CPU runtime is enough** for all 24 labs. You do NOT need a GPU.
- Colab free tier disconnects after ~90 minutes of inactivity — reconnect
  and re-run from the top of the notebook. Every lab is idempotent.
- Labs 3, 11 (training RF / XGBoost on PE feature data) are the heaviest;
  if you hit OOM, set `LAB3_USE_SMALL_DATASET=true` and restart.

---

## SECPlayground VM (Day 2 only)

Lab 5's target is the **SECPlayground vulnerable VM**. The instructor
announces the VM host on Day 2 morning. **It is the only authorised live
target** for Day 2 offensive labs (OSINT recon, vulnerability triage).

Never run recon, fuzzing, or prompt injection against your employer, your
vendors, or random websites. See `/00_Start_Here/SAFE_USE_ACKNOWLEDGEMENT.md`.

---

## Troubleshooting quick table

| Symptom | Fix |
|---|---|
| Drive popup never shows | Allow popups for `colab.research.google.com`; re-run the mount cell. |
| `SecretNotFoundError` | Key icon → your secret → toggle Notebook access ON. |
| Runtime disconnects mid-lab | Runtime → Reconnect. For Labs 3/11 set `LAB3_USE_SMALL_DATASET=true`. |
| `!nmap` hangs in Lab 5 | Venue egress may block the VM — ask the instructor; fall back to `sample_data/secplay_recon.txt`. |
| LLM call times out | Set Secret `USE_MOCK_LLM=true`, restart runtime. |
| Corporate IT blocks Colab | Switch to `05_Lab_Setup_Docker_Optional/` — identical curriculum. |

See `/00_Start_Here/STUDENT_QUICK_START.md` for the full table.
