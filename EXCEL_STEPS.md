# Step 1 — Advanced Excel Walkthrough

**File to use:** `data/fashion_ecommerce_raw.csv`
**Goal:** Explore the raw data, spot data quality issues visually, build lookup helper columns, and produce first-pass summaries with Pivot Tables — exactly as a BA would do before handing data to SQL/Power BI.

---

## 1. Initial Setup
1. Open `fashion_ecommerce_raw.csv` in Excel.
2. Convert the range to a **Table** (`Ctrl+T`) and name it `tbl_Orders`. This lets formulas auto-fill and Pivot Tables auto-refresh.
3. Freeze the header row (`View → Freeze Panes → Freeze Top Row`).

## 2. Spot Data Quality Issues with Conditional Formatting
This is the "data audit" step — making problems visible before fixing them.

| Issue | Conditional Formatting Rule | Format |
|---|---|---|
| Blank/NULL Email | `Home → Conditional Formatting → New Rule → Use a formula`: `=OR([@Email]="",[@Email]="NULL")` | Red fill |
| Blank Age / "N/A" | `=OR([@Age]="",[@Age]="N/A")` | Yellow fill |
| Negative or zero Quantity | `=[@Quantity]<=0` | Orange fill, bold |
| Blank Discount/Rating/Shipping | `=[@Rating]=""` (repeat for Discount, ShippingFee) | Light gray fill |
| Inconsistent Gender values | `=OR([@Gender]="M",[@Gender]="F",[@Gender]="male",[@Gender]="female")` | Blue text |
| Duplicate OrderIDs | Select OrderID column → `Conditional Formatting → Highlight Duplicate Values` | Purple fill |

📸 *Tip for your portfolio:* take a screenshot of the sheet after applying these — it visually demonstrates a real "data audit" to recruiters.

## 3. Build Helper Columns with VLOOKUP / HLOOKUP

### 3.1 Standardize Category Display Name (VLOOKUP)
Create a small lookup table on a new sheet `Lookups`:

| RawCategory | DisplayCategory | CategoryIcon |
|---|---|---|
| Jewellery | Jewellery & Accessories | 💍 |
| Cosmetics | Cosmetics & Makeup | 💄 |
| Skin Care | Skin Care & Wellness | 🧴 |

In `tbl_Orders`, add column **DisplayCategory**:
```excel
=VLOOKUP([@ProductCategory], Lookups!$A$2:$C$4, 2, FALSE)
```

### 3.2 Region Mapping (VLOOKUP)
Add a `StateRegion` lookup table (State → Region: North/South/East/West) on the `Lookups` sheet, then:
```excel
=IFERROR(VLOOKUP([@State], Lookups!$E$2:$F$30, 2, FALSE), "Unknown")
```

### 3.3 Price Band Lookup with HLOOKUP
On `Lookups` sheet, build a **horizontal** table of price bands (for HLOOKUP demonstration):

| | 0 | 500 | 1000 | 2000 |
|---|---|---|---|---|
| Band | Budget | Mid-Range | Premium | Luxury |

Add column **PriceBand**:
```excel
=HLOOKUP([@UnitPrice], Lookups!$H$1:$K$2, 2, TRUE)
```
*(Requires the lookup row of price breakpoints to be sorted ascending — a great talking point on HLOOKUP's "approximate match" behavior.)*

## 4. Quick Cleaning Formulas (preview of SQL step)
- **Fix casing:** `=PROPER(TRIM([@City]))`
- **Flag invalid email:** `=IF(OR([@Email]="",[@Email]="NULL",ISNUMBER(SEARCH("@@",[@Email]))),"Invalid","Valid")`
- **Net Amount preview:** `=[@UnitPrice]*[@Quantity]*(1-[@DiscountPercent]/100)+[@ShippingFee]`

## 5. Pivot Tables — First-Pass Business Summaries
Insert 3 Pivot Tables (on a new sheet `Summary`) from `tbl_Orders`:

1. **Revenue by Category & Order Status**
   - Rows: ProductCategory → OrderStatus
   - Values: Sum of GrossAmount, Count of OrderID

2. **Monthly Order Volume**
   - Rows: OrderDate (grouped by Month)
   - Columns: ProductCategory
   - Values: Count of OrderID
   - *(Note: grouping by month will surface the mixed-date-format issue — great discussion point: "this is exactly why I standardized dates in SQL next")*

3. **Customer Demographics**
   - Rows: Gender, Age (grouped into bins of 10)
   - Values: Average of UnitPrice, Count of CustomerID

Add a **Pivot Chart** (clustered column) for Revenue by Category, and a **Pivot Chart** (line) for the Monthly Order Volume trend.

## 6. What to Show in Your Resume/GitHub
- Screenshot of the raw sheet with conditional formatting highlighting issues
- Screenshot of the `Lookups` sheet showing VLOOKUP/HLOOKUP tables
- Screenshot of the 3 Pivot Tables + charts
- A short note: *"Identified data quality issues in Excel using conditional formatting before resolving them with SQL"* — this is a genuinely strong BA talking point in interviews.

➡️ **Next step:** Move to `sql/01_create_and_load.sql` to clean this data properly at scale.
