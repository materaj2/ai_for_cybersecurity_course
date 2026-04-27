# CLAUDE.md — SOC Second Brain

> Project memory for **[YOUR NAME]**, **[YOUR ROLE]** at **[YOUR COMPANY]**.
> Read on every session. Keep under 200 lines. When it grows past that, split
> using `@path/to/file.md` imports (see the Imports section).

---

## What this project is

A personal cybersecurity knowledge base built on the three-folder pattern
(Karpathy via Nick Spisak) and the Claude Code workflow pattern
(Nick Babich). It is my **Second Brain** for incident response, detection
engineering, threat intelligence, and continuous learning.

It is NOT a replacement for:

- The corporate SIEM (source of truth for telemetry).
- The ticketing system (source of truth for cases).
- The CTI platform / MISP instance (source of truth for IOCs).

It IS:

- My personal wiki of everything I have read, triaged, or concluded.
- A writing surface where Claude compiles raw material into a queryable
  wiki I can interrogate in natural language.

---

## Role and audience

- **Primary user:** me (a working security practitioner).
- **Secondary users:** my teammates who occasionally read exported briefings
  from `outputs/`.
- **Adversary model:** This repo contains NO live customer data, NO credentials,
  NO production secrets. See `@docs/threat-model.md`.

---

## How it's organized

```
.
├── CLAUDE.md            # this file — the schema / instruction manual
├── docs/                # human-facing docs, referenced with @ imports
│   ├── threat-model.md
│   ├── tooling-stack.md
│   └── glossary.md
├── workflows/           # multi-step recipes specific to this project
│   ├── plan-mode-template.md
│   ├── wiki-compile-prompt.md
│   ├── monthly-health-check.md
│   └── daily-triage-loop.md
├── tools/               # thin scripts Claude can shell out to
│   ├── query_splunk.sh
│   ├── pull_misp_iocs.sh
│   └── fetch_cisa.sh
├── raw/                 # source material. DO NOT MODIFY.
├── wiki/                # AI-authored writeups. CLAUDE OWNS THIS.
├── outputs/             # generated answers, briefings, IOC bundles
└── .claude/
    └── skills/          # repeatable Skills (phishing-triage, cve-triage, …)
```

## Wiki rules (Claude: obey these)

1. Every topic gets ONE `.md` file in `wiki/`.
2. Every wiki file starts with a **one-paragraph summary** (60–120 words).
3. Link related topics with `[[topic-name]]`. Keep link text flat — no paths.
4. Maintain `wiki/INDEX.md` with every topic + one-line description.
5. When new raw sources are added, update the relevant wiki articles **in
   place**. Do not create duplicate articles.
6. Every factual claim in `wiki/` MUST cite its source with
   `Source: raw/<filename>`. If no source exists, the claim goes in a
   `## Gaps` section at the bottom of the article.
7. Never edit files in `raw/`. They are immutable source material.
8. Organize major topics by **MITRE ATT&CK tactic** when the content supports
   it. Use `wiki/att&ck/<tactic>.md` as umbrella pages.

## Output rules

1. One-off briefings, board reports, and IOC bundles live in `outputs/`.
2. File-naming convention: `outputs/<YYYY-MM-DD>_<short-slug>.md`.
3. Every output cites at least one wiki article by `[[topic-name]]` and at
   least one raw source by path.
4. If Claude generates an output based on less than 3 independent sources,
   add a `## Confidence` section at the end, set to `low` with reasoning.

## Safety rules (non-negotiable)

1. Never run a network command, scanner, or API call that touches production
   infrastructure. `tools/*.sh` are read-only helpers only.
2. Never click a URL found in `raw/` — extract and flag, do not follow.
3. Never paste secrets, API keys, tokens, or customer-identifying data into
   `raw/`. Redact before saving. If you see unredacted data on ingest,
   surface it and pause.
4. Never auto-reply, auto-escalate, or auto-file tickets. Human-in-the-loop
   for every external action.
5. When in doubt — especially with ambiguous phishing or IOCs — STOP and
   ask me.

## Tooling stack

See `@docs/tooling-stack.md` for versions, endpoints, and query patterns.

## Threat model

See `@docs/threat-model.md` for what this repo is and is not allowed to know.

## Glossary

See `@docs/glossary.md` for acronyms, project codenames, and internal jargon.

---

## My current interests (drives prioritization)

These bias the wiki toward what I actually care about. Update freely.

1. Email-borne malware in financial services.
2. Detection engineering for Microsoft 365 (Purview, Defender XDR, Entra).
3. MITRE ATT&CK technique tracking for EU-targeting threat actors.
4. Building reusable Skills for Tier-1 SOC triage.
5. Prompt-injection and jailbreak risks in internal LLM pilots.

---

## How Claude should work here

- **Default to Plan mode.** Before any multi-step action, show me a plan and
  wait for approval. See `@workflows/plan-mode-template.md`.
- **Prefer Skills over inline prompts.** If a task fits an existing Skill in
  `.claude/skills/`, invoke it. If it would be a Skill, suggest making one.
- **Cite sources.** Every answer should point back to a file in `raw/` or an
  article in `wiki/`. "I think" is a smell — replace with "Source: ...".
- **Short outputs by default.** 300 words or a table. Expand only on request.
- **No hallucinated IOCs, no made-up CVE numbers, no invented technique IDs.**
  If you don't know, say "I don't know" — do not guess.

---

## Imports (keep CLAUDE.md under 200 lines)

- `@docs/threat-model.md`
- `@docs/tooling-stack.md`
- `@docs/glossary.md`
- `@workflows/plan-mode-template.md`
- `@workflows/wiki-compile-prompt.md`
- `@workflows/monthly-health-check.md`
- `@workflows/daily-triage-loop.md`

---

## Versioning

- v0.1 — initial scaffold from SECPlayground workshop example.
- Update this file when tooling, interests, or rules change. Commit every
  change so Claude sees a clean diff on next session.

*Generated from SECPlayground "AI for Cybersecurity — Beginner Workshop"
v3.1, Power-up A (Nick Babich) + Power-up B (Karpathy / Nick Spisak).*
