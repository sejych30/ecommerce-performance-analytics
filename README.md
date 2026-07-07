# E-commerce Performance Analytics: Sales, Delivery and Customer Satisfaction Dashboard

## Project Overview

This project analyses e-commerce business performance using the Brazilian Olist e-commerce dataset. The project focuses on three key areas: sales performance, delivery efficiency, and customer satisfaction.

Using Python, SQL, and data visualisation, the analysis identifies revenue trends, top-performing product categories, delivery bottlenecks, payment behaviour, and the relationship between late deliveries and customer review scores.

## Business Objective

The main objective of this project is to answer:

**How can an e-commerce business improve sales performance, delivery efficiency, and customer satisfaction using order, payment, delivery, product, and review data?**

## Tools and Technologies

* Python
* Pandas
* Matplotlib
* MySQL
* SQL
* VS Code
* Jupyter Notebook
* GitHub

## Dataset

The project uses the Brazilian E-commerce Public Dataset by Olist. The dataset contains multiple relational tables, including:

* Customers
* Orders
* Order items
* Payments
* Reviews
* Products
* Sellers
* Geolocation
* Product category translation

## Project Workflow

1. Data collection from Kaggle
2. Data understanding and quality checks
3. Data cleaning using Python
4. Creation of a final analysis dataset
5. SQL database creation and CSV import
6. SQL-based KPI and business analysis
7. Python exploratory data analysis
8. Data visualisation
9. Business insights and recommendations

## Key KPIs

| KPI                  |           Value |
| -------------------- | --------------: |
| Total Records        |         115,712 |
| Total Orders         |          96,469 |
| Total Revenue        | R$16,187,256.85 |
| Average Order Value  |        R$167.80 |
| Average Review Score |        4.08 / 5 |
| Late Delivery Rate   |           6.53% |

## Key Insights

### 1. Revenue grew strongly over time

Monthly revenue increased steadily throughout 2017, rising from around R$138K in January 2017 to over R$1.2M in November 2017. November 2017 was the strongest month, suggesting a seasonal sales peak likely influenced by promotional events such as Black Friday or holiday shopping demand.

![Monthly Revenue Trend](visuals/monthly_revenue_trend.png)

### 2. Health and beauty was the highest revenue category

Health and beauty was the highest revenue-generating category, followed by watches and gifts, bed bath table, sports leisure, and computers accessories. This shows that revenue is concentrated in a few strong product categories.

![Top Product Categories by Revenue](visuals/top_categories_revenue.png)

### 3. Late delivery strongly affected customer satisfaction

Orders delivered on time had an average review score of around 4.21, while late orders had a much lower average review score of around 2.25. This suggests that delivery delays are one of the strongest drivers of poor customer experience.

![Review Score: On-time vs Late Deliveries](visuals/review_score_late_vs_ontime.png)

### 4. Delivery issues were concentrated in specific states

Late delivery rates varied significantly across customer states. AL had the highest late delivery rate, followed by MA, SE, PI, and CE. These states may require closer investigation into logistics performance, delivery partners, or estimated delivery accuracy.

![Top States by Late Delivery Rate](visuals/top_late_delivery_states.png)

### 5. Credit card was the dominant payment method

Credit card was the most used payment method, followed by boleto, voucher, and debit card. This suggests that credit card payments are the main payment channel for the business. Since credit card orders also support installment payments, this method may help customers make higher-value purchases.

![Orders by Payment Method](visuals/payment_method_usage.png)

## SQL Analysis Performed

The SQL analysis included:

* Total revenue
* Total orders
* Average order value
* Average review score
* Late delivery rate
* Monthly revenue trend
* Product category performance
* Delivery performance by customer state
* Review score comparison for on-time and late deliveries
* Seller performance analysis
* Payment method usage
* Installment behaviour analysis

## Business Recommendations

1. **Improve delivery performance in high-delay states**
   States such as AL, MA, SE, PI, and CE should be prioritised for logistics improvements because they have the highest late delivery rates.

2. **Focus on high-performing product categories**
   Categories such as health and beauty, watches and gifts, and sports leisure should be prioritised because they generate strong revenue.

3. **Investigate categories with high revenue but weaker reviews**
   Categories such as bed bath table and computers accessories generate strong revenue but have relatively lower review scores, so they may require further investigation.

4. **Monitor seller-level performance**
   High-revenue sellers should be evaluated not only by sales, but also by delivery time, late delivery rate, and customer review score.

5. **Support credit card and installment payments**
   Credit card is the dominant payment method, and installment payments appear to support higher-value purchases.

## Project Structure

```text
ecommerce-performance-analytics/
│
├── data/
│   ├── raw/
│   └── processed/
│
├── notebooks/
│   ├── 01_data_understanding.ipynb
│   ├── 02_data_cleaning.ipynb
│   └── 03_exploratory_analysis.ipynb
│
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_kpi_queries.sql
│   └── 04_business_analysis_queries.sql
│
├── visuals/
│   ├── monthly_revenue_trend.png
│   ├── top_categories_revenue.png
│   ├── review_score_late_vs_ontime.png
│   ├── top_late_delivery_states.png
│   └── payment_method_usage.png
│
└── README.md
```

## Skills Demonstrated

* Data cleaning
* Exploratory data analysis
* SQL database creation
* SQL querying
* KPI analysis
* Business analysis
* Data visualisation
* Customer satisfaction analysis
* Delivery performance analysis
* Analytical storytelling
