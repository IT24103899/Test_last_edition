-- Drop the table if it exists
DROP TABLE IF EXISTS book_manager_table;

-- Create the book_manager_table
CREATE TABLE book_manager_table (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    original_booking_id INT NOT NULL,
    username VARCHAR(100) NOT NULL,
    bus_id VARCHAR(50) NOT NULL,
    seat_numbers VARCHAR(100),
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    travel_date DATE NOT NULL,
    status VARCHAR(50) DEFAULT 'PENDING',
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (original_booking_id) REFERENCES booked(booking_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert data from booked table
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