/* ============================================================
   BUI Project 2026 - alle views til de fire Tabular-modeller
   Køres i SSMS på den SQL Server (Database Engine), hvor
   databasen WideWorldImportersDW ligger. Tryk F5.
   Kan køres igen: eksisterende views med samme navn overskrives.
   Tabeller og data ændres ikke.
   ============================================================ */
USE WideWorldImportersDW;
GO

IF SCHEMA_ID(N'TransactionMart') IS NULL EXEC(N'CREATE SCHEMA TransactionMart');
GO

IF SCHEMA_ID(N'StockMart') IS NULL EXEC(N'CREATE SCHEMA StockMart');
GO

IF SCHEMA_ID(N'OrderMart') IS NULL EXEC(N'CREATE SCHEMA OrderMart');
GO


/* ---------- 1. SALES (6 views). Modellen henter dem fra dbo ---------- */

CREATE OR ALTER VIEW dbo.vw_Sales
AS
SELECT
    [Sale Key],
    [City Key],
    [Customer Key],
    [Bill To Customer Key],
    [Stock Item Key],
    [Invoice Date Key],
    [Delivery Date Key],
    [Salesperson Key],
    [WWI Invoice ID],
    [Description],
    [Package],
    [Quantity],
    [Unit Price],
    [Tax Rate],
    [Total Excluding Tax],
    [Tax Amount],
    [Profit],
    [Total Including Tax],
    [Total Dry Items],
    [Total Chiller Items],
    [Lineage Key]
FROM Fact.[Sale];
GO

CREATE OR ALTER VIEW dbo.vw_Customers
AS
SELECT
    [Customer Key],
    [WWI Customer ID],
    [Customer],
    [Bill To Customer],
    [Category],
    [Buying Group],
    [Primary Contact],
    [Postal Code],
    [Valid From],
    [Valid To],
    [Lineage Key]
FROM Dimension.[Customer];
GO

CREATE OR ALTER VIEW dbo.vw_Stock_item
AS
SELECT
    [Stock Item Key],
    [WWI Stock Item ID],
    [Stock Item],
    [Color],
    [Selling Package],
    [Buying Package],
    [Brand],
    [Size],
    [Lead Time Days],
    [Quantity Per Outer],
    [Is Chiller Stock],
    [Barcode],
    [Tax Rate],
    [Unit Price],
    [Recommended Retail Price],
    [Typical Weight Per Unit],
    [Valid From],
    [Valid To],
    [Lineage Key]
FROM Dimension.[Stock Item];
GO

CREATE OR ALTER VIEW dbo.vw_Cities
AS
SELECT
    [City Key],
    [WWI City ID],
    [City],
    [State Province],
    [Country],
    [Continent],
    [Sales Territory],
    [Region],
    [Subregion],
    [Latest Recorded Population],
    [Valid From],
    [Valid To],
    [Lineage Key]
FROM Dimension.[City];
GO

CREATE OR ALTER VIEW dbo.vw_Date
AS
SELECT
    [Date],
    [Day Number],
    [Day],
    [Month],
    [Short Month],
    [Calendar Month Number],
    [Calendar Month Label],
    [Calendar Year],
    [Calendar Year Label],
    [Fiscal Month Number],
    [Fiscal Month Label],
    [Fiscal Year],
    [Fiscal Year Label],
    [ISO Week Number]
FROM Dimension.[Date];
GO

CREATE OR ALTER VIEW dbo.vw_Employes
AS
SELECT
    [Employee Key],
    [WWI Employee ID],
    [Employee],
    [Preferred Name],
    [Is Salesperson],
    [Valid From],
    [Valid To],
    [Lineage Key]
FROM Dimension.[Employee];
GO


/* ---------- 2. TRANSACTION (6 views) ---------- */

CREATE OR ALTER VIEW TransactionMart.FactTransaction
AS
SELECT
    [Transaction Key],
    [Date Key],
    [Customer Key],
    [Bill To Customer Key],
    [Supplier Key],
    [Transaction Type Key],
    [Payment Method Key],
    [WWI Customer Transaction ID],
    [WWI Supplier Transaction ID],
    [WWI Invoice ID],
    [WWI Purchase Order ID],
    [Supplier Invoice Number],
    [Total Excluding Tax],
    [Tax Amount],
    [Total Including Tax],
    [Outstanding Balance],
    [Is Finalized]
FROM Fact.[Transaction];
GO

CREATE OR ALTER VIEW TransactionMart.DimCustomer
AS
SELECT
    [Customer Key],
    [WWI Customer ID],
    [Customer],
    [Bill To Customer],
    [Category],
    [Buying Group],
    [Primary Contact],
    [Postal Code]
FROM Dimension.[Customer];
GO

