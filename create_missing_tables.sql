USE bus_management;

-- Create bus_locations table
CREATE TABLE IF NOT EXISTS bus_locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    bus_number VARCHAR(20) NOT NULL UNIQUE,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    speed DECIMAL(5, 2) DEFAULT 0.00,
    direction VARCHAR(50),
    status ENUM('Active', 'Inactive', 'Maintenance', 'Emergency') DEFAULT 'Active',
    current_route VARCHAR(200),
    last_update TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_bus_number (bus_number),
    INDEX idx_status (status),
    INDEX idx_last_update (last_update)
);

-- Create maintenance_schedules table
CREATE TABLE IF NOT EXISTS maintenance_schedules (
    schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    bus_number VARCHAR(20) NOT NULL,
    maintenance_type ENUM('Routine', 'Preventive', 'Emergency', 'Inspection') DEFAULT 'Routine',
    scheduled_date DATE NOT NULL,
    description TEXT,
    status ENUM('SCHEDULED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED', 'OVERDUE') DEFAULT 'SCHEDULED',
    estimated_hours INT DEFAULT 0,
    estimated_cost DECIMAL(10, 2) DEFAULT 0.00,
    assigned_technician VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    notes TEXT,
    
    INDEX idx_bus_number (bus_number),
    INDEX idx_scheduled_date (scheduled_date),
    INDEX idx_status (status)
);

-- Insert sample bus locations
INSERT INTO bus_locations (bus_number, latitude, longitude, speed, direction, status, current_route) VALUES
('SL-001', 6.9271, 79.8612, 45.5, 'North', 'Active', 'Colombo - Kandy'),
('SL-002', 6.0535, 80.2210, 38.2, 'South', 'Active', 'Colombo - Galle'),
('SL-003', 9.6615, 80.0255, 0.0, 'Stationary', 'Maintenance', 'Colombo - Jaffna'),
('SL-004', 7.2906, 80.6337, 25.8, 'East', 'Active', 'Kandy - Nuwara Eliya'),
('SL-005', 5.9549, 80.5550, 42.1, 'West', 'Active', 'Galle - Matara');

-- Insert sample maintenance schedules
INSERT INTO maintenance_schedules (bus_number, maintenance_type, scheduled_date, description, status, estimated_hours, estimated_cost, assigned_technician, notes) VALUES
('SL-001', 'Routine', '2024-12-30', 'Regular service and oil change', 'SCHEDULED', 4, 15000.00, 'Kamal Technician', 'Standard maintenance'),
('SL-002', 'Preventive', '2024-12-28', 'Brake system inspection', 'IN_PROGRESS', 6, 25000.00, 'Nimal Mechanic', 'Safety check required'),
('SL-003', 'Emergency', '2024-12-20', 'Engine repair', 'OVERDUE', 12, 75000.00, 'Sunil Expert', 'Urgent repair needed'),
('SL-004', 'Inspection', '2025-01-05', 'Annual vehicle inspection', 'SCHEDULED', 2, 8000.00, 'Ravi Inspector', 'Government inspection'),
('SL-005', 'Routine', '2024-12-25', 'Tire replacement', 'COMPLETED', 3, 20000.00, 'Ajith Technician', 'All tires replaced');

SELECT 'Missing tables created successfully!' as Status;

SELECT 'Table Counts:' as Info;
SELECT 'Bus Locations' as Table_Name, COUNT(*) as Records FROM bus_locations
UNION ALL
SELECT 'Maintenance Schedules', COUNT(*) FROM maintenance_schedules;