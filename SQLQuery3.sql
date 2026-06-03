USE [retail store ];
GO

-- ==========================================
-- 1. View  المؤشرات الأساسية (Primary KPIs)
-- ==========================================
IF OBJECT_ID('dbo.v_Primary_KPIs', 'V') IS NOT NULL DROP VIEW dbo.v_Primary_KPIs;
GO
CREATE VIEW v_Primary_KPIs AS
SELECT  
    '$' + CAST(CAST(ROUND(SUM(Sales)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Revenue],
    '$' + CAST(CAST(ROUND(SUM(Profit)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Profit],
    COUNT(DISTINCT(Order_ID)) AS [Orders],
    CAST(CAST(ROUND(CAST(SUM(Profit) AS DECIMAL(18,2)) / CAST(SUM(Sales) AS DECIMAL(18,2)) * 100.0, 2) 
	 AS DECIMAL(10,2)) AS VARCHAR(50)) + '%' AS [Profit Margin %]  
FROM [retail store ].[dbo].[Retail_Dataset];
GO

-- ==========================================
-- 2. View  الإيرادات والمصاريف الشهرية (Monthly Revenue & Expenses)
-- ==========================================
IF OBJECT_ID('dbo.v_Monthly_Financials', 'V') IS NOT NULL DROP VIEW dbo.v_Monthly_Financials;
GO
CREATE VIEW v_Monthly_Financials AS
SELECT 
    YEAR(Order_Date) AS [Year],
    MONTH(Order_Date) AS [Month_Number],
    LEFT(DATENAME(MONTH, Order_Date), 3) AS [Month Name],
    '$' + CAST(CAST(ROUND(SUM(Sales)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Revenue],
    '$' + CAST(CAST(ROUND(SUM(Cost)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Expenses]
FROM [retail store ].[dbo].[Retail_Dataset]
GROUP BY YEAR(Order_Date), MONTH(Order_Date), LEFT(DATENAME(MONTH, Order_Date), 3);
GO

-- ==========================================
-- 3. View ل مبيعات الفئات الرئيسية (Category Revenue)
-- ==========================================
IF OBJECT_ID('dbo.v_Category_Revenue', 'V') IS NOT NULL DROP VIEW dbo.v_Category_Revenue;
GO
CREATE VIEW v_Category_Revenue AS
SELECT 
    Category,
    '$' + CAST(CAST(ROUND(SUM(Sales)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Revenue]
FROM [retail store ].[dbo].[Retail_Dataset]
GROUP BY Category;
GO

-- ==========================================
-- 4. View لـ مبيعات المدن (Store City Sales)
-- ==========================================
IF OBJECT_ID('dbo.v_Citys_Sales', 'V') IS NOT NULL DROP VIEW dbo.v_Citys_Sales;
GO
CREATE VIEW v_Citys_Sales AS 
SELECT
    Store_City, 
    '$' + CAST(CAST(ROUND(SUM(Sales)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Revenue]
FROM [retail store ].[dbo].[Retail_Dataset]
GROUP BY Store_City;
GO

-- ==========================================
-- 5. View طرق الدفع الأكثر استخداماً (Payment Distribution)
-- ==========================================
IF OBJECT_ID('dbo.v_Payment_Distribution', 'V') IS NOT NULL DROP VIEW dbo.v_Payment_Distribution;
GO
CREATE VIEW v_Payment_Distribution AS
SELECT 
    Payment_Method, 
    '$' + CAST(CAST(ROUND(SUM(Sales)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Revenue]
FROM [retail store ].[dbo].[Retail_Dataset]
GROUP BY Payment_Method;
GO

-- ==========================================
-- 6. View  أداء المناطق الجغرافية (Regional Performance)
-- ==========================================
IF OBJECT_ID('dbo.v_Regional_Performance', 'V') IS NOT NULL DROP VIEW dbo.v_Regional_Performance;
GO
CREATE VIEW v_Regional_Performance AS
SELECT 
   Store_Region, 
   '$' + CAST(CAST(ROUND(SUM(Sales)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Revenue],
   '$' + CAST(CAST(ROUND(SUM(Profit)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS  [Total Profit]
FROM [retail store ].[dbo].[Retail_Dataset]
GROUP BY Store_Region;
GO

-- ==========================================
-- 7. View  توزيع أرباح الفئات وعدد الطلبات (Category Profit)
-- ==========================================
IF OBJECT_ID('dbo.v_Category_Profit', 'V') IS NOT NULL DROP VIEW dbo.v_Category_Profit;
GO
CREATE VIEW v_Category_Profit AS
SELECT 
    Category, 
    COUNT(DISTINCT(Order_ID)) AS Distribution, 
    SUM(Profit) AS [Total Profit]
FROM [retail store ].[dbo].[Retail_Dataset]
GROUP BY Category;
GO

-- ==========================================
-- 8. View  الاتجاهات السنوية ونسبة النمو السنوي (Yearly Trends)
-- ==========================================
IF OBJECT_ID('dbo.v_Yearly_Trends', 'V') IS NOT NULL DROP VIEW dbo.v_Yearly_Trends;
GO
CREATE VIEW v_Yearly_Trends AS
WITH YearlySales AS (
    SELECT 
        YEAR(Order_Date) AS [Year],
        CAST(SUM(Sales) AS DECIMAL(18,2)) AS [CurrentYearSales],
        CAST((SELECT SUM(Sales) FROM [retail store ].[dbo].[Retail_Dataset]) AS DECIMAL(18,2)) AS [Total_All_Time_Sales]
    FROM [retail store ].[dbo].[Retail_Dataset]
    GROUP BY YEAR(Order_Date)
)
SELECT 
    [Year],
    '$' + CAST(CAST(ROUND([CurrentYearSales]/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Revenue],
    CAST(CAST(ROUND(([CurrentYearSales] / [Total_All_Time_Sales]) * 100.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + '%' AS [Contribution To Total %],
    ISNULL(CAST(CAST(ROUND((([CurrentYearSales] - LAG([CurrentYearSales]) OVER (ORDER BY [Year])) / 
    NULLIF(LAG([CurrentYearSales]) OVER (ORDER BY [Year]), 0)) * 100.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + '%', '0.00%') AS [YoY Growth Rate %]
FROM YearlySales;
GO

-- ==========================================
-- 9. View  مبيعات قطاعات العملاء (Customer Segment Sales)
-- ==========================================
IF OBJECT_ID('dbo.v_Segment_Sales', 'V') IS NOT NULL DROP VIEW dbo.v_Segment_Sales;
GO
CREATE VIEW v_Segment_Sales AS
SELECT 
    Segment, 
    '$' + CAST(CAST(ROUND(SUM(Sales)/1000000.0, 2) AS DECIMAL(10,2)) AS VARCHAR(50)) + 'M' AS [Total Revenue]
FROM [retail store ].[dbo].[Retail_Dataset]
GROUP BY Segment;
GO
