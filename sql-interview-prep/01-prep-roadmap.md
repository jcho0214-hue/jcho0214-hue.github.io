# Prep Roadmap — Strategy & Ops SQL

Use this as a 10–14 day plan. Compress to 5 days if you already write SQL weekly; stretch to 3 weeks if you are rusty.

## Day 0 — Diagnostic (45 min)

Without looking anything up, try to write SQL for:

1. Monthly revenue by product category
2. % of users who placed a 2nd order within 30 days of first order
3. Top 3 sales reps by closed revenue each quarter

Score yourself:

| Result | Meaning |
|--------|---------|
| All 3 clean | Skip to Days 6–10 (problems + mocks) |
| 1–2 close | Full plan, skim basics fast |
| Stuck on joins/windows | Full plan, slow on Days 1–5 |

---

## Days 1–2 — Foundations (fluency over theory)

**Goals:** write filters, aggregates, and joins without hesitation.

| Topic | Drill |
|-------|-------|
| SELECT / WHERE / ORDER | Filter orders, sort by revenue |
| GROUP BY / HAVING | Category rollups; filter groups |
| INNER vs LEFT JOIN | "Orders with customers" vs "customers with no orders" |
| CASE WHEN | Bucket AOV, flag churn risk |
| DISTINCT vs COUNT DISTINCT | Unique users vs rows |

**Outputs**

- Complete cheat-sheet sections 1–4 from memory
- 10 small queries on `practice/schema.sql`

**Pass bar:** explain left join with a customer who never ordered, and write the query.

---

## Days 3–4 — StratOps patterns

**Goals:** map business questions → SQL skeletons.

Memorize these five skeletons (see [metrics-glossary.md](reference/metrics-glossary.md)):

1. Funnel conversion (step → next step)
2. Cohort retention (signup month × activity month)
3. Period-over-period (MoM / WoW with `LAG`)
4. Top-N per group (`ROW_NUMBER` + filter)
5. Deduped "latest record" / first event

**Drill:** for each skeleton, invent 2 business prompts and solve them.

**Pass bar:** given "why did activation drop last week?", outline tables you'd need and a CTE plan in <3 minutes (no perfect SQL yet).

---

## Days 5–6 — Window functions + CTEs

**Goals:** multi-step analysis without nested spaghetti.

Focus:

- `ROW_NUMBER() OVER (PARTITION BY … ORDER BY …)`
- `LAG` / `LEAD` for prior period
- Running sum / cumulative
- CTEs named like business steps (`first_orders`, `activations`, `retained`)

**Pass bar:** rewrite a nested subquery as 2–3 readable CTEs and explain each step in one sentence.

---

## Days 7–9 — Timed practice

Work through [practice/problems.md](practice/problems.md):

| Day | Problems | Constraint |
|-----|----------|------------|
| 7 | 1–4 | 20 min each; narrate aloud |
| 8 | 5–8 | 20 min; write assumptions first |
| 9 | 9–12 | 25 min; include "so what" insight |

After each problem:

1. Compare to [solutions.md](practice/solutions.md)
2. Note any join mistake or NULL trap
3. Rewrite once cleanly (speed + clarity)

---

## Days 10–12 — Interview mode

1. Re-read [02-interview-playbook.md](02-interview-playbook.md)
2. Do 2 mock interviews (45–60 min):
   - 10 min clarifying metrics
   - 25 min SQL on a shared doc / whiteboard
   - 10 min insight + next analyses
3. Practice saying:
   - definition of the metric
   - grain of each table (one row = ?)
   - why left vs inner join
   - what you'd validate before trusting the number

---

## Day 13–14 — Polish

- Flashcard the cheat sheet
- Re-do the 3 hardest problems cold
- Prepare 2 stories: "I used SQL to change a decision" (even class / side project counts)
- Skim dialect notes for the company's stack (Snowflake, BigQuery, Redshift, Postgres)

---

## Daily habit (20–30 min, even on busy days)

1. One skeleton from memory
2. One 15-minute problem
3. One "metric definition" out loud (e.g. what is retention?)

---

## What interviewers actually score

| Signal | Weak | Strong |
|--------|------|--------|
| Clarifying | Jump into SQL | Define metric, grain, time window |
| Structure | One giant query | Named CTEs matching business logic |
| Correctness | Wrong join / double-count | Checks duplicates and NULLs |
| Insight | Dump a table | Tie result to decision / next question |
| Communication | Silent typing | Narrate plan as you write |

---

## Resources (keep short)

- This pack (primary)
- Mode SQL Tutorial — joins & windows chapters
- Company data dictionary / sample metrics if they share one
- Avoid: grinding 100 LeetCode DB hard problems (poor ROI for StratOps)
