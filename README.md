Fashion E-Commerce Sales Analytics
End-to-end Business Analyst project built on a fashion e-commerce dataset covering three categories — Jewellery, Cosmetics, and Skin Care. The goal was to take a messy, real-world-style dataset and carry it through the full analytics workflow: auditing and cleaning it in Excel, digging into it with SQL, and finally building an interactive Power BI dashboard with business recommendations at the end.
Tools used: Excel, SQL (MySQL), Power BI
---
What's in this project
The raw dataset has the kind of issues you'd actually run into on the job — missing emails, blank ages, inconsistent gender labels (Male/M/male), mixed date formats, a few duplicate orders, and even some orders with zero or negative quantities. Instead of working with a "perfect" dataset, I wanted to practice spotting and fixing these problems the way I would in a real role.
Step 1: Excel — auditing the data
Before touching SQL, I went through the raw file in Excel to get a feel for the data and flag issues visually.
Used conditional formatting to highlight blanks, "NULL" text, duplicate order IDs, and inconsistent entries
Built lookup tables and used VLOOKUP/HLOOKUP to map categories, regions, and price bands
Created a few pivot tables and charts to get an early look at revenue by category and monthly order volume
Details and screenshots: `excel/EXCEL_STEPS.md`
Step 2: SQL — cleaning and analysis
Once I had a clear picture of the issues, I moved the data into SQL to clean it properly and run business queries.
Loaded the raw data into a staging table and profiled it (counted nulls, found duplicates, checked for invalid values)
Built a clean table with standardized categories, fixed date formats, and added calculated fields like net order amount
Wrote queries using SELECT, WHERE, JOIN, GROUP BY, HAVING, and ORDER BY to answer questions like which category earns the most revenue, who the high-value repeat customers are, and how cancellation rates compare across categories
Scripts: `sql/01_create_and_load.sql`, `sql/02_data_cleaning.sql`, `sql/03_analysis_queries.sql`
Step 3: Power BI — dashboard and DAX
The cleaned data was loaded into Power BI, where I did a bit more ETL through Power Query, built a simple star schema, and wrote DAX measures for things like month-over-month revenue growth, cancellation rate, and average order value.
The dashboard has three pages:
Executive Overview — revenue trends, category and state-wise breakdowns, key KPIs
Customer Insights — demographics, top customers, ratings, payment preferences
Operations & Returns — order status, cancellation trends, discount analysis
Guide and DAX measures: `powerbi/POWERBI_GUIDE.md`
(Dashboard screenshots go here once added)
What I found
A few things stood out once everything came together:
Jewellery brings in roughly 55% of total revenue even though its order count is similar to the other two categories — it simply has a much higher average order value
Around 29% of orders end up cancelled or returned, which is honestly the biggest issue worth digging into further
A small group of about 10 customers have a lifetime value above ₹10,000 with multiple delivered orders — good candidates for a loyalty program
Discounts didn't really increase how much people bought per order, which suggests the current discounting approach might not be very effective
Full notes: `docs/BUSINESS_INSIGHTS.md`
Folder structure
```
├── data/        raw and cleaned datasets, plus query outputs
├── sql/         SQL scripts for loading, cleaning, and analysis
├── excel/       Excel audit and pivot table notes
├── powerbi/     Power Query and DAX documentation
├── docs/        business insights write-up
└── assets/      screenshots
```
A note on this project
I built this as a self-driven project to practice and demonstrate the kind of end-to-end work a business analyst does — from messy raw data all the way to a dashboard and a set of recommendations. Feel free to look through the SQL scripts and the Power BI guide for the details of how each step was done.
