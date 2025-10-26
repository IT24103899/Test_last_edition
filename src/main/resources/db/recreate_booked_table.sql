-- Drop existing table if it exists
DROP TABLE IF EXISTS booked;

-- Create new booked table with proper structure
CREATE TABLE booked (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL,
    bus_id VARCHAR(50) NOT NULL,
    route VARCHAR(200) NOT NULL,
    travel_date DATE NOT NULL,
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    passengers INT NOT NULL DEFAULT 1,
    seat_numbers VARCHAR(100),
    contact VARCHAR(50),
    email VARCHAR(100),
    total_fare DECIMAL(10,2) NOT NULL,
    base_fare DECIMAL(10,2) NOT NULL,
    taxes DECIMAL(10,2) DEFAULT 0.00,
    service_fee DECIMAL(10,2) DEFAULT 0.00,
    status VARCHAR(50) DEFAULT 'PENDING',
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_action_date TIMESTAMP,
    confirmation_sent BOOLEAN DEFAULT FALSE,
    reminder_sent BOOLEAN DEFAULT FALSE,
    payment_status VARCHAR(50) DEFAULT 'PENDING',
    cancellation_reason TEXT,
    notes TEXT,
    
    -- Add constraints
    CONSTRAINT chk_status CHECK (status IN ('PENDING', 'CONFIRMED', 'REMINDED', 'CANCELLED', 'CONFIRMED_NOTIFIED', 'CONFIRMED_REMINDED')),
    CONSTRAINT chk_payment_status CHECK (payment_status IN ('PENDING', 'PAID', 'REFUNDED', 'CANCELLED')),
    CONSTRAINT chk_passengers CHECK (passengers > 0 AND passengers <= 10),
    
    -- Add indexes for better performance
    INDEX idx_username (username),
    INDEX idx_travel_date (travel_date),
    INDEX idx_status (status),
    INDEX idx_bus_route (bus_id, route)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add comments to columns for documentation
ALTER TABLE booked
    MODIFY COLUMN booking_id INT AUTO_INCREMENT COMMENT 'Unique identifier for the booking',
    MODIFY COLUMN username VARCHAR(100) COMMENT 'Username of the customer who made the booking',
    MODIFY COLUMN bus_id VARCHAR(50) COMMENT 'ID of the bus assigned to this booking',
    MODIFY COLUMN route VARCHAR(200) COMMENT 'Route details (from - to)',
    MODIFY COLUMN travel_date DATE COMMENT 'Date of travel',
    MODIFY COLUMN booking_date TIMESTAMP COMMENT 'Date and time when booking was made',
    MODIFY COLUMN passengers INT COMMENT 'Number of passengers',
    MODIFY COLUMN seat_numbers VARCHAR(100) COMMENT 'Comma-separated list of seat numbers',
    MODIFY COLUMN contact VARCHAR(50) COMMENT 'Contact number of the customer',
    MODIFY COLUMN email VARCHAR(100) COMMENT 'Email address of the customer',
    MODIFY COLUMN total_fare DECIMAL(10,2) COMMENT 'Total fare including taxes and fees',
    MODIFY COLUMN base_fare DECIMAL(10,2) COMMENT 'Base fare before taxes and fees',
    MODIFY COLUMN taxes DECIMAL(10,2) COMMENT 'Total taxes applied',
    MODIFY COLUMN service_fee DECIMAL(10,2) COMMENT 'Service fee charged',
    MODIFY COLUMN status VARCHAR(50) COMMENT 'Current status of the booking',
    MODIFY COLUMN last_modified TIMESTAMP COMMENT 'Last modification timestamp',
    MODIFY COLUMN last_action_date TIMESTAMP COMMENT 'Date of last action (confirmation/reminder)',
    MODIFY COLUMN confirmation_sent BOOLEAN COMMENT 'Whether confirmation has been sent',
    MODIFY COLUMN reminder_sent BOOLEAN COMMENT 'Whether reminder has been sent',
    MODIFY COLUMN payment_status VARCHAR(50) COMMENT 'Current payment status',
    MODIFY COLUMN cancellation_reason TEXT COMMENT 'Reason if booking was cancelled',
    MODIFY COLUMN notes TEXT COMMENT 'Additional notes or comments';

-- Create trigger to update last_modified
DELIMITER //
CREATE TRIGGER update_last_modified 
BEFORE UPDATE ON booked
FOR EACH ROW
BEGIN
    SET NEW.last_modified = CURRENT_TIMESTAMP;
END//
DELIMITER ;

-- Create trigger to handle status changes
DELIMITER //
CREATE TRIGGER handle_status_change
BEFORE UPDATE ON booked
FOR EACH ROW
BEGIN
    IF NEW.status = 'CONFIRMED' OR NEW.status = 'CONFIRMED_NOTIFIED' THEN
        SET NEW.confirmation_sent = TRUE;
    END IF;
    IF NEW.status = 'REMINDED' OR NEW.status = 'CONFIRMED_REMINDED' THEN
        SET NEW.reminder_sent = TRUE;
    END IF;
    IF NEW.status != OLD.status THEN
        SET NEW.last_action_date = CURRENT_TIMESTAMP;
    END IF;
END//
DELIMITER ;