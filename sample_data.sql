-- Sample Data for Logistics KPI Dashboard
-- This script populates the database with realistic sample data

-- Insert Carriers
INSERT INTO dbo.Carriers (CarrierName, CarrierCode, ContactEmail, PhoneNumber) VALUES
('FedEx Express', 'FDX', 'support@fedex.com', '1-800-GO-FEDEX'),
('UPS Ground', 'UPS', 'customer@ups.com', '1-800-PICK-UPS'),
('DHL Express', 'DHL', 'service@dhl.com', '1-800-CALL-DHL'),
('USPS Priority', 'USPS', 'help@usps.com', '1-800-ASK-USPS'),
('Amazon Logistics', 'AMZN', 'support@amazon.com', '1-888-280-4331'),
('XPO Logistics', 'XPO', 'service@xpo.com', '1-866-XPO-LOGS'),
('Old Dominion', 'ODFL', 'info@odfl.com', '1-800-OLD-DOMAIN'),
('Saia LTL', 'SAIA', 'customerservice@saia.com', '1-800-SAIA-LTL');

-- Insert Customers
INSERT INTO dbo.Customers (CustomerName, CustomerCode, Region, City, State, PostalCode) VALUES
('TechCorp Solutions', 'TECH01', 'West', 'Los Angeles', 'CA', '90210'),
('Global Manufacturing Inc', 'GMI02', 'South', 'Houston', 'TX', '77001'),
('East Coast Distributors', 'ECD03', 'East', 'New York', 'NY', '10001'),
('Midwest Retail Group', 'MRG04', 'Midwest', 'Chicago', 'IL', '60601'),
('Pacific Electronics', 'PEC05', 'West', 'Seattle', 'WA', '98101'),
('Southern Supply Chain', 'SSC06', 'South', 'Atlanta', 'GA', '30301'),
('Northeast Logistics', 'NEL07', 'East', 'Boston', 'MA', '02101'),
('Central Transport Co', 'CTC08', 'Midwest', 'Detroit', 'MI', '48201'),
('Western Distribution', 'WED09', 'West', 'Phoenix', 'AZ', '85001'),
('Atlantic Trading', 'ATT10', 'East', 'Miami', 'FL', '33101');

-- Insert Routes
INSERT INTO dbo.Routes (OriginCity, OriginState, DestinationCity, DestinationState, DistanceMiles, EstimatedTransitDays, RouteType) VALUES
('Los Angeles', 'CA', 'New York', 'NY', 2791, 5, 'Standard'),
('Los Angeles', 'CA', 'New York', 'NY', 2791, 2, 'Express'),
('Los Angeles', 'CA', 'New York', 'NY', 2791, 1, 'Overnight'),
('Houston', 'TX', 'Chicago', 'IL', 1089, 3, 'Standard'),
('Houston', 'TX', 'Chicago', 'IL', 1089, 1, 'Express'),
('New York', 'NY', 'Miami', 'FL', 1289, 3, 'Standard'),
('Chicago', 'IL', 'Seattle', 'WA', 2069, 4, 'Standard'),
('Seattle', 'WA', 'Phoenix', 'AZ', 1457, 3, 'Standard'),
('Atlanta', 'GA', 'Detroit', 'MI', 706, 2, 'Standard'),
('Boston', 'MA', 'Los Angeles', 'CA', 3012, 6, 'Standard'),
('Detroit', 'MI', 'Houston', 'TX', 1253, 4, 'Standard'),
('Phoenix', 'AZ', 'Boston', 'MA', 2357, 5, 'Standard'),
('Miami', 'FL', 'Seattle', 'WA', 2734, 6, 'Standard');

-- Insert Sample Shipments (Last 12 months of data)
DECLARE @StartDate DATE = DATEADD(MONTH, -12, GETDATE());
DECLARE @EndDate DATE = GETDATE();

-- Generate shipments for the past 12 months
WITH DateSeries AS (
    SELECT @StartDate as ShipDate
    UNION ALL
    SELECT DATEADD(DAY, 1, ShipDate)
    FROM DateSeries
    WHERE ShipDate < @EndDate
),
RandomData AS (
    SELECT 
        d.ShipDate,
        ABS(CHECKSUM(NEWID())) % 10 + 1 as CustomerID,
        ABS(CHECKSUM(NEWID())) % 8 + 1 as CarrierID,
        ABS(CHECKSUM(NEWID())) % 13 + 1 as RouteID,
        ABS(CHECKSUM(NEWID())) % 100 + 10 as Weight,
        ABS(CHECKSUM(NEWID())) % 50 + 5 as Volume,
        ABS(CHECKSUM(NEWID())) % 10000 + 100 as DeclaredValue,
        ABS(CHECKSUM(NEWID())) % 500 + 25 as ShippingCost,
        CASE ABS(CHECKSUM(NEWID())) % 3
            WHEN 0 THEN 'Standard'
            WHEN 1 THEN 'Express'
            WHEN 2 THEN 'Overnight'
        END as ServiceLevel
    FROM DateSeries d
    WHERE ABS(CHECKSUM(NEWID())) % 10 < 7 -- 70% chance of shipment each day
)
INSERT INTO dbo.Shipments (TrackingNumber, CustomerID, CarrierID, RouteID, ShipDate, EstimatedDeliveryDate, ActualDeliveryDate, Weight, Volume, DeclaredValue, ShippingCost, ServiceLevel, Status)
SELECT 
    'TRK' + RIGHT('000000' + CAST(ROW_NUMBER() OVER (ORDER BY ShipDate) AS VARCHAR), 6) as TrackingNumber,
    r.CustomerID,
    r.CarrierID,
    r.RouteID,
    r.ShipDate,
    DATEADD(DAY, rt.EstimatedTransitDays, r.ShipDate) as EstimatedDeliveryDate,
    CASE 
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 85 THEN -- 85% on-time delivery
            DATEADD(DAY, rt.EstimatedTransitDays, r.ShipDate)
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 95 THEN -- 10% delayed by 1-2 days
            DATEADD(DAY, rt.EstimatedTransitDays + (ABS(CHECKSUM(NEWID())) % 2 + 1), r.ShipDate)
        ELSE NULL -- 5% not delivered yet
    END as ActualDeliveryDate,
    r.Weight,
    r.Volume,
    r.DeclaredValue,
    r.ShippingCost,
    r.ServiceLevel,
    CASE 
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 85 THEN 'Delivered'
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 95 THEN 'Delivered'
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 98 THEN 'Exception'
        ELSE 'In Transit'
    END as Status
