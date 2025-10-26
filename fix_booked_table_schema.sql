-- This script fixes the 'booked' table by adding missing columns required by the application.
-- The application was failing with an "Unknown column 'route' in 'field list'" error
-- because the 'booked' table schema was out of sync with the BookingDAO.java code.
-- Run this script on your 'bus_management' database to resolve the issue.

-- First, check if the columns exist before trying to add them to avoid errors on re-running the script.

-- Add 'route' column if it doesn't exist
ALTER TABLE booked ADD COLUMN IF NOT EXISTS route VARCHAR(255) NOT NULL;

-- Add 'base_fare' column if it doesn't exist
ALTER TABLE booked ADD COLUMN IF NOT EXISTS base_fare DECIMAL(10, 2) NOT NULL;

-- Add 'taxes' column if it doesn't exist
ALTER TABLE booked ADD COLUMN IF NOT EXISTS taxes DECIMAL(10, 2) NOT NULL;

-- Add 'service_fee' column if it doesn't exist
ALTER TABLE booked ADD COLUMN IF NOT EXISTS service_fee DECIMAL(10, 2) NOT NULL;
