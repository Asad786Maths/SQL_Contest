# Mineblocks KPI Analytics — SQL Zero to Hero Contest #1

An end-to-end SQLite business metrics analysis evaluating daily player engagement, retention, and monetization for **Mineblocks** across 116 days (Aug 4 – Nov 27, 2026) as part of Codecademy's **SQL Zero to Hero** bootcamp

## Dataset & Schema Overview
Analysis is run against a pre-populated SQLite database with two tables:
* **`purchases` (2,000 rows):** Transaction records (`id`, `user_id`, `price` in USD, `refunded_at`, `created_at`)
* **`gameplays` (14,000 rows):** Player session logs (`id`, `user_id`, `created_at`, `platform` across Web, iOS, and Android)

## Key Findings
* **Steady Daily Reach:** DAU averages **108** unique players (ranging from **86** to **130**), with no long-term decline over the four-month window.
* **Balanced Multi-Platform Traffic:** Android (~39/day), Web (~38/day), and iOS (~38/day) each contribute roughly 30–55 daily active users, keeping platform-concentration risk low.
* **Strong Repeat Buyer Loyalty:** **443 of 488** non-refunded buyers (**90.78%**) make two or more purchases, showing that first-time buyers convert well into repeat spenders.
* **Conversion Drives Revenue Swings:** Daily net revenue (excluding refunds) averages **$39.46** (peaking at **$69.50** on Oct 10 and Nov 8; low of **$11.00** on Sep 19), while daily ARPU averages **$0.37** and daily ARPPU averages **$2.49**.
* **Consistent Stickiness:** Day-1 retention averages **21.96%** (peaking at **32.20%** on Nov 7) and Day-7 retention averages **21.50%** through Nov 20 (peaking at **32.67%** on Oct 26).

## KPI Summary

| Metric | Observed Output | Takeaway |
| :--- | :--- | :--- |
| **Daily Net Revenue** | Mean $39.46 \| Peak $69.50 \| Low $11.00 | Steady baseline with sharp spikes|
| **Daily Active Users (DAU)** | Mean 108 \| Peak 130 \| Low 86 | Stable daily player base|
| **DAU by Platform** | Android, Web, iOS: ~30–55/day each | Even three-way platform split|
| **Daily ARPPU** | Mean $2.49 \| Peak $3.61 \| Low $1.44 | Predictable spend per paying user|
| **Daily ARPU** | Mean $0.37 \| Peak $0.72 \| Low $0.10 | Driven by buyer conversion swings|
| **1-Day Retention** | Mean 21.96% \| Peak 32.20% (Nov 7) | ~1 in 5 players returns the next day|
| **Repeat Purchase Rate** | 443 / 488 buyers (90.78%) | High repeat loyalty after first purchase|
| **7-Day Retention** | Mean 21.50% \| Peak 32.67% (Oct 26) | Durable week-one engagement|

## Repository Contents
* [`queries.sql`](queries.sql) — Documented SQLite queries covering core KPIs (Q1–Q6) and extra analytical queries (EQ1–EQ5), including CTEs, `LEFT JOIN` retention cohorts, and top revenue/DAU days.
* [`Mineblocks KPI Analytics Contest.pdf`](Mineblocks%20KPI%20Analytics%20Contest.pdf) — Full presentation deck with executive summary, KPI table, visualizations, and recommendations.

## Recommended Next Step
Focus on **first-purchase conversion** by auditing peak order days (Oct 10 and Nov 8) against high-DAU, lower-order days (such as Aug 9) to turn steady traffic into more repeat buyers[cite: 13].
