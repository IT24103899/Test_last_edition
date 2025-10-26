-- Create GPS tracking table
CREATE TABLE IF NOT EXISTS bus_locations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_id INT NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    speed DECIMAL(5, 2) DEFAULT 0,
    direction VARCHAR(10) DEFAULT 'N',
    status VARCHAR(20) DEFAULT 'Active',
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create maintenance schedule table
CREATE TABLE IF NOT EXISTS maintenance_schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_id INT NOT NULL,
    maintenance_type VARCHAR(100) NOT NULL,
    scheduled_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'Scheduled',
    technician VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample GPS data
INSERT INTO bus_locations (bus_id, latitude, longitude, speed, direction, status) VALUES
(1, 6.9271, 79.8612, 45.5, 'NE', 'Active'),
(2, 6.9319, 79.8478, 32.0, 'SW', 'Active'),
(3, 6.9147, 79.8731, 0.0, 'N', 'Stopped');

-- Insert sample maintenance data
INSERT INTO maintenance_schedules (bus_id, maintenance_type, scheduled_date, status, technician) VALUES
(1, 'Engine Service', '2024-10-15', 'Scheduled', 'John Smith'),
(2, 'Brake Inspection', '2024-10-12', 'Overdue', 'Mike Johnson'),
(3, 'Oil Change', '2024-10-20', 'Scheduled', 'Sarah Wilson');