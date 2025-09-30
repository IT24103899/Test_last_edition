-- Insert sample users for testing
INSERT INTO bus_management.users (username, password, full_name, email, role) VALUES 
('admin', 'admin123', 'System Administrator', 'admin@busmanagement.com', 'admin'),
('john_doe', 'password123', 'John Doe', 'john.doe@email.com', 'staff'),
('jane_smith', 'password123', 'Jane Smith', 'jane.smith@email.com', 'passenger'),
('mike_wilson', 'password123', 'Mike Wilson', 'mike.wilson@email.com', 'passenger'),
('sarah_jones', 'password123', 'Sarah Jones', 'sarah.jones@email.com', 'staff');