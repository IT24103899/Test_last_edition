-- Create buses table in bus_management schema
USE bus_management;

CREATE TABLE IF NOT EXISTS buses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_number VARCHAR(20) NOT NULL UNIQUE,
    bus_name VARCHAR(100) NOT NULL,
    capacity INT NOT NULL DEFAULT 40,
    bus_type ENUM('AC', 'Non-AC', 'Sleeper', 'Semi-Sleeper') DEFAULT 'Non-AC',
    status ENUM('Available', 'Maintenance', 'Inactive') DEFAULT 'Available',
    driver_name VARCHAR(100),
    driver_phone VARCHAR(15),
    route VARCHAR(200),
    fare_per_km DECIMAL(10,2) DEFAULT 2.50,
    registration_number VARCHAR(20) UNIQUE,
    model VARCHAR(50),
    year_of_manufacture YEAR,
    last_maintenance_date DATE,
    next_maintenance_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Insert sample data
INSERT INTO buses (bus_number, bus_name, capacity, bus_type, status, driver_name, driver_phone, route, fare_per_km, registration_number, model, year_of_manufacture, last_maintenance_date, next_maintenance_date) VALUES
('BUS001', 'City Express', 45, 'AC', 'Available', 'John Smith', '9876543210', 'City Center - Airport', 3.50, 'KA01AB1234', 'Volvo B7R', 2020, '2024-01-15', '2024-04-15'),
('BUS002', 'Metro Link', 40, 'Non-AC', 'Available', 'Mike Johnson', '9876543211', 'Metro Station - Mall', 2.00, 'KA01AB1235', 'Tata LP 909', 2019, '2024-02-10', '2024-05-10'),
('BUS003', 'Night Rider', 35, 'Sleeper', 'Maintenance', 'David Wilson', '9876543212', 'Downtown - Suburbs', 4.00, 'KA01AB1236', 'Ashok Leyland', 2021, '2024-03-01', '2024-06-01'),
('BUS004', 'Highway King', 50, 'Semi-Sleeper', 'Available', 'Robert Brown', '9876543213', 'Highway Route 1', 3.00, 'KA01AB1237', 'Mercedes Benz', 2022, '2024-01-20', '2024-04-20'),
('BUS005', 'Local Connect', 30, 'Non-AC', 'Inactive', 'James Davis', '9876543214', 'Local Circuit', 1.50, 'KA01AB1238', 'Eicher Skyline', 2018, '2023-12-15', '2024-03-15');

-- Verify the table creation
SELECT * FROM buses;