# Beaver Library Management System
# Team 33 - Nicholas Guenthner and Jespyn Gaudet
# CS340 Project Step 5 FINAL
#
# This class handles the database connection and SQL queries.
# It allows reading from all six tables, resetting the database,
# and adding, updating, or deleting records in BookAuthors.
#
# AI assistance: ChatGPT (OpenAI), November 2026, December 2026.
# Used to help draft and improve the Python database interface
# and convert CUD operations to stored procedure calls. Also
# used to help integrate Checkout Reports feature.

import mysql.connector


class LibraryQueries:

    def __init__(self, host, user, password, database):
        # Connect to our MySQL database
        self.connection = mysql.connector.connect(
            host=host,
            user=user,
            password=password,
            database=database
        )

        self.cursor = self.connection.cursor(dictionary=True)

    # Reset the database and restore all original sample data
    def reset_database(self):
        self.cursor.execute("CALL sp_reset_library()")
        self.connection.commit()
        return True

    # Get all books
    def get_all_books(self):
        self.cursor.execute(
            "SELECT * FROM Books ORDER BY BookID"
        )
        return self.cursor.fetchall()

    # Get all authors
    def get_all_authors(self):
        self.cursor.execute(
            "SELECT * FROM Authors ORDER BY AuthorID"
        )
        return self.cursor.fetchall()

    # Get all customers
    def get_all_customers(self):
        self.cursor.execute(
            "SELECT * FROM Customers ORDER BY CustomerID"
        )
        return self.cursor.fetchall()

    # Get all copies
    def get_all_copies(self):
        self.cursor.execute(
            "SELECT * FROM Copies ORDER BY CopyID"
        )
        return self.cursor.fetchall()

    # Get all checkouts
    def get_all_checkouts(self):
        self.cursor.execute(
            "SELECT * FROM Checkouts ORDER BY CheckoutID"
        )
        return self.cursor.fetchall()

    # Get all book-author relationships
    def get_all_book_authors(self):
        self.cursor.execute(
            "SELECT * FROM BookAuthors ORDER BY BookAuthorID"
        )
        return self.cursor.fetchall()

    # Get book titles with their authors' names
    def get_books_with_authors(self):
        query = """
            SELECT
                b.Title,
                a.FirstName,
                a.LastName
            FROM BookAuthors ba
            JOIN Books b ON ba.BookID = b.BookID
            JOIN Authors a ON ba.AuthorID = a.AuthorID
            ORDER BY b.Title, a.LastName, a.FirstName
        """
        self.cursor.execute(query)
        return self.cursor.fetchall()

    # Get checkout details and calculate return status using the current date.
    def get_checkout_report(self, outstanding_only=False):
        query = """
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
        """
        # Optionally exclude returned books.
        if outstanding_only:
            query += " WHERE ch.ReturnDate IS NULL"
        query += " ORDER BY ch.DueDate ASC"
        self.cursor.execute(query)
        return self.cursor.fetchall()

    # Add a new relationship between a book and author
    def add_book_author(self, book_id, author_id):
        self.cursor.execute(
            "CALL sp_add_book_author(%s, %s, @new_id)",
            (book_id, author_id)
        )
        self.cursor.execute("SELECT @new_id AS new_id")
        result = self.cursor.fetchone()
        self.connection.commit()
        return result["new_id"]

    # Update an existing book-author relationship
    def update_book_author(self, record_id, book_id, author_id):
        self.cursor.execute(
            "CALL sp_update_book_author(%s, %s, %s, @updated)",
            (record_id, book_id, author_id)
        )
        self.cursor.execute("SELECT @updated AS rows_updated")
        result = self.cursor.fetchone()
        self.connection.commit()
        return result["rows_updated"]

    # Delete a book-author relationship
    def delete_book_author(self, record_id):
        self.cursor.execute(
            "CALL sp_delete_book_author(%s, @deleted)",
            (record_id,)
        )
        self.cursor.execute("SELECT @deleted AS rows_deleted")
        result = self.cursor.fetchone()
        self.connection.commit()
        return result["rows_deleted"]

    # Close the database connection when finished
    def close(self):
        self.cursor.close()
        self.connection.close()
