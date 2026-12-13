-- ============================================================================
-- NovaByte Solutions — Task 3: Connecting the Dots (Cross-Functional SQL)
-- ============================================================================
-- By: Mukul Sharma

 
CREATE DATABASE IF NOT EXISTS novabyte_solutions;
USE novabyte_solutions;

Select * FROM Clients;
Select * FROM Sales_deals;
Select * FROM Marketing_campaigns;
Select * FROM Support_tickets;
SELECT * FROM finance_expenses;

-- ============================================================================
-- SECTION A: MARKETING QUERIES
-- ============================================================================

-- Q26. Total spend, MQLs, conversions, and average CAC by Channel

SELECT
    Channel,
    SUM(Budget_INR) AS Total_Spend_INR,
    SUM(MQLs) AS Total_MQLs,
    SUM(Conversions) AS Total_Conversions,
    ROUND(AVG(Customer_Acquisition_Cost), 2) AS Avg_CAC_INR
FROM Marketing_Campaigns
GROUP BY Channel
ORDER BY Total_Spend_INR DESC;

-- RESULT SUMMARY
-- Google Ads leads total spend (₹1.89 Cr) with the 2nd-lowest CAC (₹14,957).
-- Email has the LOWEST spend but by far the HIGHEST CAC (₹95,675) — most
-- inefficient channel per acquired customer. Social Media has the best CAC
-- Social Media has the best CAC (₹17,446) relative to its spend level.


-- Q27. Rank campaigns by ROI (Conversions per ₹ spent). Which Campaign_Type consistently outperforms?

-- Part A Top 10 individual campaigns by ROI
SELECT
    Campaign_ID, Campaign_Name, Campaign_Type, Channel,
    Conversions, Budget_INR,
    ROUND((Conversions / Budget_INR) * 100000) AS ROI_Per_100K_Spend
FROM Marketing_Campaigns
ORDER BY ROI_Per_100K_Spend DESC
LIMIT 10;

-- Part A ROI aggregated by Campaign_Type (the "consistently outperforms" view)
SELECT
    Campaign_Type,
    COUNT(*) AS Num_Campaigns,
    SUM(Conversions) AS Total_Conversions,
    SUM(Budget_INR) AS Total_Budget,
    ROUND((SUM(Conversions) / SUM(Budget_INR)) * 100000) AS Avg_ROI_Per_100K
FROM Marketing_Campaigns
GROUP BY Campaign_Type
ORDER BY Avg_ROI_Per_100K DESC;

-- RESULT SUMMARY:
-- Individual top performer: CAMP-0038 (Content Marketing, "labeled" Brand Awareness type) — 659 conversions per ₹100K, far ahead of #2 (216).
-- This is a single outlier campaign, not representative of its type.
-- At the TYPE level (the consistent view), Brand Awareness (22), Event Promotion (21),
-- Lead Generation (19) Product Launch (16) and Retargeting (16) most consistently across all campaigns of that type.


-- Q28. Map Sales_Deals Lead_Source to Marketing_Campaigns.Channel, then measure closed-deal value attributable to each channel.

SELECT
    Marketing_Channel,
    Total_Deals,
    Closed_Won_Deals,
    Win_Rate_Percent,
    Closed_Won_Value_INR
FROM (
    SELECT
        CASE sd.Lead_Source
            WHEN 'Google Ads'        THEN 'Google Ads'
            WHEN 'LinkedIn Campaign' THEN 'LinkedIn'
            WHEN 'Email Campaign'    THEN 'Email'
            WHEN 'Webinar'           THEN 'Webinar'
            WHEN 'Trade Show'        THEN 'Trade Show'
            WHEN 'Organic Search'    THEN 'SEO'
            WHEN 'Cold Outreach'     THEN 'Cold Outreach'
            WHEN 'Referral'          THEN 'Referral'
            WHEN 'Unknown'           THEN 'Unknown'
        END AS Marketing_Channel,
        COUNT(*) AS Total_Deals,
        SUM(CASE WHEN sd.Deal_Stage = 'Closed Won' THEN 1 ELSE 0 END) AS Closed_Won_Deals,
        ROUND(100.0 * SUM(CASE WHEN sd.Deal_Stage = 'Closed Won' THEN 1 ELSE 0 END) / COUNT(*), 2) AS Win_Rate_Percent,
        SUM(CASE WHEN sd.Deal_Stage = 'Closed Won' THEN sd.Deal_Value_INR ELSE 0 END) AS Closed_Won_Value_INR
    FROM Sales_Deals sd
    GROUP BY Marketing_Channel
) mapped
ORDER BY Closed_Won_Value_INR DESC;

