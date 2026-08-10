# Solutions & Talking Points

These are **reference solutions** (Postgres-flavored). In an interview, clarity > cleverness.  
Always restate assumptions before coding.

---

## Problem 1 — Executive snapshot

**Assumptions:** March 2024 calendar month; `status = 'paid'`; exclude test customers via orders→customers.

```sql
WITH march_paid AS (
  SELECT o.*
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.status = 'paid'
    AND c.is_test = FALSE
    AND o.order_date >= DATE '2024-03-01'
    AND o.order_date <  DATE '2024-04-01'
)
SELECT
  COUNT(*) AS paid_orders,
  COUNT(DISTINCT customer_id) AS paying_customers,
  SUM(revenue) AS gmv,
  SUM(revenue) * 1.0 / NULLIF(COUNT(*), 0) AS aov
FROM march_paid;
```

**Stretch — new-customer GMV**

```sql
-- ... same march_paid CTE, then:
SELECT
  SUM(revenue) AS gmv,
  SUM(CASE
        WHEN c.signup_date >= DATE '2024-03-01'
         AND c.signup_date <  DATE '2024-04-01'
        THEN revenue ELSE 0
      END) AS new_customer_gmv
FROM march_paid mp
JOIN customers c ON c.customer_id = mp.customer_id;
```

**Say:** "AOV is GMV / orders, not / customers. I'll call out if they want revenue per buyer instead."

---

## Problem 2 — Channel quality

```sql
WITH base AS (
  SELECT *
  FROM customers
  WHERE is_test = FALSE
),
paid AS (
  SELECT customer_id, SUM(revenue) AS gmv
  FROM orders
  WHERE status = 'paid'
  GROUP BY customer_id
)
SELECT
  b.channel,
  COUNT(*) AS signups,
  COUNT(p.customer_id) AS paid_customers,
  COUNT(p.customer_id) * 1.0 / NULLIF(COUNT(*), 0) AS paid_cvr,
  COALESCE(SUM(p.gmv), 0) AS gmv,
  COALESCE(SUM(p.gmv), 0) * 1.0 / NULLIF(COUNT(*), 0) AS gmv_per_signup
FROM base b
LEFT JOIN paid p ON b.customer_id = p.customer_id
GROUP BY b.channel
ORDER BY gmv_per_signup DESC;
```

**Say:** "Left join keeps channels with zero converters in the denominator. GMV per signup is a simple LTV proxy — not true LTV."

---

## Problem 3 — No paid order

```sql
SELECT c.customer_id, c.signup_date, c.channel, c.country
FROM customers c
LEFT JOIN orders o
  ON c.customer_id = o.customer_id
 AND o.status = 'paid'
WHERE c.is_test = FALSE
  AND o.order_id IS NULL;
```

**Say:** "Filter `paid` in the `ON` clause so the left join still surfaces never-paid customers. Putting `status = 'paid'` in `WHERE` would drop them."

---

## Problem 4 — Category mix

```sql
WITH cat_gmv AS (
  SELECT
    p.category,
    SUM(oi.item_revenue) AS gmv
  FROM order_items oi
  JOIN orders o   ON o.order_id = oi.order_id
  JOIN products p ON p.product_id = oi.product_id
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.status = 'paid'
    AND c.is_test = FALSE
  GROUP BY p.category
)
SELECT
  category,
  gmv,
  gmv * 1.0 / SUM(gmv) OVER () AS pct_of_total
FROM cat_gmv
ORDER BY gmv DESC;
```

**Say:** "Using item_revenue at line grain. I'll confirm it reconciles to order revenue before trusting % mix."

---

## Problem 5 — Activation funnel

```sql
WITH users AS (
  SELECT customer_id
  FROM customers
  WHERE is_test = FALSE
),
flags AS (
  SELECT
    u.customer_id,
    MAX(CASE WHEN e.event_name = 'signup'   THEN 1 ELSE 0 END) AS did_signup,
    MAX(CASE WHEN e.event_name = 'activate' THEN 1 ELSE 0 END) AS did_activate,
    MAX(CASE WHEN e.event_name = 'purchase' THEN 1 ELSE 0 END) AS did_purchase
  FROM users u
  LEFT JOIN events e ON e.customer_id = u.customer_id
  GROUP BY u.customer_id
)
SELECT
  SUM(did_signup) AS signups,
  SUM(did_activate) AS activated,
  SUM(did_purchase) AS purchased,
  SUM(did_activate) * 1.0 / NULLIF(SUM(did_signup), 0) AS signup_to_activate,
  SUM(did_purchase) * 1.0 / NULLIF(SUM(did_activate), 0) AS activate_to_purchase,
  SUM(did_purchase) * 1.0 / NULLIF(SUM(did_signup), 0) AS signup_to_purchase
FROM flags;
```

