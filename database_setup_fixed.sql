-- Complete Database Setup - Fixed Version
-- Run this file to set up the entire database

-- Create database if not exists
CREATE DATABASE IF NOT EXISTS bus_management;
USE bus_management;

-- 1. Create users table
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
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Create buses table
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
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 3. Create schedules table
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
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id) ON DELETE CASCADE
);

-- 4. Create bookings table with fare breakdown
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
    status ENUM('CONFIRMED', 'PENDING', 'CANCELLED') DEFAULT 'CONFIRMED',
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (username) REFERENCES users(username) ON DELETE CASCADE,
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id) ON DELETE CASCADE
);

-- 5. Create feedback table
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
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (booking_id) REFERENCES booked(booking_id) ON DELETE SET NULL,
    FOREIGN KEY (responded_by) REFERENCES users(id) ON DELETE SET NULL
);

-- Insert sample data
-- Users
INSERT INTO users (username, password, full_name, email, phone, role) VALUES
('admin', 'admin123', 'System Administrator', 'admin@busmanagement.com', '0771234567', 'admin'),
('staff1', 'staff123', 'John Staff', 'staff@busmanagement.com', '0771234568', 'staff'),
('passenger1', 'pass123', 'Jane Passenger', 'passenger@email.com', '0771234569', 'passenger');

-- Buses
INSERT INTO buses (bus_id, model, capacity, bus_type, status, route, fare_per_seat, last_maintenance, next_maintenance) VALUES
('SL-001', 'Volvo B7R Premium', 45, 'Premium', 'available', 'Colombo - Kandy', 1750.00, '2024-01-15', '2024-07-15'),
('SL-002', 'Mercedes Travego', 40, 'Luxury', 'available', 'Colombo - Galle', 2000.00, '2024-02-01', '2024-08-01'),
('SL-003', 'Tata Marcopolo', 48, 'Standard', 'available', 'Colombo - Jaffna', 1200.00, '2024-01-20', '2024-07-20'),
('SL-004', 'Ashok Leyland', 35, 'Economy', 'available', 'Kandy - Nuwara Eliya', 800.00, '2024-02-10', '2024-08-10');

-- Schedules
INSERT INTO schedules (route, departure_time, arrival_time, bus_id, frequency) VALUES
('Colombo - Kandy', '08:00:00', '18:00:00', 'SL-001', 'Daily'),
('Colombo - Galle', '09:30:00', '12:30:00', 'SL-002', 'Daily'),
('Colombo - Jaffna', '20:00:00', '06:00:00', 'SL-003', 'Daily'),
('Kandy - Nuwara Eliya', '07:00:00', '10:00:00', 'SL-004', 'Weekdays');

-- Verify setup
SELECT 'Users Table' as Table_Name, COUNT(*) as Record_Count FROM users
UNION ALL
SELECT 'Buses Table', COUNT(*) FROM buses
UNION ALL
SELECT 'Schedules Table', COUNT(*) FROM schedules
UNION ALL
SELECT 'Bookings Table', COUNT(*) FROM booked
UNION ALL
SELECT 'Feedback Table', COUNT(*) FROM feedback;