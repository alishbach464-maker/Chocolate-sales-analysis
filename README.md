# Chocolate Sales Analysis (SQL, Excel, Power BI)

**Author:** Alishba Shahid · **Data:** 1,094 transactions, Jan–Aug 2022, 6 countries, 22 products, 25 sales people (`sales.csv`)

## Key findings
- **Revenue:** $6,183,625 from 177,007 boxes (about $34.93 per box, $5,652 average sale).
- **Countries:** Australia leads with $1.14M (18.4% of revenue). New Zealand is lowest at $0.95M (15.4%). The spread is narrow, so no single market dominates.
- **Products:** Smooth Sliky Salty ($349.7K) and 50% Dark Bites ($341.7K) are the top two. 70% Dark Bites is lowest ($211.6K).
- **Efficiency:** Almond Choco earns the most per box ($41.20), while 70% Dark Bites earns the least ($26.40). Volume rank and value-per-box rank differ.
- **Trend:** January was the peak month ($896K). Revenue dipped in February and April, recovered to $865K in June, then fell back in July and August.
- **Sales team:** Ches Bonnell leads with $320.9K, and 12 of 25 reps are above the team average.

## Projects
1. **SQL analysis** (`sales_analysis.sql`): 10 queries using aggregation, CTEs, `RANK`, `ROW_NUMBER`, `LAG` and running totals. Tested on the full dataset in SQLite and written in standard SQL for PostgreSQL and MySQL 8+.
2. **Excel dashboard** (`Chocolate_Sales_Dashboard.xlsx`): KPI cards and four charts, driven by 1,200+ formulas (`SUMIFS`, `COUNTIF`) that read the Data sheet.
3. **Power BI report**: build steps below.

## Load the data into PostgreSQL / MySQL (using DBeaver)
1. Create the table with the `CREATE TABLE` statement at the top of `sales_analysis.sql`.
2. In DBeaver, right-click the table, choose Import Data, pick CSV and select `sales.csv`.
3. Run the queries one at a time.

## Build the Power BI report (about 1 hour)
1. **Get data:** open Power BI Desktop, choose Excel workbook, select `Chocolate_Sales_Dashboard.xlsx`, tick the `Data` sheet, then Transform Data. In Power Query make sure `Date` is a Date type and `Amount` and `Boxes Shipped` are whole numbers. Remove the `Month` column, because you'll build your own date table.
2. **Date table:** Modeling, New table: `Calendar = CALENDAR(MIN(Data[Date]), MAX(Data[Date]))`. Add `Month = FORMAT(Calendar[Date], "mmm yyyy")` and `MonthNo = MONTH(Calendar[Date])`. Mark it as the date table and relate `Calendar[Date]` to `Data[Date]`.
3. **Measures:**
   - `Revenue = SUM(Data[Amount])`
   - `Boxes = SUM(Data[Boxes Shipped])`
   - `Revenue per Box = DIVIDE([Revenue], [Boxes])`
   - `Avg Sale = AVERAGE(Data[Amount])`
   - `Revenue MoM % = DIVIDE([Revenue] - CALCULATE([Revenue], DATEADD(Calendar[Date], -1, MONTH)), CALCULATE([Revenue], DATEADD(Calendar[Date], -1, MONTH)))`
4. **Page layout:** four KPI cards on top (Revenue, Boxes, Revenue per Box, Avg Sale). Below them: a column chart of Revenue by Country, a line chart of Revenue by Month (sort by `MonthNo`), a bar chart of top 10 Products by Revenue (Top N filter), and a bar chart of Revenue by Sales Person.
5. **Slicers:** Country, Product and a date range.
6. **Publish and share:** save as `Chocolate_Sales.pbix` and add screenshots to this repo. Use File, Publish to web only if you're happy for the report to be public.

## Repository files
`sales_analysis.sql` · `sales.csv` · `Chocolate_Sales_Dashboard.xlsx` · `Chocolate_Sales.pbix` (after you build it) · `screenshots/`
