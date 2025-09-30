USE bus_management;

-- First, let's check if there are any buses
SELECT COUNT(*) as bus_count FROM buses;

-- Insert dummy buses
INSERT INTO buses (bus_number, bus_name, capacity, bus_type, status, route, driver_name, driver_phone, fare_per_km, model, registration_number, year_of_manufacture) VALUES 
('SL-001', 'Express Colombo', 45, 'AC', 'Available', 'Colombo - Kandy', 'Kamal Silva', '0771234567', 25.00, 'Volvo B9R', 'CAB-1001', 2020),
('SL-002', 'Highway Express', 50, 'AC Sleeper', 'Available', 'Colombo - Galle', 'Nimal Perera', '0772345678', 30.00, 'Mercedes Benz', 'CAB-1002', 2021),
('SL-003', 'City Bus', 35, 'Non-AC', 'Maintenance', 'Kandy - Matale', 'Sunil Fernando', '0773456789', 20.00, 'Tata Motors', 'CAB-1003', 2019),
('SL-004', 'Luxury Coach', 40, 'AC Semi Sleeper', 'Available', 'Colombo - Jaffna', 'Ravi Kumar', '0774567890', 35.00, 'Scania', 'CAB-1004', 2022),
('SL-005', 'Budget Express', 55, 'Non-AC', 'Inactive', 'Galle - Matara', 'Ajith Bandara', '0775678901', 18.00, 'Ashok Leyland', 'CAB-1005', 2018);

-- Verify the data was inserted
SELECT * FROM buses;