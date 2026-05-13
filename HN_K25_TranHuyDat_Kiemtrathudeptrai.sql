CREATE DATABASE KiemtraThu;
USE KiemtraThu;

CREATE TABLE Vehicles (
    vehicle_id VARCHAR(5) PRIMARY KEY,
    vehicle_name VARCHAR(100) NOT NULL,
    vehicle_type VARCHAR(20) NOT NULL,
    daily_rate DECIMAL(18,2) CHECK(daily_rate > 0),
    status ENUM('Available', 'Rented', 'Maintenance')
    DEFAULT 'Available'
);

CREATE TABLE Clients (
    client_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100),
    citizen_id VARCHAR(20) UNIQUE,
    phone_number VARCHAR(13),
    register_date DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Rentals (
    rental_id VARCHAR(5) PRIMARY KEY,
    client_id VARCHAR(5) NOT NULL,
    vehicle_id VARCHAR(5) NOT NULL,
    start_date DATE NOT NULL,
    expected_return_date DATE NOT NULL,
    total_amount DECIMAL(18,2)
    CHECK(total_amount >= 0),
    status ENUM('Active', 'Completed', 'Cancelled')
    DEFAULT 'Active',

    CHECK(expected_return_date >= start_date),
    FOREIGN KEY(client_id) REFERENCES Clients(client_id),
    FOREIGN KEY(vehicle_id) REFERENCES Vehicles(vehicle_id)
);

CREATE TABLE Payments (
    payment_id VARCHAR(5) PRIMARY KEY,
    rental_id VARCHAR(5) NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(18,2)
    CHECK(amount > 0),

    method ENUM('Cash', 'Card', 'Transfer'),

    FOREIGN KEY(rental_id)
    REFERENCES Rentals(rental_id)
);

CREATE TABLE Maintenance_Logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id VARCHAR(5) NOT NULL,
    description TEXT NOT NULL,
    maintenance_date DATE NOT NULL,
    cost DECIMAL(18,2)
    DEFAULT 0
    CHECK(cost >= 0),

    FOREIGN KEY(vehicle_id)
    REFERENCES Vehicles(vehicle_id)
);

-- Vehicles
INSERT INTO Vehicles (vehicle_id, vehicle_name, vehicle_type, daily_rate, status)
VALUES
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');


-- Clients
INSERT INTO Clients (client_id, full_name, citizen_id, phone_number, register_date)
VALUES
('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');

-- Rentals
INSERT INTO Rentals (
    rental_id,
    client_id,
    vehicle_id,
    start_date,
    expected_return_date,
    total_amount,
    status
)
VALUES
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');


-- Payments
INSERT INTO Payments (
    payment_id,
    rental_id,
    payment_date,
    amount,
    method
)
VALUES
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');


-- Maintenance_Logs
INSERT INTO Maintenance_Logs (
    log_id,
    vehicle_id,
    description,
    maintenance_date,
    cost
)
VALUES
(1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
(3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
(4, 'V005', 'Ve sinh noi that', '2023-10-10', 200000),
(5, 'V002', 'Sua dieu hoa', '2025-01-05', 900000);

UPDATE Vehicles
SET daily_rate = daily_rate * 1.1
WHERE vehicle_type = 'SUV';

DELETE FROM Maintenance_Logs
WHERE cost < 500000
AND maintenance_date < '2024-01-01';

-- Phan 2
SELECT * FROM Rentals
WHERE start_date BETWEEN '2025-01-01' AND '2025-03-31';

SELECT full_name, phone_number
FROM Clients
WHERE full_name LIKE 'Nguyen%'
AND YEAR(register_date) < 2025;

SELECT * FROM Payments 
ORDER BY amount DESC
LIMIT 4 OFFSET 2;

-- Phan 3
SELECT v.vehicle_name, v.vehicle_type, r.start_date, r.total_amount
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id;

SELECT c.full_name, p.total_amount
FROM Clients c
JOIN Rentals r ON c.client_id = r.client_id
JOIN (
	SELECT rental_id, SUM(amount) AS total_amount
    FROM Payments
    GROUP BY rental_id
) p ON r.rental_id = p.rental_id
WHERE p.total_amount > 20000000;

SELECT 
    v.vehicle_type AS vehicle_type,
    COUNT(*) AS rental_count
FROM Vehicles v
JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_type
ORDER BY rental_count DESC
LIMIT 1;

CREATE INDEX idx_rental_dates ON Rentals(start_date,expected_return_date);

CREATE VIEW vw_vehicle_status_summary AS
SELECT
	v.vehicle_name,
    v.vehicle_type,
    COUNT(*) AS rent_total,
    SUM(total_amount) AS total_amount
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_id;

-- Phan 5
DELIMITER //

CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
	UPDATE Rentals
    SET status = 'Completed'
    WHERE rental_id = NEW.rental_id;
    
    UPDATE Vehicles
    SET status = 'Available'
    WHERE vehicle_id = (
		SELECT vehicle_id
        FROM Rentals
        WHERE rental_id = NEW.rental_id
    );
    
END //

DELIMITER ;
    
DELIMITER //

CREATE TRIGGER trg_prevent_delete_active_client
BEFORE DELETE ON Clients
FOR EACH ROW 
BEGIN
	IF EXISTS(
		SELECT 1
        FROM Rentals
        WHERE client_id = OLD.client_id
        AND status = 'Active'
    ) THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khê';
	END IF;
END //

DELIMITER ;

-- Phan 6
DELIMITER //

CREATE PROCEDURE sp_get_vehicle_availability (
	IN p_vehicle_id VARCHAR(10),
    OUT p_message VARCHAR(50)
)
BEGIN
	DECLARE v_vehicle_status VARCHAR(20);
    
    IF NOT EXISTS(
		SELECT 1
        FROM Vehicles
        WHERE p_vehicle_id = vehicle_id
    ) THEN 
        SET p_message = 'Khê';
  ELSE
        SELECT status
        INTO v_vehicle_status
        FROM Rentals
        WHERE p_vehicle_id = vehicle_id
        AND status = 'Active'
        LIMIT 1;

        IF v_vehicle_status = 'Active' THEN
            SET p_message = 'Busy';
        ELSE
            SET p_message = 'Ready';
        END IF;

    END IF;

END //

DELIMITER ;