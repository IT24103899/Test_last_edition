-- =====================================================
-- COMPLETE BUS MANAGEMENT DATABASE SETUP
-- =====================================================

CREATE DATABASE IF NOT EXISTS bus_management;
USE bus_management;

-- Disable foreign key checks temporarily
SET FOREIGN_KEY_CHECKS = 0;

-- Drop existing tables
DROP TABLE IF EXISTS feedback;
DROP TABLE IF EXISTS booked;
DROP TABLE IF EXISTS schedules;
DROP TABLE IF EXISTS routes;
DROP TABLE IF EXISTS buses;
DROP TABLE IF EXISTS users;

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================
-- 1. USERS TABLE
-- =====================================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15),
    role ENUM('admin', 'staff', 'passenger') DEFAULT 'passenger',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_role (role)
);

-- =====================================================
-- 2. BUSES TABLE
-- =====================================================
CREATE TABLE buses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_id VARCHAR(20) NOT NULL UNIQUE,
    bus_number VARCHAR(20) NOT NULL UNIQUE,
    bus_name VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    capacity INT NOT NULL DEFAULT 40,
    bus_type ENUM('AC', 'Non-AC', 'Sleeper', 'Semi-Sleeper', 'AC Sleeper', 'AC Semi Sleeper', 'Economy', 'Standard', 'Premium', 'Luxury') DEFAULT 'Non-AC',
    status ENUM('Available', 'Maintenance', 'Inactive') DEFAULT 'Available',
    route VARCHAR(200),
    driver_name VARCHAR(100),
    driver_phone VARCHAR(15),
    fare_per_seat DECIMAL(10,2) DEFAULT 1500.00,
    fare_per_km DECIMAL(10,2) DEFAULT 2.50,
    registration_number VARCHAR(20) UNIQUE,
    year_of_manufacture YEAR,
    last_maintenance_date DATE,
    next_maintenance_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_bus_id (bus_id),
    INDEX idx_bus_number (bus_number),
    INDEX idx_status (status),
    INDEX idx_bus_type (bus_type)
);

-- =====================================================
-- 3. ROUTES TABLE
-- =====================================================
CREATE TABLE routes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    route_name VARCHAR(200) NOT NULL UNIQUE,
    from_city VARCHAR(100) NOT NULL,
    to_city VARCHAR(100) NOT NULL,
    origin VARCHAR(100) NOT NULL,
    destination VARCHAR(100) NOT NULL,
    distance_km INT NOT NULL,
    duration_hours DECIMAL(3,1) NOT NULL,
    estimated_duration TIME,
    base_fare DECIMAL(10,2) NOT NULL,
    status ENUM('Active', 'Inactive') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_route_name (route_name),
    INDEX idx_from_city (from_city),
    INDEX idx_to_city (to_city),
    INDEX idx_status (status)
);

-- =====================================================
-- 4. SCHEDULES TABLE
-- =====================================================
CREATE TABLE schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    route VARCHAR(200) NOT NULL,
    departure_time TIME NOT NULL,
    arrival_time TIME NOT NULL,
    bus_id VARCHAR(20) NOT NULL,
    frequency ENUM('Daily', 'Weekdays', 'Weekends') DEFAULT 'Daily',
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id) ON DELETE CASCADE,
    
    INDEX idx_route (route),
    INDEX idx_bus_schedule (bus_id),
    INDEX idx_departure_time (departure_time)
);

-- =====================================================
-- 5. BOOKINGS TABLE
-- =====================================================
CREATE TABLE booked (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    bus_id VARCHAR(20) NOT NULL,
    route VARCHAR(200) NOT NULL,
    travel_date DATE NOT NULL,
    passengers INT NOT NULL CHECK (passengers > 0 AND passengers <= 10),
    seat_numbers VARCHAR(100),
    contact VARCHAR(20) NOT NULL,
    total_fare DECIMAL(10,2) NOT NULL,
    base_fare DECIMAL(10,2) DEFAULT 0.00,
    taxes DECIMAL(10,2) DEFAULT 0.00,
    service_fee DECIMAL(10,2) DEFAULT 0.00,
    status ENUM('CONFIRMED', 'PENDING', 'CANCELLED') DEFAULT 'CONFIRMED',
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (username) REFERENCES users(username) ON DELETE CASCADE,
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id) ON DELETE CASCADE,
    
    INDEX idx_username_booking (username),
    INDEX idx_bus_booking (bus_id),
    INDEX idx_travel_date (travel_date),
    INDEX idx_booking_status (status)
);

-- =====================================================
-- 6. FEEDBACK TABLE
-- =====================================================
CREATE TABLE feedback (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    booking_id INT,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    feedback_text TEXT,
    feedback_type ENUM('complaint', 'suggestion', 'compliment', 'service', 'general') DEFAULT 'general',
    status ENUM('pending', 'reviewed', 'resolved') DEFAULT 'pending',
    admin_response TEXT,
    response_date TIMESTAMP NULL,
    responded_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (booking_id) REFERENCES booked(booking_id) ON DELETE SET NULL,
    FOREIGN KEY (responded_by) REFERENCES users(id) ON DELETE SET NULL,
    
    INDEX idx_user_feedback (user_id),
    INDEX idx_feedback_status (status),
    INDEX idx_feedback_type (feedback_type)
);

-- =====================================================
-- INSERT SAMPLE DATA
-- =====================================================

