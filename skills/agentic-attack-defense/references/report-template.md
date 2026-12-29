# Report template

Use this layout for the Phase 4 report. Keep it plain: the reader may not be a security specialist. Never include secret values, only their location and type.

```markdown
# Security hardening review: <system name>

Date: <date> · Scope: <what was in scope> · Out of scope: <what was not> · Reviewer: <agent/person>

## Summary

<Three to five sentences: the biggest risks in plain words, what to do first, and what is already good.>

| Severity | Count |
|---|---|
| Critical | n |
| High | n |
| Medium | n |
| Low | n |

## Findings

### C1. <Short title> (Critical)

- **Area:** <control area from the catalogue>
- **Evidence:** <command run and what it showed, or file:line, or config value. No secret values.>
- **Impact:** <what an attacker could do, in one or two sentences>
- **Chain:** <other findings this combines with, if any>
- **Fix:** <specific change>
- **Effort:** <hours / days> · **Reversible:** <yes/no> · **Owner:** <team or person>

<repeat for each finding, highest severity first>

## Already in place

<Controls verified as working, with evidence. This tells the reader what not to break.>

## 30-day plan

| Week | Action | Finding | Owner |
|---|---|---|---|
| 1 | | | |
| 2 | | | |
| 3 | | | |
| 4 | | | |

## Not recommended now

<Products or ideas that came up and why they should wait.>

## Metrics to track

<The chosen metrics, current value if known, and target.>

## Not checked

<Anything in scope that could not be checked, and why (no access, out of time, needs approval).>
```
