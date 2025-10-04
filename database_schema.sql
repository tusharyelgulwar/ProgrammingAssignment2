-- Logistics KPI Dashboard - SQL Server Database Schema
-- This creates a comprehensive logistics management system

-- Create database (uncomment if creating new database)
-- CREATE DATABASE LogisticsKPI;
-- USE LogisticsKPI;

-- Drop existing tables if they exist
IF OBJECT_ID('dbo.Shipments', 'U') IS NOT NULL DROP TABLE dbo.Shipments;
IF OBJECT_ID('dbo.Carriers', 'U') IS NOT NULL DROP TABLE dbo.Carriers;
IF OBJECT_ID('dbo.Customers', 'U') IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID('dbo.Routes', 'U') IS NOT NULL DROP TABLE dbo.Routes;
IF OBJECT_ID('dbo.DeliveryExceptions', 'U') IS NOT NULL DROP TABLE dbo.DeliveryExceptions;

-- Create Carriers table
CREATE TABLE dbo.Carriers (
    CarrierID INT IDENTITY(1,1) PRIMARY KEY,
    CarrierName NVARCHAR(100) NOT NULL,
    CarrierCode NVARCHAR(10) NOT NULL UNIQUE,
    ContactEmail NVARCHAR(100),
    PhoneNumber NVARCHAR(20),
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Create Customers table
CREATE TABLE dbo.Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName NVARCHAR(100) NOT NULL,
    CustomerCode NVARCHAR(10) NOT NULL UNIQUE,
    Region NVARCHAR(50) NOT NULL,
    City NVARCHAR(50) NOT NULL,
    State NVARCHAR(50) NOT NULL,
    PostalCode NVARCHAR(10),
    Country NVARCHAR(50) DEFAULT 'USA',
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME2 DEFAULT GETDATE()
);

-- Create Routes table
CREATE TABLE dbo.Routes (
    RouteID INT IDENTITY(1,1) PRIMARY KEY,
    OriginCity NVARCHAR(50) NOT NULL,
    OriginState NVARCHAR(50) NOT NULL,
    DestinationCity NVARCHAR(50) NOT NULL,
    DestinationState NVARCHAR(50) NOT NULL,
    DistanceMiles DECIMAL(8,2),
    EstimatedTransitDays INT,
    RouteType NVARCHAR(20) DEFAULT 'Standard' -- Standard, Express, Overnight
);

-- Create main Shipments table
CREATE TABLE dbo.Shipments (
    ShipmentID INT IDENTITY(1,1) PRIMARY KEY,
    TrackingNumber NVARCHAR(50) NOT NULL UNIQUE,
    CustomerID INT NOT NULL,
    CarrierID INT NOT NULL,
    RouteID INT NOT NULL,
    ShipDate DATETIME2 NOT NULL,
    EstimatedDeliveryDate DATETIME2 NOT NULL,
    ActualDeliveryDate DATETIME2 NULL,
    Weight DECIMAL(8,2) NOT NULL,
    Volume DECIMAL(8,2),
    DeclaredValue DECIMAL(10,2),
    ShippingCost DECIMAL(10,2) NOT NULL,
    ServiceLevel NVARCHAR(20) NOT NULL, -- Standard, Express, Overnight
    Status NVARCHAR(20) DEFAULT 'In Transit', -- In Transit, Delivered, Exception, Returned
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    UpdatedDate DATETIME2 DEFAULT GETDATE(),
    
    CONSTRAINT FK_Shipments_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT FK_Shipments_Carriers FOREIGN KEY (CarrierID) REFERENCES dbo.Carriers(CarrierID),
    CONSTRAINT FK_Shipments_Routes FOREIGN KEY (RouteID) REFERENCES dbo.Routes(RouteID)
);

-- Create Delivery Exceptions table
CREATE TABLE dbo.DeliveryExceptions (
    ExceptionID INT IDENTITY(1,1) PRIMARY KEY,
    ShipmentID INT NOT NULL,
    ExceptionType NVARCHAR(50) NOT NULL, -- Damaged, Lost, Delayed, Weather, Address Issue
    ExceptionDescription NVARCHAR(500),
    ExceptionDate DATETIME2 NOT NULL,
    ResolvedDate DATETIME2 NULL,
    ResolutionNotes NVARCHAR(500),
    CostImpact DECIMAL(10,2) DEFAULT 0,
    CreatedDate DATETIME2 DEFAULT GETDATE(),
    
    CONSTRAINT FK_Exceptions_Shipments FOREIGN KEY (ShipmentID) REFERENCES dbo.Shipments(ShipmentID)
);

-- Create indexes for better performance
CREATE INDEX IX_Shipments_ShipDate ON dbo.Shipments(ShipDate);
CREATE INDEX IX_Shipments_ActualDeliveryDate ON dbo.Shipments(ActualDeliveryDate);
CREATE INDEX IX_Shipments_CarrierID ON dbo.Shipments(CarrierID);
CREATE INDEX IX_Shipments_CustomerID ON dbo.Shipments(CustomerID);
CREATE INDEX IX_Shipments_Status ON dbo.Shipments(Status);
CREATE INDEX IX_Customers_Region ON dbo.Customers(Region);
CREATE INDEX IX_Exceptions_ExceptionDate ON dbo.DeliveryExceptions(ExceptionDate);

