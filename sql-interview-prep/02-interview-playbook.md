# Interview Playbook — Live SQL for StratOps

Use this script in every live SQL interview (CoderPad, HackerRank, whiteboard, or shared Google Doc).

---

## 0. Opening (30–60 seconds)

When you get the prompt, say something like:

> "I'll clarify the metric and table grain first, outline the steps, then write the query in CTEs. Happy to adjust if you want a different definition."

This buys you structure credit immediately.

---

## 1. Clarify before you code (2–4 minutes)

Ask / state:

1. **Metric definition** — "Is conversion = users who completed step B / users who completed step A in the same week?"
2. **Time window** — calendar month vs trailing 30 days; timezone
3. **Grain** — "Is `orders` one row per order or per line item?"
4. **Population** — all users, paid only, exclude test accounts?
5. **Output shape** — one number, trend by week, or ranked list?

If the interviewer is vague, **pick a reasonable definition out loud** and proceed:

> "I'll define retention as users with any order in month M+1 after first order in month M. I'll note that as an assumption."

---

## 2. Sketch the plan (1–2 minutes)

On the doc / whiteboard, write steps — not SQL yet:

```
1. first_order per user
2. activity in month M+1
3. join → retained flag
4. group by cohort_month → retention_rate
```

Interviewers love this. It also prevents join mistakes.

---

## 3. Write SQL in business-shaped CTEs

```sql
WITH first_orders AS (
  -- one row per user: first purchase
  ...
),
retained AS (
  -- users with an order in the next calendar month
  ...
)
SELECT ...
```

Rules of thumb:

- Name CTEs after business concepts, not `t1` / `a`
- Comment only when grain is non-obvious
- Prefer `LEFT JOIN` when you need "everyone in A, whether or not in B"
- Prefer `INNER JOIN` when the event requires both sides

---

## 4. Sanity-check before you declare done

Say these checks out loud:

| Check | Example |
|-------|---------|
| Double-counting | Line items vs orders |
| NULL traps | `LEFT JOIN` then filter in `WHERE` turns it into inner |
| Denominator | Who is in the base population? |
| Date edges | Inclusive end date? Month vs 30 days? |
| Ties | Top 3 with ties — `RANK` vs `ROW_NUMBER`? |

Quick anti-pattern to avoid:

```sql
-- BAD: filters away non-matches after LEFT JOIN
SELECT c.customer_id, o.order_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'completed';  -- kills customers with no orders
```

Fix: put the filter in the `ON` clause or a subquery/CTE.

---

## 5. Deliver the insight (1–2 minutes)

Never end on a result table. Add:

1. **What the number means** — "Activation fell 4 pts WoW"
2. **Likely drivers to investigate next** — channel mix, onboarding step X, seasonality
3. **Decision implication** — "I'd pause spend on Channel B until we fix step 2 drop-off"
4. **Follow-up query** — "Next I'd break this by device and signup source"

---

## 6. If you get stuck

| Situation | Move |
|-----------|------|
| Blank on syntax | Write the CTE skeleton + English in comments; ask to look up syntax if allowed |
| Wrong join | State the grain again; redraw 2 sample rows |
| Running out of time | Finish a correct simpler metric; say what you'd add |
| Dialect unknown | Use ANSI SQL; note "in BigQuery I'd use DATE_TRUNC" |

Never apologize at length. Reset:

> "Let me restart from the grain. One row in orders is one purchase…"

---

## 7. Communication cheat phrases

- "I'm treating `orders` as one row per order."
- "I'll left join so users with zero activity still appear as 0."
- "Using `COUNT(DISTINCT user_id)` to avoid double-counting."
- "Window function here so I can keep row-level detail and rank within group."
- "Assumption: 'active' = any session, not just purchase."

---

## 8. Whiteboard vs IDE

**Whiteboard / Doc**

- Pseudocode CTEs are fine
- Perfect syntax < clear logic
- Draw a tiny example table (3 users) if joins are fuzzy

**IDE / CoderPad with runnable DB**

- Run early on a tiny subset (`LIMIT` / sample)
- Show intermediate CTE results if stuck
- Fix with evidence: "row count jumped — I doubled on line items"

---

## 9. Behavioral add-on (often asked)

Prepare 60-second stories:

1. Used SQL to find a root cause (funnel, cohort, anomaly)
2. Challenged a metric definition with a stakeholder
3. Traded off speed vs rigor under deadline

Structure: situation → query approach → insight → decision/impact.

---

## 10. 60-second pre-interview checklist

- [ ] Know company's likely stack (BQ / Snowflake / Postgres)
- [ ] Review 5 skeletons from metrics glossary
- [ ] One funnel + one retention query cold
- [ ] Sleep > cramming new window frame syntax
