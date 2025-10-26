-- Drop the existing table if it exists
DROP TABLE IF EXISTS bus_management.buses;

-- Create the buses table with proper structure
CREATE TABLE bus_management.buses (
    id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    bus_id VARCHAR(20) NOT NULL UNIQUE,
    bus_number VARCHAR(20) NOT NULL UNIQUE,
    bus_name VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    capacity INT NOT NULL DEFAULT 40,
    bus_type ENUM('AC','Non-AC','Sleeper','Semi-Sleeper','AC Sleeper','AC Semi Sleeper','Economy','Standard','Premium','Luxury') DEFAULT 'Non-AC',
    status ENUM('Available','Maintenance','Inactive') DEFAULT 'Available',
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
    INDEX idx_bus_type (bus_type),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;