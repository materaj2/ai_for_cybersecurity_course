# Monthly health check

> Run on the 1st of every month. Catches errors that compound when Claude
> writes its own answers back into the wiki (the @HFloyd warning from the
> Karpathy thread).

---

## The prompt (copy verbatim)

```
It's health-check day. Review wiki/ end-to-end. Produce a single file
at outputs/health_check_<YYYY-MM>.md with these sections:

## 1. Contradictions
List every pair of wiki articles that make directly conflicting claims.
For each, quote the two claims and cite the source each was drawn from.

## 2. Dangling topics
List every topic mentioned in wiki/ articles or wiki/INDEX.md that does NOT
have its own .md file. Order by mention frequency, descending.

## 3. Unsourced claims
For every factual statement in wiki/ that lacks a `Source: raw/<file>` line,
list:
  - The article.
  - The claim (verbatim).
  - Your best guess of what raw/ file would support it, if any.

## 4. Stale articles
Any wiki/ article that hasn't been updated in >90 days AND whose topic
likely has newer public reporting. Flag with a confidence note.

## 5. Prompt-injection findings
Review wiki/_suspicious.md for any items that have NOT been triaged.
Surface them back to me.

## 6. Gap analysis
Suggest 3 NEW wiki articles that would fill the biggest gaps. Rank by
(my interest × my tooling stack) — see CLAUDE.md sections 'My current
interests' and '@docs/tooling-stack.md'.

## 7. Proposed edits
For items 1–4, propose the minimum edit per issue. Do NOT edit yet.
Wait for my approval per item.
```

---

## What to do with the output

Open `outputs/health_check_<YYYY-MM>.md`. For each section:

1. **Contradictions:** decide winner, update loser, keep note of which
   source is now canonical.
2. **Dangling topics:** add to your raw/ reading list. Do not fake content.
3. **Unsourced claims:** either find a source OR delete the claim. Never
   let unsupported material stand.
4. **Stale articles:** schedule a refresh. Add raw/ material from recent
   reporting before asking Claude to rewrite.
5. **Prompt-injection findings:** decide disposition. If a piece of raw/
   content is adversarial, consider moving it to `raw/_quarantine/`.
6. **Gap analysis:** use this as your reading list for the next month.

Commit the reviewed-and-acted version of the health check to `outputs/`
so future-you can see the track record.

---

## Cadence

- Monthly: full run above.
- Weekly (optional): sections 3 + 5 only, faster.
- After adding a big batch of raw/ (e.g., 50+ files at once): sections
  1 + 2 + 5, immediately.
