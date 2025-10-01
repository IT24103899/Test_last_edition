USE bus_management;

-- Add new columns for fare breakdown
ALTER TABLE booked
ADD COLUMN base_fare DECIMAL(10,2) DEFAULT 0.00 AFTER total_fare,
 ADD COLUMN taxes DECIMAL(10,2) DEFAULT 0.00 AFTER base_fare,
 ADD COLUMN service_fee DECIMAL(10,2) DEFAULT 0.00 AFTER taxes;