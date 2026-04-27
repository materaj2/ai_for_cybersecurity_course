#!/usr/bin/env python3
"""
sigma_test.py — Run a (or every) Sigma rule against a JSON log file
and print which events match.

Usage:
    # Test ONE rule against the log
    python3 sigma_test.py 01_sql_injection.yml ../lab4_webapp_logs.json

    # Test EVERY rule in this folder against the log
    python3 sigma_test.py . ../lab4_webapp_logs.json

This is a *minimal* matcher built for the workshop. It supports:
  - exact field equality           field: value
  - modifiers                      field|contains:, |startswith:, |endswith:, |re:
  - 'all of selection_*' / '1 of selection_*' style conditions
  - boolean conditions             (selA or selB) and not filterC
  - count() thresholds             | count() by src_ip > N
  - timeframe windowing            timeframe: 5m / 10m

For production use, point your real Sigma rules at a real SIEM via
sigma-cli. This script exists so students can verify rules end-to-end
without a SIEM during the workshop.
"""
from __future__ import annotations

import json
import re
import sys
from collections import defaultdict
from datetime import datetime, timedelta
from pathlib import Path
from typing import Any, Iterable

import yaml  # PyYAML — comes with Colab; pip install pyyaml otherwise


# ---------------------------------------------------------------- selections
def _check_one(value: Any, modifier: str, target: Any) -> bool:
    """Return True if `value` matches `target` under `modifier`."""
    if value is None:
        return False
    sval = str(value)
    if isinstance(target, list):
        return any(_check_one(value, modifier, t) for t in target)
    starg = str(target)
    if modifier == "" or modifier == "equals":
        return sval == starg
    if modifier == "contains":
        return starg.lower() in sval.lower()
    if modifier == "startswith":
        return sval.lower().startswith(starg.lower())
    if modifier == "endswith":
        return sval.lower().endswith(starg.lower())
    if modifier == "re":
        return bool(re.search(starg, sval))
    raise ValueError(f"Unsupported modifier: {modifier}")


def _selection_matches(event: dict, sel: dict) -> bool:
    """All key:value pairs in `sel` must match the event."""
    for key, target in sel.items():
        # Split  "field|modifier"  →  field, modifier
        if "|" in key:
            # handle |contains|all separately
            parts = key.split("|")
            field = parts[0]
            mods = parts[1:]
            if "all" in mods:
                mods.remove("all")
                # `|all` requires every target item to match
                if not isinstance(target, list):
                    target = [target]
                modifier = mods[0] if mods else ""
                if not all(_check_one(event.get(field), modifier, [t]) for t in target):
                    return False
                continue
            modifier = mods[0] if mods else ""
        else:
            field, modifier = key, ""
        if not _check_one(event.get(field), modifier, target):
            return False
    return True


# ---------------------------------------------------------------- conditions
_TOKEN_RE = re.compile(r"\b(and|or|not|of|all|1)\b|[()]|[\w\*_]+")


def _eval_condition(cond: str, sel_results: dict[str, bool]) -> bool:
    """
    Tiny boolean evaluator. Supports:
      - selection
      - selectionA and selectionB
      - selectionA or not filterC
      - 1 of selection_*
      - all of selection_*
    """
    cond = cond.strip()

    def expand_glob(pattern: str, op: str) -> str:
        keys = [k for k in sel_results if re.fullmatch(pattern.replace("*", ".*"), k)]
        if not keys:
            return "False"
        joined = (" or " if op == "1" else " and ").join(keys)
        return f"({joined})"

    # "1 of selection_*"  /  "all of selection_*"
    cond = re.sub(
        r"\b(1|all)\s+of\s+([\w\*]+)",
        lambda m: expand_glob(m.group(2), m.group(1)),
        cond,
    )

    py = " ".join(
        ("(" + str(sel_results[t]) + ")" if t in sel_results else t)
        for t in re.findall(r"\b\w+\b|[()]", cond)
    )
    return bool(eval(py, {"True": True, "False": False, "and": None, "or": None, "not": None}))


# ---------------------------------------------------------------- count() ops
_COUNT_RE = re.compile(
    r"^\s*([\w\*]+)\s*\|\s*count\(\)\s*(?:by\s+(\w+))?\s*([<>]=?)\s*(\d+)\s*$"
)


