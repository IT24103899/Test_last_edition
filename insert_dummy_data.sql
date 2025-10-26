-- Insert route prices data
INSERT INTO route_prices (from_city, to_city, base_price, distance_km, estimated_time) VALUES
('Colombo', 'Kandy', 1500.00, 115, '3 hours'),
('Colombo', 'Galle', 1200.00, 119, '2.5 hours'),
('Colombo', 'Jaffna', 2500.00, 364, '7 hours'),
('Kandy', 'Nuwara Eliya', 1000.00, 76, '2.5 hours'),
('Galle', 'Matara', 500.00, 32, '1 hour'),
('Colombo', 'Negombo', 800.00, 37, '1 hour'),
('Kandy', 'Dambulla', 900.00, 72, '1.5 hours'),
('Colombo', 'Anuradhapura', 1800.00, 199, '4 hours'),
('Colombo', 'Matara', 1600.00, 160, '3 hours'),
('Colombo', 'Badulla', 2000.00, 230, '6 hours'),
('Kandy', 'Colombo', 1500.00, 115, '3 hours'),
('Galle', 'Colombo', 1200.00, 119, '2.5 hours'),
('Jaffna', 'Colombo', 2500.00, 364, '7 hours'),
('Nuwara Eliya', 'Kandy', 1000.00, 76, '2.5 hours'),
('Matara', 'Galle', 500.00, 32, '1 hour')
ON DUPLICATE KEY UPDATE 
    base_price = VALUES(base_price),
    distance_km = VALUES(distance_km),
    estimated_time = VALUES(estimated_time);

-- Insert bus data
INSERT INTO buses (bus_id, bus_type, capacity, route, departure_time, arrival_time, available_seats) VALUES
('BUS001', 'Express', 45, 'Colombo - Kandy', '08:00:00', '11:00:00', 45),
('BUS002', 'Express', 45, 'Colombo - Galle', '09:00:00', '11:30:00', 45),
('BUS003', 'Express', 45, 'Colombo - Jaffna', '07:00:00', '14:00:00', 45),
('BUS004', 'Express', 45, 'Kandy - Nuwara Eliya', '10:00:00', '12:30:00', 45),
('BUS005', 'Express', 45, 'Galle - Matara', '11:00:00', '12:00:00', 45),
('BUS006', 'Express', 45, 'Colombo - Negombo', '09:30:00', '10:30:00', 45),
('BUS007', 'Express', 45, 'Kandy - Dambulla', '13:00:00', '14:30:00', 45),
('BUS008', 'Express', 45, 'Colombo - Anuradhapura', '07:30:00', '11:30:00', 45),
('BUS009', 'Express', 45, 'Colombo - Matara', '08:30:00', '11:30:00', 45),
('BUS010', 'Express', 45, 'Colombo - Badulla', '06:00:00', '12:00:00', 45),
-- Return routes
('BUS011', 'Express', 45, 'Kandy - Colombo', '14:00:00', '17:00:00', 45),
('BUS012', 'Express', 45, 'Galle - Colombo', '14:30:00', '17:00:00', 45),
('BUS013', 'Express', 45, 'Jaffna - Colombo', '07:00:00', '14:00:00', 45),
('BUS014', 'Express', 45, 'Nuwara Eliya - Kandy', '15:00:00', '17:30:00', 45),
('BUS015', 'Express', 45, 'Matara - Galle', '16:00:00', '17:00:00', 45)
ON DUPLICATE KEY UPDATE 
    bus_type = VALUES(bus_type),
    capacity = VALUES(capacity),
    route = VALUES(route),
    departure_time = VALUES(departure_time),
    arrival_time = VALUES(arrival_time),
    available_seats = VALUES(available_seats);

-- Insert additional bus schedules (multiple times for same routes)
INSERT INTO buses (bus_id, bus_type, capacity, route, departure_time, arrival_time, available_seats) VALUES
-- Morning buses
('BUS016', 'Express', 45, 'Colombo - Kandy', '06:00:00', '09:00:00', 45),
('BUS017', 'Express', 45, 'Colombo - Galle', '06:30:00', '09:00:00', 45),
('BUS018', 'Express', 45, 'Colombo - Kandy', '10:00:00', '13:00:00', 45),
('BUS019', 'Express', 45, 'Colombo - Galle', '11:00:00', '13:30:00', 45),
-- Afternoon buses
('BUS020', 'Express', 45, 'Colombo - Kandy', '14:00:00', '17:00:00', 45),
('BUS021', 'Express', 45, 'Colombo - Galle', '15:00:00', '17:30:00', 45),
-- Evening buses
('BUS022', 'Express', 45, 'Colombo - Kandy', '18:00:00', '21:00:00', 45),
('BUS023', 'Express', 45, 'Colombo - Galle', '18:30:00', '21:00:00', 45),
-- Night buses
('BUS024', 'Luxury', 35, 'Colombo - Kandy', '22:00:00', '01:00:00', 35),
('BUS025', 'Luxury', 35, 'Colombo - Galle', '22:30:00', '01:00:00', 35)
ON DUPLICATE KEY UPDATE 
    bus_type = VALUES(bus_type),
    capacity = VALUES(capacity),
    route = VALUES(route),
    departure_time = VALUES(departure_time),
    arrival_time = VALUES(arrival_time),
    available_seats = VALUES(available_seats);

-- Insert some luxury bus services
INSERT INTO buses (bus_id, bus_type, capacity, route, departure_time, arrival_time, available_seats) VALUES
('LUX001', 'Luxury', 35, 'Colombo - Kandy', '09:00:00', '12:00:00', 35),
('LUX002', 'Luxury', 35, 'Colombo - Galle', '10:00:00', '12:30:00', 35),
('LUX003', 'Luxury', 35, 'Colombo - Jaffna', '08:00:00', '15:00:00', 35),
('LUX004', 'Luxury', 35, 'Kandy - Colombo', '15:00:00', '18:00:00', 35),
('LUX005', 'Luxury', 35, 'Galle - Colombo', '16:00:00', '18:30:00', 35)
ON DUPLICATE KEY UPDATE 
    bus_type = VALUES(bus_type),
    capacity = VALUES(capacity),
    route = VALUES(route),
    departure_time = VALUES(departure_time),
    arrival_time = VALUES(arrival_time),
    available_seats = VALUES(available_seats);