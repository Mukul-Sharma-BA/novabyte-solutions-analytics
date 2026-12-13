# NovaByte Solutions — Cross-Functional Business Performance & Revenue Slowdown Analysis

An end-to-end Business Intelligence, SQL, Excel, and statistical diagnostics project identifying the root causes behind NovaByte Solutions' post-mid-2024 revenue plateau across **Sales, Marketing, Customer Support, and Finance**.

## Business Problem & Objective
Despite steady pipeline volume, rising marketing activity, and increasing support escalations, overall revenue growth plateaued. This analysis integrates five cross-functional datasets (8,000+ raw records) to separate surface-level assumptions from statistically proven drivers and deliver a prioritized 90-day action plan.

## Data Architecture & Cleaning
Five relational datasets were audited, cleaned, and modeled into a Power BI star schema:
* **Clients** (`315 → 300` rows): Deduplicated `Client_ID` primary keys to prevent many-to-many join fan-out.
* **Sales_Deals** (`2,540 → 2,500` rows): Pipeline and closed-won revenue fact table (`₹696.1M` pipeline, `₹168.4M` closed-won).
* **Marketing_Campaigns** (`158 → 150` rows): Spend and lead-generation performance across channels, mapped to standardized Sales `Lead_Source` labels.
* **Support_Tickets** (`4,060` rows): Ticket priority, resolution times, and SLA compliance tracking.
* **Finance_Expenses** (`1,025 → 1,000` rows): Departmental budget vs. actual spend (`₹341.8M` actual vs. `₹355.8M` budget), cleaned for negative values and unlinked schema structure.

## Analytical Methods & Tools
* **SQL:** Data deduplication, vocabulary mapping, and fan-out-safe cross-joins.
* **Excel:** Formula-driven variance reconciliation, pivot modeling, and cohort checks.
* **Statistical Testing:** Chi-square tests, two-sample t-tests, Pearson correlation, linear regression, and one-way ANOVA to validate hypotheses.
* **Power BI:** Star-schema data modeling and interactive executive dashboards.

## Key Findings
1. **Eroding Win Rate (63.4% overall):** Quarter-over-quarter win rate decline—concentrated in East (`~61.4%`) and North (`~61.3%`)—drives the revenue plateau rather than deal volume or cycle time (`~97` days).
2. **Critical-Ticket SLA Breakdown:** Only `37%` of tickets meet SLA (`34.6%` for Critical priority), exposing `43` "At Risk" accounts worth **`₹16.65M`** in annual revenue.
3. **Lead Quality Dilution (`₹91K → ₹7K` CAC):** Lower acquisition costs coincided with declining revenue, while 3 campaigns spent `₹34L` combined for just 1 customer each.
4. **Systemic North Region Lag:** North ranks lowest across revenue (`₹156.3M`), deals (`584`), win rate, and SLA compliance (`34.9%`).
5. **Conservative Budget Planning:** Every department underspent its budget (`-3.9%` combined / `₹14.0M` variance), pointing to conservative target-setting rather than cost overruns.

## Repository Structure
* `/datasets` — Source CSV files across all five business functions
* `/sql` — Data cleaning, transformation, and fan-out-safe aggregation queries
* `/powerbi` — Star-schema Power BI report (`.pbix`) and dashboard visuals
* `/presentation` — Executive review slide deck (`NovaByte_Executive_Presentation.pptx`)
