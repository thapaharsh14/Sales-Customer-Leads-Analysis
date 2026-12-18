select * from sales_leads;
describe sales_leads;

UPDATE sales_leads
SET Enrollment_Date = NULL
WHERE Enrollment_Date = '' OR Enrollment_Date IS NULL;


ALTER TABLE sales_leads
MODIFY COLUMN Lead_Date DATE,
MODIFY COLUMN Enrollment_Date DATE;

describe sales_leads;
## Task 2: Exploratory Data Analysis

-- Q1: Total Leads by Lead Source

select Lead_Source, count(*) as Total_leads 
from sales_leads
group by Lead_Source
order by Total_leads desc;


-- Q2: Conversion Rate by Lead Source
SELECT 
    Lead_Source,
    COUNT(*) AS Total_Leads,
    SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Converted_Leads,
    ROUND(
        (SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) * 100.0) / COUNT(*),
        2
    ) AS Conversion_Rate_Pct
FROM sales_leads
GROUP BY Lead_Source
ORDER BY Conversion_Rate_Pct DESC;


-- Q3: Course-wise Performance & Revenue
SELECT 
    Course_Name,
    COUNT(*) AS Total_Leads,
    SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Converted_Leads,
    SUM(Amount_Paid) AS Total_Revenue
FROM sales_leads
GROUP BY Course_Name
ORDER BY Total_Revenue DESC;


## Q4: Counselor Performance

select Counselor_Name , count(*) As Total_Leads,
SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Converted_Leads,
    ROUND(
        (SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) * 100.0) / COUNT(*),
        2
    ) AS Conversion_Rate_Pct,
     SUM(Amount_Paid) AS Total_Revenue
FROM sales_leads
GROUP BY Counselor_Name
ORDER BY Total_Revenue DESC;

-- Q5: Average Follow-Up Count by Lead Status
SELECT 
    Lead_Status,
    COUNT(*) AS Total_Leads,
    ROUND(AVG(Follow_Up_Count), 2) AS Avg_Follow_Ups
FROM sales_leads
GROUP BY Lead_Status
ORDER BY Avg_Follow_Ups DESC;

-- (Q6): Cities with Most Enrollments
SELECT 
    City,
    COUNT(*) AS Total_Leads,
    SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Converted_Leads,
    ROUND(
        (SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) * 100.0) / COUNT(*),
        2
    ) AS Conversion_Rate_Pct
FROM sales_leads
GROUP BY City
ORDER BY Converted_Leads DESC;

-- Task 2 (Q7): Lead Distribution & Lost Percentage by Stage
SELECT 
    Lead_Status,
    COUNT(*) AS Lead_Count,
    ROUND(
        (COUNT(*) * 100.0) / (SELECT COUNT(*) FROM sales_leads),
        2
    ) AS Percentage_Of_Total_Leads
FROM sales_leads
GROUP BY Lead_Status
ORDER BY Lead_Count DESC;

## Task 3: Advanced Business Analytics

--  (1): Overall Lead Conversion Rate
SELECT 
    COUNT(*) AS Total_Leads,
    SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Total_Enrollments,
    ROUND(
        (SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) * 100.0) / COUNT(*),
        2
    ) AS Overall_Conversion_Rate_Pct
FROM sales_leads;

-- Task 3 (2): Counselor-wise Conversion Rate
SELECT 
    Counselor_Name,
    COUNT(*) AS Total_Leads,
    SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Converted_Leads,
    ROUND(
        (SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) * 100.0) / COUNT(*),
        2
    ) AS Conversion_Rate_Pct
FROM sales_leads
GROUP BY Counselor_Name
ORDER BY Conversion_Rate_Pct DESC;

-- Task 3 (3): Revenue by Course
SELECT 
    Course_Name,
    SUM(Amount_Paid) AS Total_Revenue
FROM sales_leads
GROUP BY Course_Name
ORDER BY Total_Revenue DESC;

-- Task 3 (4): Average Revenue Per Enrollment
SELECT 
    SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Total_Enrollments,
    SUM(CASE WHEN Lead_Status = 'Converted' THEN Amount_Paid ELSE 0 END) AS Total_Enrollment_Revenue,
    ROUND(
        SUM(CASE WHEN Lead_Status = 'Converted' THEN Amount_Paid ELSE 0 END) /
        SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END),
        2
    ) AS Avg_Revenue_Per_Enrollment
FROM sales_leads;

-- Task 3 (5): Lead-to-Enrollment Time (in Days)
SELECT 
    Course_Name,
    COUNT(*) AS Converted_Students,
    ROUND(AVG(DATEDIFF(Enrollment_Date, Lead_Date)), 1) AS Avg_Days_To_Convert,
    MIN(DATEDIFF(Enrollment_Date, Lead_Date)) AS Min_Days,
    MAX(DATEDIFF(Enrollment_Date, Lead_Date)) AS Max_Days
