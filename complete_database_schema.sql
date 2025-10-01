-- =====================================================
-- BUS MANAGEMENT SYSTEM - COMPLETE DATABASE SCHEMA
-- For Viva Presentation
-- =====================================================

-- Create database
CREATE DATABASE IF NOT EXISTS bus_management;
USE bus_management;

-- =====================================================
-- 1. USERS TABLE
-- =====================================================
DROP TABLE IF EXISTS users;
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
    
    -- Indexes for performance
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_role (role)
);

-- =====================================================
-- 2. BUSES TABLE
-- =====================================================
DROP TABLE IF EXISTS buses;
CREATE TABLE buses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_id VARCHAR(20) NOT NULL UNIQUE,
    model VARCHAR(100) NOT NULL,
    capacity INT NOT NULL DEFAULT 40,
    bus_type ENUM('Economy', 'Standard', 'Premium', 'Luxury') DEFAULT 'Standard',
    status ENUM('available', 'maintenance', 'inactive') DEFAULT 'available',
    route VARCHAR(200),
    fare_per_seat DECIMAL(10,2) DEFAULT 1500.00,
    last_maintenance DATE,
    next_maintenance DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_bus_id (bus_id),
    INDEX idx_status (status),
    INDEX idx_bus_type (bus_type)
);

-- =====================================================
-- 3. SCHEDULES TABLE
-- =====================================================
DROP TABLE IF EXISTS schedules;
CREATE TABLE schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    route VARCHAR(200) NOT NULL,
    departure_time TIME NOT NULL,
    arrival_time TIME NOT NULL,
    bus_id VARCHAR(20) NOT NULL,
    frequency ENUM('Daily', 'Weekdays', 'Weekends') DEFAULT 'Daily',
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key constraint
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id) ON DELETE CASCADE,
    
    -- Indexes
    INDEX idx_route (route),
    INDEX idx_bus_schedule (bus_id),
    INDEX idx_departure_time (departure_time)
);

-- =====================================================
-- 4. BOOKINGS TABLE (with fare breakdown)
-- =====================================================
DROP TABLE IF EXISTS booked;
CREATE TABLE booked (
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

-- =====================================================
-- 5. FEEDBACK TABLE
-- =====================================================
DROP TABLE IF EXISTS feedback;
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
    
    -- Foreign key constraints
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (booking_id) REFERENCES booked(booking_id) ON DELETE SET NULL,
    FOREIGN KEY (responded_by) REFERENCES users(id) ON DELETE SET NULL,
    
    -- Indexes
    INDEX idx_user_feedback (user_id),
    INDEX idx_feedback_status (status),
    INDEX idx_feedback_type (feedback_type),
    INDEX idx_rating (rating)
);

-- =====================================================
-- 6. ROUTES TABLE (Optional - for route management)
-- =====================================================
DROP TABLE IF EXISTS routes;
CREATE TABLE routes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    route_name VARCHAR(200) NOT NULL UNIQUE,
    origin VARCHAR(100) NOT NULL,
    destination VARCHAR(100) NOT NULL,
    distance_km DECIMAL(8,2),
    estimated_duration TIME,
    base_fare DECIMAL(10,2) DEFAULT 1500.00,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_route_name (route_name),
    INDEX idx_origin (origin),
    INDEX idx_destination (destination),
    INDEX idx_route_status (status)
);

-- =====================================================
-- 7. PAYMENTS TABLE (Optional - for payment tracking)
-- =====================================================
DROP TABLE IF EXISTS payments;
CREATE TABLE payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    payment_method ENUM('cash', 'card', 'online', 'wallet') DEFAULT 'online',
    payment_status ENUM('pending', 'completed', 'failed', 'refunded') DEFAULT 'pending',
    amount DECIMAL(10,2) NOT NULL,
    transaction_id VARCHAR(100),
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign key constraint
    FOREIGN KEY (booking_id) REFERENCES booked(booking_id) ON DELETE CASCADE,
    
    -- Indexes
    INDEX idx_booking_payment (booking_id),
    INDEX idx_payment_status (payment_status),
    INDEX idx_transaction_id (transaction_id)
);

-- =====================================================
-- INSERT SAMPLE DATA
-- =====================================================

-- Sample Users
INSERT INTO users (username, password, full_name, email, phone, role) VALUES
('admin', 'admin123', 'System Administrator', 'admin@busmanagement.com', '0771234567', 'admin'),
('staff1', 'staff123', 'John Staff', 'staff@busmanagement.com', '0771234568', 'staff'),
('passenger1', 'pass123', 'Jane Passenger', 'passenger@email.com', '0771234569', 'passenger'),
('passenger2', 'pass456', 'Mike Traveler', 'mike@email.com', '0771234570', 'passenger');

