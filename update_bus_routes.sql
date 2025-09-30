USE bus_management;

-- Update existing buses with Sri Lankan routes
UPDATE buses SET route = 'Colombo - Kandy' WHERE id = 1;
UPDATE buses SET route = 'Colombo - Galle' WHERE id = 2;
UPDATE buses SET route = 'Kandy - Nuwara Eliya' WHERE id = 3;

-- Insert additional buses with popular Sri Lankan routes
INSERT INTO buses (bus_number, bus_name, capacity, bus_type, status, driver_name, driver_phone, route, fare_per_km, registration_number, model, year_of_manufacture) VALUES
('SL-001', 'Express Colombo', 45, 'AC Sleeper', 'Available', 'Kamal Silva', '0771234567', 'Colombo - Jaffna', 25.00, 'CAB-1234', 'Volvo B9R', 2020),
('SL-002', 'Highway Express', 50, 'AC Semi Sleeper', 'Available', 'Nimal Perera', '0772345678', 'Colombo - Matara', 20.00, 'CAC-5678', 'Ashok Leyland', 2019),
('SL-003', 'Hill Country', 40, 'Non-AC', 'Available', 'Sunil Fernando', '0773456789', 'Kandy - Badulla', 15.00, 'CAD-9012', 'Tata LP', 2018),
('SL-004', 'Coastal Rider', 48, 'AC Sleeper', 'Available', 'Ravi Jayawardena', '0774567890', 'Colombo - Trincomalee', 30.00, 'CAE-3456', 'Mercedes Benz', 2021),
('SL-005', 'City Express', 35, 'AC', 'Available', 'Chaminda Rathnayake', '0775678901', 'Colombo - Negombo', 12.00, 'CAF-7890', 'Isuzu NPR', 2017),
('SL-006', 'Mountain Express', 42, 'AC Semi Sleeper', 'Available', 'Pradeep Kumara', '0776789012', 'Colombo - Ella', 22.00, 'CAG-2345', 'Volvo B7R', 2020),
('SL-007', 'Southern Express', 46, 'AC Sleeper', 'Available', 'Ajith Bandara', '0777890123', 'Colombo - Hambantota', 28.00, 'CAH-6789', 'Scania K360', 2019),
('SL-008', 'Northern Express', 44, 'AC', 'Available', 'Mahinda Rajapaksa', '0778901234', 'Colombo - Anuradhapura', 18.00, 'CAI-0123', 'Ashok Leyland Viking', 2018);