--Load bảng DimCustomer

insert into NorthwindSalesDW.dbo.DimCustomer  
	(CustomerId, 
	CompanyName, 
	ContactName, 
	ContactTitle,  
	CustomerCountry, 
	CustomerRegion, 
	CustomerCity, 
	CustomerPostalCode) 
select  
	CustomerID, 
	CompanyName, 
	ContactName, 
	ContactTitle, 
	Country,  
	case 
		when Region is null then 'N/A' 
		else Region 
	end,  
	City, 
	PostalCode 
from NorthwindSalesDWStage.dbo.NorthwindStageCustomers 

--Load bảng DimEmployee 

insert into NorthwindSalesDW.dbo.DimEmployee  
	(EmployeeID, 
	EmployeeName, 
	EmployeeTitle) 
select  
	EmployeeId, 
	FirstName + ' ' + LastName, 
	Title 
from NorthwindSalesDWStage.dbo.NorthwindStageEmployees 

--Load bảng DimProduct 

insert into NorthwindSalesDW.dbo.DimProducts  
	(ProductID, 
	ProductName, 
	Discontinued, 
	SupplierName,
	CategoryName) 
select  
	ProductID, 
	ProductName,  
	case 
		when Discontinued = 1 then 'Y' 
		else 'N' 
	end,  
	CompanyName,
	CategoryName 
from NorthwindSalesDWStage.dbo.NorthwindStageProducts 

--Load bảng DimDate 

insert into NorthwindSalesDW.dbo.DimDate  
	(DateKey, 
	Date, 
	DayOfWeek, 
	DayName, 
	DayOfMonth, 
	DayOfYear, 
	WeekOfYear, 
	MonthName, 
	MonthOfYear, 
	Quarter, 
	QuarterName, 
	Year, 
	IsWeekday)
select  
	date_key, 
	full_date, 
	day_of_week, 
	day_name, 
	day_num_in_month,  
	day_num_overall, 
	week_num_in_year, 
	month_name, 
	month, 
	quarter,  
	case  
		when quarter >= 1 and quarter <= 3 then 'First' 
		when quarter >= 4 and quarter <= 6 then 'Second' 
		when quarter >= 7 and quarter <= 9 then 'Third' 
		when quarter >= 10 and quarter <= 12 then 'Fourth' 
	end, 
	year, 
	weekday_flag 
from NorthwindSalesDWStage.dbo.NorthwindStageDate 


--Load bảng DimShippers
insert into NorthwindSalesDW.dbo.DimShipper
	(ShipperID,
	CompanyName,
	Phone)
select
	ShipperID,
	CompanyName,
	Phone
from NorthwindSalesDWStage.dbo.NorthwindStageShippers


--Load bảng DimSupplier
insert into NorthwindSalesDW.dbo.DimSupplier
	(SupplierID,
	CompanyName,
	ContactName,
	ContactTitle,
	Address,
	City,
	Region,
	PostalCode,
	Country,
	Phone)
select
	SupplierID,
	CompanyName,
	ContactName,
	ContactTitle,
	Address,
	City,
	case 
		when Region is null then 'N/A' 
		else Region 
	end as Region,
	PostalCode,
	Country,
	Phone
from NorthwindSalesDWStage.dbo.NorthwindStageSupplier


--Load bảng DimCategory 
insert into NorthwindSalesDW.dbo.DimCategory
	(CategoryID,
	CategoryName,
	Description)
select
	CategoryID,
	CategoryName,
	Description
from NorthwindSalesDWStage.dbo.NorthwindStageCategory


--Load bảng FactSales 

insert into NorthwindSalesDW.dbo.FactSales 
	(ProductKey, 
	CustomerKey, 
	EmployeeKey, 
	OrderDateKey, 
	ShippedDateKey, 
	OrderID, 
	Quantity, 
	ExtendedPriceAmount, 
	DiscountAmount, 
	SoldAmount) 
