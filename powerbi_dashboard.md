# Logistics KPI Dashboard - Power BI Implementation Guide

## Dashboard Overview
This Power BI dashboard provides comprehensive logistics performance monitoring with key metrics including on-time delivery rates, cost analysis, carrier performance, and delivery exceptions tracking.

## Data Source Configuration

### SQL Server Connection
- **Server**: Your SQL Server instance
- **Database**: LogisticsKPI
- **Authentication**: Windows Authentication or SQL Server Authentication
- **Tables**: Use the views `vw_ShipmentKPIs` and `vw_DateTable` for optimal performance

### Key Tables to Import
1. `vw_ShipmentKPIs` - Main data table with all shipment metrics
2. `vw_DateTable` - Date dimension table
3. `Carriers` - Carrier reference data
4. `Customers` - Customer reference data
5. `Routes` - Route information

## DAX Measures for KPIs

### 1. On-Time Delivery Rate
```dax
On-Time Delivery Rate = 
VAR TotalDelivered = CALCULATE(COUNTROWS('vw_ShipmentKPIs'), 'vw_ShipmentKPIs'[ActualDeliveryDate] <> BLANK())
VAR OnTimeDelivered = CALCULATE(COUNTROWS('vw_ShipmentKPIs'), 'vw_ShipmentKPIs'[IsOnTime] = 1)
RETURN
IF(TotalDelivered > 0, DIVIDE(OnTimeDelivered, TotalDelivered, 0), 0)
```

### 2. Average Cost per Shipment
```dax
Average Cost per Shipment = 
AVERAGE('vw_ShipmentKPIs'[ShippingCost])

Total Shipping Cost = 
SUM('vw_ShipmentKPIs'[ShippingCost])
```

### 3. Exception Rate
```dax
Exception Rate = 
VAR TotalShipments = COUNTROWS('vw_ShipmentKPIs')
VAR ExceptionShipments = CALCULATE(COUNTROWS('vw_ShipmentKPIs'), 'vw_ShipmentKPIs'[HasException] = 1)
RETURN
IF(TotalShipments > 0, DIVIDE(ExceptionShipments, TotalShipments, 0), 0)
```

### 4. Average Transit Days
```dax
Average Transit Days = 
AVERAGE('vw_ShipmentKPIs'[ActualTransitDays])

Average Transit Days Variance = 
AVERAGE('vw_ShipmentKPIs'[ActualTransitDays]) - AVERAGE('vw_ShipmentKPIs'[EstimatedTransitDays])
```

### 5. Total Exception Cost Impact
```dax
Total Exception Cost = 
SUM('vw_ShipmentKPIs'[CostImpact])
```

### 6. Monthly Performance Trends
```dax
Monthly Shipments = 
COUNTROWS('vw_ShipmentKPIs')

Monthly Revenue = 
SUM('vw_ShipmentKPIs'[ShippingCost])
```

## Dashboard Layout and Visualizations

### Page 1: Executive Summary Dashboard

#### Top Row - Key Performance Indicators
1. **On-Time Delivery Rate** - Card Visual
   - Measure: `On-Time Delivery Rate`
   - Format: Percentage with 2 decimal places
   - Conditional formatting: Green (>90%), Yellow (80-90%), Red (<80%)

2. **Average Cost per Shipment** - Card Visual
   - Measure: `Average Cost per Shipment`
   - Format: Currency ($)

3. **Exception Rate** - Card Visual
   - Measure: `Exception Rate`
   - Format: Percentage with 2 decimal places
   - Conditional formatting: Green (<5%), Yellow (5-10%), Red (>10%)

4. **Total Monthly Shipments** - Card Visual
   - Measure: `Monthly Shipments`
   - Format: Number with comma separator

#### Middle Row - Trend Analysis
1. **Monthly Performance Trends** - Line Chart
   - X-axis: Date (Month)
   - Y-axis: On-Time Delivery Rate (line), Exception Rate (line)
   - Legend: Performance metrics

2. **Cost Analysis by Month** - Column Chart
   - X-axis: Date (Month)
   - Y-axis: Total Shipping Cost (columns), Average Cost per Shipment (line)
   - Secondary Y-axis: Average Cost per Shipment

#### Bottom Row - Regional Performance
1. **Performance by Region** - Bar Chart
   - X-axis: Region
   - Y-axis: On-Time Delivery Rate
   - Color: Exception Rate (conditional formatting)

