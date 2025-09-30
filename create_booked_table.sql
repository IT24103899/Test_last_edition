USE bus_management;

CREATE TABLE IF NOT EXISTS booked (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    bus_id VARCHAR(50) NOT NULL,
    route VARCHAR(200) NOT NULL,
    travel_date DATE NOT NULL,
    passengers INT NOT NULL,
    seat_numbers VARCHAR(100),
    contact VARCHAR(20) NOT NULL,
    total_fare DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'CONFIRMED',
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample booking data
INSERT INTO booked (username, bus_id, route, travel_date, passengers, seat_numbers, contact, total_fare, status) VALUES
('john_doe', '1', 'New York - Boston', '2024-01-15', 2, 'A1,A2', '1234567890', 150.00, 'CONFIRMED'),
('jane_smith', '2', 'Los Angeles - San Francisco', '2024-01-16', 1, 'B5', '0987654321', 75.50, 'CONFIRMED');