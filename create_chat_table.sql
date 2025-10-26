USE bus_management;

-- Create chat_messages table
CREATE TABLE IF NOT EXISTS chat_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sender VARCHAR(50) NOT NULL,
    recipient VARCHAR(50) NOT NULL,
    message TEXT NOT NULL,
    sender_role ENUM('admin', 'staff', 'passenger') DEFAULT 'passenger',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_sender (sender),
    INDEX idx_recipient (recipient),
    INDEX idx_created_at (created_at)
);

-- Insert sample messages for testing
INSERT INTO chat_messages (sender, recipient, message, sender_role) VALUES
('passenger1', 'admin', 'Hello, I need help with my booking', 'passenger'),
('admin', 'passenger1', 'Hi! I can help you with that. What do you need?', 'admin'),
('passenger1', 'admin', 'I want to cancel my ticket for tomorrow', 'passenger');

SELECT 'Chat table created successfully!' as Status;
SELECT * FROM chat_messages;