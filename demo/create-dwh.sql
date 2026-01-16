USE NorthwindSalesDW;
GO

IF OBJECT_ID('DimCustomer', 'U') IS NOT NULL
    DROP TABLE DimCustomer;
GO

CREATE TABLE DimCustomer (
	   [CustomerKey]  INT IDENTITY  NOT NULL
	,  [CustomerID]  nvarchar(50)   NOT NULL
	,  [CompanyName]  nvarchar(50)   NOT NULL
	,  [ContactName]  nvarchar(50)   NOT NULL
	,  [ContactTitle]  nvarchar(50)   NULL
	,  [CustomerCountry]  nvarchar(50)   NULL
	,  [CustomerRegion]  nvarchar(50)   NULL
	,  [CustomerCity]  nvarchar(50)   NULL
	,  [CustomerPostalCode]  nvarchar(50)   NULL
	,  [RowIsCurrent] BIT NOT NULL DEFAULT 1
	,  [RowStartDate] DATETIME NOT NULL DEFAULT GETDATE()
	,  [RowEndDate] DATETIME NOT NULL DEFAULT '9999-12-31'
	,  [RowChangeReason] NVARCHAR(200) NOT NULL DEFAULT 'Initial Load'
	, CONSTRAINT [PK_NorthwindSalesDW.DimCustomers] PRIMARY KEY CLUSTERED 
( [CustomerKey] )
) ON [PRIMARY]
GO

IF OBJECT_ID('DimEmployee', 'U') IS NOT NULL
    DROP TABLE DimEmployee;
GO

CREATE TABLE DimEmployee (
	   [EmployeeKey]  INT IDENTITY  NOT NULL
	,  [EmployeeID]  INT   NOT NULL
	,  [EmployeeName]  nvarchar(100)   NOT NULL
	,  [EmployeeTitle]  nvarchar(30)   NOT NULL
	,  [RowIsCurrent] BIT NOT NULL DEFAULT 1
	,  [RowStartDate] DATETIME NOT NULL DEFAULT GETDATE()
	,  [RowEndDate] DATETIME NOT NULL DEFAULT '9999-12-31'
	,  [RowChangeReason] NVARCHAR(200) NOT NULL DEFAULT 'Initial Load'
, CONSTRAINT [PK_NorthwindSalesDW.DimEmployee] PRIMARY KEY CLUSTERED 
( [EmployeeKey] )
) ON [PRIMARY]
GO

IF OBJECT_ID('DimProducts', 'U') IS NOT NULL
    DROP TABLE DimProducts;
GO

CREATE TABLE DimProducts (
	   [ProductKey]  INT IDENTITY  NOT NULL
	,  [ProductID]  INT   NOT NULL
	,  [ProductName]  nvarchar(200)   NOT NULL
	,  [Discontinued]  nvarchar(5)   NOT NULL
	,  [CategoryName]  nvarchar(200)   NOT NULL
	,  [SupplierName]  nvarchar(40)   NOT NULL
	,  [RowIsCurrent] BIT NOT NULL DEFAULT 1
	,  [RowStartDate] DATETIME NOT NULL DEFAULT GETDATE()
	,  [RowEndDate] DATETIME NOT NULL DEFAULT '9999-12-31'
	,  [RowChangeReason] NVARCHAR(200) NOT NULL DEFAULT 'Initial Load'
, CONSTRAINT [PK_dbo.DimProducts] PRIMARY KEY CLUSTERED 
( [ProductKey] )
) ON [PRIMARY]
GO

IF OBJECT_ID('DimDate', 'U') IS NOT NULL
    DROP TABLE DimDate;
GO

CREATE TABLE DimDate (
	   [DateKey]  INT  NOT NULL
	,  [Date]  DATETIME   NOT NULL
	,  [DayOfWeek]  INT   NOT NULL
	,  [DayName]  nvarchar(50)   NOT NULL
	,  [DayOfMonth]  INT   NOT NULL
	,  [DayOfYear]  INT   NOT NULL
	,  [WeekOfYear]  INT   NOT NULL
	,  [MonthName]  nvarchar(50)   NOT NULL
	,  [MonthOfYear]  INT   NOT NULL
	,  [Quarter]  INT  NOT NULL
	,  [QuarterName]  nvarchar(50)   NOT NULL
	,  [Year]  INT   NOT NULL
	,  [IsWeekday]  nvarchar(50)   NOT NULL
	, CONSTRAINT [PK_dbo.DimDate] PRIMARY KEY CLUSTERED 
( [DateKey] )
) ON [PRIMARY]
GO