-- Sample Users
INSERT INTO users (username, password, full_name, email, phone, role) VALUES
('BharanaM', 'bharana123', 'Bharana Mihijaya', 'bharana@email.com', '0771234567', 'admin'),
('admin', 'admin123', 'System Administrator', 'admin@busmanagement.com', '0771234568', 'admin'),
('staff1', 'staff123', 'John Staff', 'staff@busmanagement.com', '0771234569', 'staff'),
('passenger1', 'pass123', 'Jane Passenger', 'passenger@email.com', '0771234570', 'passenger'),
('user1', 'user123', 'Test User', 'user@test.com', '0771234571', 'passenger');

-- Sample Buses
INSERT INTO buses (bus_id, bus_number, bus_name, model, capacity, bus_type, status, route, driver_name, driver_phone, fare_per_seat, fare_per_km, registration_number, year_of_manufacture, last_maintenance_date, next_maintenance_date) VALUES
('SL-001', 'BUS001', 'Express Colombo', 'Volvo B7R Premium', 45, 'AC', 'Available', 'Colombo - Kandy', 'Kamal Silva', '0771234567', 1750.00, 25.00, 'CAB-1001', 2020, '2024-01-15', '2024-07-15'),
('SL-002', 'BUS002', 'Highway Express', 'Mercedes Travego', 40, 'AC Sleeper', 'Available', 'Colombo - Galle', 'Nimal Perera', '0772345678', 2000.00, 30.00, 'CAB-1002', 2021, '2024-02-01', '2024-08-01'),
('SL-003', 'BUS003', 'City Bus', 'Tata Marcopolo', 48, 'Non-AC', 'Available', 'Colombo - Jaffna', 'Sunil Fernando', '0773456789', 1200.00, 20.00, 'CAB-1003', 2019, '2024-01-20', '2024-07-20'),
('SL-004', 'BUS004', 'Luxury Coach', 'Ashok Leyland', 35, 'AC Semi Sleeper', 'Available', 'Kandy - Nuwara Eliya', 'Ravi Kumar', '0774567890', 800.00, 35.00, 'CAB-1004', 2022, '2024-02-10', '2024-08-10'),
('SL-005', 'BUS005', 'Budget Express', 'Eicher Skyline', 55, 'Non-AC', 'Available', 'Galle - Matara', 'Ajith Bandara', '0775678901', 600.00, 18.00, 'CAB-1005', 2018, '2023-12-15', '2024-06-15');

-- Sample Routes
INSERT INTO routes (route_name, from_city, to_city, origin, destination, distance_km, duration_hours, base_fare) VALUES
('Colombo - Kandy', 'Colombo', 'Kandy', 'Colombo', 'Kandy', 115, 3.5, 350.00),
('Colombo - Galle', 'Colombo', 'Galle', 'Colombo', 'Galle', 119, 2.5, 280.00),
('Kandy - Nuwara Eliya', 'Kandy', 'Nuwara Eliya', 'Kandy', 'Nuwara Eliya', 77, 2.0, 200.00),
('Colombo - Jaffna', 'Colombo', 'Jaffna', 'Colombo', 'Jaffna', 396, 8.0, 950.00),
('Colombo - Matara', 'Colombo', 'Matara', 'Colombo', 'Matara', 160, 3.0, 420.00),
('Galle - Matara', 'Galle', 'Matara', 'Galle', 'Matara', 41, 1.0, 120.00);

-- Sample Schedules
INSERT INTO schedules (route, departure_time, arrival_time, bus_id, frequency) VALUES
('Colombo - Kandy', '08:00:00', '11:30:00', 'SL-001', 'Daily'),
('Colombo - Galle', '09:30:00', '12:00:00', 'SL-002', 'Daily'),
('Colombo - Jaffna', '20:00:00', '04:00:00', 'SL-003', 'Daily'),
('Kandy - Nuwara Eliya', '07:00:00', '09:00:00', 'SL-004', 'Daily'),
('Galle - Matara', '10:00:00', '11:00:00', 'SL-005', 'Daily');

-- Sample Bookings
INSERT INTO booked (username, bus_id, route, travel_date, passengers, seat_numbers, contact, total_fare, base_fare, taxes, service_fee, status) VALUES
('passenger1', 'SL-001', 'Colombo - Kandy', '2024-12-25', 2, 'A1,A2', '0771234570', 3815.00, 3500.00, 315.00, 50.00, 'CONFIRMED'),
('user1', 'SL-002', 'Colombo - Galle', '2024-12-26', 1, 'B5', '0771234571', 2410.00, 2000.00, 360.00, 50.00, 'CONFIRMED');

-- Sample Feedback
INSERT INTO feedback (user_id, booking_id, rating, feedback_text, feedback_type, status) VALUES
(4, 1, 5, 'Excellent service! Very comfortable journey.', 'compliment', 'pending'),
(5, 2, 4, 'Good service but could improve punctuality.', 'suggestion', 'pending');

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================
SELECT 'Database setup complete!' as Status;

SELECT 'Table Counts:' as Info;
SELECT 
    'Users' as Table_Name, COUNT(*) as Records FROM users
UNION ALL
SELECT 'Buses', COUNT(*) FROM buses
UNION ALL
SELECT 'Routes', COUNT(*) FROM routes
UNION ALL
SELECT 'Schedules', COUNT(*) FROM schedules
UNION ALL
SELECT 'Bookings', COUNT(*) FROM booked
UNION ALL
SELECT 'Feedback', COUNT(*) FROM feedback;

SELECT 'Sample Data Check:' as Info;
SELECT username, role FROM users LIMIT 3;
SELECT bus_id, bus_name, bus_type FROM buses LIMIT 3;