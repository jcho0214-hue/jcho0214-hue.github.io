# SQL Cheat Sheet — Strategy & Ops

Memorize these patterns. Interview fluency = recognizing which pattern fits the business question.

---

## 1. Query skeleton

```sql
SELECT
  column,
  AGG(column) AS metric
FROM table
WHERE condition          -- filters rows before grouping
GROUP BY column
HAVING AGG(column) > x   -- filters groups after aggregation
ORDER BY metric DESC
LIMIT 10;
```

---

## 2. Aggregates you actually use

| Function | Use |
|----------|-----|
| `COUNT(*)` | Rows |
| `COUNT(col)` | Non-null rows in col |
| `COUNT(DISTINCT col)` | Unique values (users, orders) |
| `SUM(col)` | Revenue, quantity |
| `AVG(col)` | AOV, session length |
| `MIN` / `MAX` | First/last dates, extremes |

```sql
SELECT
  COUNT(*) AS orders,
  COUNT(DISTINCT user_id) AS buyers,
  SUM(revenue) AS gmv,
  AVG(revenue) AS aov
FROM orders
WHERE order_date >= DATE '2024-01-01';
```

---

## 3. CASE WHEN (bucketing & flags)

```sql
SELECT
  user_id,
  CASE
    WHEN revenue >= 500 THEN 'high'
    WHEN revenue >= 100 THEN 'mid'
    ELSE 'low'
  END AS value_tier,
  CASE WHEN refunded THEN 1 ELSE 0 END AS is_refunded
FROM orders;
```

---

## 4. Joins (decide by grain + population)

| Join | Keeps |
|------|-------|
| `INNER` | Rows with matches on both sides |
| `LEFT` | All left rows; NULLs if no match |
| `FULL OUTER` | All from both (rare in interviews) |

```sql
-- Customers who never ordered
SELECT c.customer_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
```

**Trap:** `WHERE` on right table after `LEFT JOIN` → accidentally becomes inner join. Put filters in `ON` or pre-filter in a CTE.

---

## 5. CTEs (always prefer for interviews)

```sql
WITH paid_orders AS (
  SELECT *
  FROM orders
  WHERE status = 'paid'
),
user_gmv AS (
  SELECT user_id, SUM(revenue) AS gmv
  FROM paid_orders
  GROUP BY user_id
)
SELECT *
FROM user_gmv
WHERE gmv >= 1000;
```

---

## 6. Window functions

```sql
-- Rank within group
ROW_NUMBER() OVER (PARTITION BY region ORDER BY revenue DESC)

-- Ties share rank, skip next
RANK() OVER (PARTITION BY region ORDER BY revenue DESC)

-- Prior / next period value
LAG(revenue, 1) OVER (PARTITION BY product_id ORDER BY month)
LEAD(revenue, 1) OVER (PARTITION BY product_id ORDER BY month)

-- Running total
SUM(revenue) OVER (
  PARTITION BY user_id
  ORDER BY order_date
  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
)
```

**Top-N per group pattern**

```sql
WITH ranked AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY category
      ORDER BY revenue DESC
    ) AS rn
  FROM product_sales
)
SELECT *
FROM ranked
WHERE rn <= 3;
```

---

## 7. Dates (ANSI-ish; adjust per dialect)

```sql
-- Truncate to month (Postgres)
DATE_TRUNC('month', order_date)

-- BigQuery
DATE_TRUNC(order_date, MONTH)

-- Snowflake
DATE_TRUNC('month', order_date)

-- Add / diff
order_date + INTERVAL '30' DAY
DATE_DIFF('day', start_date, end_date)   -- dialect varies
```

Always state: calendar month vs rolling 30 days.

---

## 8. NULL handling

```sql
COALESCE(discount, 0)
NULLIF(denominator, 0)           -- avoid div by zero → NULL
COALESCE(x / NULLIF(y, 0), 0)  -- safe rate
```

---

## 9. Dedup / first event

```sql
WITH ordered AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY user_id
      ORDER BY event_at ASC
    ) AS rn
  FROM events
)
SELECT *
FROM ordered
WHERE rn = 1;
```

Or:

```sql
SELECT user_id, MIN(event_at) AS first_event_at
FROM events
GROUP BY user_id;
```

---

## 10. Funnel (same users, sequential steps)

```sql
WITH steps AS (
  SELECT
    user_id,
    MAX(CASE WHEN event = 'signup' THEN 1 ELSE 0 END) AS s1,
    MAX(CASE WHEN event = 'activate' THEN 1 ELSE 0 END) AS s2,
    MAX(CASE WHEN event = 'purchase' THEN 1 ELSE 0 END) AS s3
  FROM events
  WHERE event_date BETWEEN ... AND ...
  GROUP BY user_id
)
SELECT
  SUM(s1) AS signups,
  SUM(s2) AS activated,
  SUM(s3) AS purchased,
  SUM(s2) * 1.0 / NULLIF(SUM(s1), 0) AS signup_to_activate,
  SUM(s3) * 1.0 / NULLIF(SUM(s2), 0) AS activate_to_purchase
FROM steps;
```

---

## 11. Cohort retention (classic)

```sql
WITH first_orders AS (
  SELECT
    user_id,
    DATE_TRUNC('month', MIN(order_date)) AS cohort_month
  FROM orders
  GROUP BY user_id
),
activity AS (
  SELECT DISTINCT
    user_id,
    DATE_TRUNC('month', order_date) AS activity_month
  FROM orders
)
SELECT
  f.cohort_month,
  a.activity_month,
  COUNT(DISTINCT f.user_id) AS users
FROM first_orders f
JOIN activity a ON f.user_id = a.user_id
GROUP BY 1, 2
ORDER BY 1, 2;
```

Add month-index with date diff between `activity_month` and `cohort_month`.

---

## 12. MoM growth

```sql
WITH monthly AS (
  SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(revenue) AS revenue
  FROM orders
  GROUP BY 1
)
SELECT
  month,
  revenue,
  LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
  (revenue - LAG(revenue) OVER (ORDER BY month))
    * 1.0 / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) AS mom_growth
FROM monthly;
```

---

## 13. Quick dialect notes

| Need | Postgres | BigQuery | Snowflake |
|------|----------|----------|-----------|
| Month trunc | `DATE_TRUNC('month', d)` | `DATE_TRUNC(d, MONTH)` | `DATE_TRUNC('month', d)` |
| Safe div | `NULLIF` | `SAFE_DIVIDE(a,b)` | `NULLIF` / `DIV0` |
| Limit | `LIMIT n` | `LIMIT n` | `LIMIT n` |

Default to readable ANSI; mention dialect if you know the company's stack.

---

## 14. One-liners to remember

- Filter rows → `WHERE`; filter groups → `HAVING`
- Unique people → `COUNT(DISTINCT user_id)`
- Keep non-matches → `LEFT JOIN` + filter in `ON` / CTE
- Top N per group → `ROW_NUMBER` + filter
- Multi-step story → CTEs named like the story