select 
	p.ProductKey, 
	c.CustomerKey, 
	e.EmployeeKey, 
	Day(s.OrderDate) + MONTH(s.OrderDate) * 100 + YEAR(s.OrderDate) * 10000 As 
	OrderDateKey, 
	case when s.ShippedDate is null then null 
		else Day(s.ShippedDate) + MONTH(s.ShippedDate) * 100 + YEAR(s.ShippedDate) * 10000 
	end as ShippedDateKey, 
	s.OrderID, 
	s.Quantity, 
	s.Quantity * s.UnitPrice as ExtendedPriceAmount, 
	s.Quantity * s.UnitPrice * s.Discount as DiscountAmount, 
	s.Quantity * s.UnitPrice * (1 - s.Discount) as SoldAmount 
from NorthwindSalesDWStage.dbo.NorthwindStageSales s 
join NorthwindSalesDW.dbo.DimCustomer c 
on s.CustomerID COLLATE SQL_Latin1_General_CP1_CI_AS = c.CustomerId
join NorthwindSalesDW.dbo.DimEmployee e 
on s.EmployeeID = e.EmployeeId 
join NorthwindSalesDW.dbo.DimProducts p 
on s.ProductID = p.ProductID

--Load bảng FactOrderFulfillment
insert into NorthwindSalesDW.dbo.FactOrderFulfillment
    (OrderID,
    CustomerKey,
    EmployeeKey,
    ShipperKey,
    OrderDateKey,
    RequiredDateKey,
    ShippedDateKey,
    Freight,
    OrderToShipDays,
    IsOrderDelayed,
    DaysDelayed,
    ShipRegion,
    ShipCity,
    ShipCountry,
    TotalOrderItems,
    TotalOrderAmount)
select
    sof.OrderID,
    c.CustomerKey,
    e.EmployeeKey,
    s.ShipperKey,
    Day(sof.OrderDate) + MONTH(sof.OrderDate) * 100 + YEAR(sof.OrderDate) * 10000 as OrderDateKey,
    Day(sof.RequiredDate) + MONTH(sof.RequiredDate) * 100 + YEAR(sof.RequiredDate) * 10000 as RequiredDateKey,
    case when sof.ShippedDate is null then null 
        else Day(sof.ShippedDate) + MONTH(sof.ShippedDate) * 100 + YEAR(sof.ShippedDate) * 10000 
    end as ShippedDateKey,
    sof.Freight,
    sof.OrderToShipDays,
    sof.IsOrderDelayed,
    sof.DaysDelayed,
    sof.ShipRegion,
    sof.ShipCity,
    sof.ShipCountry,
    sof.TotalOrderItems,
    sof.TotalOrderAmount
from NorthwindSalesDWStage.dbo.NorthwindStageOrderFulfillment sof
join NorthwindSalesDW.dbo.DimCustomer c 
    on sof.CustomerID COLLATE SQL_Latin1_General_CP1_CI_AS = c.CustomerID
join NorthwindSalesDW.dbo.DimEmployee e 
    on sof.EmployeeID = e.EmployeeID
join NorthwindSalesDW.dbo.DimShipper s
    on sof.ShipperID = s.ShipperID

--Load bảng FactInventory
insert into NorthwindSalesDW.dbo.FactInventory
    (ProductKey,
    SupplierKey,
    CategoryKey,
    UnitsInStock,
    UnitsOnOrder,
    ReorderLevel,
    LeadTimeDays,
    Discontinued,
    InventoryValue,
    DaysSinceLastOrder,
    DaysSinceLastShipment,
    StockCoverDays,
    QuantityPerUnit,
    SafetyStockLevel,
    InventoryDate)
select
    p.ProductKey,
    s.SupplierKey,
    c.CategoryKey,
    si.UnitsInStock,
    si.UnitsOnOrder,
    si.ReorderLevel,
    si.LeadTimeDays,
    si.Discontinued,
    si.InventoryValue,
    si.DaysSinceLastOrder,
    si.DaysSinceLastShipment,
    si.StockCoverDays,
    si.QuantityPerUnit,
    si.SafetyStockLevel,
    si.InventoryDate
from NorthwindSalesDWStage.dbo.NorthwindStageInventory si
join NorthwindSalesDW.dbo.DimProducts p
    on si.ProductID = p.ProductID
join NorthwindSalesDW.dbo.DimSupplier s
    on si.SupplierID = s.SupplierID
join NorthwindSalesDW.dbo.DimCategory c
    on si.CategoryID = c.CategoryID
