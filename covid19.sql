-- =============================
-- COVID-19 Vaccination & Case Tracking
-- =============================

-- Step 0: Create and use schema
DROP DATABASE IF EXISTS covid_tracker;
CREATE DATABASE covid_tracker;
USE covid_tracker;

-- Step 1: Create Tables

-- Vaccination Centers
CREATE TABLE Vaccination_Centers (
    center_id INT PRIMARY KEY AUTO_INCREMENT,
    center_name VARCHAR(100) NOT NULL,
    location VARCHAR(50) NOT NULL
);

-- Vaccination Records
CREATE TABLE Vaccination_Records (
    record_id INT PRIMARY KEY AUTO_INCREMENT,
    center_id INT NOT NULL,
    vacc_date DATE NOT NULL,
    people_vaccinated INT NOT NULL,
    FOREIGN KEY (center_id) REFERENCES Vaccination_Centers(center_id) ON DELETE CASCADE
);

-- COVID Cases
CREATE TABLE Covid_Cases (
    case_id INT PRIMARY KEY AUTO_INCREMENT,
    location VARCHAR(50) NOT NULL,
    case_date DATE NOT NULL,
    new_cases INT NOT NULL,
    recoveries INT NOT NULL,
    deaths INT NOT NULL
);

-- Step 2: Insert Sample Data

-- Vaccination Centers
INSERT INTO Vaccination_Centers (center_name, location)
VALUES
('City Hospital Center', 'City A'),
('Community Health Center', 'City B'),
('Downtown Clinic', 'City C'),
('Suburb Medical Center', 'City D'),
('Central Vaccination Hub', 'City E');

-- Vaccination Records (dummy realistic data)
INSERT INTO Vaccination_Records (center_id, vacc_date, people_vaccinated)
VALUES
(1, '2025-08-01', 500),
(1, '2025-08-02', 600),
(2, '2025-08-01', 400),
(2, '2025-08-03', 550),
(3, '2025-08-02', 300),
(3, '2025-08-04', 450),
(4, '2025-08-01', 350),
(4, '2025-08-03', 500),
(5, '2025-08-02', 700),
(5, '2025-08-04', 800);

-- COVID Cases
INSERT INTO Covid_Cases (location, case_date, new_cases, recoveries, deaths)
VALUES
('City A', '2025-08-01', 50, 30, 1),
('City A', '2025-08-02', 45, 35, 0),
('City B', '2025-08-01', 60, 40, 2),
('City B', '2025-08-02', 55, 45, 1),
('City C', '2025-08-01', 40, 20, 0),
('City C', '2025-08-02', 35, 25, 1),
('City D', '2025-08-01', 30, 15, 0),
('City D', '2025-08-02', 25, 20, 0),
('City E', '2025-08-01', 70, 50, 2),
('City E', '2025-08-02', 65, 55, 1);

-- Step 3: Queries for Insights

-- 3.1 Vaccination rate over time by location
SELECT vc.location, vr.vacc_date, SUM(vr.people_vaccinated) AS total_vaccinated
FROM Vaccination_Records vr
JOIN Vaccination_Centers vc ON vr.center_id = vc.center_id
GROUP BY vc.location, vr.vacc_date
ORDER BY vc.location, vr.vacc_date;

-- 3.2 Correlation: Vaccinations vs drop in new cases (weekly sum)
SELECT 
    vc.location,
    SUM(vr.people_vaccinated) AS total_vaccinated,
    SUM(cc.new_cases) AS total_new_cases
FROM Vaccination_Records vr
JOIN Vaccination_Centers vc ON vr.center_id = vc.center_id
JOIN Covid_Cases cc ON vc.location = cc.location
WHERE cc.case_date BETWEEN '2025-08-01' AND '2025-08-04'
GROUP BY vc.location
ORDER BY vc.location;

-- 3.3 Top 5 locations with highest vaccination coverage
SELECT vc.location, SUM(vr.people_vaccinated) AS total_vaccinated
FROM Vaccination_Records vr
JOIN Vaccination_Centers vc ON vr.center_id = vc.center_id
GROUP BY vc.location
ORDER BY total_vaccinated DESC
LIMIT 5;

-- 3.4 Locations where cases rose despite vaccination efforts
SELECT cc.location, SUM(cc.new_cases) AS total_new_cases, SUM(vr.people_vaccinated) AS total_vaccinated
FROM Covid_Cases cc
JOIN Vaccination_Centers vc ON cc.location = vc.location
JOIN Vaccination_Records vr ON vc.center_id = vr.center_id
GROUP BY cc.location
HAVING SUM(cc.new_cases) > 50 AND SUM(vr.people_vaccinated) > 500;

-- 3.5 Verify inserted data
SELECT * FROM Vaccination_Centers;
SELECT * FROM Vaccination_Records;
SELECT * FROM Covid_Cases;