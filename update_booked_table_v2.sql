-- This script updates the 'booked' table to include columns required by the application.
-- It adds 'route', 'base_fare', 'taxes', and 'service_fee'.
-- Run this script on your 'bus_management' database to fix the "Unknown column" error.

ALTER TABLE booked
ADD COLUMN route VARCHAR(255) NOT NULL,
ADD COLUMN base_fare DECIMAL(10, 2) NOT NULL,
ADD COLUMN taxes DECIMAL(10, 2) NOT NULL,
ADD COLUMN service_fee DECIMAL(10, 2) NOT NULL;
