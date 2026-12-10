-- Beaver Library Management System
-- Team 33, Nicholas Guenthner & Jespyn Gaudet
-- CS340 Project Step 5 FINAL

USE beaverlibrary;

DROP PROCEDURE IF EXISTS sp_reset_library;
DROP PROCEDURE IF EXISTS sp_add_book_author;
DROP PROCEDURE IF EXISTS sp_update_book_author;
DROP PROCEDURE IF EXISTS sp_delete_book_author;

DELIMITER //

-- RESET: Recreate all six tables and restore the original sample data.
-- Tables are dropped in dependency order; foreign key checks remain enabled.
CREATE PROCEDURE sp_reset_library()
BEGIN
    -- Remove existing tables
    DROP TABLE IF EXISTS Checkouts;
    DROP TABLE IF EXISTS BookAuthors;
    DROP TABLE IF EXISTS Copies;
    DROP TABLE IF EXISTS Customers;
    DROP TABLE IF EXISTS Authors;
    DROP TABLE IF EXISTS Books;

    -- Books table
    CREATE TABLE Books (
        BookID INT NOT NULL AUTO_INCREMENT,
        Title VARCHAR(255) NOT NULL,
        Genre VARCHAR(50) NOT NULL,
        ISBN VARCHAR(13) UNIQUE,
        PRIMARY KEY (BookID)
    ) ENGINE=InnoDB;

    -- Customers table
    CREATE TABLE Customers (
        CustomerID INT NOT NULL AUTO_INCREMENT,
        FirstName VARCHAR(100) NOT NULL,
        LastName VARCHAR(100) NOT NULL,
        Email VARCHAR(255) NOT NULL UNIQUE,
        Phone VARCHAR(20),
        PRIMARY KEY (CustomerID)
    ) ENGINE=InnoDB;

    -- Authors table
    CREATE TABLE Authors (
        AuthorID INT NOT NULL AUTO_INCREMENT,
        FirstName VARCHAR(100) NOT NULL,
        LastName VARCHAR(100) NOT NULL,
        PRIMARY KEY (AuthorID)
    ) ENGINE=InnoDB;

    -- Copies table
    CREATE TABLE Copies (
        CopyID INT NOT NULL AUTO_INCREMENT,
        BookID INT NOT NULL,
        `Condition` VARCHAR(50),
        PRIMARY KEY (CopyID),
        FOREIGN KEY (BookID) REFERENCES Books(BookID)
            ON DELETE RESTRICT
            ON UPDATE CASCADE
    ) ENGINE=InnoDB;

    -- Checkouts table
    CREATE TABLE Checkouts (
        CheckoutID INT NOT NULL AUTO_INCREMENT,
        CustomerID INT NOT NULL,
        CopyID INT NOT NULL,
        CheckoutDate DATE NOT NULL,
        DueDate DATE NOT NULL,
        ReturnDate DATE NULL,
        PRIMARY KEY (CheckoutID),
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
            ON DELETE RESTRICT
            ON UPDATE CASCADE,
        FOREIGN KEY (CopyID) REFERENCES Copies(CopyID)
            ON DELETE RESTRICT
            ON UPDATE CASCADE
    ) ENGINE=InnoDB;

    -- BookAuthors intersection table
    CREATE TABLE BookAuthors (
        BookAuthorID INT NOT NULL AUTO_INCREMENT,
        BookID INT NOT NULL,
        AuthorID INT NOT NULL,
        PRIMARY KEY (BookAuthorID),
        UNIQUE (BookID, AuthorID),
        FOREIGN KEY (BookID) REFERENCES Books(BookID)
            ON DELETE CASCADE
            ON UPDATE CASCADE,
        FOREIGN KEY (AuthorID) REFERENCES Authors(AuthorID)
            ON DELETE CASCADE
            ON UPDATE CASCADE
    ) ENGINE=InnoDB;

    -- Sample data for Books
    INSERT INTO Books (BookID, Title, Genre, ISBN)
    VALUES
    (1, 'Hamlet', 'Tragedy', '9780743477123'),
    (2, 'The Shining', 'Horror', '9780307743657'),
    (3, '1984', 'Dystopian Fiction', '9780451524935'),
    (4, 'Pride and Prejudice', 'Romance', '9780141439518'),
    (5, 'The Promise', 'Romance', NULL),
    (6, 'Good Omens', 'Fantasy', NULL),
    (7, 'Misery', 'Horror', NULL);

    -- Sample data for Authors
    INSERT INTO Authors (AuthorID, FirstName, LastName)
    VALUES
    (1, 'William', 'Shakespeare'),
    (2, 'Stephen', 'King'),
    (3, 'George', 'Orwell'),
    (4, 'Jane', 'Austen'),
    (5, 'Danielle', 'Steel'),
    (6, 'Neil', 'Gaiman'),
    (7, 'Terry', 'Pratchett');

    -- Sample data for Customers
    INSERT INTO Customers
    (CustomerID, FirstName, LastName, Email, Phone)
    VALUES
    (1, 'Tristan', 'Shelby',
     'tristan.shelby@example.com', '5415550101'),
    (2, 'Johnnie', 'Gilman',
     'johnnie.gilman@example.com', '5415550102'),
    (3, 'Caden', 'Humphreys',
     'caden.humphreys@example.com', '5415550103'),
    (4, 'James', 'Roth',
     'james.roth@example.com', '5415550104'),
    (5, 'Greyson', 'Mcwhorter',
     'greyson.mcwhorter@example.com', '5415550105');

    -- Sample data for Copies
    -- Subqueries retrieve BookID from the Books table
    INSERT INTO Copies (CopyID, BookID, `Condition`)
    VALUES
    (1, (SELECT BookID FROM Books
         WHERE ISBN = '9780743477123'), 'Good'),
    (2, (SELECT BookID FROM Books
         WHERE ISBN = '9780307743657'), 'New'),
    (3, (SELECT BookID FROM Books
         WHERE ISBN = '9780451524935'), 'Good'),
    (4, (SELECT BookID FROM Books
         WHERE ISBN = '9780451524935'), 'Fair'),
    (5, (SELECT BookID FROM Books
         WHERE ISBN = '9780141439518'), 'Good');

    -- Sample data for BookAuthors
    -- Subqueries retrieve IDs from Books and Authors
    INSERT INTO BookAuthors (BookID, AuthorID)
    VALUES
    ((SELECT BookID FROM Books WHERE Title = 'Hamlet'),
     (SELECT AuthorID FROM Authors
      WHERE FirstName = 'William' AND LastName = 'Shakespeare')),

    ((SELECT BookID FROM Books WHERE Title = 'The Shining'),
     (SELECT AuthorID FROM Authors
      WHERE FirstName = 'Stephen' AND LastName = 'King')),

    ((SELECT BookID FROM Books WHERE Title = '1984'),
     (SELECT AuthorID FROM Authors
      WHERE FirstName = 'George' AND LastName = 'Orwell')),

    ((SELECT BookID FROM Books WHERE Title = 'Pride and Prejudice'),
     (SELECT AuthorID FROM Authors
      WHERE FirstName = 'Jane' AND LastName = 'Austen')),

    ((SELECT BookID FROM Books WHERE Title = 'The Promise'),
     (SELECT AuthorID FROM Authors
      WHERE FirstName = 'Danielle' AND LastName = 'Steel')),

    ((SELECT BookID FROM Books WHERE Title = 'Good Omens'),
     (SELECT AuthorID FROM Authors
      WHERE FirstName = 'Neil' AND LastName = 'Gaiman')),

    ((SELECT BookID FROM Books WHERE Title = 'Good Omens'),
     (SELECT AuthorID FROM Authors
      WHERE FirstName = 'Terry' AND LastName = 'Pratchett')),

    ((SELECT BookID FROM Books WHERE Title = 'Misery'),
     (SELECT AuthorID FROM Authors
      WHERE FirstName = 'Stephen' AND LastName = 'King'));

    -- Sample data for Checkouts
    -- Subqueries retrieve customer and copy IDs
    INSERT INTO Checkouts
    (CustomerID, CopyID, CheckoutDate, DueDate, ReturnDate)
    VALUES
    ((SELECT CustomerID FROM Customers
      WHERE Email = 'tristan.shelby@example.com'),
     (SELECT CopyID FROM Copies WHERE CopyID = 1),
     '2026-10-01', '2026-10-15', '2026-10-14'),

    ((SELECT CustomerID FROM Customers
      WHERE Email = 'johnnie.gilman@example.com'),
     (SELECT CopyID FROM Copies WHERE CopyID = 2),
     '2026-10-05', '2026-10-19', '2026-10-18'),

    ((SELECT CustomerID FROM Customers
      WHERE Email = 'caden.humphreys@example.com'),
     (SELECT CopyID FROM Copies WHERE CopyID = 3),
     '2026-10-10', '2026-10-24', NULL),

    ((SELECT CustomerID FROM Customers
      WHERE Email = 'james.roth@example.com'),
     (SELECT CopyID FROM Copies WHERE CopyID = 4),
     '2026-10-15', '2026-10-29', NULL),

    ((SELECT CustomerID FROM Customers
      WHERE Email = 'tristan.shelby@example.com'),
     (SELECT CopyID FROM Copies WHERE CopyID = 5),
     '2026-10-18', '2026-11-01', NULL);

    COMMIT;
END //

-- CREATE: Add a relationship between a book and author
CREATE PROCEDURE sp_add_book_author(
    IN p_book_id INT,
    IN p_author_id INT,
    OUT p_new_id INT
)
BEGIN
    INSERT INTO BookAuthors (BookID, AuthorID)
    VALUES (p_book_id, p_author_id);

    SET p_new_id = LAST_INSERT_ID();
END //

-- UPDATE: Change an existing book-author relationship
CREATE PROCEDURE sp_update_book_author(
    IN p_record_id INT,
    IN p_book_id INT,
    IN p_author_id INT,
    OUT p_rows_affected INT
)
BEGIN
    UPDATE BookAuthors
    SET BookID = p_book_id,
        AuthorID = p_author_id
    WHERE BookAuthorID = p_record_id;

    SET p_rows_affected = ROW_COUNT();
END //

-- DELETE: Remove a book-author relationship
CREATE PROCEDURE sp_delete_book_author(
    IN p_record_id INT,
    OUT p_rows_affected INT
)
BEGIN
    DELETE FROM BookAuthors
    WHERE BookAuthorID = p_record_id;

    SET p_rows_affected = ROW_COUNT();
END //

DELIMITER ;