def _eval_count(rule: dict, matched_events: list[dict]) -> list[dict]:
    """If condition uses count() by field > N, group + threshold-filter matches."""
    cond = rule["detection"]["condition"]
    m = _COUNT_RE.match(cond)
    if not m:
        return matched_events  # no count() — return as-is

    sel_name, by_field, op, n = m.groups()
    n = int(n)
    op_map = {">": (lambda a, b: a > b), ">=": (lambda a, b: a >= b),
              "<": (lambda a, b: a < b), "<=": (lambda a, b: a <= b)}
    cmp = op_map[op]

    if not by_field:
        return matched_events if cmp(len(matched_events), n) else []

    # timeframe windowing — slide a window over the events
    timeframe = rule["detection"].get("timeframe")
    if not timeframe:
        groups: dict[Any, list[dict]] = defaultdict(list)
        for e in matched_events:
            groups[e.get(by_field)].append(e)
        out: list[dict] = []
        for events in groups.values():
            if cmp(len(events), n):
                out.extend(events)
        return out

    # Parse "5m" / "1h"
    tf_match = re.match(r"(\d+)([smh])", timeframe)
    if not tf_match:
        return matched_events
    qty, unit = int(tf_match.group(1)), tf_match.group(2)
    unit_map = {"s": "seconds", "m": "minutes", "h": "hours"}
    delta = timedelta(**{unit_map[unit]: qty})

    out = []
    by_groups: dict[Any, list[dict]] = defaultdict(list)
    for e in matched_events:
        by_groups[e.get(by_field)].append(e)

    for events in by_groups.values():
        events.sort(key=lambda e: e.get("timestamp", ""))
        # sliding window
        from datetime import datetime as dt_cls
        timestamps = []
        for ev in events:
            ts = dt_cls.fromisoformat(ev["timestamp"].replace("Z", "+00:00"))
            timestamps.append(ts)
        for i in range(len(events)):
            j = i
            while j < len(events) and (timestamps[j] - timestamps[i]) <= delta:
                j += 1
            if cmp(j - i, n):
                out.extend(events[i:j])
                break
    # dedupe preserving order
    seen, deduped = set(), []
    for e in out:
        rid = e.get("request_id") or id(e)
        if rid not in seen:
            seen.add(rid)
            deduped.append(e)
    return deduped


# ---------------------------------------------------------------- driver
def run_rule(rule_path: Path, events: list[dict]) -> tuple[str, list[dict]]:
    """Run one rule (or every rule in a multi-document YAML) against events."""
    docs = list(yaml.safe_load_all(rule_path.read_text()))
    docs = [d for d in docs if d]   # drop None / empty separator docs

    # First pass — index any building-block rules by `name` so correlation
    # rules in the same file can reference them.
    by_name: dict[str, dict] = {}
    for rule in docs:
        if "name" in rule and "detection" in rule:
            by_name[rule["name"]] = rule

    results: list[tuple[str, list[dict]]] = []
    for rule in docs:
        title = rule.get("title", rule_path.name)

        # CASE 1 — correlation rule (modern Sigma).
        if "correlation" in rule:
            matched = _run_correlation(rule, by_name, events)
            results.append((title, matched))
            continue

        # CASE 2 — plain detection rule.
        detection = rule.get("detection") or {}
        if not detection:
            continue

        selections = {k: v for k, v in detection.items() if k not in {"condition", "timeframe"}}
        matched = []
        for event in events:
            sel_results = {name: _selection_matches(event, sel) for name, sel in selections.items()}
            try:
                if _eval_condition(detection["condition"].split("|", 1)[0], sel_results):
                    matched.append(event)
            except Exception as e:
                print(f"  ! condition error in {rule_path.name} ({title}): {e}", file=sys.stderr)
                matched = []
                break

        # Legacy pipe count() clauses (only if encountered)
        if "count(" in detection.get("condition", ""):
            matched = _eval_count(rule, matched)

        results.append((title, matched))

    if len(results) == 1:
        return results[0]
    return results


