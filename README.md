# Olist | E-commerce Performance Analytics

**SQL · Python · MySQL (original exploration) · SQLite (validated reporting) · Data Visualisation**

A portfolio case study investigating marketplace sales, delivery reliability and customer satisfaction. The goal is to identify where an e-commerce business could improve its operations and customer experience, using transaction-level data rather than assumptions.

![Validated Olist performance dashboard](visuals/validated_dashboard.png)

## Executive summary

| 96,478 delivered orders | R$15.42M payment value | 6.77% late deliveries | 4.16/5 average review |
| :--- | :--- | :--- | :--- |

The underlying data contains 99,441 orders. The validated analysis found a **2.02-point difference in average review scores** between on-time and late deliveries (4.29 vs 2.27 out of 5). Delivery reliability is therefore a useful starting point for investigating customer experience and operational improvement.

## Business insights and recommendations

| Finding | Recommended action | How success could be measured |
| --- | --- | --- |
| Late orders averaged **2.27/5** vs **4.29/5** for on-time orders. | Monitor at-risk orders, investigate dispatch and carrier bottlenecks, and test proactive delay notifications. | Late-order rate, review score, delivery-related support contacts. |
| November 2017 recorded **R$1.15M** in delivered-order payments, the highest month observed. | Use purchase peaks as an input to inventory and fulfilment capacity planning; validate seasonality with additional years. | On-time delivery, stock availability, fulfilment capacity. |
| Health and beauty led delivered product item value at **R$1.23M** (excluding freight). | Review availability and seller performance in major categories before allocating additional merchandising resources. | Category item value, availability, conversion and margin (if collected). |
| Rio de Janeiro (RJ) had **1,495** late orders and a **12.11%** late rate; São Paulo (SP) had **1,820** late orders but a **4.49%** rate. | Prioritise logistics investigations by both late-order volume and rate, not percentage alone. | Late orders and late rate by state, with carrier and route breakdowns. |
| Credit cards appeared on **74,304** delivered orders (an order may use more than one method). | Preserve reliable credit-card checkout and examine payment failure and installment conversion data before changing payment strategy. | Payment completion, checkout conversion and chargebacks (if collected). |

These are evidence-based proposals, not implemented improvements. The review-score relationship is observational; it does not prove late delivery caused every poor review.

## Analysis workflow

<table>
<tr><td><b>1. Understand</b><br>Inspect relational CSVs, keys, missing data and duplicate risks.</td><td><b>2. Model</b><br>Aggregate items, payments and reviews to order level before joining.</td><td><b>3. Analyse</b><br>Use SQL for KPIs, monthly trends, product categories, delivery and payment analysis.</td><td><b>4. Communicate</b><br>Visualise evidence and translate findings into business recommendations.</td></tr>
</table>

The key modelling decision is to keep **one row per order** for order-level metrics. Product-category values use the item-level table separately, and payment-method analysis uses each payment transaction once.

```mermaid
flowchart LR
  S[Olist source CSVs] --> I[Items aggregated by order]
  S --> P[Payments aggregated by order]
  S --> R[Reviews aggregated by order]
  S --> O[Orders and customers]
  I --> F[Order fact: one row per order]
  P --> F
  R --> F
  O --> F
  F --> K[Validated KPIs and delivery insights]
  S --> C[Item-level category analysis]
  S --> M[Payment-method analysis]
  K --> D[Dashboard and recommendations]
  C --> D
  M --> D
```

## KPI definitions and data quality

| Metric | Result | Definition |
| --- | ---: | --- |
| Total source orders | 99,441 | All order statuses. |
| Delivered orders | 96,478 | Order status is delivered. |
| Delivered-order payment value | R$15,422,461.77 | Sum of recorded payment transactions for delivered orders; not Olist net revenue or profit. |
| Average order payment | R$159.86 | Payment value divided by 96,477 delivered orders with payment information. |
| Average review | 4.16 / 5 | Mean of per-order review scores across reviewed delivered orders. |
| Late delivery rate | 6.77% | 6,534 / 96,470 delivered orders with usable actual and promised delivery dates; same calendar day is on time. |

Validation: 99,441 source orders = 99,441 order-fact rows = 99,441 distinct order IDs. The total payment value reconciles exactly with source payment records. One delivered order lacks payment data, eight lack usable delivery dates, and 646 lack a review; those missing values are excluded from their relevant metrics.

Read [the validation notes](docs/validation_notes.md) for the correction to the original exploratory model and limitations.

## Reproduce the validated analysis

1. Download the original [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/olistbr/brazilian-ecommerce/home/) from Kaggle. Extract the CSVs locally into `data/raw/`. They are intentionally excluded from this repository.
2. From the repository root, with Python 3.10 or later, run:

```bash
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
python src/run_validated_analysis.py
```

On macOS, use `python3` if `python` is not available. To use a different data folder:

```bash
python src/run_validated_analysis.py --data /path/to/extracted/olist
```

The validated pipeline uses Python's built-in SQLite database, so a separate database server is not required. It checks key uniqueness, creates the order fact, runs the SQL, reconciles payments to source records and regenerates the CSV reports and dashboard.

## Explore the project

| File or folder | Purpose |
| --- | --- |
| [sql/05_order_level_model.sql](sql/05_order_level_model.sql) | Corrected one-row-per-order model |
| [sql/06_validated_kpis.sql](sql/06_validated_kpis.sql) | Validated business queries and data-quality checks |
| [src/run_validated_analysis.py](src/run_validated_analysis.py) | Reproducible Python pipeline and dashboard |
| [tests/test_order_model.py](tests/test_order_model.py) | Regression test for duplicate counting and delivery dates |
| [outputs/](outputs/) | Aggregate results (KPI, monthly, category, state, delivery and payment summaries) |
| [project_summary.md](project_summary.md) | Short business case study |
| [notebooks/](notebooks/) and SQL scripts 01–04 | Original July 2026 exploration and MySQL workflow, preserved for context; initial metrics are superseded by the validated results above. |
| [visuals/](visuals/) | Validated dashboard and original exploratory charts; use the validated dashboard for current KPIs. |

## About this case study

Original project completed by Sejal Chaudhari in 2026. The December 2026 validation and dashboard refresh were prepared with AI assistance and retain the original exploration. This is an independent portfolio analysis, not a commissioned Olist project.

**Data source:** Olist and collaborators, Brazilian E-Commerce Public Dataset (2016–2018), distributed through Kaggle under CC BY-NC-SA 4.0. Dataset-derived charts and aggregate data are attributed to that source and provided under those terms for this non-commercial case study. The source data is not redistributed.