-- -- RESULT SUMMARY:
-- Trade Show drives the highest closed-won value (₹2.87 Cr) AND the best win
-- rate (30.25%) among mapped channels

-- ============================================================================
-- SECTION B: SUPPORT QUERIES
-- ===========================================================================

-- Q29. SLA compliance rate by Priority and by Product

-- Part A by Priority

SELECT 
    Priority,
    COUNT(*) AS Total_Tickets,
    SUM(SLA_Met = 'Yes') AS SLA_Met_Count,
    SUM(SLA_Met = 'Yes') * 100 / COUNT(*) AS SLA_Percentage
FROM Support_Tickets
WHERE SLA_Met IS NOT NULL
GROUP BY Priority
ORDER BY SLA_Percentage desc;
 
-- Part B by Product
SELECT 
    Product,
    COUNT(*) AS Total_Tickets,
    SUM(SLA_Met = 'Yes') AS SLA_Met_Count,
    SUM(SLA_Met = 'Yes') * 100 / COUNT(*) AS SLA_Percentage
FROM Support_Tickets
WHERE SLA_Met IS NOT NULL
GROUP BY Product
ORDER BY SLA_Percentage desc;

-- RESULT SUMMARY:
-- Overall SLA compliance is low, with most categories between 34% and 41%.
-- Critical priority tickets have the lowest SLA compliance (34.55%).
-- This is a concern because Critical tickets should normally be handled faster.
-- The SLA results are based on Resolution_Hours and SLA_Target_Hours.
-- By Product, DataVault Pro has the best SLA compliance (42.57%).
-- CloudShift Platform has the lowest SLA compliance (33.77%).

-- Q30. Top 10 clients by support ticket volume — cross-reference with Clients table. Are these high-value or low-value accounts?

SELECT
    c.Client_ID,
    c.Company_Name,
    c.Account_Status,
    c.Annual_Contract_Value,
    c.Satisfaction_Score,
    COUNT(st.Ticket_ID) AS Ticket_Count
FROM Support_Tickets st
JOIN Clients c ON st.Client_ID = c.Client_ID
GROUP BY c.Client_ID, c.Company_Name, c.Account_Status, c.Annual_Contract_Value, c.Satisfaction_Score
ORDER BY Ticket_Count DESC
LIMIT 10;

SELECT ROUND(AVG(Annual_Contract_Value), 2) AS Avg_ACV
FROM Clients;

SELECT AVG(Annual_Contract_Value) AS Average_ACV
FROM (
    SELECT 
        c.Client_ID,
        c.Annual_Contract_Value
    FROM Support_Tickets st
    LEFT JOIN Clients c 
        ON st.Client_ID = c.Client_ID
    GROUP BY c.Client_ID, c.Annual_Contract_Value
    ORDER BY COUNT(st.Ticket_ID) DESC
    LIMIT 10
) AS Top10;


-- Top 10 highest-ticket-volume clients average ₹1.58L ACV — about half the portfolio average of ₹3.17L
-- — meaning support effort is disproportionately going to lower-value accounts.

-- Q31. Average resolution time by Issue_Type — link to satisfaction scores


SELECT
    Issue_Type,
    COUNT(*) AS Ticket_Count,
    ROUND(AVG(Resolution_Hours), 1) AS Avg_Resolution_Hours,
    ROUND(AVG(Customer_Satisfaction), 1) AS Avg_Satisfaction_Score
FROM Support_Tickets
WHERE Resolution_Hours IS NOT NULL
GROUP BY Issue_Type
ORDER BY Avg_Resolution_Hours DESC;

