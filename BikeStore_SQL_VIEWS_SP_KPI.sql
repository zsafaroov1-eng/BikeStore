
--•	vw_StoreSalesSummary: Revenue, #Orders, AOV per store
--Har bir do'kon bo'yicha daromad, buyurtmalar soni, o'rtacha buyurtma qiymati

CREATE VIEW vw_StoreSalesSummary AS
WITH CTE_ORDERS AS (
	SELECT 
		O.order_id,
		O.store_id,
		OI.quantity * (OI.list_price - OI.list_price*OI.discount) AS SOLD_PRICE -- har bir item sotilgan narxi
	FROM orders AS O
	INNER JOIN order_items AS OI ON O.order_id = OI.order_id  
) -- har bir ordederni summasini hisoblash uchun orders bilan order_items join qilingan 
,
CTE_ORDER_PRICE AS (
	SELECT 
		O.order_id,
		O.store_id,
		S.store_name,
		O.SOLD_PRICE
	FROM stores  AS S
	LEFT JOIN CTE_ORDERS AS O ON O.store_id = S.store_id --har bir store boyicha orders
)
,
CTE_STORE AS (
	SELECT DISTINCT
		store_id,
		store_name,
		order_id,
		SUM(SOLD_PRICE) OVER(PARTITION BY store_id)  AS Revenue -- har bir store uchun jami sotuvlar
	FROM CTE_ORDER_PRICE
)

SELECT DISTINCT
	store_id,
	store_name,
	Revenue,
	COUNT(order_id) OVER(PARTITION BY store_id) AS  Total_orders, -- har bir store uchun jami orders
	Revenue/COUNT(order_id) OVER(PARTITION BY store_id) AS Avg_sales -- har bir store uchun o'rtacha sotuvlar
FROM CTE_STORE;


SELECT * FROM vw_StoreSalesSummary





--•	vw_TopSellingProducts: Rank products by total sales
--Mahsulotlarni umumiy savdo bo'yicha reytinglash

CREATE VIEW vw_TopSellingProducts AS
WITH CTE_ORDER AS (
	SELECT
		P.product_id,
		P.product_name,
		P.brand_id,
		O.quantity * (O.list_price - O.list_price*O.discount) AS SOLD_PRICE -- har bir product sotilgan narxi
	FROM order_items AS O
	LEFT JOIN products AS P ON P.product_id = O.product_id -- sotilgan productlar uchun
	
)
,
CTE_SALES  AS (
	SELECT DISTINCT
		product_id,
		product_name,
		brand_id,
		SUM(SOLD_PRICE) OVER(PARTITION BY product_id) AS Total_sales -- har bir product sotilgan jami summasi
	FROM CTE_ORDER 
)

SELECT
	product_id,
	product_name,
	brand_id,
	Total_sales,
	DENSE_RANK() OVER(ORDER BY Total_sales DESC) AS RANK 
FROM CTE_SALES;

SELECT * FROM vw_TopSellingProducts



--•	vw_InventoryStatus: Items running low on stock
--Kam qolgan mahsulotlarni ko'rsatish

CREATE VIEW vw_InventoryStatus AS
SELECT
	P.product_id,
	P.product_name,
	SUM(S.quantity) AS Total_quantity
FROM stocks AS S
INNER JOIN products AS P ON P.product_id = S.product_id
GROUP BY P.product_id, P.product_name


SELECT * FROM vw_InventoryStatus



--•	vw_StaffPerformance: Orders and revenue handled per staff
--Har bir xodim tomonidan boshqarilgan buyurtmalar va daromad


CREATE VIEW vw_StaffPerformance AS
WITH CTE_ORDER  AS (
	SELECT
		O.staff_id,
		O.order_id,
		OI.quantity * (OI.list_price - OI.list_price*OI.discount) AS SOLD_PRICE -- har bir product sotilgan narxi 
	FROM order_items AS OI  
	INNER JOIN orders AS O ON O.order_id = OI.order_id -- keyinchalik Staff bilan bog'lashimiz uchun
)
,
CTE_SALES AS (
	SELECT DISTINCT
		staff_id,
		order_id,
		SUM(SOLD_PRICE) OVER (PARTITION BY order_id) AS Total_sales -- har bir orderni jami sotuvi
	FROM CTE_ORDER
)
,
CTE_STAFF AS (
	SELECT DISTINCT
		S.staff_id,
		S.first_name,
		S.last_name,
		COUNT(C.order_id) OVER (PARTITION BY S.staff_id) AS Total_orders,
		SUM(C.Total_sales) OVER (PARTITION BY S.staff_id) AS Total_sales
	FROM staffs AS S
	LEFT JOIN CTE_SALES AS C ON C.staff_id = S.staff_id
)

