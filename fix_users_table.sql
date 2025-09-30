-- Fix users table structure
USE bus_management;

-- Drop and recreate table to ensure correct structure
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    email VARCHAR(100),
    role ENUM('admin', 'staff', 'passenger') DEFAULT 'passenger',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample data
INSERT INTO users (username, password, full_name, email, role) VALUES
('admin', 'admin123', 'System Administrator', 'admin@test.com', 'admin'),
('staff1', 'staff123', 'John Staff', 'staff@test.com', 'staff'),
('user1', 'user123', 'Jane Passenger', 'user@test.com', 'passenger');

-- Verify table
SELECT * FROM users;