# Project summary | Olist marketplace performance

**Business challenge:** Identify operational opportunities to improve delivery reliability, understand sales performance and investigate customer satisfaction using relational marketplace data.

**Approach:** Analysed 99,441 source orders using SQL and Python. Built and tested an order-level reporting model, aggregating multiple item, payment and review records before joining to prevent duplicate counting. Created business KPIs, product-category and payment analysis, regional delivery comparisons, and a visual dashboard.

**Key evidence:**

- 96,478 delivered orders and R$15.42M in recorded delivered-order payments.
- 6.77% of delivered orders with valid delivery dates were late (6,534 orders).
- Late orders averaged 2.27/5 in reviews compared with 4.29/5 for on-time orders.
- November 2017 had the highest observed monthly payment value (R$1.15M).
- Health and beauty led item value (R$1.23M, excluding freight).
- Rio de Janeiro recorded 1,495 late orders and a 12.11% late rate.

**Potential business value:** The findings provide a baseline to prioritise delivery bottlenecks, plan capacity around demand peaks, and evaluate major product categories. Recommendations include monitoring at-risk deliveries and investigating logistics by state using a combination of volume and rate. No measured business improvement is claimed.

**Technical skills:** SQL aggregation and joins, data grain, quality assurance, Python, pandas, Matplotlib, database modelling, data visualisation, business analysis and analytical communication.

The [validated analysis](README.md) supersedes the initial exploratory metrics. Original notebooks and MySQL scripts remain in the repository for context.
