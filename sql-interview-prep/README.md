# SQL Interview Prep — Strategy & Operations

A focused prep pack for Strategy & Ops, BizOps, Growth Ops, and similar roles where SQL is used to **answer business questions**, not build data pipelines.

## Who this is for

You need SQL to:

- Size opportunities and diagnose funnel drops
- Build metrics (retention, conversion, AOV, NPS cohorts)
- Partner with Finance / Product / Sales on ad-hoc analysis
- Defend recommendations with data in interviews and on the job

You do **not** need to be a data engineer. Interviewers care that you can think in metrics, write clean queries, and narrate insight.

## What's in this pack

| File | Purpose |
|------|---------|
| [01-prep-roadmap.md](01-prep-roadmap.md) | 2-week study plan + what to prioritize |
| [02-interview-playbook.md](02-interview-playbook.md) | How to approach live SQL questions |
| [reference/cheat-sheet.md](reference/cheat-sheet.md) | Patterns you must memorize |
| [reference/core-concepts.md](reference/core-concepts.md) | Joins, windows, CTEs with StratOps examples |
| [reference/metrics-glossary.md](reference/metrics-glossary.md) | Business metrics ↔ SQL patterns |
| [reference/flashcards.md](reference/flashcards.md) | Rapid verbal drills |
| [practice/problems.md](practice/problems.md) | 12 interview-style problems |
| [practice/solutions.md](practice/solutions.md) | Worked solutions + talking points |
| [practice/schema.sql](practice/schema.sql) | Sample tables to practice against |

## How to use this (short version)

1. Skim the **roadmap** and honestly rate yourself on each skill.
2. Memorize the **cheat sheet** (30–45 min/day until fluent).
3. Work **problems** under a timer (15–20 min each). Always say the business question out loud first.
4. Check **solutions** for both the SQL *and* the interview narration.
5. Do 2–3 mock sessions (friend, peer, or talking aloud to a blank screen).

## Skill bar for StratOps SQL interviews

**Must nail**

- `SELECT` / `WHERE` / `GROUP BY` / `HAVING` / `ORDER BY`
- Inner / left joins and when to use each
- `CASE WHEN` for bucketing and flags
- Aggregate functions + distinct counts
- CTEs for multi-step logic
- Funnel, cohort, and retention patterns

**Should know**

- Window functions: `ROW_NUMBER`, `RANK`, `LAG`/`LEAD`, running totals
- Date truncation and period-over-period
- Deduplication patterns
- NULL handling (`COALESCE`, `NULLIF`)

**Nice to have (rarely make-or-break)**

- Query performance / indexes
- Recursive CTEs
- Advanced window frames
- Dialect quirks (Snowflake vs BigQuery vs Postgres)

## Suggested practice environment

Any of these work:

- [Mode SQL Tutorial](https://mode.com/sql-tutorial/) (browser, free)
- [SQLBolt](https://sqlbolt.com/) (basics)
- Local Postgres / DuckDB / SQLite with `practice/schema.sql`
- LeetCode Database (easy/medium) for mechanics only — always reframe as a business question

---

Start here → [01-prep-roadmap.md](01-prep-roadmap.md)
