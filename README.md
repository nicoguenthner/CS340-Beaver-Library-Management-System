# Beaver Library Management System

A relational database and Python console application developed for CS 340: Introduction to Databases at Oregon State University.

The system manages books, authors, physical copies, customers, and checkout records using MySQL. It demonstrates relational database design, application-tier queries, stored procedures, and checkout reporting.

## Key Features

- Read operations for all six database tables.
- Create, update, and delete operations for book-author relationships through stored procedures.
- Many-to-many book-author relationships with a dedicated intersection table.
- Checkout reports with borrower names, book titles, due dates, return status, and overdue detection.
- Filtering for outstanding checkouts and sorting by due date.
- Database reset procedure and record-by-record verification of restored sample data.
- Menu-driven Python console demonstration.

## Database Design

The six tables are Books, Authors, Customers, Copies, Checkouts, and BookAuthors. Foreign keys maintain relationships, while unique constraints prevent duplicate ISBNs, customer emails, and book-author pairs.

### Entity-Relationship Diagram

![Entity-relationship diagram](docs/erd.png)

### Relational Schema

![MySQL schema diagram](docs/schema.png)

## Repository Structure

| File | Purpose |
| --- | --- |
| `DDL.sql` | Creates the database, tables, and sample records. |
| `DML.sql` | SQL read queries and checkout reports. |
| `PLSQL.sql` | Reset and book-author stored procedures. |
| `library_queries.py` | Python database connection and query methods. |
| `test_library.py` | Interactive console and demonstration tests. |
| `CLI_OUT.txt` | Recorded application output. |
| `requirements.txt` | Python dependency. |
| `docs/` | Database diagrams. |

## Installation and Setup

Requirements: Python 3, MySQL Server, and optionally MySQL Workbench.

Install the Python dependency from the repository directory:

```bash
python -m pip install -r requirements.txt
```

1. Start MySQL Server and connect using MySQL Workbench or the MySQL command-line client.
2. Execute `DDL.sql` in full to create the `beaverlibrary` database and populate the sample data.
3. Execute `PLSQL.sql` in full to install the four stored procedures.
4. Optionally review `DML.sql` for the SQL read queries. Procedure output variables may be null before the corresponding procedures are called.

**Warning:** The setup script and reset procedure replace existing data in the six project tables. Use a dedicated test database and an account with the required table and procedure permissions.

## Running the Application

```bash
python test_library.py
```

Enter your MySQL password when prompted. The demonstration defaults to `localhost`, user `root`, database `beaverlibrary`, and port 3306. Change the connection settings in `test_library.py` as needed; for a different port, update the connection in `library_queries.py`. The password is not stored in the source code.

The console provides five options:

```text
1. Run complete demonstration (resets sample data)
2. Display all checkouts
3. Display outstanding checkouts
4. RESET database (replaces all existing project data)
5. Exit
```

## Application Demonstration

The complete demonstration reads all tables, checks both checkout reports, creates, updates, and deletes a temporary book-author relationship, and verifies that RESET restores the original records.

See [recorded terminal output](CLI_OUT.txt) for the team's test run. Checkout status depends on the current MySQL server date.

## Scope and Limitations

This is an educational console application, not a production library interface. Read operations cover all tables, while create, update, and delete operations are demonstrated on BookAuthors only. Reset is intended for testing and replaces project data.

## Contributors

- Nicholas Guenthner
- Jespyn Gaudet

Oregon State University | CS 340 | Fall 2026

## Originality and AI Assistance

This project was completed by Nicholas Guenthner and Jespyn Gaudet. ChatGPT was used to generate and revise portions of our SQL, Python code, and project documentation. The final files were adapted from our earlier project steps with AI assistance and tested by our team.

**Source:** ChatGPT (OpenAI), https://chatgpt.com/  
**Dates:** November 2026 and December 2026.

AI assistance and example prompt summaries included:

- DDL.sql and PLSQL.sql – Convert the schema and sample data into a RESET procedure, separate the standalone DDL from RESET, and create the BookAuthors stored procedures.
- DML.sql – Develop and organize SELECT queries and add the Checkout Report with overdue detection and filtering.
- library_queries.py – Replace direct CUD statements with stored procedure calls, and add the Checkout Report.
- test_library.py – Update the database tests, add report verification and a console menu, and verify RESET record by record.
- README and project documentation – Revise the documentation based on feedback and final project changes.