FROM sales_leads
WHERE Lead_Status = 'Converted'
  AND Enrollment_Date IS NOT NULL
GROUP BY Course_Name
ORDER BY Avg_Days_To_Convert ASC;

-- Task 3 (6): Lead Source ROI
-- Limitation: Campaign cost data is not available in the dataset, so exact ROI cannot be calculated.


-- Task 3 (7): Payment Collection Percentage
SELECT 
    Course_Name,
    SUM(Course_Fees) AS Total_Fees,
    SUM(Amount_Paid) AS Total_Collected,
    SUM(Course_Fees - Amount_Paid) AS Pending_Amount,
    ROUND((SUM(Amount_Paid) * 100.0) / SUM(Course_Fees), 2) AS Collection_Pct
FROM sales_leads
WHERE Lead_Status = 'Converted'
GROUP BY Course_Name
ORDER BY Collection_Pct ASC;

-- Task 3 (8): Month-over-Month Revenue Growth
WITH Monthly_Revenue AS (
    SELECT 
        DATE_FORMAT(Lead_Date, '%Y-%m') AS Month,
        SUM(Amount_Paid) AS Total_Revenue
    FROM sales_leads
    GROUP BY Month
)
SELECT 
    Month,
    Total_Revenue,
    LAG(Total_Revenue) OVER (ORDER BY Month) AS Prev_Month_Revenue,
    ROUND(
        ((Total_Revenue - LAG(Total_Revenue) OVER (ORDER BY Month)) * 100.0) /
        NULLIF(LAG(Total_Revenue) OVER (ORDER BY Month), 0),
        2
    ) AS MoM_Growth_Pct
FROM Monthly_Revenue
ORDER BY Month ASC;

## Task 4: Advanced Analytical Investigation

-- Task 4 (1): Counselor Follow-ups on Converted vs Lost / Not Interested Leads
SELECT 
    Counselor_Name,
    Lead_Status,
    COUNT(*) AS Total_Leads,
    ROUND(AVG(Follow_Up_Count), 2) AS Avg_Follow_Ups
FROM sales_leads
WHERE Lead_Status IN ('Converted', 'Lost', 'Not Interested')
GROUP BY Counselor_Name, Lead_Status
ORDER BY Counselor_Name, Lead_Status;

-- Task 4 (2): Lead Volume vs Conversion Rate by Source
SELECT 
    Lead_Source,
    COUNT(*) AS Total_Leads,
    SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Converted_Leads,
    ROUND(
        (SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) * 100.0) / COUNT(*),
        2
    ) AS Conversion_Rate_Pct
FROM sales_leads
GROUP BY Lead_Source
ORDER BY Total_Leads DESC, Conversion_Rate_Pct ASC;

-- Task 4 (3): High Demand vs Low Conversion Courses
SELECT 
    Course_Name,
    COUNT(*) AS Total_Leads,
    SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) AS Converted_Leads,
    ROUND(
        (SUM(CASE WHEN Lead_Status = 'Converted' THEN 1 ELSE 0 END) * 100.0) / COUNT(*),
        2
    ) AS Conversion_Rate_Pct
FROM sales_leads
GROUP BY Course_Name
ORDER BY Total_Leads DESC, Conversion_Rate_Pct ASC;

-- Task 4 (4): Delayed Follow-ups Impact
-- Limitation: Follow-up timestamps are unavailable in the dataset, so delay impact cannot be established.

-- Task 4 (5): Top 20% High-Potential Leads (Lead Scoring)
WITH Lead_Scores AS (
    SELECT 
        Lead_ID,
        Lead_Source,
        Course_Name,
        City,
        Lead_Status,
        Follow_Up_Count,
        (
            CASE 
                WHEN Lead_Source = 'Referral' THEN 40
                WHEN Lead_Source = 'LinkedIn' THEN 30
                WHEN Lead_Source = 'Google' THEN 20
                WHEN Lead_Source = 'Website' THEN 15
                ELSE 10
            END
            +
            CASE 
                WHEN Lead_Status = 'Interested' THEN 30
                WHEN Lead_Status = 'New' THEN 15
                ELSE 0
            END
            +
            CASE 
                WHEN Follow_Up_Count >= 3 THEN 20
                WHEN Follow_Up_Count >= 1 THEN 10
                ELSE 0
            END
        ) AS Lead_Score
    FROM sales_leads
    WHERE Lead_Status NOT IN ('Converted', 'Lost', 'Not Interested')
)
SELECT *
FROM Lead_Scores
ORDER BY Lead_Score DESC
LIMIT 102;