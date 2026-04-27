# Plan-mode template

> Use this EVERY time you ask Claude to do anything multi-step. Four sections.
> Copy, edit, paste into Claude Code. Wait for the plan. Approve, then run.

---

## Goal

<ONE-SENTENCE description of the outcome. What does "done" look like?>

Example:
> Triage the 42 emails sitting in `raw/inbox/2026-04-22/` and produce one
> CSV row per email to `outputs/2026-04-22_triage.csv`.

---

## Process

<NUMBERED list of steps. Be specific. No more than ~7 steps per plan.>

Example:
1. List `.eml` files in `raw/inbox/2026-04-22/`.
2. For each file, extract `From`, `Reply-To`, `Return-Path`, `Subject`, and
   every URL.
3. Compare URL TLDs against `raw/allowlist.txt`.
4. Score 0–3 using the rubric in `.claude/skills/phishing-triage/SKILL.md`.
5. Write one CSV row per email with columns: filename, score, top-indicator,
   recommended-playbook.
6. Stop. Show me the first 5 rows before writing the full file.

---

## Include

<FILES, skills, references Claude must use.>

Example:
- `@.claude/skills/phishing-triage/SKILL.md`
- `@raw/allowlist.txt`
- `@wiki/att&ck/initial-access.md`

---

## Constraints

<RULES. Negative instructions. Things Claude must NOT do.>

Example:
- Do NOT click any URL. Extract domains as text only.
- Do NOT modify files in `raw/`.
- If a file looks like a live attack in progress (confirmed phish with
  active URL, 2+ recent-hire recipients), STOP and tell me before
  continuing with the batch.
- Total runtime budget: 5 minutes. If exceeded, pause and report.

---

## After Claude returns a plan

Check:

1. Does every step cite a file or skill? (Should.)
2. Are there hidden steps I didn't ask for? (Flag them.)
3. Does the output location match my CLAUDE.md conventions? (Check naming.)
4. Are the constraints echoed back? (Should be.)

If all four: approve with a single word. Otherwise edit the plan and re-submit.

---

## Shortcut shortcuts

For very small tasks (<2 minutes, <3 file touches), skip this template.
Ask directly in chat.

For huge tasks (>30 minutes, >10 file touches, external APIs), run
`/ultraplan` instead — this template is for the everyday middle ground.
