-- Add more buses to make them available for scheduling
INSERT INTO bus_management.buses (bus_id, model, capacity, status, route, last_maintenance, next_maintenance) VALUES 
('SL-011', 'Volvo B7R Premium', 48, 'available', 'Colombo - Negombo', '2024-02-01', '2024-08-01'),
('SL-012', 'Mercedes Travego', 45, 'available', 'Kandy - Kurunegala', '2024-01-20', '2024-07-20'),
('SL-013', 'Scania Irizar', 50, 'available', 'Galle - Hambantota', '2024-03-10', '2024-09-10'),
('SL-014', 'Ashok Leyland Falcon', 42, 'available', 'Colombo - Batticaloa', '2024-02-15', '2024-08-15'),
('SL-015', 'Tata Marcopolo', 46, 'available', 'Anuradhapura - Polonnaruwa', '2024-01-25', '2024-07-25');

-- Add sample schedule records
INSERT INTO bus_management.schedules (route, departure_time, arrival_time, bus_id, frequency) VALUES 
('Colombo - Kandy', '08:00:00', '18:00:00', 'SL-001', 'Daily'),
('Colombo - Galle', '09:30:00', '12:30:00', 'SL-002', 'Daily'),
('Colombo - Jaffna', '20:00:00', '06:00:00', 'SL-006', 'Daily'),
('Colombo - Trincomalee', '21:30:00', '07:30:00', 'SL-008', 'Weekdays'),
('Colombo - Anuradhapura', '07:00:00', '12:00:00', 'SL-010', 'Daily');

-- Check the results
SELECT * FROM bus_management.buses WHERE status = 'available';
SELECT * FROM bus_management.schedules;