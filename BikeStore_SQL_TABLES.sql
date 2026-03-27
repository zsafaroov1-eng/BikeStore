--CREATE DATABASE
CREATE DATABASE BikeStore
USE BikeStore



--CREATE TABLES 
CREATE TABLE brands(
	brand_id INT IDENTITY PRIMARY KEY,
	brand_name	VARCHAR(100) 
)

CREATE TABLE categories(
	category_id INT IDENTITY PRIMARY KEY,
	category_name VARCHAR(100) NOT NULL
)


CREATE TABLE products(
	product_id INT IDENTITY PRIMARY KEY,
	product_name VARCHAR(100) NOT NULL,
	brand_id INT ,
	category_id INT ,
	model_year INT NOT NULL,
	list_price DECIMAL(10,2) NOT NULL,
	CONSTRAINT FK_brands_products FOREIGN KEY (brand_id) REFERENCES brands(brand_id),
	CONSTRAINT FK_categories_products FOREIGN KEY (category_id) REFERENCES categories(category_id)
)

CREATE TABLE order_items(
	order_id INT,
	item_id INT,
	product_id INT, 
	quantity INT NOT NULL,
	list_price DECIMAL(10,2) NOT NULL,
	discount DECIMAL(5,2),
	PRIMARY KEY (order_id, item_id),
	CONSTRAINT FK_products_order_items FOREIGN KEY (product_id) REFERENCES products(product_id)
)

CREATE TABLE stores(
	store_id INT IDENTITY PRIMARY KEY,
	store_name VARCHAR(100) NOT NULL,
	phone NVARCHAR(100) NOT NULL,
	email NVARCHAR(100) NOT NULL,
	street VARCHAR(100) NOT NULL, 
	city VARCHAR(100) NOT NULL,
	state VARCHAR(100) NOT NULL,
	zip_code INT NOT NULL
)

CREATE TABLE stocks(
	store_id INT,
	product_id INT,
	quantity INT,
	CONSTRAINT FK_stores_stocks FOREIGN KEY(store_id) REFERENCES stores(store_id),
	CONSTRAINT FK_products_stocks FOREIGN KEY(product_id) REFERENCES products(product_id)
)

CREATE TABLE staffs(
	staff_id INT PRIMARY KEY,
	first_name VARCHAR(100) NOT NULL,
	last_name VARCHAR(100) NOT NULL,
	email NVARCHAR(100) NOT NULL,
	phone NVARCHAR(100) NOT NULL,
	active INT CHECK(active IN (1, 0)) DEFAULT 1,
	store_id INT NOT NULL,
	manager_id VARCHAR(5),
	CONSTRAINT FK_stores_staffs FOREIGN KEY (store_id) REFERENCES stores(store_id)
)




CREATE TABLE customers(
	customer_id INT PRIMARY KEY,
	first_name VARCHAR(100) NOT NULL,
	last_name VARCHAR(100) NOT NULL,
	phone NVARCHAR(100) ,
	email NVARCHAR(100) ,
	street VARCHAR(100) NOT NULL,
	city VARCHAR(100) NOT NULL,
	state VARCHAR(100) NOT NULL,
	zip_code INT NOT NULL
)

CREATE TABLE orders(
	order_id INT PRIMARY KEY,
	customer_id INT,
	order_status INT,
	order_date DATE  ,
	required_date DATE  ,
	shipped_date DATE ,
	store_id INT,
	staff_id INT,
	CONSTRAINT FK_stores_orders FOREIGN KEY (store_id) REFERENCES stores(store_id),
	CONSTRAINT FK_staffs_orders FOREIGN KEY (staff_id) REFERENCES staffs(staff_id),
	CONSTRAINT FK_staffs_customers FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
)




