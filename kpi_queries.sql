-- Logistics KPI Dashboard - Optimized SQL Queries
-- These queries are designed for Power BI integration and performance

-- =============================================
-- 1. ON-TIME DELIVERY RATE KPI QUERIES
-- =============================================

-- Overall On-Time Delivery Rate
SELECT 
    COUNT(*) as TotalShipments,
    SUM(CASE WHEN ActualDeliveryDate <= EstimatedDeliveryDate THEN 1 ELSE 0 END) as OnTimeShipments,
    CAST(SUM(CASE WHEN ActualDeliveryDate <= EstimatedDeliveryDate THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as OnTimeDeliveryRate
FROM dbo.Shipments 
WHERE ActualDeliveryDate IS NOT NULL;

-- On-Time Delivery Rate by Month
SELECT 
    YEAR(ShipDate) as Year,
    MONTH(ShipDate) as Month,
    DATENAME(MONTH, ShipDate) as MonthName,
    COUNT(*) as TotalShipments,
    SUM(CASE WHEN ActualDeliveryDate <= EstimatedDeliveryDate THEN 1 ELSE 0 END) as OnTimeShipments,
    CAST(SUM(CASE WHEN ActualDeliveryDate <= EstimatedDeliveryDate THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as OnTimeDeliveryRate
FROM dbo.Shipments 
WHERE ActualDeliveryDate IS NOT NULL
GROUP BY YEAR(ShipDate), MONTH(ShipDate), DATENAME(MONTH, ShipDate)
ORDER BY Year DESC, Month DESC;

-- On-Time Delivery Rate by Region
SELECT 
    c.Region,
    COUNT(*) as TotalShipments,
    SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) as OnTimeShipments,
    CAST(SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as OnTimeDeliveryRate
FROM dbo.Shipments s
JOIN dbo.Customers c ON s.CustomerID = c.CustomerID
WHERE s.ActualDeliveryDate IS NOT NULL
GROUP BY c.Region
ORDER BY OnTimeDeliveryRate DESC;

-- On-Time Delivery Rate by Carrier
SELECT 
    car.CarrierName,
    car.CarrierCode,
    COUNT(*) as TotalShipments,
    SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) as OnTimeShipments,
    CAST(SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as OnTimeDeliveryRate
FROM dbo.Shipments s
JOIN dbo.Carriers car ON s.CarrierID = car.CarrierID
WHERE s.ActualDeliveryDate IS NOT NULL
GROUP BY car.CarrierName, car.CarrierCode
ORDER BY OnTimeDeliveryRate DESC;

-- =============================================
-- 2. AVERAGE COST PER SHIPMENT KPI QUERIES
-- =============================================

-- Overall Average Cost per Shipment
SELECT 
    COUNT(*) as TotalShipments,
    SUM(ShippingCost) as TotalShippingCost,
    CAST(AVG(ShippingCost) AS DECIMAL(10,2)) as AverageCostPerShipment,
    CAST(SUM(ShippingCost) / COUNT(*) AS DECIMAL(10,2)) as CostPerShipment
FROM dbo.Shipments;

-- Average Cost per Shipment by Month
SELECT 
    YEAR(ShipDate) as Year,
    MONTH(ShipDate) as Month,
    DATENAME(MONTH, ShipDate) as MonthName,
    COUNT(*) as TotalShipments,
    SUM(ShippingCost) as TotalShippingCost,
    CAST(AVG(ShippingCost) AS DECIMAL(10,2)) as AverageCostPerShipment
FROM dbo.Shipments 
GROUP BY YEAR(ShipDate), MONTH(ShipDate), DATENAME(MONTH, ShipDate)
ORDER BY Year DESC, Month DESC;

-- Average Cost per Shipment by Region
SELECT 
    c.Region,
    COUNT(*) as TotalShipments,
    SUM(s.ShippingCost) as TotalShippingCost,
    CAST(AVG(s.ShippingCost) AS DECIMAL(10,2)) as AverageCostPerShipment,
    CAST(SUM(s.ShippingCost) / COUNT(*) AS DECIMAL(10,2)) as CostPerShipment
FROM dbo.Shipments s
JOIN dbo.Customers c ON s.CustomerID = c.CustomerID
GROUP BY c.Region
ORDER BY AverageCostPerShipment DESC;

-- Average Cost per Shipment by Carrier
SELECT 
    car.CarrierName,
    car.CarrierCode,
    COUNT(*) as TotalShipments,
    SUM(s.ShippingCost) as TotalShippingCost,
    CAST(AVG(s.ShippingCost) AS DECIMAL(10,2)) as AverageCostPerShipment
FROM dbo.Shipments s
JOIN dbo.Carriers car ON s.CarrierID = car.CarrierID
GROUP BY car.CarrierName, car.CarrierCode
ORDER BY AverageCostPerShipment ASC;

-- =============================================
-- 3. CARRIER PERFORMANCE ANALYSIS QUERIES
-- =============================================

-- Comprehensive Carrier Performance Dashboard
SELECT 
    car.CarrierName,
    car.CarrierCode,
    COUNT(*) as TotalShipments,
    SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) as OnTimeDeliveries,
    CAST(SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as OnTimeDeliveryRate,
    CAST(AVG(s.ShippingCost) AS DECIMAL(10,2)) as AverageShippingCost,
    SUM(s.ShippingCost) as TotalRevenue,
    COUNT(DISTINCT s.CustomerID) as UniqueCustomers,
    AVG(DATEDIFF(DAY, s.ShipDate, s.ActualDeliveryDate)) as AverageTransitDays
FROM dbo.Shipments s
JOIN dbo.Carriers car ON s.CarrierID = car.CarrierID
WHERE s.ActualDeliveryDate IS NOT NULL
GROUP BY car.CarrierName, car.CarrierCode
ORDER BY OnTimeDeliveryRate DESC, AverageShippingCost ASC;

-- Carrier Performance by Service Level
SELECT 
    car.CarrierName,
    s.ServiceLevel,
    COUNT(*) as TotalShipments,
    SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) as OnTimeDeliveries,
    CAST(SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as OnTimeDeliveryRate,
    CAST(AVG(s.ShippingCost) AS DECIMAL(10,2)) as AverageShippingCost
FROM dbo.Shipments s
JOIN dbo.Carriers car ON s.CarrierID = car.CarrierID
WHERE s.ActualDeliveryDate IS NOT NULL
GROUP BY car.CarrierName, s.ServiceLevel
ORDER BY car.CarrierName, s.ServiceLevel;

-- =============================================
-- 4. DELIVERY EXCEPTIONS TRACKING QUERIES
-- =============================================

-- Overall Exception Rate
SELECT 
    COUNT(*) as TotalShipments,
    COUNT(e.ExceptionID) as TotalExceptions,
    CAST(COUNT(e.ExceptionID) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as ExceptionRate
FROM dbo.Shipments s
LEFT JOIN dbo.DeliveryExceptions e ON s.ShipmentID = e.ShipmentID;

-- Exception Rate by Month
SELECT 
    YEAR(s.ShipDate) as Year,
    MONTH(s.ShipDate) as Month,
    DATENAME(MONTH, s.ShipDate) as MonthName,
    COUNT(*) as TotalShipments,
    COUNT(e.ExceptionID) as TotalExceptions,
    CAST(COUNT(e.ExceptionID) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as ExceptionRate
FROM dbo.Shipments s
LEFT JOIN dbo.DeliveryExceptions e ON s.ShipmentID = e.ShipmentID
GROUP BY YEAR(s.ShipDate), MONTH(s.ShipDate), DATENAME(MONTH, s.ShipDate)
ORDER BY Year DESC, Month DESC;

-- Exception Types Analysis
SELECT 
    e.ExceptionType,
    COUNT(*) as ExceptionCount,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.DeliveryExceptions) AS DECIMAL(5,2)) as PercentageOfExceptions,
    SUM(e.CostImpact) as TotalCostImpact,
    CAST(AVG(e.CostImpact) AS DECIMAL(10,2)) as AverageCostImpact,
    SUM(CASE WHEN e.ResolvedDate IS NOT NULL THEN 1 ELSE 0 END) as ResolvedExceptions,
    CAST(SUM(CASE WHEN e.ResolvedDate IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as ResolutionRate
FROM dbo.DeliveryExceptions e
GROUP BY e.ExceptionType
ORDER BY ExceptionCount DESC;

-- Exception Rate by Carrier
SELECT 
    car.CarrierName,
    car.CarrierCode,
    COUNT(s.ShipmentID) as TotalShipments,
    COUNT(e.ExceptionID) as TotalExceptions,
    CAST(COUNT(e.ExceptionID) * 100.0 / COUNT(s.ShipmentID) AS DECIMAL(5,2)) as ExceptionRate,
    SUM(ISNULL(e.CostImpact, 0)) as TotalCostImpact
FROM dbo.Shipments s
JOIN dbo.Carriers car ON s.CarrierID = car.CarrierID
LEFT JOIN dbo.DeliveryExceptions e ON s.ShipmentID = e.ShipmentID
GROUP BY car.CarrierName, car.CarrierCode
ORDER BY ExceptionRate DESC;

-- Exception Rate by Region
SELECT 
    c.Region,
    COUNT(s.ShipmentID) as TotalShipments,
    COUNT(e.ExceptionID) as TotalExceptions,
    CAST(COUNT(e.ExceptionID) * 100.0 / COUNT(s.ShipmentID) AS DECIMAL(5,2)) as ExceptionRate,
    SUM(ISNULL(e.CostImpact, 0)) as TotalCostImpact
FROM dbo.Shipments s
JOIN dbo.Customers c ON s.CustomerID = c.CustomerID
LEFT JOIN dbo.DeliveryExceptions e ON s.ShipmentID = e.ShipmentID
GROUP BY c.Region
ORDER BY ExceptionRate DESC;

-- =============================================
-- 5. COMPREHENSIVE KPI DASHBOARD QUERY
-- =============================================

-- Master KPI Dashboard - All Key Metrics
WITH MonthlyKPIs AS (
    SELECT 
        YEAR(s.ShipDate) as Year,
        MONTH(s.ShipDate) as Month,
        DATENAME(MONTH, s.ShipDate) as MonthName,
        COUNT(*) as TotalShipments,
        SUM(s.ShippingCost) as TotalShippingCost,
        CAST(AVG(s.ShippingCost) AS DECIMAL(10,2)) as AverageCostPerShipment,
        SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) as OnTimeDeliveries,
        CAST(SUM(CASE WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as OnTimeDeliveryRate,
        COUNT(e.ExceptionID) as TotalExceptions,
        CAST(COUNT(e.ExceptionID) * 100.0 / COUNT(*) AS DECIMAL(5,2)) as ExceptionRate,
        SUM(ISNULL(e.CostImpact, 0)) as TotalExceptionCost
    FROM dbo.Shipments s
    LEFT JOIN dbo.DeliveryExceptions e ON s.ShipmentID = e.ShipmentID
    WHERE s.ActualDeliveryDate IS NOT NULL
    GROUP BY YEAR(s.ShipDate), MONTH(s.ShipDate), DATENAME(MONTH, s.ShipDate)
)
SELECT 
    Year,
    Month,
    MonthName,
    TotalShipments,
    TotalShippingCost,
    AverageCostPerShipment,
    OnTimeDeliveries,
    OnTimeDeliveryRate,
    TotalExceptions,
    ExceptionRate,
    TotalExceptionCost,
    (TotalShippingCost + TotalExceptionCost) as TotalCostWithExceptions
FROM MonthlyKPIs
ORDER BY Year DESC, Month DESC;

-- =============================================
-- 6. PERFORMANCE OPTIMIZED VIEWS FOR POWER BI
-- =============================================

-- Create view for Power BI Date Table
CREATE VIEW vw_DateTable AS
SELECT 
    ShipDate as Date,
    YEAR(ShipDate) as Year,
    MONTH(ShipDate) as Month,
    DAY(ShipDate) as Day,
    DATENAME(MONTH, ShipDate) as MonthName,
    DATENAME(WEEKDAY, ShipDate) as DayName,
    DATEPART(WEEK, ShipDate) as WeekOfYear,
    DATEPART(QUARTER, ShipDate) as Quarter
FROM dbo.Shipments
GROUP BY ShipDate;

-- Create comprehensive shipment view for Power BI
CREATE VIEW vw_ShipmentKPIs AS
SELECT 
    s.ShipmentID,
    s.TrackingNumber,
    s.ShipDate,
    s.EstimatedDeliveryDate,
    s.ActualDeliveryDate,
    s.ShippingCost,
    s.Weight,
    s.Volume,
    s.DeclaredValue,
    s.ServiceLevel,
    s.Status,
    DATEDIFF(DAY, s.ShipDate, s.ActualDeliveryDate) as ActualTransitDays,
    DATEDIFF(DAY, s.ShipDate, s.EstimatedDeliveryDate) as EstimatedTransitDays,
    CASE 
        WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 1 
        ELSE 0 
    END as IsOnTime,
    CASE 
        WHEN s.ActualDeliveryDate IS NULL THEN 'Not Delivered'
        WHEN s.ActualDeliveryDate <= s.EstimatedDeliveryDate THEN 'On Time'
        WHEN DATEDIFF(DAY, s.EstimatedDeliveryDate, s.ActualDeliveryDate) <= 1 THEN '1 Day Late'
        WHEN DATEDIFF(DAY, s.EstimatedDeliveryDate, s.ActualDeliveryDate) <= 3 THEN '2-3 Days Late'
        ELSE 'More than 3 Days Late'
    END as DeliveryPerformance,
    c.CustomerName,
    c.Region,
    c.City,
    c.State,
    car.CarrierName,
    car.CarrierCode,
    rt.DistanceMiles,
    rt.RouteType,
    CASE WHEN e.ExceptionID IS NOT NULL THEN 1 ELSE 0 END as HasException,
    e.ExceptionType,
    e.ExceptionDescription,
    e.CostImpact
FROM dbo.Shipments s
JOIN dbo.Customers c ON s.CustomerID = c.CustomerID
JOIN dbo.Carriers car ON s.CarrierID = car.CarrierID
JOIN dbo.Routes rt ON s.RouteID = rt.RouteID
LEFT JOIN dbo.DeliveryExceptions e ON s.ShipmentID = e.ShipmentID;

PRINT 'KPI queries created successfully!';

