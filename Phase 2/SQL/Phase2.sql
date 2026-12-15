/*==============================================================
   PHASE 2: Modifying Data, Retrieving Data & Views
   Database: HotelHousekeepingManagementSystem (created in Phase 1)
  ==============================================================*/

USE HotelHousekeepingManagementSystem;
GO


/*==============================================================
   PART 1: INSERT, UPDATE, DELETE, TRUNCATE
  ==============================================================*/

-- 1.1 Rooms (parent table)
-- Single-row INSERT
INSERT INTO dbo.Rooms (RoomNumber, RoomType, Room_Floor, Room_Status)
VALUES ('101', 'Single', 1, 'Clean');

-- Multi-row INSERT
INSERT INTO dbo.Rooms (RoomNumber, RoomType, Room_Floor, Room_Status)
VALUES
    ('102', 'Double', 1, 'Dirty'),
    ('201', 'Double', 2, 'In Progress'),
    ('202', 'Suite',  2, 'Clean'),
    ('301', 'Single', 3, 'Dirty'),
    ('302', 'Suite',  3, 'Clean'),
    ('303', 'Double', 3, 'Dirty');
GO

SELECT * FROM dbo.Rooms;


-- 1.2 Housekeepers (parent table)
INSERT INTO dbo.Housekeepers (FullName, Phone, Salary, HireDate)
VALUES
    ('Ahmed Hassan',  '01012345678', 6500.00, '2022-03-15'),
    ('Mona Ali',      '01123456789', 5800.00, '2023-01-10'),
    ('Ali Mahmoud',   '01234567890', 7200.00, '2021-07-01'),
    ('Sara Ibrahim',  '01512345678', 5000.00, '2024-02-20'),
    ('Omar Khaled',   '01098765432', 6000.00, '2023-09-05'),
    ('Amira Youssef', '01187654321', 5500.00, '2024-06-12'),
    ('Karim Adel',    '01276543210', 4800.00, DEFAULT);
GO

SELECT * FROM dbo.Housekeepers;


-- 1.3 Tasks (parent table)
INSERT INTO dbo.Tasks (TaskName, Description, EstimatedMinutes, Priority)
VALUES
    ('Full Cleaning',     'Complete cleaning of the room',   60, 'High'),
    ('Bed Making',        'Change sheets and make the bed',  15, 'Normal'),
    ('Bathroom Cleaning', 'Clean and sanitize the bathroom', 30, 'High'),
    ('Vacuuming',         'Vacuum floors and carpets',       20, 'Normal'),
    ('Towel Replacement', NULL,                              10, 'Low'),
    ('Window Cleaning',   'Clean windows and mirrors',       25, 'Low');
GO

SELECT * FROM dbo.Tasks;


-- 1.4 Supplies (parent table)
INSERT INTO dbo.Supplies (SupplyName, Quantity, UnitPrice, ExpiryDate)
VALUES
    ('Floor Detergent',    40,  60.00,  '2027-03-15'),
    ('Bed Sheets',         100, 150.00, NULL),
    ('Towels',             120, 80.00,  NULL),
    ('Disinfectant Spray', 30,  45.75,  '2027-01-20'),
    ('Vacuum Bags',        25,  20.00,  NULL),
    ('Hand Soap',          60,  15.50,  '2027-08-01'),
    ('Air Freshener',      0,   25.00,  '2026-12-31');
GO

SELECT * FROM dbo.Supplies;


-- 1.5 Schedules (child table: Rooms, Housekeepers, Tasks)
INSERT INTO dbo.Schedules (RoomID, HouseKeeperID, TaskID, ScheduledDate, Status)
VALUES
    (1, 1, 1, '2026-12-01', 'Completed'),
    (2, 2, 2, '2026-12-01', 'Completed'),
    (3, 3, 3, '2026-12-02', 'Completed'),
    (4, 1, 4, '2026-12-02', 'Completed'),
    (5, 4, 5, '2026-12-03', 'Completed'),
    (1, 5, 3, '2026-12-05', 'Completed'),
    (2, 3, 1, '2026-12-10', 'In Progress'),
    (4, 2, 2, '2026-12-11', DEFAULT);
