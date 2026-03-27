--INSERT DATA

BULK INSERT brands
FROM 'C:\Users\user\Downloads\brands.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ','
);



BULK INSERT categories
FROM 'C:\Users\user\Downloads\categories.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ','
);




BULK INSERT products
FROM 'C:\Users\user\Downloads\products.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ','
);



BULK INSERT order_items
FROM 'C:\Users\user\Downloads\order_items.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ','
);



BULK INSERT stores
FROM 'C:\Users\user\Downloads\stores.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ','
);




BULK INSERT stocks
FROM 'C:\Users\user\Downloads\stocks.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ','
);


--=====================================================================

BULK INSERT staffs
FROM 'C:\Users\user\Downloads\staffs.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ','
);


BULK INSERT staffs
FROM 'C:\Users\user\Downloads\staffs.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    TABLOCK,
	KEEPNULLS        
);


--=====================================================================

BULK INSERT customers
FROM 'C:\Users\user\Downloads\customers.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ','
);



BULK INSERT orders
FROM 'C:\Users\user\Downloads\orders.csv'
WITH (
	FIRSTROW = 2,
    FIELDTERMINATOR = ','
);