**Stretch — activate within 7 days**

```sql
WITH signups AS (
  SELECT customer_id, MIN(event_at) AS signup_at
  FROM events
  WHERE event_name = 'signup'
  GROUP BY customer_id
),
activated AS (
  SELECT s.customer_id
  FROM signups s
  JOIN events e
    ON e.customer_id = s.customer_id
   AND e.event_name = 'activate'
   AND e.event_at <= s.signup_at + INTERVAL '7' DAY
  GROUP BY s.customer_id
)
SELECT ...
```

**Say:** "Lifetime funnel overstates conversion vs a 7-day activation SLA. I'd pick the definition that matches the product goal."

---

## Problem 6 — Month-1 retention

```sql
WITH first_paid AS (
  SELECT
    o.customer_id,
    DATE_TRUNC('month', MIN(o.order_date))::date AS cohort_month
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.status = 'paid'
    AND c.is_test = FALSE
  GROUP BY o.customer_id
),
month1 AS (
  SELECT DISTINCT f.customer_id, f.cohort_month
  FROM first_paid f
  JOIN orders o
    ON o.customer_id = f.customer_id
   AND o.status = 'paid'
   AND DATE_TRUNC('month', o.order_date)::date
       = (f.cohort_month + INTERVAL '1 month')::date
)
SELECT
  f.cohort_month,
  COUNT(*) AS cohort_size,
  COUNT(m.customer_id) AS retained_users,
  COUNT(m.customer_id) * 1.0 / NULLIF(COUNT(*), 0) AS retention_rate
FROM first_paid f
LEFT JOIN month1 m
  ON f.customer_id = m.customer_id
 AND f.cohort_month = m.cohort_month
GROUP BY f.cohort_month
ORDER BY f.cohort_month;
```

**Say:** "Calendar-month retention ≠ 30-day repeat rate. Latest cohort may look worse simply because month+1 isn't complete — I'd flag incomplete periods."

---

## Problem 7 — MoM GMV

```sql
WITH monthly AS (
  SELECT
    DATE_TRUNC('month', o.order_date)::date AS month,
    SUM(o.revenue) AS gmv
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.status = 'paid'
    AND c.is_test = FALSE
  GROUP BY 1
)
SELECT
  month,
  gmv,
  LAG(gmv) OVER (ORDER BY month) AS prev_gmv,
  (gmv - LAG(gmv) OVER (ORDER BY month)) * 1.0
    / NULLIF(LAG(gmv) OVER (ORDER BY month), 0) AS mom_growth
FROM monthly
ORDER BY month;
```

---

## Problem 8 — Top products per category

```sql
WITH product_gmv AS (
  SELECT
    p.category,
    p.product_name,
    SUM(oi.item_revenue) AS gmv
  FROM order_items oi
  JOIN orders o ON o.order_id = oi.order_id
  JOIN products p ON p.product_id = oi.product_id
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.status = 'paid'
    AND c.is_test = FALSE
  GROUP BY p.category, p.product_name
),
ranked AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY category
      ORDER BY gmv DESC
    ) AS rank_in_category
  FROM product_gmv
)
SELECT *
FROM ranked
WHERE rank_in_category <= 2
ORDER BY category, rank_in_category;
```

**Say:** "I used `ROW_NUMBER` so ties break arbitrarily. If ties should all appear, I'd use `RANK` or `DENSE_RANK`."

---

## Problem 9 — Time to second order

```sql
WITH paid AS (
  SELECT o.customer_id, o.order_date, o.order_id,
         ROW_NUMBER() OVER (
           PARTITION BY o.customer_id
           ORDER BY o.order_date, o.order_id
         ) AS rn
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.status = 'paid'
    AND c.is_test = FALSE
),
first_two AS (
  SELECT
    customer_id,
    MAX(CASE WHEN rn = 1 THEN order_date END) AS first_order,
    MAX(CASE WHEN rn = 2 THEN order_date END) AS second_order
  FROM paid
  WHERE rn <= 2
  GROUP BY customer_id
  HAVING MAX(CASE WHEN rn = 2 THEN order_date END) IS NOT NULL
)
SELECT
  COUNT(*) AS customers_with_2plus,
  AVG(second_order - first_order) AS avg_days_to_second
FROM first_two;
```