FROM RandomData r
JOIN dbo.Routes rt ON r.RouteID = rt.RouteID
OPTION (MAXRECURSION 0);

-- Insert Delivery Exceptions
INSERT INTO dbo.DeliveryExceptions (ShipmentID, ExceptionType, ExceptionDescription, ExceptionDate, ResolvedDate, ResolutionNotes, CostImpact)
SELECT 
    s.ShipmentID,
    CASE ABS(CHECKSUM(NEWID())) % 5
        WHEN 0 THEN 'Damaged'
        WHEN 1 THEN 'Lost'
        WHEN 2 THEN 'Delayed'
        WHEN 3 THEN 'Weather'
        WHEN 4 THEN 'Address Issue'
    END as ExceptionType,
    CASE ABS(CHECKSUM(NEWID())) % 5
        WHEN 0 THEN 'Package arrived with visible damage to contents'
        WHEN 1 THEN 'Package not located at destination facility'
        WHEN 2 THEN 'Delivery delayed due to routing issues'
        WHEN 3 THEN 'Severe weather conditions preventing delivery'
        WHEN 4 THEN 'Incorrect or incomplete address provided'
    END as ExceptionDescription,
    DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 5 + 1, s.ShipDate) as ExceptionDate,
    CASE 
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 80 THEN -- 80% resolved
            DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 10 + 2, s.ShipDate)
        ELSE NULL
    END as ResolvedDate,
    CASE 
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 80 THEN
            CASE ABS(CHECKSUM(NEWID())) % 3
                WHEN 0 THEN 'Issue resolved with customer satisfaction'
                WHEN 1 THEN 'Replacement shipment sent'
                WHEN 2 THEN 'Refund processed'
            END
        ELSE NULL
    END as ResolutionNotes,
    CASE ABS(CHECKSUM(NEWID())) % 5
        WHEN 0 THEN s.ShippingCost * 0.5 -- 50% of shipping cost
        WHEN 1 THEN s.DeclaredValue -- Full declared value
        WHEN 2 THEN s.ShippingCost * 0.2 -- 20% of shipping cost
        WHEN 3 THEN s.ShippingCost * 0.3 -- 30% of shipping cost
        WHEN 4 THEN s.ShippingCost * 0.1 -- 10% of shipping cost
    END as CostImpact
FROM dbo.Shipments s
WHERE s.Status = 'Exception' AND ABS(CHECKSUM(NEWID())) % 100 < 60; -- 60% of exception shipments get exception records

-- Update some shipments to have more realistic delivery patterns
UPDATE s 
SET ActualDeliveryDate = CASE 
    WHEN ABS(CHECKSUM(NEWID())) % 100 < 75 THEN 
        s.EstimatedDeliveryDate -- On time
    WHEN ABS(CHECKSUM(NEWID())) % 100 < 90 THEN 
        DATEADD(DAY, 1, s.EstimatedDeliveryDate) -- 1 day late
    WHEN ABS(CHECKSUM(NEWID())) % 100 < 97 THEN 
        DATEADD(DAY, 2, s.EstimatedDeliveryDate) -- 2 days late
    ELSE 
        DATEADD(DAY, 3 + ABS(CHECKSUM(NEWID())) % 5, s.EstimatedDeliveryDate) -- 3-7 days late
END
FROM dbo.Shipments s
WHERE s.ActualDeliveryDate IS NOT NULL AND s.Status = 'Delivered';

-- Display summary of inserted data
DECLARE @CarrierCount INT, @CustomerCount INT, @RouteCount INT, @ShipmentCount INT, @ExceptionCount INT;

SELECT @CarrierCount = COUNT(*) FROM dbo.Carriers;
SELECT @CustomerCount = COUNT(*) FROM dbo.Customers;
SELECT @RouteCount = COUNT(*) FROM dbo.Routes;
SELECT @ShipmentCount = COUNT(*) FROM dbo.Shipments;
SELECT @ExceptionCount = COUNT(*) FROM dbo.DeliveryExceptions;

PRINT 'Sample data inserted successfully!';
PRINT 'Total Carriers: ' + CAST(@CarrierCount AS VARCHAR);
PRINT 'Total Customers: ' + CAST(@CustomerCount AS VARCHAR);
PRINT 'Total Routes: ' + CAST(@RouteCount AS VARCHAR);
PRINT 'Total Shipments: ' + CAST(@ShipmentCount AS VARCHAR);
PRINT 'Total Exceptions: ' + CAST(@ExceptionCount AS VARCHAR);

