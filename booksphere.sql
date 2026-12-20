-- =====================================================================
-- BookSphere Online Bookstore - Oracle SQL schema, sample data and queries
-- Author: Chelsea Gallagher
-- Platform: Oracle APEX (SQL Workshop > SQL Scripts)
--
-- Script order:
--   1. DROP tables   (children first, so foreign keys don't block the drop)
--   2. CREATE tables (parents first, so foreign keys have something to point to)
--   3. INSERT data   (parents first, so child rows reference existing keys)
--   4. Example queries (seven common bookstore lookups and updates)
--
-- Note: the first time this runs, the DROP statements will report
-- "table or view does not exist". That is expected and harmless.
-- =====================================================================


-- =====================================================================
-- 1. DROP TABLES (child tables first)
-- =====================================================================
DROP TABLE reviews          CASCADE CONSTRAINTS PURGE;
DROP TABLE order_items      CASCADE CONSTRAINTS PURGE;
DROP TABLE orders           CASCADE CONSTRAINTS PURGE;
DROP TABLE book_authors     CASCADE CONSTRAINTS PURGE;
DROP TABLE books            CASCADE CONSTRAINTS PURGE;
DROP TABLE shipping_methods CASCADE CONSTRAINTS PURGE;
DROP TABLE customers        CASCADE CONSTRAINTS PURGE;
DROP TABLE authors          CASCADE CONSTRAINTS PURGE;
DROP TABLE categories       CASCADE CONSTRAINTS PURGE;


-- =====================================================================
-- 2. CREATE TABLES (parent tables first)
-- =====================================================================

-- CATEGORIES: genres/subjects a book can belong to
CREATE TABLE categories (
    category_id    NUMBER(5)      CONSTRAINT categories_pk PRIMARY KEY,
    category_name  VARCHAR2(50)   NOT NULL CONSTRAINT categories_name_uk UNIQUE
);

-- AUTHORS: people who write books
CREATE TABLE authors (
    author_id   NUMBER(5)     CONSTRAINT authors_pk PRIMARY KEY,
    first_name  VARCHAR2(40)  NOT NULL,
    last_name   VARCHAR2(40)  NOT NULL
);

-- CUSTOMERS: people who place orders and write reviews
CREATE TABLE customers (
    customer_id  NUMBER(6)     CONSTRAINT customers_pk PRIMARY KEY,
    first_name   VARCHAR2(40)  NOT NULL,
    last_name    VARCHAR2(40)  NOT NULL,
    email        VARCHAR2(100) NOT NULL CONSTRAINT customers_email_uk UNIQUE,
    phone        VARCHAR2(20),
    street       VARCHAR2(100),
    city         VARCHAR2(50),
    state        CHAR(2),
    zip          VARCHAR2(10)
);

-- SHIPPING_METHODS: delivery options and what they cost
CREATE TABLE shipping_methods (
    shipping_method_id  NUMBER(3)     CONSTRAINT shipping_methods_pk PRIMARY KEY,
    method_name         VARCHAR2(40)  NOT NULL,
    cost                NUMBER(6,2)   NOT NULL CONSTRAINT ship_cost_ck CHECK (cost >= 0),
    est_days            NUMBER(3)
);

-- BOOKS: inventory items; each book belongs to one category
CREATE TABLE books (
    book_id         NUMBER(6)      CONSTRAINT books_pk PRIMARY KEY,
    title           VARCHAR2(150)  NOT NULL,
    isbn            VARCHAR2(17)   CONSTRAINT books_isbn_uk UNIQUE,
    price           NUMBER(7,2)    NOT NULL CONSTRAINT books_price_ck CHECK (price >= 0),
    stock_qty       NUMBER(5)      DEFAULT 0 NOT NULL,
    published_year  NUMBER(4),
    category_id     NUMBER(5)      NOT NULL
                    CONSTRAINT books_category_fk REFERENCES categories (category_id)
);

-- BOOK_AUTHORS: bridge table that resolves the many-to-many
-- relationship between BOOKS and AUTHORS
CREATE TABLE book_authors (
    book_id    NUMBER(6) CONSTRAINT ba_book_fk   REFERENCES books (book_id),
    author_id  NUMBER(5) CONSTRAINT ba_author_fk REFERENCES authors (author_id),
    CONSTRAINT book_authors_pk PRIMARY KEY (book_id, author_id)
);

-- ORDERS: one row per customer order, including how it ships
CREATE TABLE orders (
    order_id            NUMBER(8)     CONSTRAINT orders_pk PRIMARY KEY,
    customer_id         NUMBER(6)     NOT NULL
                        CONSTRAINT orders_customer_fk REFERENCES customers (customer_id),
    order_date          DATE          DEFAULT SYSDATE NOT NULL,
    shipping_method_id  NUMBER(3)     NOT NULL
                        CONSTRAINT orders_ship_fk REFERENCES shipping_methods (shipping_method_id),
    tracking_number     VARCHAR2(40),
    order_status        VARCHAR2(20)  DEFAULT 'Pending'
);

-- ORDER_ITEMS: bridge table listing which books are in each order
CREATE TABLE order_items (
    order_id    NUMBER(8)    CONSTRAINT oi_order_fk REFERENCES orders (order_id),
    book_id     NUMBER(6)    CONSTRAINT oi_book_fk  REFERENCES books (book_id),
    quantity    NUMBER(4)    NOT NULL CONSTRAINT oi_qty_ck CHECK (quantity > 0),
    unit_price  NUMBER(7,2)  NOT NULL,
    CONSTRAINT order_items_pk PRIMARY KEY (order_id, book_id)
);

-- REVIEWS: a customer's rating and comments on a book
CREATE TABLE reviews (
    review_id    NUMBER(8)       CONSTRAINT reviews_pk PRIMARY KEY,
    book_id      NUMBER(6)       NOT NULL CONSTRAINT reviews_book_fk     REFERENCES books (book_id),
    customer_id  NUMBER(6)       NOT NULL CONSTRAINT reviews_customer_fk REFERENCES customers (customer_id),
    rating       NUMBER(1)       NOT NULL CONSTRAINT reviews_rating_ck CHECK (rating BETWEEN 1 AND 5),
    review_text  VARCHAR2(1000),
    review_date  DATE            DEFAULT SYSDATE NOT NULL
);


-- =====================================================================
-- 3. INSERT SAMPLE DATA (parent tables first)
-- =====================================================================

-- Categories
INSERT INTO categories VALUES (1, 'Fiction');
INSERT INTO categories VALUES (2, 'Science Fiction');
INSERT INTO categories VALUES (3, 'Technology');
INSERT INTO categories VALUES (4, 'Biography');

-- Authors (authors 5 and 6 have NO books - used to test the DELETE task)
INSERT INTO authors VALUES (1, 'Maya',    'Holloway');
INSERT INTO authors VALUES (2, 'Daniel',  'Reyes');
INSERT INTO authors VALUES (3, 'Priya',   'Natarajan');
INSERT INTO authors VALUES (4, 'Thomas',  'Whitfield');
INSERT INTO authors VALUES (5, 'Lena',    'Marsh');
INSERT INTO authors VALUES (6, 'Oscar',   'Bennett');

-- Customers
INSERT INTO customers VALUES (101, 'Jordan', 'Ellis',   'jordan.ellis@example.com',  '317-555-0101', '12 Oak St',     'Indianapolis', 'IN', '46204');
INSERT INTO customers VALUES (102, 'Sam',    'Carter',  'sam.carter@example.com',    '765-555-0142', '88 Main St',    'Terre Haute',  'IN', '47807');
INSERT INTO customers VALUES (103, 'Avery',  'Nguyen',  'avery.nguyen@example.com',  '812-555-0177', '407 Elm Ave',   'Bloomington',  'IN', '47401');

-- Shipping methods
INSERT INTO shipping_methods VALUES (1, 'Standard Ground', 4.99,  5);
INSERT INTO shipping_methods VALUES (2, 'Expedited',       9.99,  2);
INSERT INTO shipping_methods VALUES (3, 'Overnight',       19.99, 1);

-- Books
INSERT INTO books VALUES (1001, 'The River Between Us',        '978-1-111-11111-1', 16.99, 40, 2021, 1);
INSERT INTO books VALUES (1002, 'Signals from Kepler',         '978-1-222-22222-2', 18.50, 25, 2023, 2);
INSERT INTO books VALUES (1003, 'Practical SQL for Beginners', '978-1-333-33333-3', 39.95, 15, 2024, 3);
INSERT INTO books VALUES (1004, 'Code and Character',          '978-1-444-44444-4', 24.00, 10, 2022, 4);
INSERT INTO books VALUES (1005, 'Last Light on Europa',        '978-1-555-55555-5', 14.25, 30, 2025, 2);

-- Book/author links (book 1003 has two authors)
INSERT INTO book_authors VALUES (1001, 1);
INSERT INTO book_authors VALUES (1002, 2);
INSERT INTO book_authors VALUES (1005, 2);
INSERT INTO book_authors VALUES (1003, 3);
INSERT INTO book_authors VALUES (1003, 4);
INSERT INTO book_authors VALUES (1004, 4);

-- Orders
INSERT INTO orders VALUES (5001, 101, DATE '2026-10-02', 1, '1Z999AA10123456784', 'Delivered');
INSERT INTO orders VALUES (5002, 102, DATE '2026-10-15', 2, '9400111899223197428490', 'Delivered');
INSERT INTO orders VALUES (5003, 101, DATE '2026-11-20', 3, '7712 3456 7890', 'Shipped');
INSERT INTO orders VALUES (5004, 103, DATE '2026-12-01', 1, NULL, 'Pending');
-- Order 5005 has no items yet (cart just started) - tests the LEFT JOIN in Task 2
INSERT INTO orders VALUES (5005, 101, DATE '2026-12-04', 1, NULL, 'Pending');

-- Order items
INSERT INTO order_items VALUES (5001, 1001, 1, 16.99);
INSERT INTO order_items VALUES (5001, 1003, 1, 39.95);
INSERT INTO order_items VALUES (5002, 1002, 2, 18.50);
INSERT INTO order_items VALUES (5003, 1005, 1, 14.25);
INSERT INTO order_items VALUES (5004, 1004, 1, 24.00);

-- Reviews
INSERT INTO reviews VALUES (9001, 1003, 101, 5, 'Clear examples - finally understood joins.',  DATE '2026-10-20');
INSERT INTO reviews VALUES (9002, 1003, 103, 4, 'Great for beginners, a bit light on Oracle.', DATE '2026-11-03');
INSERT INTO reviews VALUES (9003, 1002, 102, 5, 'Could not put it down.',                      DATE '2026-10-28');

COMMIT;


-- =====================================================================
-- 4. EXAMPLE QUERIES
-- =====================================================================

-- ---------------------------------------------------------------------
-- Task 1: Retrieve all books written by a specific author.
-- Joins BOOKS to AUTHORS through the BOOK_AUTHORS bridge table.
-- Example author: Daniel Reyes (expected: 2 books)
-- ---------------------------------------------------------------------
SELECT a.first_name || ' ' || a.last_name AS author_name,
       b.book_id,
       b.title,
       b.price
FROM   authors a
JOIN   book_authors ba ON ba.author_id = a.author_id
JOIN   books b         ON b.book_id    = ba.book_id
WHERE  a.first_name = 'Daniel'
AND    a.last_name  = 'Reyes'
ORDER  BY b.title;

-- ---------------------------------------------------------------------
-- Task 2: Get the order history for a specific customer.
-- Shows each order, the books in it, and the line total.
-- LEFT JOIN keeps orders that have no items yet, so the customer's
-- full history appears (an inner JOIN would silently drop order 5005).
-- Example customer: 101 (Jordan Ellis; expected: 3 orders, 4 rows)
-- ---------------------------------------------------------------------
SELECT o.order_id,
       o.order_date,
       o.order_status,
       b.title,
       oi.quantity,
       oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM   orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
LEFT JOIN books b        ON b.book_id   = oi.book_id
WHERE  o.customer_id = 101
ORDER  BY o.order_date, o.order_id;

-- ---------------------------------------------------------------------
-- Task 3: Find all reviews for a specific book.
-- Includes the reviewer's name from CUSTOMERS.
-- Example book: 1003 'Practical SQL for Beginners' (expected: 2 reviews)
-- ---------------------------------------------------------------------
SELECT b.title,
       c.first_name || ' ' || c.last_name AS reviewer,
       r.rating,
       r.review_text,
       r.review_date
FROM   reviews r
JOIN   books b     ON b.book_id     = r.book_id
JOIN   customers c ON c.customer_id = r.customer_id
WHERE  r.book_id = 1003
ORDER  BY r.review_date;

-- ---------------------------------------------------------------------
-- Task 4: Retrieve the list of books along with their category names.
-- LEFT JOIN so every book is listed even if it were ever missing a category.
-- ---------------------------------------------------------------------
SELECT b.book_id,
       b.title,
       c.category_name
FROM   books b
LEFT JOIN categories c ON c.category_id = b.category_id
ORDER  BY c.category_name, b.title;

-- ---------------------------------------------------------------------
-- Task 5: Get all orders with their shipping method and tracking number.
-- LEFT JOIN so "all orders" really means all of them.
-- NVL shows a friendly message for orders that haven't shipped yet.
-- ---------------------------------------------------------------------
SELECT o.order_id,
       o.order_date,
       sm.method_name AS shipping_method,
       NVL(o.tracking_number, 'Not yet assigned') AS tracking_number
FROM   orders o
LEFT JOIN shipping_methods sm ON sm.shipping_method_id = o.shipping_method_id
ORDER  BY o.order_id;

-- ---------------------------------------------------------------------
-- Task 6: Update the cost of a specific shipping method ID.
-- Example: raise Expedited (ID 2) from 9.99 to 11.49.
-- The SELECTs before and after show the change.
-- ---------------------------------------------------------------------
SELECT * FROM shipping_methods WHERE shipping_method_id = 2;

UPDATE shipping_methods
SET    cost = 11.49
WHERE  shipping_method_id = 2;

SELECT * FROM shipping_methods WHERE shipping_method_id = 2;

-- ---------------------------------------------------------------------
-- Task 7: Delete authors who do not have any books in the bookstore.
-- NOT EXISTS keeps any author who appears in BOOK_AUTHORS, so only
-- authors with no linked books are removed.
-- Expected: authors 5 (Lena Marsh) and 6 (Oscar Bennett) are deleted.
-- ---------------------------------------------------------------------

-- Preview which authors will be deleted
SELECT a.author_id, a.first_name, a.last_name
FROM   authors a
WHERE  NOT EXISTS (SELECT 1
                   FROM   book_authors ba
                   WHERE  ba.author_id = a.author_id);

DELETE FROM authors
WHERE  NOT EXISTS (SELECT 1
                   FROM   book_authors ba
                   WHERE  ba.author_id = authors.author_id);

-- Confirm: only authors with books remain (expected: authors 1-4)
SELECT * FROM authors ORDER BY author_id;

COMMIT;
