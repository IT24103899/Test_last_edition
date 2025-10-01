-- Debug script to check database state
USE bus_management;

-- Check if tables exist
SHOW TABLES;

-- Check users table
SELECT 'USERS TABLE:' as info;
SELECT username, role FROM users;

-- Check buses table  
SELECT 'BUSES TABLE:' as info;
SELECT bus_id, model, status FROM buses;

-- Check booked table structure
SELECT 'BOOKED TABLE STRUCTURE:' as info;
DESCRIBE booked;

-- Check existing bookings
SELECT 'EXISTING BOOKINGS:' as info;
SELECT booking_id, username, bus_id, route, travel_date, status, booking_date FROM booked ORDER BY booking_date DESC;

-- Check foreign key constraints
SELECT 'FOREIGN KEY CONSTRAINTS:' as info;
SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE 
WHERE REFERENCED_TABLE_SCHEMA = 'bus_management' 
AND TABLE_NAME = 'booked';