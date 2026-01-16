--Staging bảng Customers 
select CustomerID 
	, CompanyName 
	, ContactName 
	, ContactTitle 
	, Address 
	, City 
	, Region 
	, PostalCode 
	, Country 
into [dbo].[NorthwindStageCustomers] 
from [NORTHWND].[dbo].[Customers]

--Staging bảng Employees
select EmployeeID 
	, FirstName 
	, LastName 
	, Title 
into [dbo].[NorthwindStageEmployees] 
from [NORTHWND].[dbo].[Employees] 

--Staging bảng Products 
select ProductID 
	, ProductName 
	, Discontinued 
	, CompanyName 
	, CategoryName 
into [dbo].[NorthwindStageProducts] 
from [NORTHWND].[dbo].[Products] p 
join [NORTHWND].[dbo].[Suppliers] s 
on p.[SupplierID] = s.[SupplierID] 
join [NORTHWND].[dbo].[Categories] c 
on c.[CategoryID] = p.[CategoryID] 


--Staging bảng Date 
select min(OrderDate) As StartOrderDate 
	, max(OrderDate) As EndOrderDate 
	, min(ShippedDate) As StartShippedDate 
	, min(ShippedDate) As EndShippedDate 
from [NORTHWND].[dbo].[Orders] 


select * 
into [dbo].[NorthwindStageDate] 
from [Temp].[dbo].[Date_Dimension] 
where year between 1996 and 1998 

-- staging DimShipper
select     
	ShipperID ,
	CompanyName ,
	Phone 
into [dbo].[NorthwindStageShippers] 
from [NORTHWND].[dbo].[Shippers]

-- staging DimSupplier
select     
    SupplierID ,
    CompanyName ,
    ContactName ,
    ContactTitle,
    Address,
    City ,
    Region ,
    PostalCode,
    Country ,
    Phone 
into [dbo].[NorthwindStageSupplier] 
from [NORTHWND].[dbo].[Suppliers]


-- staging DimCategory
select     
    CategoryID ,
    CategoryName ,
    Description
into [dbo].[NorthwindStageCategory] 
from [NORTHWND].[dbo].[Categories]


--Staging fact sale 
select ProductID 
	, od.OrderID 
	, CustomerID 
	, EmployeeID 
	, OrderDate 
	, ShippedDate 
	, UnitPrice 
	, Quantity 
	, Discount 
into [dbo].[NorthwindStageSales] 
from [NORTHWND].[dbo].[Order Details] od 
join [NORTHWND].[dbo].[Orders]o 
on od.OrderID = o.OrderID


--Staging fact FactOrderFulfillment
select 
    o.OrderID,
    o.CustomerID,
    o.EmployeeID,
    o.ShipVia as ShipperID,
    o.OrderDate,
    o.RequiredDate,
    o.ShippedDate,
    o.Freight,
    DATEDIFF(day, o.OrderDate, ISNULL(o.ShippedDate, GETDATE())) as OrderToShipDays,
    CASE 
        WHEN o.ShippedDate > o.RequiredDate THEN 1
        ELSE 0
    END as IsOrderDelayed,
    CASE 
        WHEN o.ShippedDate > o.RequiredDate THEN DATEDIFF(day, o.RequiredDate, o.ShippedDate)
        ELSE 0
    END as DaysDelayed,
    ISNULL(o.ShipRegion, 'N/A') as ShipRegion,
    o.ShipCity,
    o.ShipCountry,
    COUNT(od.ProductID) as TotalOrderItems,
    SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) as TotalOrderAmount
into [dbo].[NorthwindStageOrderFulfillment]
from [NORTHWND].[dbo].[Orders] o
join [NORTHWND].[dbo].[Order Details] od on o.OrderID = od.OrderID
group by 
    o.OrderID, 
    o.CustomerID, 
    o.EmployeeID,
    o.ShipVia,
    o.OrderDate,
    o.RequiredDate,
    o.ShippedDate,
    o.Freight,
    o.ShipRegion,
    o.ShipCity,
    o.ShipCountry


--Staging fact FactInventory
select 
    p.ProductID,
    p.SupplierID,
    p.CategoryID,
    p.UnitsInStock,
    p.UnitsOnOrder,
    p.ReorderLevel,
    DATEDIFF(day, MAX(o.OrderDate), MAX(o.ShippedDate)) as LeadTimeDays,
    CASE 
        WHEN p.Discontinued = 1 THEN 'Y'
        ELSE 'N'
    END as Discontinued,
    p.UnitPrice * p.UnitsInStock as InventoryValue,
    DATEDIFF(day, MAX(o.OrderDate), GETDATE()) as DaysSinceLastOrder,
    DATEDIFF(day, MAX(o.ShippedDate), GETDATE()) as DaysSinceLastShipment,
    CASE 
        WHEN p.UnitsInStock > 0 AND AVG(od.Quantity) > 0 
        THEN p.UnitsInStock / AVG(od.Quantity)
        ELSE 0
    END as StockCoverDays,
    p.QuantityPerUnit,
    p.ReorderLevel * 2 as SafetyStockLevel,
    GETDATE() as InventoryDate
into [dbo].[NorthwindStageInventory]
from [NORTHWND].[dbo].[Products] p
left join [NORTHWND].[dbo].[Order Details] od on p.ProductID = od.ProductID
left join [NORTHWND].[dbo].[Orders] o on od.OrderID = o.OrderID
group by 
    p.ProductID,
    p.SupplierID,
    p.CategoryID,
    p.UnitsInStock,
    p.UnitsOnOrder,
    p.ReorderLevel,
    p.Discontinued,
    p.UnitPrice,
    p.QuantityPerUnit



