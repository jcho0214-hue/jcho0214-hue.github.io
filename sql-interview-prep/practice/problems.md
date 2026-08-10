# Practice Problems — StratOps SQL

Work against [`schema.sql`](schema.sql).  
**Rules for interview mode:** 15–25 minutes each. Clarify assumptions in writing first. Narrate aloud.

Exclude `is_test = TRUE` customers unless a problem says otherwise.  
Treat `paid` orders as revenue unless noted.

---

## Problem 1 — Executive snapshot

**Prompt:** Leadership wants March 2024 performance.

Return one row with:

- paid order count
- distinct paying customers
- GMV (`SUM(revenue)` for paid)
- AOV

**Stretch:** also return March GMV from customers whose `signup_date` was in March (new-customer GMV).

---

## Problem 2 — Channel quality

**Prompt:** Which acquisition channels bring the best buyers?

For each `channel`, return:

- signups (non-test)
- customers with ≥1 paid order
- conversion rate to paid
- total paid GMV
- GMV per signup

Order by GMV per signup descending.

---

## Problem 3 — Customers with no paid order

**Prompt:** CS wants a win-back list.

Return `customer_id`, `signup_date`, `channel`, `country` for non-test customers who have **never** placed a paid order.

---

## Problem 4 — Category mix

**Prompt:** What share of paid GMV comes from each product category?

Join `order_items` → `orders` → `products`.  
Only `paid` orders.  
Return category, gmv, and pct_of_total.

---

## Problem 5 — Activation funnel

**Prompt:** For non-test customers, build the funnel:

`signup → activate → purchase` (event names in `events`).

Return counts at each step and step-to-step conversion rates.  
A user counts at a step if they ever fired that event (lifetime, for this exercise).

**Stretch:** require activation within 7 days of signup.

---

## Problem 6 — Month-1 repeat purchase retention

**Prompt:** Define cohort = calendar month of each customer's **first paid order**.  
Retention = customer has ≥1 paid order in the **next** calendar month.

Return `cohort_month`, `cohort_size`, `retained_users`, `retention_rate`.

---

## Problem 7 — MoM GMV trend

**Prompt:** Monthly paid GMV with prior month and MoM growth rate.  
Exclude months with no paid orders if any.

---

## Problem 8 — Top products per category

**Prompt:** Within each category, find the top 2 products by paid item GMV (`SUM(item_revenue)` on paid orders).  
Return category, product_name, gmv, rank_in_category.

---

## Problem 9 — Time to second order

**Prompt:** Among customers with ≥2 paid orders, what is the average number of days between 1st and 2nd paid order?  
Also return how many customers are in that set.

---

## Problem 10 — Sales attainment

**Prompt:** For Q1 2024 (Jan–Mar), compute each rep's closed-won revenue, quota, and attainment %.  
Include reps with zero closed-won.

---

## Problem 11 — Support ops health

**Prompt:** For each month of `created_at`:

- tickets created
- tickets resolved in that month (based on `resolved_at`)
- open tickets created that month that are still unresolved (`resolved_at IS NULL`)
- avg resolution days for tickets resolved in that month

---

## Problem 12 — Mini case (interview favorite)

**Prompt:** Paid GMV grew, but leadership worries quality is down.

Produce an analysis table for each month with:

- paid gmv
- paying customers
- aov
- % of GMV from customers on their **first** paid order ("new GMV share")
- % of GMV from `google_cpc` + `meta_cpc` channels ("paid channel GMV share")

Then write 3 bullet insights you would say in the interview room (even if the seed data is small — practice the narrative).

---

## Self-scoring rubric

| Score | Meaning |
|-------|---------|
| 3 | Correct logic + clean CTEs + stated assumptions |
| 2 | Mostly correct; minor grain/NULL issue |
| 1 | Right idea, wrong join or denominator |
| 0 | Incomplete / incorrect approach |

Target: ≥2 on all, ≥3 on problems 5, 6, 12.
