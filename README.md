# Indian E-Commerce Sales & Customer Analytics (SQL Server & Power BI)

An end-to-end analysis of **250,000 orders**, **40,000 customers** and **2,000 products** across India (June 2024 – June 2026): data auditing and cleaning in **SQL Server (T-SQL)**, followed by a 3-page **Power BI** dashboard.

📄 **[Read the full project report (PDF)](Ecommerce_Project_Report.pdf)**

## Objectives
- Audit data integrity across the `sales`, `customers` and `products` tables.
- Analyze sales performance, order status and monthly trends.
- Understand customers by age, gender, state and loyalty tier.
- Review product categories, brands, ratings and low-stock items.

## Data Model
Star schema, exposed to Power BI through three SQL views:

| View | Type | Rows | Content |
|---|---|---|---|
| `vw_Fact_Sales` | Fact | 250,000 | Orders, dates, amounts, coupons, payment mode, status, rating |
| `vw_Dim_Customers` | Dimension | 40,000 | Demographics, location, tier, total orders and spend |
| `vw_Dim_Products` | Dimension | 2,000 | Category, brand, prices, stock, rating, reviews |

## Data Cleaning (`data_cleaning.sql`)
1. **Integrity checks:** primary key uniqueness, repeated order lines, and sales pointing to missing customers or products.
2. **Validation:** null values, delivery dates earlier than order dates, and invalid quantities or amounts.
3. **Money columns:** converted from `FLOAT` to `DECIMAL`. 296 rows where `Total_Amount` did not match its components were resolved by recalculating it.
4. **Negative totals:** where a coupon exceeded order value plus shipping, the total is floored at 0.
5. **Coupons:** blank codes replaced with `No Coupon`, missing discounts with 0.

## Dashboard

### 1. Sales Overview
![Sales Overview](images/sales_overview.png)

Orders, total sales, average, maximum and minimum order value (minimum is before shipping and discounts), sales by category, and a monthly trend. Filterable by month and order status.

### 2. Customer Analytics
![Customer Analytics](images/customers.png)

Customers by age group and state (with drill-down), spend by gender and tier, and average order value per tier.

### 3. Product Performance
![Product Performance](images/products.png)

Rating vs. units sold, top 10 brands by units sold, and a low-stock alert per SKU (under 15 units).

## Key Insights
1. **Cancellations and returns:** of ₹5.93bn gross sales, ₹4.74bn (79.95%) was delivered. About ₹602.5M (10%) was cancelled (₹302.1M) or returned (₹300.4M). The rest is still processing or shipped.
2. **Electronics dominates:** ₹4.31bn, about 72.6% of gross sales, followed by Home (₹716M), Sports (₹476M) and Fashion (₹334M).
3. **Return rates are similar across categories:** between 4.9% and 5.1% of orders, so reducing returns is not an Electronics-only issue, although its returns carry the most value.
4. **Loyalty concentration:** Platinum customers are about 68% of the customer base and account for 93.96% of delivered spend. Their average order value is about ₹28K, against ₹11K for Gold and ₹7K for Silver.
5. **Age:** the 26–35 group is the largest (about 14K customers), followed by 18–25 (about 10K).
6. **Brands:** Nike and Puma lead in units sold (about 20K each), followed by Noise and boAt.
7. **Ratings:** there is almost no relationship between a product's average rating and its units sold.
8. **Stock:** several individual SKUs are below 15 units, even where other SKUs with the same product name are well stocked.

## Recommendations
- Investigate the reasons for returns, starting with high-value Electronics orders. A 2% reduction in returned value would retain about ₹6M.
- Test campaigns that encourage Gold customers to order more often.
- Track restocking per SKU rather than per product name.

## How to Run
1. Download the dataset from [Kaggle](https://www.kaggle.com/datasets/srisyra02/e-commerce-sales-performance-analysis).
2. Create a SQL Server database named `IndianEcommerceDB` and import the files as tables `sales`, `customers` and `products`.
3. Run `data_cleaning.sql`. It cleans the data and creates the three views.
4. Open `EcommerceDB.pbix`, change the data source to your server, and refresh.

## Repository Structure
```text
├── images/
│   ├── sales_overview.png
│   ├── customers.png
│   └── products.png
├── data_cleaning.sql
├── EcommerceDB.pbix
├── Ecommerce_Project_Report.pdf
└── README.md
```

## Data Source
[E-Commerce Sales Performance Analysis](https://www.kaggle.com/datasets/srisyra02/e-commerce-sales-performance-analysis) on Kaggle. The raw data is not included in this repository.

## Tools
SQL Server, SSMS, T-SQL, Power BI (data modeling, drill-down hierarchies, dark theme)