IF OBJECT_ID('DimShipper', 'U') IS NOT NULL
    DROP TABLE DimShipper;
GO

CREATE TABLE DimShipper (
    ShipperKey INT IDENTITY(1,1) NOT NULL,
    ShipperID INT NOT NULL,
    CompanyName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(30) NULL,
    RowIsCurrent BIT NOT NULL DEFAULT 1,
    RowStartDate DATETIME NOT NULL DEFAULT GETDATE(),
    RowEndDate DATETIME NOT NULL DEFAULT '9999-12-31',
    RowChangeReason NVARCHAR(200) NOT NULL DEFAULT 'Initial Load',
    CONSTRAINT PK_gold_DimShipper PRIMARY KEY CLUSTERED (ShipperKey)
);
GO

IF OBJECT_ID('DimSupplier', 'U') IS NOT NULL
    DROP TABLE DimSupplier;
GO

CREATE TABLE DimSupplier (
    SupplierKey INT IDENTITY(1,1) NOT NULL,
    SupplierID INT NOT NULL,
    CompanyName NVARCHAR(100) NOT NULL,
    ContactName NVARCHAR(100) NULL,
    ContactTitle NVARCHAR(100) NULL,
    Address NVARCHAR(100) NULL,
    City NVARCHAR(50) NULL,
    Region NVARCHAR(50) NULL,
    PostalCode NVARCHAR(20) NULL,
    Country NVARCHAR(50) NULL,
    Phone NVARCHAR(30) NULL,
    RowIsCurrent BIT NOT NULL DEFAULT 1,
    RowStartDate DATETIME NOT NULL DEFAULT GETDATE(),
    RowEndDate DATETIME NOT NULL DEFAULT '9999-12-31',
    RowChangeReason NVARCHAR(200) NOT NULL DEFAULT 'Initial Load',
    CONSTRAINT PK_gold_DimSupplier PRIMARY KEY CLUSTERED (SupplierKey)
);
GO

IF OBJECT_ID('DimCategory', 'U') IS NOT NULL
    DROP TABLE DimCategory;
GO


CREATE TABLE DimCategory (
    CategoryKey INT IDENTITY(1,1) NOT NULL,
    CategoryID INT NOT NULL,
    CategoryName NVARCHAR(50) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    RowIsCurrent BIT NOT NULL DEFAULT 1,
    RowStartDate DATETIME NOT NULL DEFAULT GETDATE(),
    RowEndDate DATETIME NOT NULL DEFAULT '9999-12-31',
    RowChangeReason NVARCHAR(200) NOT NULL DEFAULT 'Initial Load',
    CONSTRAINT PK_gold_DimCategory PRIMARY KEY CLUSTERED (CategoryKey)
);

GO


CREATE TABLE FactSales (
   [OrderID] INT  NOT NULL,
   [ProductKey] INT NOT NULL,
   [CustomerKey] INT NOT NULL,
   [EmployeeKey] INT NOT NULL,
   [OrderDateKey] INT NOT NULL,
   [ShippedDateKey] INT ,
   [Quantity] INT NOT NULL,
   [DiscountAmount] DECIMAL(18, 2) NOT NULL,
   [SoldAmount] DECIMAL(18, 2) NOT NULL,
   [ExtendedPriceAmount] DECIMAL(18, 2) NOT NULL,
   
   -- Foreign Key Constraints
   CONSTRAINT FK_FactSales_ProductKey FOREIGN KEY ([ProductKey]) REFERENCES DimProducts ([ProductKey]),
   CONSTRAINT FK_FactSales_CustomerKey FOREIGN KEY ([CustomerKey]) REFERENCES DimCustomer ([CustomerKey]),
   CONSTRAINT FK_FactSales_EmployeeKey FOREIGN KEY ([EmployeeKey]) REFERENCES DimEmployee ([EmployeeKey]),
   CONSTRAINT FK_FactSales_OrderDateKey FOREIGN KEY ([OrderDateKey]) REFERENCES DimDate ([DateKey]),
   CONSTRAINT FK_FactSales_ShippedDateKey FOREIGN KEY ([ShippedDateKey]) REFERENCES DimDate ([DateKey])
) ON [PRIMARY];


