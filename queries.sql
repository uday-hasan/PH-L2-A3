-- Query 1: Retrieve booking information along with Customer name and Vehicle name.
SELECT booking_id, users.name as customer_name, vehicles.name as vehicle_name, start_date, end_date, bookings.status as status 
FROM bookings 
JOIN users 
USING(user_id) 
JOIN vehicles 
USING(vehicle_id);

-- Query 2: Find all vehicles that have never been booked.
SELECT *
FROM vehicles AS v 
WHERE NOT EXISTS 
(SELECT * FROM bookings AS b WHERE v.vehicle_id = b.vehicle_id );

-- Query 3: Retrieve all available vehicles of a specific type (e.g. cars).
CREATE FUNCTION get_available_vehicle(p_type VEHICLETYPE)
RETURNS SETOF vehicles
LANGUAGE SQL
AS
$$
SELECT * FROM vehicles AS v WHERE v.type = p_type AND status = 'available'
$$

SELECT * FROM get_available_vehicle('car');

-- Query 4: Find the total number of bookings for each vehicle and display only those vehicles that have more than 2 bookings.
SELECT vehicles.name as vehicle_name, COUNT(bookings.booking_id) AS total_booking 
FROM bookings 
JOIN vehicles 
USING(vehicle_id) 
GROUP BY vehicles.name 
HAVING COUNT(bookings.booking_id) > 2;