-- Sample Buses
INSERT INTO buses (bus_id, model, capacity, bus_type, status, route, fare_per_seat, last_maintenance, next_maintenance) VALUES
('SL-001', 'Volvo B7R Premium', 45, 'Premium', 'available', 'Colombo - Kandy', 1750.00, '2024-01-15', '2024-07-15'),
('SL-002', 'Mercedes Travego', 40, 'Luxury', 'available', 'Colombo - Galle', 2000.00, '2024-02-01', '2024-08-01'),
('SL-003', 'Tata Marcopolo', 48, 'Standard', 'available', 'Colombo - Jaffna', 1200.00, '2024-01-20', '2024-07-20'),
('SL-004', 'Ashok Leyland', 35, 'Economy', 'available', 'Kandy - Nuwara Eliya', 800.00, '2024-02-10', '2024-08-10');

-- Sample Routes
INSERT INTO routes (route_name, origin, destination, distance_km, estimated_duration, base_fare) VALUES
('Colombo - Kandy', 'Colombo', 'Kandy', 115.0, '03:00:00', 1750.00),
('Colombo - Galle', 'Colombo', 'Galle', 119.0, '02:30:00', 2000.00),
('Colombo - Jaffna', 'Colombo', 'Jaffna', 396.0, '08:00:00', 1200.00),
('Kandy - Nuwara Eliya', 'Kandy', 'Nuwara Eliya', 77.0, '02:30:00', 800.00);

-- Sample Schedules
INSERT INTO schedules (route, departure_time, arrival_time, bus_id, frequency) VALUES
('Colombo - Kandy', '08:00:00', '11:00:00', 'SL-001', 'Daily'),
('Colombo - Galle', '09:30:00', '12:00:00', 'SL-002', 'Daily'),
('Colombo - Jaffna', '20:00:00', '04:00:00', 'SL-003', 'Daily'),
('Kandy - Nuwara Eliya', '07:00:00', '09:30:00', 'SL-004', 'Weekdays');

-- Sample Bookings
INSERT INTO booked (username, bus_id, route, travel_date, passengers, seat_numbers, contact, total_fare, base_fare, taxes, service_fee, status) VALUES
('passenger1', 'SL-001', 'Colombo - Kandy', '2024-12-25', 2, 'A1,A2', '0771234569', 3815.00, 3500.00, 315.00, 50.00, 'CONFIRMED'),
('passenger2', 'SL-002', 'Colombo - Galle', '2024-12-26', 1, 'B5', '0771234570', 2410.00, 2000.00, 360.00, 50.00, 'CONFIRMED');

-- Sample Feedback
INSERT INTO feedback (user_id, booking_id, rating, feedback_text, feedback_type, status) VALUES
(3, 1, 5, 'Excellent service! Very comfortable journey.', 'compliment', 'pending'),
(4, 2, 4, 'Good service but could improve punctuality.', 'suggestion', 'pending');

-- =====================================================
-- USEFUL QUERIES FOR VIVA DEMONSTRATION
-- =====================================================

-- 1. Show all tables
SHOW TABLES;

-- 2. User statistics
SELECT role, COUNT(*) as user_count FROM users GROUP BY role;

-- 3. Bus statistics by type
SELECT bus_type, COUNT(*) as bus_count, AVG(fare_per_seat) as avg_fare 
FROM buses GROUP BY bus_type;

-- 4. Booking analytics
SELECT 
    COUNT(*) as total_bookings,
    SUM(total_fare) as total_revenue,
    AVG(total_fare) as average_booking_value,
    SUM(passengers) as total_passengers
FROM booked;

-- 5. Revenue by route
SELECT route, COUNT(*) as bookings, SUM(total_fare) as revenue 
FROM booked GROUP BY route ORDER BY revenue DESC;

-- 6. Feedback summary
SELECT 
    feedback_type,
    AVG(rating) as avg_rating,
    COUNT(*) as feedback_count
FROM feedback 
GROUP BY feedback_type;

-- 7. Monthly booking trends
SELECT 
    DATE_FORMAT(booking_date, '%Y-%m') as month,
    COUNT(*) as bookings,
    SUM(total_fare) as revenue
FROM booked 
GROUP BY DATE_FORMAT(booking_date, '%Y-%m')
ORDER BY month;

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================
SELECT 'Database Setup Complete!' as Status;
SELECT 'Total Tables Created: 7' as Info;
SELECT CONCAT('Sample Data: ', 
    (SELECT COUNT(*) FROM users), ' users, ',
    (SELECT COUNT(*) FROM buses), ' buses, ',
    (SELECT COUNT(*) FROM booked), ' bookings'
) as Sample_Data;