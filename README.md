# ShopSphere E-commerce Analytics

An end-to-end analytics portfolio project on a fictional e-commerce business, ShopSphere. It covers sales, profitability, customer segments, product performance, order status, delivery performance, and product returns.

## Tools

- **Python** (Google Colab / Jupyter): data cleaning, validation, and exploratory analysis
- **SQL Server**: relational analysis and business questions
- **Excel**: PivotTables and exploratory dashboard
- **Power BI**: interactive reporting with KPIs, charts, and filters

## Repository layout

| Folder | Contents |
|---|---|
| `docs/` | Business Requirements Document (objectives, stakeholders, KPI definitions) |
| `sql/` | SQL dataset script and analysis queries |
| `notebooks/` | Python cleaning script and Jupyter notebook for sales and revenue analysis |
| `data/` | Cleaned CSV datasets (7 tables) and the Excel analysis workbook |
| `powerbi/` | Power BI dashboard (`.pbix`) |
| `images/` | Dashboard screenshots |

## Datasets

| File | Description |
|---|---|
| `customers.csv` | Customer profile, location, and segment |
| `products.csv` | Product catalog with cost and selling price |
| `orders.csv` | Order header: customer, dates, status, and links to payment and delivery |
| `order_details.csv` | Order line items: product, quantity, and discount |
| `payments.csv` | Payment method and status per order |
| `deliveries.csv` | Shipping and delivery dates and status |
| `returns.csv` | Returned orders and return reasons |

## Data cleaning

The Python cleaning process loads the raw CSVs, checks data types, row counts, nulls, and invalid values, then cleans them:

- Dates are converted to standard date format.
- Missing values are filled with `Unknown` (text fields) or `0` (discount).
- Cleaned tables are exported as CSV.

**Data notes:** the cleaned files contain a small number of exact duplicate rows from the source extract: 20 in `order_details.csv` and 10 in `customers.csv`. They are kept in the files as delivered and should be taken into account when counting records.

## Dashboards

**Power BI: Executive Overview**
![Power BI executive overview](images/powerbi_executive_overview.png)

**Power BI: Customer Analysis**
![Power BI customer analysis](images/powerbi_customer_analysis.png)

**Power BI: Product Analysis**
![Power BI product analysis](images/powerbi_product_analysis.png)

## Proposed KPIs

- **Total Revenue**: sum of item sales after discount
- **Total Profit**: revenue minus product cost
- **Profit Margin %**: total profit ÷ total revenue × 100
- **Total Orders**: distinct count of `Order_ID`
- **Cancellation Rate %**: cancelled orders ÷ total orders × 100
- **Return Rate %**: returned eligible delivered orders ÷ eligible delivered orders × 100
- **Average Delivery Days**: average of delivery date minus shipping date, for valid dates only

The KPI definitions are proposed and should be confirmed before the Power BI report is finalized. Cancelled orders, returns, and duplicate return records should be treated the same way across SQL, Excel, and Power BI.

## Status

- [x] Business requirements documented
- [x] Data cleaning and validation (Python)
- [x] Remove duplicate `order_details` rows
- [x] SQL analysis
- [x] Excel dashboard (exploratory)
- [x] Power BI dashboards (Executive, Customer, Product)
- [x] Reconciliation of Power BI results with SQL results

ShopSphere is a fictional business, and the requirements are proposed for this analytics exercise.