*(In some dialects use `DATE_DIFF` instead of date subtraction.)*

---

## Problem 10 — Sales attainment

```sql
WITH q1_won AS (
  SELECT
    rep_id,
    SUM(amount) AS closed_won_revenue
  FROM opportunities
  WHERE stage = 'closed_won'
    AND close_date >= DATE '2024-01-01'
    AND close_date <  DATE '2024-04-01'
  GROUP BY rep_id
)
SELECT
  r.rep_name,
  r.region,
  r.quota_q1,
  COALESCE(q.closed_won_revenue, 0) AS closed_won_revenue,
  COALESCE(q.closed_won_revenue, 0) * 1.0
    / NULLIF(r.quota_q1, 0) AS attainment
FROM sales_reps r
LEFT JOIN q1_won q ON r.rep_id = q.rep_id
ORDER BY attainment DESC;
```

**Say:** "Left join keeps zero-attainment reps visible. I'd confirm whether pipeline should be shown alongside for forecast."

---

## Problem 11 — Support ops

```sql
WITH created AS (
  SELECT
    DATE_TRUNC('month', created_at)::date AS month,
    COUNT(*) AS tickets_created,
    SUM(CASE WHEN resolved_at IS NULL THEN 1 ELSE 0 END) AS still_open_from_month
  FROM support_tickets
  GROUP BY 1
),
resolved AS (
  SELECT
    DATE_TRUNC('month', resolved_at)::date AS month,
    COUNT(*) AS tickets_resolved,
    AVG(resolved_at - created_at) AS avg_resolution_days
  FROM support_tickets
  WHERE resolved_at IS NOT NULL
  GROUP BY 1
)
SELECT
  COALESCE(c.month, r.month) AS month,
  COALESCE(c.tickets_created, 0) AS tickets_created,
  COALESCE(r.tickets_resolved, 0) AS tickets_resolved,
  COALESCE(c.still_open_from_month, 0) AS open_created_that_month,
  r.avg_resolution_days
FROM created c
FULL OUTER JOIN resolved r ON c.month = r.month
ORDER BY 1;
```

**Say:** "Created and resolved are different cohorts — a ticket can be created in Feb and resolved in March. I wouldn't subtract them and call it 'net backlog' without a running inventory."

---

## Problem 12 — Mini case

```sql
WITH paid_orders AS (
  SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.revenue,
    c.channel,
    DATE_TRUNC('month', o.order_date)::date AS month,
    MIN(o.order_date) OVER (PARTITION BY o.customer_id) AS first_paid_date
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.status = 'paid'
    AND c.is_test = FALSE
)
SELECT
  month,
  SUM(revenue) AS gmv,
  COUNT(DISTINCT customer_id) AS paying_customers,
  SUM(revenue) * 1.0 / NULLIF(COUNT(*), 0) AS aov,
  SUM(CASE WHEN order_date = first_paid_date THEN revenue ELSE 0 END) * 1.0
    / NULLIF(SUM(revenue), 0) AS new_gmv_share,
  SUM(CASE WHEN channel IN ('google_cpc', 'meta_cpc') THEN revenue ELSE 0 END) * 1.0
    / NULLIF(SUM(revenue), 0) AS paid_channel_gmv_share
FROM paid_orders
GROUP BY month
ORDER BY month;
```

**Example narration (practice saying this):**

1. "I'd first confirm GMV growth isn't only price or one large deal — AOV and customer count tell us which."
2. "If new GMV share rises while retention is flat, growth is acquisition-led and more fragile."
3. "If paid-channel GMV share rises and organic conversion is flat, I'd check CAC payback before scaling spend."

**Follow-up queries you'd offer:** retention by cohort (Prob 6), channel CVR (Prob 2), time-to-second-order (Prob 9).

---

## How to review your attempts

1. Did you state numerator / denominator / window?
2. Did any `LEFT JOIN` get killed by `WHERE`?
3. Could a teammate read your CTE names like a memo?
4. Did you end with a business implication?
