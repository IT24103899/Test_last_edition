USE bus_management;

-- Check current bus IDs
SELECT bus_id, bus_number, bus_name FROM buses;

-- Check what bus_id is being sent in bookings
SELECT DISTINCT bus_id FROM booked;

-- If there's a mismatch, let's temporarily disable foreign key constraint
SET FOREIGN_KEY_CHECKS = 0;

-- Update any existing bookings with invalid bus_id to use valid ones
UPDATE booked SET bus_id = 'SL-001' WHERE bus_id NOT IN (SELECT bus_id FROM buses);

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;

-- Show the current state
SELECT 'Current Buses:' as Info;
SELECT bus_id, bus_name FROM buses;

SELECT 'Current Bookings:' as Info;
SELECT booking_id, username, bus_id, route FROM booked;