# Flashcards — say out loud

Use these as rapid drills. Cover the answer, speak for 20–30 seconds, then check.

---

**Q1.** When do you use `WHERE` vs `HAVING`?  
**A.** `WHERE` filters rows before aggregation; `HAVING` filters groups after.

**Q2.** Why does `LEFT JOIN` + `WHERE right.id IS NOT NULL` equal an inner join?  
**A.** The WHERE removes unmatched left rows (NULLs), so only matches remain.

**Q3.** How do you keep unmatched left rows while filtering the right table?  
**A.** Put right-table filters in the `ON` clause, or pre-filter right side in a CTE.

**Q4.** Define AOV.  
**A.** Total revenue / number of orders (not customers), for a defined population and window.

**Q5.** Define month-1 commerce retention.  
**A.** Of users whose first paid order was in month M, % with ≥1 paid order in month M+1.

**Q6.** `COUNT(*)` vs `COUNT(col)` vs `COUNT(DISTINCT col)`?  
**A.** Rows; non-null col values; unique non-null values.

**Q7.** When window vs `GROUP BY`?  
**A.** `GROUP BY` collapses to one row per group; windows add metrics while keeping row detail.

**Q8.** Top 3 reps per region — pattern?  
**A.** `ROW_NUMBER() OVER (PARTITION BY region ORDER BY revenue DESC)` then filter `<= 3`.

**Q9.** What is table grain and why say it?  
**A.** What one row means; prevents double-counting when joining (orders vs line items).

**Q10.** Safe conversion rate expression?  
**A.** `numerator * 1.0 / NULLIF(denominator, 0)` (or dialect `SAFE_DIVIDE`).

**Q11.** Funnel SQL pattern in one sentence?  
**A.** One row per user with step flags via `MAX(CASE…)`, then sum flags and divide sequential steps.

**Q12.** MoM growth pattern?  
**A.** Aggregate by month, `LAG(metric)` ordered by month, `(curr-prev)/prev`.

**Q13.** Latest CRM row per customer?  
**A.** `ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY updated_at DESC) = 1`.

**Q14.** What do you clarify before coding a retention question?  
**A.** Activity definition, calendar vs rolling window, cohort event, incomplete latest period.

**Q15.** How do you end a SQL interview answer?  
**A.** Interpret the number, cite one caveat, propose the next cut or decision implication.
