# Metrics Glossary — Business ↔ SQL

Memorize definitions *and* the SQL skeleton. Interviewers often care more about the definition than fancy syntax.

---

## North-star style metrics

### GMV / Revenue

- **Def:** sum of order value (confirm gross vs net of discounts/refunds)
- **SQL:** `SUM(revenue)` with status/date filters
- **Ask:** gross merchandise value vs recognized revenue?

### AOV (Average Order Value)

- **Def:** `SUM(revenue) / COUNT(DISTINCT order_id)`
- **Trap:** averaging line items instead of orders

### Active users (DAU / WAU / MAU)

- **Def:** distinct users with a qualifying event in the period
- **SQL:** `COUNT(DISTINCT user_id)` where event in window
- **Ask:** what counts as activity — any session, key action, or purchase?

---

## Funnel & conversion

### Step conversion rate

- **Def:** users completing step N+1 / users completing step N (same cohort window)
- **Skeleton:** pivot step flags per user → sum → divide
- **Ask:** same-session funnel vs anytime-within-7-days?

### Activation rate

- **Def:** % of new signups who hit the "aha" event within N days
- **SQL:** first signup + activation event within interval
- **Ops angle:** often the best early warning metric

### Checkout conversion

- **Def:** completed purchases / checkout starts
- **Trap:** bot traffic and abandoned duplicates

---

## Retention & cohorts

### N-day retention

- **Def:** % of users acquired on day 0 who are active on day N (or within day N window — clarify!)
- **Classic product:** active on day N
- **Classic commerce:** repeat purchase within N days

### Month-1 retention (commerce)

- **Def:** users with a purchase in calendar month after first-purchase month
- **Skeleton:** first_order CTE → activity join → rate by cohort_month

### Churn

- **Def (sub):** cancel / fail renewal in period ÷ starting subscribers
- **Def (activity):** no activity for N days — "silent churn"
- **Ask:** voluntary vs involuntary (failed payment)

---

## Growth & period comparisons

### MoM / WoW growth

- **Def:** `(this - prior) / prior`
- **SQL:** aggregate by period → `LAG` → ratio
- **Say:** "I'll use calendar weeks starting Monday unless you prefer trailing 7 days."

### New vs returning buyers

- **Def:** first-ever order in period vs had prior order
- **SQL:** compare `order_date` to `MIN(order_date)` per user

### Organic vs paid contribution

- **Def:** share of signups/revenue by channel group
- **SQL:** `CASE` channel map → group → share of total (`SUM() OVER ()`)

---

## Customer value

### LTV (simplified interview version)

- **Def:** total revenue per customer over horizon (90d / 365d / lifetime)
- **SQL:** sum revenue per user in window after first order
- **Caveat:** true LTV needs margin, refunds, and often a model — say so

### Repeat purchase rate

- **Def:** % of buyers with ≥ 2 orders in period or ever
- **SQL:** count users with `COUNT(orders) >= 2`

### Time to second order

- **Def:** median/avg days between first and second order
- **SQL:** first two orders via `ROW_NUMBER` → date diff

---

## Ops / efficiency

### Fill rate / SLA attainment

- **Def:** on-time deliveries / total deliveries
- **SQL:** `AVG(CASE WHEN delivered_at <= promised_at THEN 1.0 ELSE 0 END)`

### Ticket volume & backlog

- **Def:** created vs resolved; open = created cumulative − resolved cumulative
- **SQL:** daily counts + running sum windows

### Sales attainment

- **Def:** closed revenue / quota
- **SQL:** join reps → opportunities → period rollup

---

## Metric definition checklist (say this)

For any metric in an interview:

1. **Numerator**
2. **Denominator**
3. **Time window**
4. **Population filters**
5. **Grain**

Example — "activation rate":

> Numerator = users with `event = 'first_value_action'` within 7 days of signup. Denominator = users who signed up in the week. Window = signup week cohorts. Exclude internal accounts. Grain = one row per signup week.

---

## Skeleton index (memorize)

| Business ask | Pattern |
|--------------|---------|
| How big is X? | filtered `SUM` / `COUNT DISTINCT` |
| How does X break down? | `GROUP BY` dimension |
| Where do we lose users? | funnel step flags |
| Do they come back? | cohort × activity matrix |
| Is it getting better? | period agg + `LAG` |
| Who are the top N? | `ROW_NUMBER` + filter |
| What's different about segment A? | `CASE` segment + compare rates |
| What's the latest status? | dedup with `ROW_NUMBER` DESC |
