-- First, let's see what we have in the booked table
SELECT * FROM booked;

-- Then insert only the basic matching columns
INSERT INTO book_manager_table 
(booking_id, original_booking_id, username, bus_id, seat_numbers, booking_date, travel_date, status)
SELECT 
    booking_id,
    booking_id as original_booking_id,
    username,
    bus_id,
    seat_numbers,
    booking_date,
    travel_date,
    status
FROM booked;