CREATE OR ALTER VIEW TransactionMart.DimSupplier
AS
SELECT
    [Supplier Key],
    [WWI Supplier ID],
    [Supplier],
    [Category],
    [Primary Contact],
    [Supplier Reference],
    [Payment Days],
    [Postal Code]
FROM Dimension.[Supplier];
GO

CREATE OR ALTER VIEW TransactionMart.DimDate
AS
SELECT
    [Date],
    [Day Number],
    [Day],
    [Month],
    [Short Month],
    [Calendar Month Number],
    [Calendar Month Label],
    [Calendar Year],
    [Calendar Year Label],
    [Fiscal Month Number],
    [Fiscal Month Label],
    [Fiscal Year],
    [Fiscal Year Label],
    [ISO Week Number]
FROM Dimension.[Date];
GO

CREATE OR ALTER VIEW TransactionMart.DimPaymentMethod
AS
SELECT
    [Payment Method Key],
    [WWI Payment Method ID],
    [Payment Method]
FROM Dimension.[Payment Method];
GO

CREATE OR ALTER VIEW TransactionMart.DimTransactionType
AS
SELECT
    [Transaction Type Key],
    [WWI Transaction Type ID],
    [Transaction Type]
FROM Dimension.[Transaction Type];
GO


/* ---------- 3. STOCK HOLDING (2 views) ---------- */

CREATE OR ALTER VIEW StockMart.vFactStockHolding
AS
SELECT
    [Stock Holding Key] AS [StockHoldingKey],
    [Stock Item Key] AS [StockItemKey],
    [Quantity On Hand] AS [QuantityOnHand],
    [Bin Location] AS [BinLocation],
    [Last Stocktake Quantity] AS [LastStocktakeQuantity],
    [Last Cost Price] AS [LastCostPrice],
    [Reorder Level] AS [ReorderLevel],
    [Target Stock Level] AS [TargetStockLevel]
FROM Fact.[Stock Holding];
GO

CREATE OR ALTER VIEW StockMart.vDimStockItem
AS
SELECT
    [Stock Item Key] AS [StockItemKey],
    [WWI Stock Item ID] AS [WWIStockItemID],
    [Stock Item] AS [StockItem],
    [Color],
    [Brand],
    [Size],
    [Selling Package] AS [SellingPackage],
    [Buying Package] AS [BuyingPackage],
    [Quantity Per Outer] AS [QuantityPerOuter],
    [Lead Time Days] AS [LeadTimeDays],
    [Is Chiller Stock] AS [IsChillerStock],
    [Tax Rate] AS [TaxRate],
    [Unit Price] AS [UnitPrice],
    [Recommended Retail Price] AS [RecommendedRetailPrice],
    [Typical Weight Per Unit] AS [TypicalWeightPerUnit],
    [Valid From] AS [ValidFrom],
    [Valid To] AS [ValidTo]
FROM Dimension.[Stock Item];
GO


/* ---------- 4. ORDER (3 views) ---------- */

CREATE OR ALTER VIEW OrderMart.vFactOrder
AS
SELECT
    [Order Key] AS [OrderKey],
    [WWI Order ID] AS [WWIOrderID],
    [Stock Item Key] AS [StockItemKey],
    [Order Date Key] AS [OrderDateKey],
    [Quantity]
FROM Fact.[Order];
GO

CREATE OR ALTER VIEW OrderMart.vDimensionDate
AS
SELECT
    [Date] AS [OrderDate],
    [Calendar Year] AS [CalendarYear],
    [Calendar Month Number] AS [CalendarMonthNumber],
    [Calendar Month Label] AS [CalendarMonthLabel]
FROM Dimension.[Date];
GO

CREATE OR ALTER VIEW OrderMart.vDimensionStockItem
AS
SELECT
    [Stock Item Key] AS [StockItemKey],
    [Stock Item] AS [StockItem]
FROM Dimension.[Stock Item];
GO


/* ---------- 5. KONTROL: skal vise 17 rækker ---------- */

SELECT s.name AS [Schema], v.name AS [View]
FROM sys.views v JOIN sys.schemas s ON s.schema_id = v.schema_id
WHERE s.name IN (N'TransactionMart', N'StockMart', N'OrderMart')
   OR (s.name = N'dbo' AND v.name IN (N'vw_Sales', N'vw_Customers', N'vw_Stock_item', N'vw_Cities', N'vw_Date', N'vw_Employes'))
ORDER BY s.name, v.name;

SELECT 'Sales' AS Mart, COUNT(*) AS Antal FROM dbo.vw_Sales
UNION ALL SELECT 'Transaction', COUNT(*) FROM TransactionMart.FactTransaction
UNION ALL SELECT 'Stock Holding (rapporten siger 227)', COUNT(*) FROM StockMart.vFactStockHolding
UNION ALL SELECT 'Order', COUNT(*) FROM OrderMart.vFactOrder;

SELECT @@SERVERNAME AS [Dit SQL Server-navn];
GO