-- Fact Table for Order Fulfillment Analysis
CREATE TABLE FactOrderFulfillment (
    OrderFulfillmentKey INT IDENTITY(1,1) NOT NULL,
    OrderID INT NOT NULL,
    CustomerKey INT NOT NULL,
    EmployeeKey INT NOT NULL,
    ShipperKey INT NOT NULL,  
    OrderDateKey INT NOT NULL,
    RequiredDateKey INT NOT NULL,
    ShippedDateKey INT NULL,
    Freight DECIMAL(10,2) NULL,  
    OrderToShipDays INT NULL,
    IsOrderDelayed BIT NULL,
    DaysDelayed INT NULL,       
    ShipRegion NVARCHAR(50) NULL, 
    ShipCity NVARCHAR(50) NULL,  
    ShipCountry NVARCHAR(50) NULL, 
    TotalOrderItems INT NULL,    
    TotalOrderAmount DECIMAL(18,2) NULL, 
    CONSTRAINT PK_FactOrderFulfillment PRIMARY KEY CLUSTERED (OrderFulfillmentKey),
    CONSTRAINT FK_FactOrderFulfillment_CustomerKey FOREIGN KEY (CustomerKey) REFERENCES DimCustomer (CustomerKey),
    CONSTRAINT FK_FactOrderFulfillment_EmployeeKey FOREIGN KEY (EmployeeKey) REFERENCES DimEmployee (EmployeeKey),
    CONSTRAINT FK_FactOrderFulfillment_ShipperKey FOREIGN KEY (ShipperKey) REFERENCES DimShipper (ShipperKey),
    CONSTRAINT FK_FactOrderFulfillment_OrderDateKey FOREIGN KEY (OrderDateKey) REFERENCES DimDate (DateKey),
    CONSTRAINT FK_FactOrderFulfillment_RequiredDateKey FOREIGN KEY (RequiredDateKey) REFERENCES DimDate (DateKey),
    CONSTRAINT FK_FactOrderFulfillment_ShippedDateKey FOREIGN KEY (ShippedDateKey) REFERENCES DimDate (DateKey)
);
GO


-- Fact Table for Inventory Analysis
CREATE TABLE FactInventory (
    InventoryKey INT IDENTITY(1,1) NOT NULL,
    ProductKey INT NOT NULL,
    SupplierKey INT NOT NULL,      
    CategoryKey INT NOT NULL,      
    UnitsInStock INT NOT NULL,
    UnitsOnOrder INT NOT NULL,
    ReorderLevel INT NULL,
    LeadTimeDays INT NULL,         
    Discontinued NVARCHAR(5) NOT NULL,
    InventoryValue DECIMAL(18, 2) NOT NULL,
    DaysSinceLastOrder INT NULL,
    DaysSinceLastShipment INT NULL, 
    StockCoverDays INT NULL,        
    QuantityPerUnit NVARCHAR(50) NULL, 
    SafetyStockLevel INT NULL,
    InventoryDate DATETIME DEFAULT GETDATE(),  -- Optional: add this if you still want to track when inventory was recorded
    CONSTRAINT PK_FactInventory PRIMARY KEY CLUSTERED (InventoryKey),
    CONSTRAINT FK_FactInventory_ProductKey FOREIGN KEY (ProductKey) REFERENCES DimProducts (ProductKey),
    CONSTRAINT FK_FactInventory_SupplierKey FOREIGN KEY (SupplierKey) REFERENCES DimSupplier (SupplierKey),
    CONSTRAINT FK_FactInventory_CategoryKey FOREIGN KEY (CategoryKey) REFERENCES DimCategory (CategoryKey)
);
GO