2. **Shipment Volume by Region** - Treemap
   - Category: Region
   - Values: Monthly Shipments
   - Color: On-Time Delivery Rate

### Page 2: Carrier Performance Dashboard

#### Top Row - Carrier KPIs
1. **Carrier Performance Matrix** - Table Visual
   - Columns: Carrier Name, On-Time Delivery Rate, Average Cost, Exception Rate, Total Shipments
   - Conditional formatting for performance indicators

2. **Carrier Comparison** - Multi-Row Card
   - Cards for: Top 3 carriers by on-time delivery, Lowest cost carriers, Highest exception rate carriers

#### Middle Row - Detailed Analysis
1. **Carrier Performance by Service Level** - Clustered Column Chart
   - X-axis: Carrier Name
   - Y-axis: On-Time Delivery Rate
   - Legend: Service Level (Standard, Express, Overnight)

2. **Cost vs Performance Scatter Plot**
   - X-axis: Average Cost per Shipment
   - Y-axis: On-Time Delivery Rate
   - Bubble size: Total Shipments
   - Category: Carrier Name

#### Bottom Row - Service Level Analysis
1. **Service Level Performance** - Donut Chart
   - Legend: Service Level
   - Values: On-Time Delivery Rate
   - Detail: Shipment count

2. **Transit Time Analysis** - Box and Whisker Chart
   - Category: Carrier Name
   - Values: Actual Transit Days

### Page 3: Exception Management Dashboard

#### Top Row - Exception Overview
1. **Exception Rate by Month** - Line Chart
   - X-axis: Date (Month)
   - Y-axis: Exception Rate
   - Trend line: 6-month average

2. **Exception Types Distribution** - Pie Chart
   - Legend: Exception Type
   - Values: Exception Count

#### Middle Row - Exception Analysis
1. **Exception Impact by Carrier** - Bar Chart
   - X-axis: Carrier Name
   - Y-axis: Total Exception Cost
   - Color: Exception Rate

2. **Exception Resolution Rate** - Gauge Chart
   - Value: Resolution Rate percentage
   - Target: 80%

#### Bottom Row - Exception Details
1. **Exception Timeline** - Area Chart
   - X-axis: Date
   - Y-axis: Exception Count
   - Legend: Exception Type

2. **Exception Details Table** - Table Visual
   - Columns: Exception Type, Count, Cost Impact, Resolution Rate

## Filters and Slicers

### Global Filters
1. **Date Range Slicer**
   - Type: Between
   - Default: Last 12 months

2. **Region Slicer**
   - Type: Multi-select
   - Default: All regions selected

3. **Carrier Slicer**
   - Type: Multi-select
   - Default: All carriers selected

4. **Service Level Slicer**
   - Type: Multi-select
   - Default: All service levels selected

## Conditional Formatting Rules

### On-Time Delivery Rate
- Green: >= 90%
- Yellow: 80% - 89%
- Red: < 80%

### Exception Rate
- Green: <= 5%
- Yellow: 6% - 10%
- Red: > 10%

### Cost Performance
- Green: Below average cost
- Red: Above average cost

## Performance Optimization Tips

1. **Use Views**: Import `vw_ShipmentKPIs` instead of joining tables in Power BI
2. **Date Table**: Create proper date table with relationships
3. **Incremental Refresh**: Set up incremental refresh for large datasets
4. **Aggregations**: Create aggregations for large fact tables
5. **DirectQuery**: Consider DirectQuery for real-time data requirements

## Mobile Layout Considerations

1. **Responsive Design**: Ensure cards and charts resize properly
2. **Touch-Friendly**: Use larger slicers and buttons
3. **Simplified Views**: Create mobile-specific pages with key metrics only

## Security and Access Control

1. **Row-Level Security**: Implement RLS based on user roles
2. **Workspace Access**: Control access to workspace and datasets
3. **Data Sensitivity**: Mark sensitive data appropriately

## Refresh Schedule

1. **Daily Refresh**: Schedule automatic refresh at 6 AM daily
2. **Incremental Refresh**: Set up for last 30 days of data
3. **Real-Time Alerts**: Set up alerts for critical KPI thresholds

## Training and Documentation

1. **User Guide**: Create step-by-step guide for dashboard navigation
2. **Video Tutorials**: Record short videos for key features
3. **Best Practices**: Document data interpretation guidelines

