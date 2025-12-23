# Vehicle Rental Management System

`A guideline to use this queries.sql`

## Step 1: Create Custom Enum Types

Define enum values for roles, vehicle types, and statuses:

```sql
CREATE TYPE USERROLE AS ENUM ('Admin', 'Customer');
```

```sql
CREATE TYPE VEHICLETYPE AS ENUM('bike', 'car', 'truck');
```

```sql
CREATE TYPE VEHICLESTATUS AS ENUM('available', 'rented', 'maintenance');
```

```sql
CREATE TYPE BOOKINGSTATUS AS ENUM('pending', 'confirmed', 'completed', 'cancelled');
```

---

## Step 2: Create Tables

Creating the tables: `users`, `vehicles`, and `bookings`.

### 2.1 Create Users Table

```sql
CREATE TABLE IF NOT EXISTS users(
  user_id SERIAL PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  phone VARCHAR(20) NOT NULL,
  role USERROLE NOT NULL,
  password VARCHAR(150) NOT NULL DEFAULT 'HASHED PASSWORD'
);
```

### 2.2 Create Vehicles Table

```sql
CREATE TABLE IF NOT EXISTS vehicles(
  vehicle_id SERIAL PRIMARY KEY,
  name VARCHAR(30) NOT NULL,
  type VEHICLETYPE NOT NULL,
  model INT NOT NULL,
  registration_number VARCHAR(30) UNIQUE NOT NULL,
  rental_price INTEGER NOT NULL,
  status VEHICLESTATUS NOT NULL
);
```

### 2.3 Create Bookings Table

```sql
CREATE TABLE IF NOT EXISTS bookings(
  booking_id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(user_id) NOT NULL,
  vehicle_id INT REFERENCES vehicles(vehicle_id) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status BOOKINGSTATUS NOT NULL DEFAULT 'pending',
  total_cost INTEGER NOT NULL
);
```

---

## Step 3: Insert Sample Data

Seed the database with initial records:

### 3.1 Insert Users

```sql
INSERT INTO users(name, email, phone, role)
VALUES
('Charlie', 'charlie@example.com', '1122334455', 'Customer'),
('Alice', 'alice@example.com', '1234567890', 'Customer'),
('Bob', 'bob1@example.com', '0987654321', 'Admin');
```

### 3.2 Insert Vehicles

```sql
INSERT INTO vehicles(name, type, model, registration_number, rental_price, status)
VALUES
('Toyota Corolla', 'car', '2022', 'ABC-123', 50, 'available'),
('Honda Civic', 'car', '2021', 'DEF-456', 60, 'rented'),
('Yamaha R15', 'bike', '2023', 'GHI-789' ,30, 'available'),
('Ford F-150', 'truck', '2020', 'JKL-012',	100, 'maintenance');
```

### 3.3 Insert Bookings

```sql
INSERT INTO bookings(user_id, vehicle_id, start_date, end_date, status, total_cost) VALUES
(1,	2, '2023-10-01', '2023-10-05', 'completed', 240),
(1,	2,	'2023-11-01', '2023-11-03', 'completed', 120),
(3,	2,	'2023-12-01', '2023-12-02',	'confirmed', 60),
(1, 1, '2023-12-10', '2023-12-12', 'pending', 100);
```

---

## Step 4: Queries and Solutions

### Query 1: Retrieve booking information along with Customer name and Vehicle name.

#### Here I use JOIN for retrieve booking information because booking table has a column called vehicle_id which is primary key in vehicle table and has relation 1 to N, means many booking can have same vehicle.

**SQL Command:**

```sql
SELECT booking_id, users.name as customer_name, vehicles.name as vehicle_name, start_date, end_date, bookings.status as status
FROM bookings
JOIN users
USING(user_id)
JOIN vehicles
USING(vehicle_id);
```

**Output:**
| booking_id | customer_name | vehicle_name | start_date | end_date | status |
|------------|---------------|----------------|------------|------------|-----------|
| 1 | Charlie | Honda Civic | 2023-10-01 | 2023-10-05 | completed |
| 2 | Charlie | Honda Civic | 2023-11-01 | 2023-11-03 | completed |
| 3 | Bob | Honda Civic | 2023-12-01 | 2023-12-02 | confirmed |
| 4 | Charlie | Toyota Corolla | 2023-12-10 | 2023-12-12 | pending |

---

### Query 2: Find all vehicles that have never been booked.

#### Here I use EXISTING because for the given statement we need subquery. We also can solve this problem using LEFT JOIN. For that sql command

```sql
SELECT vehicle_id, name, type, model, registration_number, rental_price, vehicles.status as status FROM vehicles LEFT JOIN bookings USING(vehicle_id) WHERE booking_id IS NULL;
```

**SQL Command:**

```sql
SELECT *
FROM vehicles AS v
WHERE NOT EXISTS
(SELECT * FROM bookings AS b WHERE v.vehicle_id = b.vehicle_id );
```

**Output:**
| vehicle_id | name | type | model | registration_number | rental_price | status |
|------------|------------|-------|-------|---------------------|--------------|-------------|
| 3 | Yamaha R15 | bike | 2023 | GHI-789 | 30 | available |
| 4 | Ford F-150 | truck | 2020 | JKL-012 | 100 | maintenance |

---

### Query 3: Retrieve all available vehicles of a specific type (e.g. cars).

#### Here I use function to explore psql function and make this problem solution dynamic

**SQL Command:(For create the function)**

```sql
CREATE FUNCTION get_available_vehicle(p_type VEHICLETYPE)
RETURNS SETOF vehicles
LANGUAGE SQL
AS
$$
SELECT * FROM vehicles AS v WHERE v.type = p_type AND status = 'available'
$$;
```

**SQL Command (For Execution):**

```sql
SELECT * FROM get_available_vehicle('car');
```

**Output:**
| vehicle_id | name | type | model | registration_number | rental_price | status |
|------------|----------------|------|-------|---------------------|--------------|-----------|
| 1 | Toyota Corolla | car | 2022 | ABC-123 | 50 | available |

---

### Query 4: Find the total number of bookings for each vehicle and display only those vehicles that have more than 2 bookings.

#### GROUP BY and HAVING work for a type of group and we can use aggregate function here.

**SQL Command:**

```sql
SELECT vehicles.name as vehicle_name, COUNT(bookings.booking_id) AS total_booking
FROM bookings
JOIN vehicles
USING(vehicle_id)
GROUP BY vehicles.name
HAVING COUNT(bookings.booking_id) > 2;
```

**Output:**
| vehicle_name | total_booking |
|--------------|---------------|
| Honda Civic | 3 |