GO

SELECT * FROM dbo.Schedules;


-- 1.6 TaskSupplies (child table: Tasks, Supplies)
INSERT INTO dbo.TaskSupplies (TaskID, SupplyID, QuantityRequired)
VALUES
    (1, 1, 1),
    (1, 4, 1),
    (2, 2, 2),
    (3, 3, 2),
    (3, 4, 1),
    (4, 5, 1),
    (5, 3, 3);
GO

SELECT * FROM dbo.TaskSupplies;


-- 1.7 Inspections (child table: Schedules)
INSERT INTO dbo.Inspections (ScheduleID, InspectionDate, Result, Notes)
VALUES
    (1, '2026-12-01', 'Passed', 'Room is very clean'),
    (2, '2026-12-01', 'Passed', NULL),
    (3, '2026-12-02', 'Failed', 'Bathroom needs more cleaning'),
    (4, '2026-12-03', 'Passed', NULL),
    (5, '2026-12-03', 'Failed', 'Missing towels'),
    (6, DEFAULT,      'Passed', 'Good work');
GO

SELECT * FROM dbo.Inspections;


-- 1.8 UPDATE 1: mark schedule 7 as completed
UPDATE dbo.Schedules
SET Status = 'Completed'
WHERE ScheduleID = 7;
GO

-- 1.9 UPDATE 2: room 102 is now clean
UPDATE dbo.Rooms
SET Room_Status = 'Clean'
WHERE RoomNumber = '102';
GO

SELECT * FROM dbo.Schedules WHERE ScheduleID = 7;
SELECT * FROM dbo.Rooms WHERE RoomNumber = '102';


-- 1.10 DELETE 1: room 303 has no schedules
DELETE FROM dbo.Rooms
WHERE RoomNumber = '303';
GO

-- 1.11 DELETE 2: out-of-stock supply (not used by any task)
DELETE FROM dbo.Supplies
WHERE Quantity = 0;
GO

SELECT * FROM dbo.Rooms;
SELECT * FROM dbo.Supplies;


-- 1.12 TRUNCATE: create a copy of Rooms (no foreign keys reference it), then truncate it
SELECT * INTO dbo.Rooms_Copy
FROM dbo.Rooms;
GO

SELECT * FROM dbo.Rooms_Copy;   -- 6 rows

TRUNCATE TABLE dbo.Rooms_Copy;
GO

SELECT * FROM dbo.Rooms_Copy;   -- 0 rows
SELECT * FROM dbo.Rooms;        -- still 6 rows


/*==============================================================
   PART 2: Aliases, WHERE, ORDER BY, Sub-queries
  ==============================================================*/

-- 2.1 Aliases + LIKE + AND + BETWEEN + ORDER BY DESC
SELECT h.FullName AS HousekeeperName,
       h.Salary   AS MonthlySalary
FROM dbo.Housekeepers AS h
WHERE h.FullName LIKE 'A%'
  AND h.Salary BETWEEN 5000 AND 7000
ORDER BY h.Salary DESC;
GO

-- 2.2 Aliases + IN + OR + ORDER BY ASC
SELECT t.TaskName         AS Task,
       t.EstimatedMinutes AS Minutes,
       t.Priority         AS TaskPriority
FROM dbo.Tasks AS t
WHERE t.Priority IN ('High', 'Low')
   OR t.EstimatedMinutes <= 15
ORDER BY t.EstimatedMinutes ASC;
GO

-- 2.3 Aliases + AND + IS NOT NULL + ORDER BY ASC
SELECT s.SupplyName AS Supply,
       s.Quantity   AS InStock,
       s.ExpiryDate AS ExpiresOn
FROM dbo.Supplies AS s
WHERE s.ExpiryDate IS NOT NULL
  AND s.Quantity >= 30
ORDER BY s.ExpiryDate ASC;
GO

-- 2.4 Sub-query: housekeepers earning more than the average salary
SELECT h.FullName AS HousekeeperName,
       h.Salary   AS MonthlySalary
