-- Copy data from booked table to book_manager_table
INSERT INTO book_manager_table (booking_id, username, bus_id, seat_numbers, booking_date, travel_date, status)
SELECT booking_id, username, bus_id, seat_numbers, booking_date, travel_date, status 
FROM booked;