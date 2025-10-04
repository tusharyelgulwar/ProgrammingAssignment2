-- Simple Sample Data for Logistics KPI Dashboard
-- This creates basic sample data without complex CTEs

-- Insert Carriers
INSERT INTO dbo.Carriers (CarrierName, CarrierCode, ContactEmail, PhoneNumber) VALUES
('FedEx Express', 'FDX', 'support@fedex.com', '1-800-GO-FEDEX'),
('UPS Ground', 'UPS', 'customer@ups.com', '1-800-PICK-UPS'),
('DHL Express', 'DHL', 'service@dhl.com', '1-800-CALL-DHL'),
('USPS Priority', 'USPS', 'help@usps.com', '1-800-ASK-USPS'),
('Amazon Logistics', 'AMZN', 'support@amazon.com', '1-888-280-4331');

-- Insert Customers
INSERT INTO dbo.Customers (CustomerName, CustomerCode, Region, City, State, PostalCode) VALUES
('TechCorp Solutions', 'TECH01', 'West', 'Los Angeles', 'CA', '90210'),
('Global Manufacturing Inc', 'GMI02', 'South', 'Houston', 'TX', '77001'),
('East Coast Distributors', 'ECD03', 'East', 'New York', 'NY', '10001'),
('Midwest Retail Group', 'MRG04', 'Midwest', 'Chicago', 'IL', '60601'),
('Pacific Electronics', 'PEC05', 'West', 'Seattle', 'WA', '98101');

-- Insert Routes
INSERT INTO dbo.Routes (OriginCity, OriginState, DestinationCity, DestinationState, DistanceMiles, EstimatedTransitDays, RouteType) VALUES
('Los Angeles', 'CA', 'New York', 'NY', 2791, 5, 'Standard'),
('Houston', 'TX', 'Chicago', 'IL', 1089, 3, 'Standard'),
('New York', 'NY', 'Miami', 'FL', 1289, 3, 'Standard'),
('Chicago', 'IL', 'Seattle', 'WA', 2069, 4, 'Standard'),
('Seattle', 'WA', 'Phoenix', 'AZ', 1457, 3, 'Standard');

-- Insert Sample Shipments (Last 3 months)
DECLARE @StartDate DATE = DATEADD(MONTH, -3, GETDATE());
DECLARE @EndDate DATE = GETDATE();
DECLARE @CurrentDate DATE = @StartDate;
DECLARE @DailyShipmentCount INT;
DECLARE @Counter INT;

WHILE @CurrentDate <= @EndDate
BEGIN
    -- Insert 5-10 shipments per day
    SET @DailyShipmentCount = 5 + (ABS(CHECKSUM(NEWID())) % 6);
    SET @Counter = 1;
    
    WHILE @Counter <= @DailyShipmentCount
    BEGIN
        INSERT INTO dbo.Shipments (
            TrackingNumber, CustomerID, CarrierID, RouteID, ShipDate, 
            EstimatedDeliveryDate, ActualDeliveryDate, Weight, Volume, 
            DeclaredValue, ShippingCost, ServiceLevel, Status
        )
        VALUES (
            'TRK' + RIGHT('000000' + CAST((ABS(CHECKSUM(NEWID())) % 999999) AS VARCHAR), 6),
            1 + (ABS(CHECKSUM(NEWID())) % 5), -- CustomerID 1-5
            1 + (ABS(CHECKSUM(NEWID())) % 5), -- CarrierID 1-5
            1 + (ABS(CHECKSUM(NEWID())) % 5), -- RouteID 1-5
            @CurrentDate,
            DATEADD(DAY, 2 + (ABS(CHECKSUM(NEWID())) % 4), @CurrentDate), -- 2-5 days transit
            CASE 
                WHEN ABS(CHECKSUM(NEWID())) % 100 < 85 THEN -- 85% delivered
                    DATEADD(DAY, 2 + (ABS(CHECKSUM(NEWID())) % 4), @CurrentDate)
                ELSE NULL
            END,
            10 + (ABS(CHECKSUM(NEWID())) % 50), -- Weight 10-60 lbs
            5 + (ABS(CHECKSUM(NEWID())) % 20),  -- Volume 5-25
            100 + (ABS(CHECKSUM(NEWID())) % 500), -- Declared value $100-600
            25 + (ABS(CHECKSUM(NEWID())) % 100),  -- Shipping cost $25-125
            CASE ABS(CHECKSUM(NEWID())) % 3
                WHEN 0 THEN 'Standard'
                WHEN 1 THEN 'Express'
                WHEN 2 THEN 'Overnight'
            END,
            CASE 
                WHEN ABS(CHECKSUM(NEWID())) % 100 < 85 THEN 'Delivered'
                WHEN ABS(CHECKSUM(NEWID())) % 100 < 95 THEN 'Delivered'
                WHEN ABS(CHECKSUM(NEWID())) % 100 < 98 THEN 'Exception'
                ELSE 'In Transit'
            END
        );
        
        SET @Counter = @Counter + 1;
    END
    
    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END

-- Insert some delivery exceptions
INSERT INTO dbo.DeliveryExceptions (ShipmentID, ExceptionType, ExceptionDescription, ExceptionDate, ResolvedDate, ResolutionNotes, CostImpact)
SELECT TOP 20
    s.ShipmentID,
    CASE ABS(CHECKSUM(NEWID())) % 4
        WHEN 0 THEN 'Damaged'
        WHEN 1 THEN 'Delayed'
        WHEN 2 THEN 'Weather'
        WHEN 3 THEN 'Address Issue'
    END,
    CASE ABS(CHECKSUM(NEWID())) % 4
        WHEN 0 THEN 'Package arrived with visible damage'
        WHEN 1 THEN 'Delivery delayed due to routing issues'
        WHEN 2 THEN 'Severe weather conditions'
        WHEN 3 THEN 'Incorrect address provided'
    END,
    DATEADD(DAY, 1, s.ShipDate),
    CASE 
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 80 THEN
            DATEADD(DAY, 3, s.ShipDate)
        ELSE NULL
    END,
    CASE 
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 80 THEN 'Issue resolved'
        ELSE NULL
    END,
    s.ShippingCost * 0.3
FROM dbo.Shipments s
WHERE s.Status = 'Exception' AND ABS(CHECKSUM(NEWID())) % 100 < 60;

-- Display summary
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
