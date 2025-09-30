USE bus_management;

-- Create routes table
CREATE TABLE IF NOT EXISTS routes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    route_name VARCHAR(200) NOT NULL,
    from_city VARCHAR(100) NOT NULL,
    to_city VARCHAR(100) NOT NULL,
    distance_km INT NOT NULL,
    duration_hours DECIMAL(3,1) NOT NULL,
    base_fare DECIMAL(8,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert Sri Lankan routes
INSERT INTO routes (route_name, from_city, to_city, distance_km, duration_hours, base_fare, status) VALUES
('Colombo - Kandy', 'Colombo', 'Kandy', 115, 3.5, 350.00, 'Active'),
('Colombo - Galle', 'Colombo', 'Galle', 119, 2.5, 280.00, 'Active'),
('Kandy - Nuwara Eliya', 'Kandy', 'Nuwara Eliya', 77, 2.0, 200.00, 'Active'),
('Colombo - Jaffna', 'Colombo', 'Jaffna', 396, 8.0, 950.00, 'Active'),
('Colombo - Matara', 'Colombo', 'Matara', 160, 3.0, 420.00, 'Active'),
('Kandy - Badulla', 'Kandy', 'Badulla', 129, 4.0, 320.00, 'Active'),
('Colombo - Trincomalee', 'Colombo', 'Trincomalee', 257, 5.5, 650.00, 'Active'),
('Colombo - Negombo', 'Colombo', 'Negombo', 37, 1.0, 120.00, 'Active'),
('Colombo - Ella', 'Colombo', 'Ella', 200, 5.0, 500.00, 'Active'),
('Colombo - Hambantota', 'Colombo', 'Hambantota', 237, 4.5, 580.00, 'Active'),
('Colombo - Anuradhapura', 'Colombo', 'Anuradhapura', 205, 4.0, 480.00, 'Active');