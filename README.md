# BookSphere Online Bookstore Database

A relational database I designed and built for a fictional online bookstore, BookSphere, in my Introduction to Data Analytics course (DBMS 110) at Ivy Tech Community College, Fall 2026.

## What's here

| File | What it is |
|------|------------|
| `booksphere.sql` | Oracle SQL script that drops, creates and fills 9 tables, then runs 7 example queries |
| `booksphere_inventory.json` | Book inventory exported as JSON (semi-structured data) |
| `booksphere_inventory.xml` | The same inventory as XML |
| `booksphere-erd.png` | Entity relationship diagram (ERD) for the bookstore |

## How the database is designed

- **9 tables:** categories, authors, customers, shipping_methods, books, book_authors, orders, order_items and reviews.
- **Normalized** so each fact is stored once. Two bridge tables (`book_authors` and `order_items`) handle the many-to-many relationships between books and authors, and between orders and books.
- **Data rules built in:** primary and foreign keys, `UNIQUE` emails and ISBNs, `CHECK` constraints (prices can't be negative, ratings must be 1 to 5) and sensible defaults.
- I started from an entity relationship diagram (ERD), converted it to tables and applied normalization before writing any SQL.

## Entity relationship diagram

The full ERD I designed first, before building the tables:

![BookSphere ERD](booksphere-erd.png)

## Example queries

1. All books by a specific author (three-table join through the bridge table)
2. A customer's full order history, using a `LEFT JOIN` so orders with no items still show
3. All reviews for a book, with reviewer names
4. Every book with its category name
5. All orders with shipping method and tracking number, using `NVL` for orders not shipped yet
6. Updating the cost of a shipping method, with before and after checks
7. Deleting authors who have no books, using `NOT EXISTS`

## How to run it

Paste `booksphere.sql` into Oracle APEX (SQL Workshop > SQL Scripts) or any Oracle database and run it. The first run will say the tables don't exist yet when it tries to drop them. That's expected.

## Skills shown

SQL (DDL and DML), relational design, normalization, joins, constraints, JSON and XML.

---
Chelsea Gallagher · Software Development student, Ivy Tech Community College
