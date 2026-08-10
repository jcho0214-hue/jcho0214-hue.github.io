# Core Concepts — with StratOps examples

Each concept below pairs syntax with a business framing you can say in an interview.

---

## 1. Table grain

**Definition:** what one row represents.

| Table | Typical grain |
|-------|----------------|
| `customers` | one row per customer |
| `orders` | one row per order |
| `order_items` | one row per line item |
| `events` | one row per event occurrence |
| `daily_user_activity` | one row per user per day |

**Interview move:** state grain before joining.

> "If I join `order_items` to `orders` and then sum revenue from both, I'll double-count. I'll aggregate items first or pick one revenue column."

---

## 2. Filtering vs aggregating

```sql
-- Row filter
WHERE status = 'paid' AND order_date >= '2024-01-01'

-- Group filter
HAVING SUM(revenue) >= 1000
```

**Business:** "Show categories with ≥ $1M GMV" → `HAVING`, not `WHERE`.

---

## 3. Joins in business English

### Inner join — intersection

"Only customers who placed at least one paid order."

```sql
SELECT c.customer_id, o.order_id
FROM customers c
INNER JOIN orders o
  ON c.customer_id = o.customer_id
 AND o.status = 'paid';
```

### Left join — keep the base population

"All customers, and their last order if any — including never-ordered."

```sql
SELECT
  c.customer_id,
  MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;
```

### Self join — compare rows to rows

"Users whose second order was within 7 days of the first."

Often cleaner with windows than self joins — prefer windows in interviews unless self join is clearer.

---

## 4. CASE WHEN as business logic

Used for:

- Tiers (VIP / standard)
- Funnel step flags
- Channel grouping (paid vs organic)
- Exception flags (refund, chargeback)

```sql
CASE
  WHEN channel IN ('google_cpc', 'meta_cpc') THEN 'paid'
  WHEN channel IN ('seo', 'direct') THEN 'organic'
  ELSE 'other'
END AS channel_group
```

---

## 5. CTEs as analysis narrative

Bad interview SQL looks like nested subqueries. Good StratOps SQL reads like a memo:

```sql
WITH eligible_users AS (...),      -- who is in scope
first_touch AS (...),              -- acquisition
activated AS (...),                -- product milestone
converted AS (...)                 -- revenue event
SELECT ...
```

Each CTE should answer one intermediate question.

---

## 6. Window functions vs GROUP BY

| Need | Use |
|------|-----|
| One row per group with aggregates only | `GROUP BY` |
| Keep detail rows + add rank / prior value / running sum | Window |

Example — attach each order to that user's lifetime GMV without collapsing orders:

```sql
SELECT
  order_id,
  user_id,
  revenue,
  SUM(revenue) OVER (PARTITION BY user_id) AS user_ltv_to_date_all_orders
FROM orders;
```

---

## 7. Deduplication patterns

Common StratOps need: CRM exports, event streams, and slowly changing dimensions create duplicates.

**Latest record per entity**

```sql
ROW_NUMBER() OVER (
  PARTITION BY customer_id
  ORDER BY updated_at DESC
) = 1
```

**First conversion event**

```sql
MIN(converted_at) ... GROUP BY user_id
-- or ROW_NUMBER ... ORDER BY converted_at ASC
```

---

## 8. Rates and avoid divide-by-zero

Always cast to float / multiply by `1.0` / use dialect safe-divide:

```sql
SUM(converted) * 1.0 / NULLIF(SUM(eligible), 0) AS cvr
```

State numerator and denominator definitions verbally.

---

## 9. Time windows

Be explicit:

| Phrase | Meaning |
|--------|---------|
| January 2024 | calendar month |
| Last 30 days | rolling window ending today/yesterday |
| Q1 | company fiscal vs calendar? ask |
| Cohort month 0 | month of first event |

Off-by-one errors are the #1 silent bug in ops interviews.

---

## 10. Common StratOps pitfalls

| Pitfall | Fix |
|---------|-----|
| Counting order lines as orders | Aggregate to order grain first |
| Mixing test users | Filter `is_test = FALSE` early |
| Currency mixes | Convert or filter to one currency |
| Timezones | Ask; often store UTC, report local |
| Surviving filter after left join | Filter in `ON` or CTE |
| Retention with wrong base | Base = cohort members, not all actives |

---

## 11. Explaining a query in 20 seconds

Template:

1. **Population:** who is included
2. **Grain after CTEs:** what one output row means
3. **Metric math:** numerator / denominator
4. **Caveat:** one assumption

Example:

> "Population is users with a first paid order in 2024. Grain is one row per cohort month. Retention = share with any paid order in month +1. Assumption: refunds still count as retained activity."
