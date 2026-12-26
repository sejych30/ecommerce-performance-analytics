# Data validation and methodological changes

## Why the original figures were revised

The original July 2026 exploratory dataset combined orders, items, payments and reviews into a wide table. These are different levels of detail: one order can have multiple rows in multiple child tables. Joining them without aggregation can repeat a single item or payment. The original queries summed the item-and-freight value over the resulting rows and calculated some averages over rows instead of orders.

An audit of the original supplied processed CSV found 115,712 rows across 96,469 distinct orders. For those same order IDs, the original row-level sum of item prices plus freight was R$16,187,256.85, while the sum of prices plus freight from the original order-items source was R$15,418,251.37. The difference of R$769,005.48 is attributable to duplicated item-level amounts in the joined dataset. The revised payment KPI is a different metric (recorded payment transactions) and should not be compared as an equivalent revenue figure.

The revised model starts with the orders table, joins only order-level aggregates and applies explicit metric denominators. This allows individual metrics to use the appropriate data grain.

## Reconciliation

| Check | Result |
| --- | --- |
| Source orders / order fact rows / distinct order IDs | 99,441 / 99,441 / 99,441 |
| Delivered-order payments summed independently from source | R$15,422,461.77 |
| Delivered-order payments summed from the order fact | R$15,422,461.77 |
| Delivered orders with no payment | 1 |
| Delivered orders missing an actual or promised delivery date | 8 |
| Delivered orders with no review | 646 |
| Synthetic regression test | Pass: multiple payments, items and reviews remain separate; same-day delivery is on time; missing dates are null. |

## Design choices

- Delivered order selection: all orders marked delivered, retaining those with incomplete fields for the delivered-order count.
- Payment value: customer payment amounts, not platform commission, net revenue or profit.
- Average payment: computed for orders with payment records only.
- Review score: each order has equal weight; multiple reviews of an order are averaged first.
- Late delivery: actual calendar date after estimated calendar date. Do not treat delivery on the promised day as late. Missing dates are not on-time or late.
- Category analysis: sum the original item price (without freight) by product category. No payment allocations to categories are assumed.
- Payment methods: distinct delivered orders by payment type and transaction value. An order can have more than one method, so the counts are not additive.
- State analysis: inspect both count and proportion of late dated orders; small-volume states can have unstable rates.

## Limitations

- The historical source spans 2016–2018. It is not evidence of current Olist performance.
- Delivered-order purchases end in August 2018; early months have sparse data and a missing payment. Gaps are not interpreted as zero revenue.
- Reviews are observational and incomplete. Review differences cannot demonstrate causality or isolate delivery from product/service issues.
- Data lacks cost, margin, stock availability, shipment carrier details and customer-support metrics. Proposed actions require additional data and testing.
- Seller and geolocation sources are retained locally for the original exploration but are not joined in the validated model. A naive ZIP-code join can duplicate records.
- SQL in this version runs in SQLite; original MySQL scripts are preserved but their initial KPI calculations are not the current reporting source.

**Source:** Olist and collaborators, Brazilian E-Commerce Public Dataset, Kaggle, CC BY-NC-SA 4.0. Original CSVs were supplied for the audit. The rebuilt aggregate analysis and QA were prepared with AI assistance.