SELECT 
	*
FROM CTE_STAFF

SELECT * FROM vw_StaffPerformance





--•	vw_RegionalTrends: Revenue by city or region
--Shahar yoki mintaqa bo'yicha daromad


CREATE VIEW vw_RegionalTrends AS
WITH CTE_ORDERS AS (
	SELECT 
		O.customer_id,
		OI.quantity * (OI.list_price - OI.list_price*OI.discount) AS SOLD_PRICE -- har bir product sotilgan narxi
	FROM orders AS O
	INNER JOIN order_items AS OI ON O.order_id = OI.order_id  
)
,
CTE_CUSTOMERS AS (
	SELECT DISTINCT
		C.city,
		SUM(O.SOLD_PRICE) OVER(PARTITION BY C.city) AS Total_sales -- HAR BIR SHAHARDA BOLGAN JAMI SOTUVLAR 
	FROM CTE_ORDERS AS O
	INNER JOIN customers AS C ON O.customer_id = C.customer_id
)

SELECT * FROM CTE_CUSTOMERS;


SELECT * FROM vw_RegionalTrends;








--•	vw_SalesByCategory: Sales volume and margin by product category
--Mahsulot kategoriyasi bo'yicha savdo hajmi va marjasi

CREATE VIEW vw_SalesByCategory AS 
WITH CTE_ORDERS AS (
	SELECT 
		P.category_id,
		OI.list_price * OI.quantity * OI.discount AS discount_amount,
		OI.quantity * (OI.list_price - OI.list_price*OI.discount) AS SOLD_PRICE -- har bir product sotilgan narxi
	FROM products AS P
	INNER JOIN order_items AS OI ON P.product_id  = OI.product_id 
)
,
CTE_CATEGORY AS (
	SELECT DISTINCT
		C.category_name,
		SUM(O.SOLD_PRICE) OVER(PARTITION BY C.category_id) AS Total_sales,
		SUM(O.discount_amount) OVER(PARTITION BY C.category_id) AS Total_discount
	FROM categories AS C
	INNER JOIN CTE_ORDERS AS O ON O.category_id = C.category_id
)

SELECT
	*
FROM CTE_CATEGORY;

SELECT * FROM vw_SalesByCategory;






--•	sp_CalculateStoreKPI: Input store ID, return full KPI breakdown
--Do'kon ID sini kiriting — to'liq KPI hisobotini qaytaradi







CREATE PROCEDURE sp_CalculateStoreKPI
	@store_id INT

AS
BEGIN
	SELECT
		ST.store_id,
		ST.store_name,
		COUNT(DISTINCT SF.staff_id) AS Total_staff,
		SUM(OI.quantity * (OI.list_price - OI.list_price*OI.discount)) AS Revenue,
		COUNT(DISTINCT O.order_id) Total_order
	FROM stores AS ST
	LEFT JOIN staffs AS SF ON ST.store_id = SF.store_id
	LEFT JOIN stocks AS SK ON ST.store_id = SK.store_id
	LEFT JOIN orders AS O ON O.store_id = ST.store_id
	INNER JOIN order_items AS OI ON OI.order_id = O.order_id
	WHERE ST.store_id = @store_id
	GROUP BY ST.store_id, ST.store_name
END;

EXEC sp_CalculateStoreKPI
@store_id = 2




--•	sp_GenerateRestockList: Output low-stock items per store
--Har bir do'kon uchun kam qolgan mahsulotlar ro'yxatini chiqaradi

CREATE PROCEDURE sp_GenerateRestockList
	@quantity INT

AS 
BEGIN
	SELECT
		S.store_id,
		S.store_name,
		C.quantity
	FROM stores AS S
	INNER JOIN stocks AS C ON S.store_id = C.store_id
	WHERE C.quantity < @quantity
END;

EXEC sp_GenerateRestockList
@quantity = 20





--•	sp_CompareSalesYearOverYear: Compare sales between two years
--Ikki yil orasidagi savdolarni solishtiradi

CREATE PROCEDURE sp_CompareSalesYearOverYear
	@Year1 INT,
	@Year2 INT

