# Daily triage loop

> 15-minute morning routine. Use the Second Brain to get ready for the day.

---

## Step 1 — Ingest overnight intel (5 min)

```
agent-browser open https://www.cisa.gov/news-events/alerts
agent-browser get text "article" > raw/cisa_$(date +%F).md

agent-browser open https://www.cisa.gov/known-exploited-vulnerabilities-catalog
agent-browser get text "table" > raw/kev_$(date +%F).md
```

(Replace URLs with your vendor / ISAC / TI source list in `tools/fetch_cisa.sh`.)

## Step 2 — Incremental compile (5 min)

Paste the "Incremental run" block from `@workflows/wiki-compile-prompt.md`
into Claude Code, listing the new files from Step 1.

## Step 3 — Ask your three questions (5 min)

```
Using only wiki/, answer these three questions. Short answers, cite sources.

1. Any NEW technique relevant to [my top interest from CLAUDE.md] shipped
   in the overnight intel? If yes, list TTPs with ATT&CK IDs.

2. Any item in the CISA KEV update that is in my tooling stack
   (see @docs/tooling-stack.md)? If yes, flag with CVSS and due date.

3. One detection engineering TODO: what is the single highest-leverage
   detection rule I could add today based on overnight intel? Propose a
   Sigma draft.
```

Save the answer to `outputs/briefing_<YYYY-MM-DD>.md`.

## Step 4 — Act

- The ATT&CK TTPs from question 1: feed them into your threat-hunting queue.
- The KEV items from question 2: open a ticket in whichever system your
  team uses (DO NOT let Claude open tickets on its own).
- The Sigma draft from question 3: review, test, and promote through your
  detection-as-code pipeline.

---

## When to skip the loop

- You're on-call with a live incident — skip, do the incident first, run
  the loop at handoff instead.
- Vacation / PTO — do not try to catch up on missed days. Run one loop
  that covers the full gap. The wiki will cluster it correctly.
- Your raw/ is already >2 GB — it's time to archive. Move raw/ older than
  1 year to `raw/_archive/<YYYY>/` and run the re-compile workflow.
