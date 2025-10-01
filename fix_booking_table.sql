-- Create new booked2 table with all required columns
USE bus_management;

-- Create booked2 table
CREATE TABLE booked2 (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    bus_id VARCHAR(20) NOT NULL,
    route VARCHAR(200) NOT NULL,
    travel_date DATE NOT NULL,
    passengers INT NOT NULL,
    seat_numbers VARCHAR(100),
    contact VARCHAR(20) NOT NULL,
    total_fare DECIMAL(10,2) NOT NULL,
    base_fare DECIMAL(10,2) DEFAULT 0.00,
    taxes DECIMAL(10,2) DEFAULT 0.00,
    service_fee DECIMAL(10,2) DEFAULT 0.00,
    status VARCHAR(20) DEFAULT 'CONFIRMED',
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Verify the table structure
DESCRIBE booked2;
select * from b