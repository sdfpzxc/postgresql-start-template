-- CREATE TABLE p11_catalog.products (
-- 	product_id integer GENERATED ALWAYS AS IDENTITY
-- 		PRIMARY KEY,
-- 	sku text NOT NULL UNIQUE,
-- 	title varchar(100) NOT NULL,
-- 	price numeric(10,2) NOT NULL CHECK (price >= 0),
-- 	stock integer NOT NULL CHECK (stock >= 0),
-- 	is_active boolean NOT NULL DEFAULT true,
-- 	added_on date NOT NULL DEFAULT CURRENT_DATE
-- ); 

-- CREATE TABLE p11_archive.products (
-- 	product_id integer PRIMARY KEY,
-- 	sku text NOT NULL UNIQUE,
-- 	title varchar(100) NOT NULL,
-- 	price numeric(10,2) NOT NULL CHECK (price >= 0),
-- 	stock integer NOT NULL CHECK (stock >= 0),
-- 	is_active boolean NOT NULL ,
-- 	added_on date NOT NULL 
-- ); 

-- INSERT INTO p11_catalog.products
-- 	(sku, title, price, stock, is_active, added_on)
-- VALUES
-- 	('K-101', 'Клавиатура', 2490.50, 8, true, DATE '2026-11-01'),
-- 	('M-202', 'Мышь', 1299.90, 15, true, DATE '2026-11-02'),
-- 	('H-303', 'Наушники', 3990, 0, false, DATE '2026-11-03');
-- INSERT INTO p11_archive.products VALUES
-- 	(1, 'K-101', 'Клавиатура', 1990.00, 0, false, DATE '2025-11-01'),
-- 	(2, 'S-404', 'Колонки', 850.00, 0, false, DATE '2025-11-02');
-- SELECT sku, title, price
-- FROM p11_catalog.products ORDER BY sku;
-- SELECT sku, title, price
-- FROM p11_archive.products ORDER BY sku;

-- BEGIN;

-- SET LOCAL search_path TO p11_catalog, p11_archive;
-- SHOW search_path;
-- SELECT current_schema();
-- SELECT sku, price FROM products ORDER BY sku;

-- ROLLBACK;

CREATE TABLE p11_catalog.stock_events(
	event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	product_id integer NOT NULL
		REFERENCES p11_catalog.products(product_id),
	delta integer NOT NULL CHECK (delta <> 0),
	event_date date NOT NULL,
	local_slot time NOT NULL,
	recorder_at timestamptz NOT NULL,
	details jsonb NOT NULL DEFAULT '{}'::jsonb
);
