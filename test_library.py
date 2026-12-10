# Beaver Library Management System
# Team 33 - Nicholas Guenthner and Jespyn Gaudet
# CS340 Project Step 5 FINAL
#
# This script tests the methods in library_queries.py.
# All database operations are executed through LibraryQueries.
# RESET and CUD operations use MySQL stored procedures.
#
# AI Assistance:
# ChatGPT (OpenAI), November 2026.
# Used to help organize the test script and add tests for
# stored procedures and database RESET. Also included Checkout Reports.

from getpass import getpass
from library_queries import LibraryQueries


# Display the records returned by a READ method
def display_records(title, records):
    print("\n" + "=" * 55)
    print(title)
    print("=" * 55)

    if not records:
        print("No records found.")
    else:
        for record in records:
            print(record)


# Verify the number of records in each table
def verify_sample_data(db):
    expected_counts = {
        "Books": 7,
        "Authors": 7,
        "Customers": 5,
        "Copies": 5,
        "Checkouts": 5,
        "BookAuthors": 8
    }

    actual_counts = {
        "Books": len(db.get_all_books()),
        "Authors": len(db.get_all_authors()),
        "Customers": len(db.get_all_customers()),
        "Copies": len(db.get_all_copies()),
        "Checkouts": len(db.get_all_checkouts()),
        "BookAuthors": len(db.get_all_book_authors())
    }

    print("\n" + "=" * 55)
    print("Verifying Original Sample Data")
    print("=" * 55)

    for table, expected in expected_counts.items():
        actual = actual_counts[table]
        status = "PASS" if actual == expected else "FAIL"

        print(
            f"{table}: {actual} records "
            f"(expected {expected}) - {status}"
        )

        if actual != expected:
            raise AssertionError(
                f"{table} has {actual} records, expected {expected}"
            )


# Capture all table contents to verify RESET restores actual records.
def snapshot(db):
    return (db.get_all_books(), db.get_all_authors(),
            db.get_all_customers(), db.get_all_copies(),
            db.get_all_checkouts(), db.get_all_book_authors())


def verify_checkout_reports(db):
    all_rows = db.get_checkout_report()
    outstanding = db.get_checkout_report(outstanding_only=True)
    display_records("Step 5 Enhancement - Complete Checkout Report", all_rows)
    display_records("Step 5 Enhancement - Outstanding Checkout Report", outstanding)
    if len(all_rows) != 5 or len(outstanding) != 3:
        raise AssertionError("Unexpected checkout report counts")
    if outstanding != [row for row in all_rows if row["ReturnDate"] is None]:
        raise AssertionError("Outstanding report filter failed")
    for row in all_rows:
        if (row["ReturnStatus"] == "Returned") != (row["ReturnDate"] is not None):
            raise AssertionError("Return status does not match return date")
    if [row["DueDate"] for row in all_rows] != sorted(row["DueDate"] for row in all_rows):
        raise AssertionError("Checkout report sorting failed")
    print("Checkout report counts, filtering, return status and sorting: PASS")


