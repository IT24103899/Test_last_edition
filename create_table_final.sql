USE bus_management;

DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    email VARCHAR(100),
    role VARCHAR(20) DEFAULT 'passenger',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (username, password, full_name, email, role) VALUES
('admin', 'admin123', 'Admin User', 'admin@test.com', 'admin'),
('staff1', 'staff123', 'John Staff', 'staff@test.com', 'staff'),
('user1', 'user123', 'Jane User', 'user@test.com', 'passenger');

SELECT * FROM users;