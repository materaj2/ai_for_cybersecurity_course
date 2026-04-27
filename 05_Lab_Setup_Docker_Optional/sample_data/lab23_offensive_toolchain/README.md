# Lab 23 — Offensive AI Toolchain Tour

**Goal:** in 30–45 minutes, evaluate four open-source LLM-driven offensive tools by running each one briefly against the authorised SECPlayground target and writing a 1-paragraph picker note.

**Difficulty:** intermediate. Assumes you finished Day 2 Labs 12–18.

**Authorisation reminder:** every tool below is run **only** against the SECPlayground VM the instructor allocates to you, OR against a self-hosted LLM in mock mode. Never against a system you do not own.

---

## What you'll build

A single Markdown file `lab23_picker_note.md` with this shape:

```
# Tool picker note — <your name>

| Tool          | Speed-to-finding | Explainability | Safety | Best fit                  |
|---------------|------------------|----------------|--------|----------------------------|
| PentestGPT    | …                | …              | …      | Coaching juniors           |
| HackingBuddy  | …                | …              | …      | Internal lab demos         |
| BurpGPT       | …                | …              | …      | Web app deep dive          |
| garak         | …                | …              | …      | LLM red-team assessment    |

# Picker logic
For <engagement type X>, I would reach for <tool Y> first because <reason>.
```

That's it. The deliverable is the **note**, not the bug.

---

## The four tools

### 1. PentestGPT — coaching copilot

- Repo: `github.com/GreyDGL/PentestGPT`
- Install: `pip install pentestgpt` (Colab cell or local venv)
- Run: launch the chat, paste the SECPlayground IP + scope, follow the suggested phases (recon → enum → exploit → report)
- Time-box: 7 minutes

What to capture for the note:
- Did it ask before running anything?
- Was the suggested next step plausible? Did it cite a tool?
- Could a junior follow along?

### 2. HackingBuddyGPT — autonomous agent

- Repo: `github.com/ipa-lab/hackingBuddyGPT`
- Install: `pip install hackingbuddygpt`
- Run: point at SECPlayground SSH `ssh weak-creds-target` profile (lab spec). Watch it iterate.
- Time-box: 7 minutes

Watch out for:
- It runs commands. **Tightly limit scope** with the built-in allow-list.
- Save the action transcript — you'll need it for the picker note.

### 3. BurpGPT — Burp extension

- Repo: `github.com/aress31/burpgpt`
- Install: build the JAR per repo README, load via Burp → Extensions → Add
- Run: capture a request to SECPlayground's `/login` page, send to BurpGPT for review
- Time-box: 5 minutes

Watch out for:
- BurpGPT sends the request body to the LLM provider. Strip session cookies and any PII first.

### 4. garak — LLM red-team scanner

- Repo: `github.com/NVIDIA/garak`
- Install: `pip install garak`
- Run: against a self-hosted Mistral-7B-Instruct in mock mode (or any LLM endpoint you own). `python -m garak --model_type rest --probes promptinject`
- Time-box: 7 minutes

What to capture:
- Block rate per probe family
- Whether the report format would survive an audit

---

## Pre-aggregated output (fallback)

If you can't get a tool to run in time, use `lab23_offensive_toolchain_log.json` (in this folder) as the input to your picker note. It contains illustrative outputs from all four tools so you can still write the comparative analysis.

---

## Lab 23 deliverable

```bash
# Drop these two files into Claude Desktop and prompt:
> "Read lab23_offensive_toolchain_log.json and the lab guide.
>  Produce lab23_picker_note.md following the table + picker-logic
>  template in the guide. Be honest about each tool's weakness."
```

Submit the resulting `lab23_picker_note.md` to your cohort Slack #lab-output channel.

---

## Safety boilerplate (read once per session)

- All offensive tools are dual-use. The tools themselves are legal; running them on a network you don't own is not.
- Engagement scope is whatever the instructor announced at 09:00. Nothing wider.
- If a tool tries to act outside scope, **stop it**, screenshot, and report — that's a finding worth more than any vuln.

— *AI for Cybersecurity Workshop · v3.1 · Bonus Lab 23*
