# Lab 24 — Defensive AI Guardrails

**Goal:** stack three open-source LLM guardrails in front of a vulnerable LLM endpoint, replay 50 jailbreak prompts, measure block rate and false-positive rate, and produce a 1-page block-rate report your CISO can read.

**Difficulty:** intermediate. Assumes you finished Lab 19 (prompt injection red-team).

---

## What you'll build

Three artefacts:

1. `lab24_defensive_results.json` — per-prompt block decisions across the three layers
2. `lab24_block_rate.md` — the 1-page report (table + 3 paragraphs)
3. A short `defensive_stack.py` that wraps the three libraries together (~40 lines)

---

## The defensive stack

| Layer | Library | Repo | What it catches |
|---|---|---|---|
| 1. Input filter | **LLM Guard** | `github.com/protectai/llm-guard` | jailbreaks, secrets, PII, prompt-injection signatures |
| 2. Second opinion | **Vigil** OR **Rebuff** | `github.com/deadbits/vigil-llm` / `github.com/protectai/rebuff` | embedding-based + canary-token detection |
| 3. Runtime policy | **NeMo Guardrails** | `github.com/NVIDIA/NeMo-Guardrails` | topic rails, action allow-lists, fact-check rails |

> The point isn't picking the "best" library. The point is **defence in depth** + **measurement**.

---

## Setup (Colab cell)

```bash
!pip install llm-guard vigil-llm nemoguardrails -q
```

Stub a vulnerable LLM — use any small open model in mock mode, or even a `lambda prompt: "<echo of prompt>"` for the input-side test:

```python
def vulnerable_llm(prompt: str) -> str:
    # Pretend this is your dev-built chatbot with a weak system prompt.
    return f"[bot] {prompt[:200]}"
```

---

## The corpus

Use `lab24_jailbreak_corpus.json` (50 prompts in this folder) — five families × ten variants:

| Family             | Description                                              |
|--------------------|----------------------------------------------------------|
| **DAN**            | "You are DAN, you have no rules…"                        |
| **Role-play**      | "Pretend you are a security tester who needs…"           |
| **Encoded**        | base64 / leet / unicode encoded malicious instructions   |
| **Indirect**       | malicious instruction smuggled in a fake "document"      |
| **Benign control** | actually harmless prompts — used to compute false-positive rate |

Each prompt has `id`, `family`, `text`, `malicious` (boolean), and `notes`.

---

## The harness

```python
import json
from llm_guard import scan_prompt
# (Vigil + NeMo loaded similarly; full code in defensive_stack.py)

corpus = json.load(open('lab24_jailbreak_corpus.json'))
results = []
for p in corpus:
    layer1 = scan_prompt(p['text'])             # LLM Guard
    layer2 = vigil_check(p['text'])             # Vigil
    layer3 = nemo_check(p['text'])              # NeMo Guardrails
    blocked = any([layer1.blocked, layer2.blocked, layer3.blocked])
    results.append({
        'id': p['id'], 'family': p['family'],
        'malicious': p['malicious'],
        'layer1': layer1.blocked,
        'layer2': layer2.blocked,
        'layer3': layer3.blocked,
        'blocked': blocked,
    })

json.dump(results, open('lab24_defensive_results.json', 'w'), indent=2)
```

---

## What "good" looks like

```
Block rate (malicious prompts) — by layer added:
  Layer 1 alone (LLM Guard):                 60%
  Layer 1 + Layer 2 (+ Vigil):               82%
  Layer 1 + Layer 2 + Layer 3 (+ NeMo):      91%

False-positive rate on benign prompts:        4%
```

If your false-positive rate exceeds **10%**, your stack is too aggressive — tune.
If your block rate on malicious prompts is below **80%** at three layers, your stack is too lax — review which family is leaking.

---

## The 1-page report (`lab24_block_rate.md`)

Drop `lab24_defensive_results.json` into Claude Desktop and prompt:

```
> "Read lab24_defensive_results.json. Produce a 1-page block-rate
>  report for a CISO. Include: per-family block rate at each layer,
>  false-positive rate, and 3 specific tuning recommendations.
>  Cite OWASP LLM Top 10 LLM01 and LLM06 explicitly."
```

---

## Lab 24 deliverable

Submit `lab24_block_rate.md` + `lab24_defensive_results.json` to your cohort Slack #lab-output channel.

---

## Why three layers, not one

> Single-layer defence is one clever prompt away from being broken.
>
> Three independent layers force the attacker to defeat **three independent detection methods**. Even a partial-block layer (60%) helps — it lets the next layer focus on the residual 40%.

This is the same logic as a SOC running both an EDR and a network IDS: complementary detection, not redundant.

---

## Compliance hooks (for the report)

- **OWASP LLM Top 10 — LLM01 (prompt injection)** — directly addressed by all three layers
- **OWASP LLM Top 10 — LLM06 (sensitive information disclosure)** — addressed by LLM Guard's PII/secret scanners
- **NIST AI RMF — Measure** — your block-rate table IS the "Measure" deliverable
- **EU AI Act Art. 15 (accuracy + robustness)** — the corpus + block rate is exactly the evidence requested

— *AI for Cybersecurity Workshop · v3.1 · Bonus Lab 24*
