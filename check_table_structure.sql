-- Check table structure
USE bus_management;
DESCRIBE users;

-- Check if table exists and has data
SELECT COUNT(*) as total_users FROM users;

-- Show sample data
SELECT * FROM users LIMIT 3;