def run_full_demo(db):
    # -------------------------------------------------
    # RESET Operation
    # -------------------------------------------------

    print("\n" + "=" * 55)
    print("Testing Database RESET")
    print("=" * 55)

    print("\nCalling sp_reset_library...")
    db.reset_database()
    print("RESET procedure executed successfully.")

    # Verify the original sample data was restored
    verify_sample_data(db)
    original_data = snapshot(db)

    # -------------------------------------------------
    # READ Operations
    # -------------------------------------------------

    display_records("READ Operation - Books", db.get_all_books())
    display_records("READ Operation - Authors", db.get_all_authors())
    display_records("READ Operation - Customers", db.get_all_customers())
    display_records("READ Operation - Copies", db.get_all_copies())
    display_records("READ Operation - Checkouts", db.get_all_checkouts())
    display_records("READ Operation - BookAuthors", db.get_all_book_authors())

    # Display book titles with their authors
    display_records(
        "Books with Authors (JOIN)",
        db.get_books_with_authors()
    )

    verify_checkout_reports(db)

    # -------------------------------------------------
    # CREATE, UPDATE, DELETE Operations
    # -------------------------------------------------

    print("\n" + "=" * 55)
    print("Testing BookAuthors CREATE, UPDATE, DELETE")
    print("=" * 55)

    display_records(
        "BookAuthors Before Changes",
        db.get_all_book_authors()
    )

    # CREATE: Add a temporary relationship
    print("\nCREATE: Adding BookID 5 with AuthorID 1")
    new_id = db.add_book_author(5, 1)
    print("Created BookAuthorID:", new_id)

    if new_id is None:
        raise AssertionError("CREATE did not return a record ID")

    display_records(
        "BookAuthors After CREATE",
        db.get_all_book_authors()
    )

    # UPDATE: Change the temporary relationship
    print("\nUPDATE: Changing AuthorID from 1 to 2")
    rows_updated = db.update_book_author(new_id, 5, 2)
    print("Rows updated:", rows_updated)

    if rows_updated != 1:
        raise AssertionError("UPDATE did not affect one row")

    display_records(
        "BookAuthors After UPDATE",
        db.get_all_book_authors()
    )

    # DELETE: Remove the temporary relationship
    print("\nDELETE: Removing the temporary relationship")
    rows_deleted = db.delete_book_author(new_id)
    print("Rows deleted:", rows_deleted)

    if rows_deleted != 1:
        raise AssertionError("DELETE did not affect one row")

    display_records(
        "BookAuthors After DELETE",
        db.get_all_book_authors()
    )

    # -------------------------------------------------
    # Final RESET Verification
    # -------------------------------------------------

    print("\n" + "=" * 55)
    print("Testing Final Database RESET")
    print("=" * 55)

    # Add a temporary record to prove RESET removes changes
    print("\nCREATE: Adding temporary relationship before RESET")
    temp_id = db.add_book_author(5, 1)
    print("Temporary BookAuthorID:", temp_id)

    count_before = len(db.get_all_book_authors())
    print("BookAuthors count before RESET:", count_before)

    if count_before != 9:
        raise AssertionError(
            "Expected 9 BookAuthors records before RESET"
        )

    print("\nCalling RESET again...")
    db.reset_database()

    count_after = len(db.get_all_book_authors())
    print("BookAuthors count after RESET:", count_after)

    if count_after != 8:
        raise AssertionError(
            "RESET did not restore the original BookAuthors count"
        )

    # Confirm all six tables contain the original data
    verify_sample_data(db)
    if snapshot(db) != original_data:
        raise AssertionError("RESET did not restore original records")
    print("RESET record-by-record comparison: PASS")

    print("\n" + "=" * 55)
    print("All database operations completed successfully.")
    print("=" * 55)



def main():
    print("Beaver Library Management System")
    print("CS340 - Project Step 5 FINAL")
    print("Team 33\n")

    # Get the MySQL password without displaying it
    password = getpass("Enter your MySQL password: ")

    db = None

    try:
        # Connect to the local database
        db = LibraryQueries(
            host="localhost",
            user="root",
            password=password,
            database="beaverlibrary"
        )

        print("\nSuccessfully connected to the database.")

        while True:
            print("\n1. Run complete demonstration (resets sample data)")
            print("2. Display all checkouts")
            print("3. Display outstanding checkouts")
            print("4. RESET database (replaces all existing project data)")
            print("5. Exit")
            choice = input("Select an option: ").strip()
            if choice == "1":
                run_full_demo(db)
            elif choice == "2":
                display_records("Complete Checkout Report", db.get_checkout_report())
            elif choice == "3":
                display_records("Outstanding Checkout Report", db.get_checkout_report(True))
            elif choice == "4":
                db.reset_database()
                verify_sample_data(db)
                print("RESET procedure executed successfully.")
            elif choice == "5":
                break
            else:
                print("Invalid option. Please select 1-5.")

    except Exception as error:
        print("\nAn error occurred:", error)
        raise

    finally:
        # Always close the database connection
        if db is not None:
            db.close()
            print("\nDatabase connection closed.")


if __name__ == "__main__":
    main()