def _run_correlation(rule: dict, by_name: dict[str, dict], events: list[dict]) -> list[dict]:
    """Execute a Sigma correlation rule (event_count or value_count)."""
    corr = rule["correlation"]
    ctype = corr.get("type")
    referenced = corr.get("rules") or []
    group_by = corr.get("group-by") or []
    timespan = corr.get("timespan", "")
    cond = corr.get("condition") or {}

    # 1. Run each referenced building-block to get the candidate event set.
    candidates: list[dict] = []
    for ref_name in referenced:
        ref = by_name.get(ref_name)
        if not ref:
            continue
        det = ref.get("detection") or {}
        sels = {k: v for k, v in det.items() if k != "condition"}
        for ev in events:
            sel_results = {n: _selection_matches(ev, s) for n, s in sels.items()}
            if _eval_condition(det["condition"].split("|", 1)[0], sel_results):
                candidates.append(ev)

    if not candidates:
        return []

    # 2. Parse timespan
    tf = re.match(r"(\d+)([smh])", timespan or "")
    delta = None
    if tf:
        unit_map = {"s": "seconds", "m": "minutes", "h": "hours"}
        delta = timedelta(**{unit_map[tf.group(2)]: int(tf.group(1))})

    # 3. Threshold parsing (gte / gt / lte / lt / eq)
    threshold_op, threshold_n = None, 0
    for op_name in ("gte", "gt", "lte", "lt", "eq"):
        if op_name in cond:
            threshold_n = int(cond[op_name])
            threshold_op = {"gte": ">=", "gt": ">", "lte": "<=",
                            "lt": "<", "eq": "=="}[op_name]
            break
    cmp_func = {">=": (lambda a, b: a >= b),
                ">":  (lambda a, b: a >  b),
                "<=": (lambda a, b: a <= b),
                "<":  (lambda a, b: a <  b),
                "==": (lambda a, b: a == b)}.get(threshold_op or ">=", lambda a, b: a >= b)

    # 4. Group by the chosen field(s)
    groups: dict = defaultdict(list)
    for ev in candidates:
        key = tuple(ev.get(g) for g in group_by) if group_by else ("_all",)
        groups[key].append(ev)

    out: list[dict] = []
    count_field = cond.get("field") if ctype == "value_count" else None

    # 5. For each group, slide a window and threshold-check
    for key, group_events in groups.items():
        group_events.sort(key=lambda e: e.get("timestamp", ""))
        for i, anchor in enumerate(group_events):
            try:
                anchor_ts = datetime.fromisoformat(anchor["timestamp"].replace("Z", "+00:00"))
            except Exception:
                continue
            window: list[dict] = []
            for ev in group_events[i:]:
                try:
                    ev_ts = datetime.fromisoformat(ev["timestamp"].replace("Z", "+00:00"))
                except Exception:
                    continue
                if delta and (ev_ts - anchor_ts) > delta:
                    break
                window.append(ev)
            # Compute the metric for this window
            if ctype == "value_count" and count_field:
                metric = len({e.get(count_field) for e in window})
            else:  # event_count default
                metric = len(window)
            if cmp_func(metric, threshold_n):
                out.extend(window)
                break  # one alert per group per scan

    # Dedupe
    seen, deduped = set(), []
    for e in out:
        rid = e.get("request_id") or id(e)
        if rid not in seen:
            seen.add(rid)
            deduped.append(e)
    return deduped


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(1)
    rule_arg, log_arg = Path(sys.argv[1]), Path(sys.argv[2])

    print(f"📂 Loading log: {log_arg}")
    events = json.loads(log_arg.read_text())
    print(f"   → {len(events):,} events\n")

    if rule_arg.is_dir():
        rules = sorted(p for p in rule_arg.glob("*.yml") if p.name != "README.md")
    else:
        rules = [rule_arg]

    print(f"🔬 Testing {len(rules)} rule(s)...\n")
    print(f"{'Rule':<55}  {'Hits':>6}  Top source IP(s)")
    print("─" * 90)

    grand_total = 0
    last_matched: list[dict] = []
    for rp in rules:
        result = run_rule(rp, events)
        # Normalise: run_rule may return (title, matches) OR list of those
        result_list = result if isinstance(result, list) else [result]

        for title, matched in result_list:
            grand_total += len(matched)
            last_matched = matched
            ips = defaultdict(int)
            for e in matched:
                ips[e.get("src_ip", "?")] += 1
            top = ", ".join(f"{ip} ({n})" for ip, n in sorted(ips.items(), key=lambda x: -x[1])[:2])
            title_short = title[:53] + "…" if len(title) > 54 else title
            print(f"{title_short:<55}  {len(matched):>6}  {top}")

    print("─" * 90)
    print(f"{'TOTAL':<55}  {grand_total:>6}\n")

    # Show first 3 example matches when testing exactly one rule
    if len(rules) == 1 and last_matched:
        print("\n🔍 First 3 example matches:\n")
        for e in last_matched[:3]:
            ts = e.get("timestamp", "")
            ip = e.get("src_ip", "")
            method = e.get("method", "")
            path = (e.get("path", "") or "")[:90]
            print(f"  {ts}  {ip:<18}  {method:<5}  {path}")


if __name__ == "__main__":
    main()
