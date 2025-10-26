-- Check if tables exist
SHOW TABLES;

-- Check structure of booked table
DESCRIBE booked;

-- Check structure of book_manager_table
DESCRIBE book_manager_table;

-- Check data in booked table
SELECT COUNT(*) as booked_count FROM booked;

-- Check data in book_manager_table
SELECT COUNT(*) as manager_count FROM book_manager_table;

-- Show sample data from both tables
SELECT * FROM booked LIMIT 5;
SELECT * FROM book_manager_table LIMIT 5;