-- View all bookings
SELECT * FROM bus_management.booked ORDER BY booking_date DESC;

-- View recent bookings (last 10)
SELECT booking_id, username, bus_id, route, travel_date, passengers, total_fare, status 
FROM bus_management.booked 
ORDER BY booking_date DESC 
LIMIT 10;

-- View bookings by status
SELECT * FROM bus_management.booked WHERE status = 'CONFIRMED';

-- View bookings for a specific user
SELECT * FROM bus_management.booked WHERE username = 'your_username';

-- Count total bookings
SELECT COUNT(*) as total_bookings FROM bus_management.booked;