-- RESULT SUMMARY:
-- Resolution time ranges narrowly (27.1 to 31.8 hrs) across issue types —
-- no single issue type is a major outlier. Satisfaction scores also cluster
-- tightly (3.6-3.8) and show NO clear inverse relationship with resolution
-- time (e.g. Access Permission Issue has both the longest resolution time
-- AND a mid-range satisfaction score, not the lowest). This is a genuine
-- null finding — do not force a "slower resolution = lower satisfaction"
-- narrative that the data doesn't support.



-- ============================================================================
-- SECTION C: CROSS-FUNCTIONAL QUERIES
-- ===========================================================================

-- Q32. Do clients with more support escalations show lower satisfaction and fewer repeat deals?

SELECT
    c.Client_ID,
    c.Company_Name,
    c.Satisfaction_Score,
    COUNT(DISTINCT st.Ticket_ID) AS Escalation_Count,
    COUNT(DISTINCT sd.Deal_ID) AS Won_Deals
FROM Clients c
LEFT JOIN Support_Tickets st 
    ON c.Client_ID = st.Client_ID AND st.Status = 'Escalated'
LEFT JOIN Sales_Deals sd 
    ON c.Client_ID = sd.Client_ID AND sd.Deal_Stage = 'Closed Won'
GROUP BY c.Client_ID, c.Company_Name, c.Satisfaction_Score
ORDER BY Escalation_Count DESC;

-- RESULT SUMMARY:
-- No relationship found
-- 3+ escalations, and won deals actually rise slightly with
-- more escalations, not fall. This is a genuine null finding: escalation
-- volume does not predict lower satisfaction or fewer repeat deals in this dataset.



-- Q33 (CORRECTED): Compare regions by combining Sales revenue,
-- Marketing spend, Support SLA compliance, and Finance expenses.
-- Which region has the best and worst overall health?
--
-- CORRECTION: Finance_Expenses has no Region column, so it cannot
-- be joined into a region-level rollup with Sales/Marketing/Support.
-- Split into two parts:

--   Part A: Sales + Marketing + Support, grouped by Region

SELECT
    cl.Region,
    SUM(COALESCE(t.Ticket_Count, 0)) AS Ticket_Count,
    SUM(COALESCE(t.SLA_Met_Count, 0)) AS SLA_Met_Count,
    ROUND(
        SUM(COALESCE(t.SLA_Met_Count, 0)) * 100.0 
        / NULLIF(SUM(COALESCE(t.Ticket_Count, 0)), 0), 2
    ) AS SLA_Compliance_Pct,
    SUM(COALESCE(d.Deal_Count, 0)) AS Deal_Count,
    SUM(COALESCE(d.Total_Deal_Value, 0)) AS Total_Deal_Value
FROM Clients cl
LEFT JOIN (
    SELECT Client_ID,
           COUNT(Ticket_ID) AS Ticket_Count,
           SUM(CASE WHEN SLA_Met = 'Yes' THEN 1 ELSE 0 END) AS SLA_Met_Count
    FROM Support_Tickets
    GROUP BY Client_ID
) t ON cl.Client_ID = t.Client_ID
LEFT JOIN (
    SELECT Client_ID,
           COUNT(Deal_ID) AS Deal_Count,
           SUM(Deal_Value_INR) AS Total_Deal_Value
    FROM Sales_Deals
    GROUP BY Client_ID
) d ON cl.Client_ID = d.Client_ID
GROUP BY cl.Region;


--   Part B: Finance, analyzed separately by Department
SELECT Department,
SUM(Amount_INR) AS Total_Spend,
SUM(Budget_Allocated_INR) AS Total_Budget,
SUM(Amount_INR) - SUM(Budget_Allocated_INR) AS Net_Variance
FROM Finance_Expenses
GROUP BY Department
ORDER BY Net_Variance DESC;



/* South has the best overall health, and North has the worst — South leads on every metric:
 highest SLA compliance (39.26%), highest deal count (651), and highest revenue (₹182.7M). 
North is weakest across the board too: lowest SLA compliance (34.90%), lowest deal count (584), and lowest revenue (₹156.3M).

*/