AS 
BEGIN
	WITH CTE_ORDERS AS (
		SELECT 
			YEAR(O.order_date) AS Year,
			OI.quantity * (OI.list_price - OI.list_price*OI.discount) AS SOLD_PRICE -- har bir product sotilgan narxi
		FROM orders AS O
		INNER JOIN order_items AS OI ON O.order_id = OI.order_id  
	),
	CTE_YEAR AS (
		SELECT DISTINCT
			Year,
			SUM(SOLD_PRICE) OVER(PARTITION BY Year) AS Total_sales
		FROM CTE_ORDERS
		WHERE Year IN (@Year1, @Year2)
	)
	SELECT * FROM CTE_YEAR
END;

EXEC sp_CompareSalesYearOverYear
@Year1 = 2017,
@Year2 = 2018




--•	sp_GetCustomerProfile: Returns total spend, orders, and most bought items
--Umumiy xarajat, buyurtmalar va eng ko'p sotib olingan mahsulotlarni qaytaradi


CREATE PROCEDURE sp_GetCustomerProfile 
	@customer_id INT

AS 
BEGIN
WITH CTE_CUSTOMER AS (
	SELECT 
		OI.product_id,
		C.customer_id,
        C.first_name,
        O.order_id,
		OI.quantity,
        OI.quantity * (OI.list_price - OI.list_price * OI.discount) AS SOLD_PRICE
    FROM customers AS C
    INNER JOIN orders AS O ON C.customer_id = O.customer_id
    INNER JOIN order_items AS OI ON O.order_id = OI.order_id
)
,
CTE_PRODUCT AS (
	SELECT DISTINCT TOP(1)
		C.first_name,
		COUNT(C.order_id) OVER(PARTITION BY C.customer_id) AS Total_order,
		SUM(SOLD_PRICE) OVER(PARTITION BY C.customer_id) AS Total_sales,
		P.product_name,
		SUM(quantity) OVER(PARTITION BY C.customer_id) AS Total_quantity
	FROM CTE_CUSTOMER AS C
	INNER JOIN products AS P ON P.product_id = C.product_id
	WHERE C.customer_id = @customer_id
	ORDER BY Total_quantity DESC
)
SELECT * FROM CTE_PRODUCT
END;

EXEC sp_GetCustomerProfile
@customer_id = 2;



--Business KPIs

--Total Revenue
--Umumiy Daromad

SELECT SUM(Revenue) AS Total_revenue
FROM vw_StoreSalesSummary





--Average Order Value (AOV)
--O'rtacha Buyurtma Qiymati
SELECT
	SUM(Avg_sales)/COUNT(store_id) AS Average_Order_Value
FROM vw_StoreSalesSummary




--Inventory Turnover
--Inventar Aylanmasi
SELECT
	V.product_name,
	SUM(V.Total_quantity)/SUM(O.quantity) AS Turnover
FROM order_items AS O
INNER JOIN vw_InventoryStatus AS V ON V.product_id = O.order_id
GROUP BY V.product_name



--Revenue by Store
--Do'kon bo'yicha Daromad


SELECT
	store_name,
	Revenue
FROM vw_StoreSalesSummary





--Gross Profit by Category
--Kategoriya bo'yicha Yalpi Foyda

SELECT
	category_name,
	Total_sales
FROM vw_SalesByCategory




--Sales by Brand
--Brend bo'yicha Savdo
SELECT
	B.brand_name,
	SUM(V.Total_sales) AS Total_revenue
FROM vw_TopSellingProducts AS V
INNER JOIN brands AS B ON B.brand_id = V.brand_id
GROUP BY B.brand_name





--Staff Revenue Contribution
--Xodimning Daromadga Hissasi


SELECT
	first_name,
	last_name,
	Total_sales
FROM vw_StaffPerformance
ORDER BY Total_sales DESC






SELECT * FROM [dbo].[vw_InventoryStatus]
SELECT * FROM [dbo].[vw_RegionalTrends]
SELECT * FROM [dbo].[vw_SalesByCategory]
SELECT * FROM [dbo].[vw_StaffPerformance]
SELECT * FROM [dbo].[vw_StoreSalesSummary]
SELECT * FROM [dbo].[vw_TopSellingProducts]



SELECT * FROM [dbo].[brands]
SELECT * FROM [dbo].[categories]
SELECT * FROM [dbo].[customers]
SELECT * FROM [dbo].[order_items]
SELECT * FROM [dbo].[orders]
SELECT * FROM [dbo].[products]
SELECT * FROM [dbo].[staffs]
SELECT * FROM [dbo].[stocks]
SELECT * FROM [dbo].[stores]






