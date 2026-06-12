# Step 3 — Power BI: ETL, DAX & Dashboard Guide

**File to use:** `data/clean_orders.csv` (output of the SQL cleaning step)

---

## 1. Get Data & Power Query (ETL)
1. `Home → Get Data → Text/CSV` → select `clean_orders.csv`.
2. Click **Transform Data** to open Power Query Editor and apply these steps (even though the file is already clean, replicate a real ETL pipeline so the project shows Power Query skills):

| Step | Power Query Action |
|---|---|
| Set data types | Set `OrderDate`/`SignupDate` → Date, `UnitPrice/NetAmount/GrossAmount` → Decimal, `Quantity/DiscountPercent/Age/Rating/ShippingFee` → Whole Number |
| Trim/Clean text | `Transform → Format → Trim` + `Clean` on CustomerName, City, Brand, ProductName |
| Remove duplicates | `Home → Remove Rows → Remove Duplicates` on a copy keyed by OrderID |
| Handle nulls in Rating | `Replace Values`: leave as null but add a flag column `IsRated = if [Rating] = null then "No" else "Yes"` |
| Split / extract | Add column `OrderYear = Date.Year([OrderDate])`, `OrderMonth = Date.MonthName([OrderDate])`, `OrderMonthNum = Date.Month([OrderDate])` |
| Conditional column | `AgeGroup`: 18-24 / 25-34 / 35-44 / 45+ / Unknown (using Add Column → Conditional Column) |
| Merge queries | Create a separate **Products** query (Reference of main query → Remove Duplicates on ProductID/ProductName/Brand/Category) and a **Customers** query (Reference → Remove Duplicates on CustomerID...) to build a simple star schema |

3. Rename the main query to **Orders** (fact table). Click **Close & Apply**.

## 2. Build the Data Model
- `Orders[CustomerID]` → `Customers[CustomerID]` (many-to-one)
- `Orders[ProductID]` → `Products[ProductID]` (many-to-one)
- Create a **Date table** (recommended): `Modeling → New Table`
```dax
DateTable = CALENDAR(MIN(Orders[OrderDate]), MAX(Orders[OrderDate]))
```
Then add columns:
```dax
Year = YEAR(DateTable[Date])
MonthName = FORMAT(DateTable[Date], "MMM")
MonthNum = MONTH(DateTable[Date])
Quarter = "Q" & QUARTER(DateTable[Date])
```
Mark `DateTable` as a **Date Table** (Modeling → Mark as Date Table) and relate `DateTable[Date]` → `Orders[OrderDate]`.

## 3. Intermediate DAX Measures
Create a new measure table `_Measures` (Modeling → New Table → `_Measures = {}` then add measures to it) for organization.

```dax
Total Revenue = SUM(Orders[NetAmount])

Total Orders = DISTINCTCOUNT(Orders[OrderID])

Total Units Sold = SUM(Orders[Quantity])

Avg Order Value = DIVIDE([Total Revenue], [Total Orders])

Cancelled Orders = CALCULATE([Total Orders], Orders[OrderStatus] = "Cancelled")

Cancellation Rate % = DIVIDE([Cancelled Orders], [Total Orders])

Returned Orders = CALCULATE([Total Orders], Orders[OrderStatus] = "Returned")

Cancel + Return Rate % =
    DIVIDE(
        CALCULATE([Total Orders], Orders[OrderStatus] IN {"Cancelled","Returned"}),
        [Total Orders]
    )

Avg Rating = AVERAGE(Orders[Rating])

Rated Orders % = DIVIDE(CALCULATE([Total Orders], NOT ISBLANK(Orders[Rating])), [Total Orders])

Revenue MTD = TOTALMTD([Total Revenue], DateTable[Date])

Revenue Prev Month =
    CALCULATE([Total Revenue], DATEADD(DateTable[Date], -1, MONTH))

Revenue MoM Growth % =
    DIVIDE([Total Revenue] - [Revenue Prev Month], [Revenue Prev Month])

Revenue YTD = TOTALYTD([Total Revenue], DateTable[Date])

High Value Customers =
    CALCULATE(
        DISTINCTCOUNT(Orders[CustomerID]),
        FILTER(
            VALUES(Orders[CustomerID]),
            CALCULATE([Total Revenue]) > 10000
        )
    )

Category Revenue Share % =
    DIVIDE([Total Revenue], CALCULATE([Total Revenue], ALL(Orders[ProductCategory])))

Top Product Rank =
    RANKX(ALL(Orders[ProductName]), CALCULATE([Total Units Sold]))

Discount Impact =
    SUMX(Orders, Orders[UnitPrice] * Orders[Quantity] * Orders[DiscountPercent] / 100)
```

---

## 4. Dashboard Pages & Visuals

### Page 1 — Executive Overview
| Visual | Type | Fields |
|---|---|---|
| KPI Cards | Card x4 | Total Revenue, Total Orders, Avg Order Value, Cancel+Return Rate % |
| Revenue Trend | Line chart | Axis: DateTable[MonthName] (sorted by MonthNum), Values: Total Revenue, Legend: ProductCategory |
| Revenue by Category | Donut/Pie chart | Legend: ProductCategory, Values: Total Revenue |
| Revenue by State | Filled Map or Bar chart | Axis: State, Values: Total Revenue |
| Top 10 Products | Bar chart (horizontal) | Axis: ProductName, Values: Total Units Sold |
| Slicers | Slicer panel | OrderStatus, ProductCategory, DateTable[Year], Gender |

### Page 2 — Customer Insights
| Visual | Type | Fields |
|---|---|---|
| Customers by Age Group | Column chart | Axis: AgeGroup, Values: Total Orders, Legend: Gender |
| Top Customers Table | Table | CustomerName, City, Total Orders, Total Revenue (sorted desc) |
| High Value Customers KPI | Card | Measure: High Value Customers |
| Revenue by Gender | Stacked bar | Axis: ProductCategory, Legend: Gender, Values: Total Revenue |
| Avg Rating by Brand | Bar chart | Axis: Brand, Values: Avg Rating (filter Rated Orders >= some threshold) |
| Payment Method Split | Pie chart | Legend: PaymentMethod, Values: Total Orders |

### Page 3 — Operations & Returns
| Visual | Type | Fields |
|---|---|---|
| Order Status Breakdown | Stacked column | Axis: ProductCategory, Legend: OrderStatus, Values: Total Orders |
| Cancellation Rate by Category | Bar chart + data labels | Axis: ProductCategory, Values: Cancel+Return Rate % |
| Discount Bracket Analysis | Clustered column | Axis: Discount bins (use Power Query conditional column), Values: Total Revenue, Total Orders |
| Monthly Cancel Rate Trend | Line chart | Axis: MonthName, Values: Cancel+Return Rate % |
| Matrix table | Matrix | Rows: ProductCategory/Brand, Columns: OrderStatus, Values: Total Orders |

## 5. Visual Polish Checklist
- Apply a consistent theme: `View → Themes` → pick a soft pastel theme matching a fashion brand (blush pink / gold accents)
- Add a title text box + your name/logo header
- Use **bookmarks** + a **buttons** navigation bar across the top of each page (Overview / Customers / Operations)
- Add tooltips with extra detail (right-click visual → Format → Tooltip → Report page)
- Use **Top N filters** on bar charts (Filter pane → Top N → 10)
- Export each page as an image/PDF for your resume and GitHub README screenshots

## 6. Publish
- Publish to Power BI Service (`Home → Publish`)
- Save the `.pbix` file and upload it to your GitHub repo's `powerbi/` folder (along with screenshots/GIFs of each page) — recruiters love seeing the actual file + visuals.