FROM dbo.Housekeepers AS h
WHERE h.Salary > (SELECT AVG(Salary) FROM dbo.Housekeepers)
ORDER BY h.Salary DESC;
GO


/*==============================================================
   PART 3: INNER, LEFT, RIGHT, FULL OUTER JOIN
  ==============================================================*/

-- 3.1 INNER JOIN (3 tables): schedules with room number and housekeeper name
SELECT s.ScheduleID,
       r.RoomNumber,
       h.FullName AS HousekeeperName,
       s.ScheduledDate,
       s.Status
FROM dbo.Schedules AS s
INNER JOIN dbo.Rooms AS r
    ON s.RoomID = r.RoomID
INNER JOIN dbo.Housekeepers AS h
    ON s.HouseKeeperID = h.HouseKeeperID
ORDER BY s.ScheduleID;
GO

-- 3.2 LEFT JOIN: all rooms, with or without schedules
SELECT r.RoomNumber,
       r.RoomType,
       s.ScheduleID,
       s.ScheduledDate
FROM dbo.Rooms AS r
LEFT JOIN dbo.Schedules AS s
    ON r.RoomID = s.RoomID
ORDER BY r.RoomNumber, s.ScheduleID;
GO

-- 3.3 RIGHT JOIN: all supplies, used by a task or not
SELECT s.SupplyName,
       ts.TaskID,
       ts.QuantityRequired
FROM dbo.TaskSupplies AS ts
RIGHT JOIN dbo.Supplies AS s
    ON ts.SupplyID = s.SupplyID
ORDER BY s.SupplyID, ts.TaskID;
GO

-- 3.4 FULL OUTER JOIN: all tasks and all supplies
SELECT t.TaskName,
       s.SupplyName,
       ts.QuantityRequired
FROM dbo.Tasks AS t
FULL OUTER JOIN dbo.TaskSupplies AS ts
    ON t.TaskID = ts.TaskID
FULL OUTER JOIN dbo.Supplies AS s
    ON ts.SupplyID = s.SupplyID
ORDER BY t.TaskID, s.SupplyID;
GO


/*==============================================================
   PART 4: COUNT, SUM, AVG, MAX, MIN, GROUP BY, HAVING
  ==============================================================*/

-- 4.1 SUM, AVG, MAX, MIN on salaries
SELECT SUM(Salary) AS TotalSalaries,
       AVG(Salary) AS AverageSalary,
       MAX(Salary) AS HighestSalary,
       MIN(Salary) AS LowestSalary
FROM dbo.Housekeepers;
GO

-- 4.2 COUNT + GROUP BY + HAVING: housekeepers with more than one schedule
SELECT h.FullName AS HousekeeperName,
       COUNT(s.ScheduleID) AS TotalSchedules
FROM dbo.Housekeepers AS h
INNER JOIN dbo.Schedules AS s
    ON h.HouseKeeperID = s.HouseKeeperID
GROUP BY h.HouseKeeperID, h.FullName
HAVING COUNT(s.ScheduleID) > 1
ORDER BY h.FullName;
GO


/*==============================================================
   PART 5: CREATE, USE and DROP Views
  ==============================================================*/

-- 5.1 View on a single table
CREATE VIEW dbo.vw_HousekeeperContacts
AS
SELECT FullName, Phone
FROM dbo.Housekeepers;
GO

SELECT * FROM dbo.vw_HousekeeperContacts;
GO

-- 5.2 View using JOIN
CREATE VIEW dbo.vw_ScheduleDetails
AS
SELECT
    s.ScheduleID,
    r.RoomNumber,
    h.FullName AS HousekeeperName,
    s.ScheduledDate,
    s.Status
FROM dbo.Schedules AS s
INNER JOIN dbo.Rooms AS r
    ON s.RoomID = r.RoomID
INNER JOIN dbo.Housekeepers AS h
    ON s.HouseKeeperID = h.HouseKeeperID;
GO

SELECT * FROM dbo.vw_ScheduleDetails
WHERE Status = 'Completed';
GO

-- 5.3 Drop a view
DROP VIEW dbo.vw_HousekeeperContacts;
GO
