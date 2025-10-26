-- Create bus_management database
CREATE DATABASE IF NOT EXISTS bus_management;
USE bus_management;

-- Create users table
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15),
    role ENUM('admin', 'staff', 'passenger') DEFAULT 'passenger',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create buses table
CREATE TABLE buses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_id VARCHAR(20) NOT NULL UNIQUE,
    model VARCHAR(100) NOT NULL,
    capacity INT NOT NULL DEFAULT 40,
    bus_type ENUM('Economy', 'Standard', 'Premium', 'Luxury') DEFAULT 'Standard',
    status ENUM('available', 'maintenance', 'inactive') DEFAULT 'available',
    route VARCHAR(200),
    fare_per_seat DECIMAL(10,2) DEFAULT 1500.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create booked table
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
    status ENUM('CONFIRMED', 'PENDING', 'CANCELLED') DEFAULT 'CONFIRMED',
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert test users
INSERT INTO users (username, password, full_name, email, phone, role) VALUES
('BharanaM', 'bharana123', 'Bharana Mihijaya', 'bharana@email.com', '0771234567', 'admin'),
('admin', 'admin123', 'System Admin', 'admin@busmanagement.com', '0771234568', 'admin'),
('passenger1', 'pass123', 'Test Passenger', 'passenger@email.com', '0771234569', 'passenger');

-- Insert test buses
INSERT INTO buses (bus_id, model, capacity, bus_type, route, fare_per_seat) VALUES
('SL-001', 'Volvo Premium', 45, 'Premium', 'Colombo - Kandy', 1750.00),
('SL-002', 'Mercedes Luxury', 40, 'Luxury', 'Colombo - Galle', 2000.00),
('SL-003', 'Tata Standard', 48, 'Standard', 'Colombo - Jaffna', 1200.00);

SELECT 'Database setup complete!' as Status;