-- Beaver Library Management System
-- Team 33 - Nicholas Guenthner and Jespyn Gaudet
-- CS340 Project Step 5 FINAL
--
-- SQL READ queries used by the Python application.
-- CREATE, UPDATE, DELETE and RESET are implemented in PLSQL.sql.
--
-- AI Assistance:
-- ChatGPT (OpenAI), November 2026, December 2026
-- Used to help organize and improve SQL queries for the project, along with implement checkout report.

USE beaverlibrary;

-- Get all books ordered by BookID
SELECT *
FROM Books
ORDER BY BookID;

-- Get all authors ordered by AuthorID
SELECT *
FROM Authors
ORDER BY AuthorID;

-- Get all customers ordered by CustomerID
SELECT *
FROM Customers
ORDER BY CustomerID;

-- Get all copies ordered by CopyID
SELECT *
FROM Copies
ORDER BY CopyID;

-- Get all checkouts ordered by CheckoutID
SELECT *
FROM Checkouts
ORDER BY CheckoutID;

-- Get all book-author relationships ordered by BookAuthorID
SELECT *
FROM BookAuthors
ORDER BY BookAuthorID;

-- Get book titles and their corresponding authors
SELECT
    b.Title,
    a.FirstName,
    a.LastName
FROM BookAuthors ba
JOIN Books b ON ba.BookID = b.BookID
JOIN Authors a ON ba.AuthorID = a.AuthorID
ORDER BY b.Title, a.LastName, a.FirstName;

-- Checkout Report: display all checkouts, sorted by due date.
SELECT
    ch.CheckoutID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    b.Title AS BookTitle,
    ch.CheckoutDate,
    ch.DueDate,
    ch.ReturnDate,
    CASE
        WHEN ch.ReturnDate IS NOT NULL THEN 'Returned'
        WHEN ch.DueDate < CURDATE() THEN 'Overdue'
        ELSE 'Checked Out'
    END AS ReturnStatus
FROM Checkouts ch
JOIN Customers c ON ch.CustomerID = c.CustomerID
JOIN Copies cp ON ch.CopyID = cp.CopyID
JOIN Books b ON cp.BookID = b.BookID
ORDER BY ch.DueDate ASC;

-- Checkout Report: display only outstanding checkouts.
SELECT
    ch.CheckoutID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    b.Title AS BookTitle,
    ch.CheckoutDate,
    ch.DueDate,
    ch.ReturnDate,
    CASE
        WHEN ch.ReturnDate IS NOT NULL THEN 'Returned'
        WHEN ch.DueDate < CURDATE() THEN 'Overdue'
        ELSE 'Checked Out'
    END AS ReturnStatus
FROM Checkouts ch
JOIN Customers c ON ch.CustomerID = c.CustomerID
JOIN Copies cp ON ch.CopyID = cp.CopyID
JOIN Books b ON cp.BookID = b.BookID
WHERE ch.ReturnDate IS NULL
ORDER BY ch.DueDate ASC;

-- Retrieve BookAuthors procedure output parameters.
-- These variables are populated by the corresponding CALL in Python.
-- Without a preceding CALL, their values may be NULL or stale.
SELECT @new_id AS new_id;
SELECT @updated AS rows_updated;
SELECT @deleted AS rows_deleted;
