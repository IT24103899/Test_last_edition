-- Add loyalty_points column to users table
ALTER TABLE users ADD COLUMN loyalty_points INT DEFAULT 0;

-- Create loyalty_transactions table
CREATE TABLE loyalty_transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    points INT NOT NULL,
    transaction_type ENUM('EARNED', 'REDEEMED') NOT NULL,
    reason VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Create notifications table
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    booking_id INT NULL,
    message TEXT NOT NULL,
    notification_type ENUM('BOOKING_REMINDER', 'LOYALTY_REWARD', 'GENERAL') NOT NULL,
    scheduled_time TIMESTAMP NOT NULL,
    status ENUM('PENDING', 'SENT', 'FAILED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    sent_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE SET NULL
);

-- Insert sample loyalty data
INSERT INTO loyalty_transactions (user_id, points, transaction_type, reason) VALUES
(1, 100, 'EARNED', 'Welcome bonus'),
(1, 50, 'EARNED', 'Booking reward'),
(2, 200, 'EARNED', 'Referral bonus'),
(2, 75, 'EARNED', 'Booking reward');

-- Update users with sample loyalty points
UPDATE users SET loyalty_points = 150 WHERE id = 1;
UPDATE users SET loyalty_points = 275 WHERE id = 2;

-- Insert sample notifications
INSERT INTO notifications (user_id, message, notification_type, scheduled_time, status) VALUES
(1, 'Your bus departs in 2 hours. Have a safe journey!', 'BOOKING_REMINDER', NOW() + INTERVAL 1 HOUR, 'PENDING'),
(2, 'Congratulations! You earned 50 loyalty points.', 'LOYALTY_REWARD', NOW(), 'SENT');