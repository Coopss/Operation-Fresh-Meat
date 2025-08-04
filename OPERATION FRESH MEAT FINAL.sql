CREATE DATABASE OPERATION_FRESH_MEAT;
USE OPERATION_FRESH_MEAT;

-- bunker structure.
CREATE TABLE bunker (
    bunker_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    construction_date DATE NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    security_level ENUM('Low', 'Medium', 'High', 'Maximum'),
    structural_integrity INT CHECK (structural_integrity BETWEEN 1 AND 100),
    last_inspection DATE NOT NULL,
    commander_id INT
);

-- survivor registry.
CREATE TABLE survivor (
    survivor_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    dob DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Non-binary'),
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'),
    infection_status ENUM('Clean', 'Exposed', 'Infected', 'Carrier', 'Immune') NOT NULL DEFAULT 'Clean',
    skill_tag VARCHAR(50) NOT NULL,
    admission_date DATE NOT NULL,
    last_medical_check DATETIME,
    psychological_profile ENUM('Stable', 'Depressed', 'Anxious', 'Aggressive', 'Despondent'),
    UNIQUE KEY unique_survivor (first_name, last_name, dob),
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE
);

-- zombie threat classification.
CREATE TABLE zombie_type (
    zombie_id INT AUTO_INCREMENT PRIMARY KEY,
    classification VARCHAR(50) NOT NULL UNIQUE,
    speed_class ENUM('Slow', 'Medium', 'Fast', 'Extreme') NOT NULL,
    strength_class ENUM('Weak', 'Moderate', 'Strong', 'Extreme') NOT NULL,
    sensory_capabilities VARCHAR(100),
    infection_vector VARCHAR(50),
    avg_threat_level INT CHECK (avg_threat_level BETWEEN 1 AND 10),
    known_weaknesses TEXT
);

-- resource inventory system.
CREATE TABLE resource (
    resource_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category ENUM('Food', 'Water', 'Medical', 'Ammunition', 'Fuel', 'Tools', 'Electronics', 'Clothing', 'Hygiene') NOT NULL,
    subcategory VARCHAR(50),
    unit VARCHAR(20) NOT NULL,
    caloric_value DECIMAL(8,2),
    shelf_life_days INT,
    critical_threshold DECIMAL(10,2)
);

-- inventory management.
CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    resource_id INT,
    quantity DECIMAL(10,2) NOT NULL CHECK (quantity >= 0),
    storage_location VARCHAR(50) NOT NULL,
    storage_condition ENUM('Room Temp', 'Refrigerated', 'Frozen', 'Vacuum'),
    batch_number VARCHAR(20),
    expiry_date DATE,
    last_audit DATETIME,
    audit_by INT,
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE,
    FOREIGN KEY (resource_id) REFERENCES resource(resource_id) ON DELETE CASCADE,
    FOREIGN KEY (audit_by) REFERENCES survivor(survivor_id)
);

-- security systems.
CREATE TABLE security_system (
    system_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    system_name VARCHAR(100) NOT NULL,
    system_type ENUM('Motion Sensor', 'Camera', 'Auto-Turret', 'Perimeter Fence', 'Biometric Scanner', 'Air Filtration', 'Radiation Detector') NOT NULL,
    status ENUM('Active', 'Disabled', 'Damaged', 'Maintenance') NOT NULL DEFAULT 'Active',
    coverage_area VARCHAR(50),
    power_consumption DECIMAL(6,2),
    last_maintenance DATE,
    maintenance_interval_days INT,
    criticality ENUM('Low', 'Medium', 'High'),
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE
);

-- threat log.
CREATE TABLE threat_log (
    threat_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    threat_type ENUM('Zombie Horde', 'Raiders', 'Infiltration', 'Internal Outbreak', 'Infected Wildlife', 'Environmental Hazard') NOT NULL,
    zombie_type_id INT,
    severity INT NOT NULL CHECK (severity BETWEEN 1 AND 10),
    timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    duration_minutes INT,
    entry_point VARCHAR(50),
    casualties INT,
    resolved BOOLEAN NOT NULL DEFAULT FALSE,
    resolution_method VARCHAR(100),
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE,
    FOREIGN KEY (zombie_type_id) REFERENCES zombie_type(zombie_id)
);

-- mission operations.
CREATE TABLE mission (
    mission_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    mission_code VARCHAR(20) UNIQUE NOT NULL,
    mission_type ENUM('Supply Run', 'Recon', 'Rescue', 'Zombie Clearance', 'Intel Gathering', 'Alliance Contact', 'Infrastructure Repair') NOT NULL,
    objective TEXT NOT NULL,
    leader_id INT,
    departure_time DATETIME NOT NULL,
    planned_return DATETIME NOT NULL,
    actual_return DATETIME,
    success_level INT CHECK (success_level BETWEEN 1 AND 5),
    casualties INT NOT NULL DEFAULT 0 CHECK (casualties >= 0),
    resources_used JSON,
    findings_report TEXT,
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE,
    FOREIGN KEY (leader_id) REFERENCES survivor(survivor_id)
);

-- mission participants.
CREATE TABLE mission_participant (
    mission_id INT,
    survivor_id INT,
    role VARCHAR(50) NOT NULL,
    equipment_assigned JSON,
    status ENUM('Assigned', 'Returned', 'Injured', 'Deceased', 'MIA') NOT NULL DEFAULT 'Assigned',
    PRIMARY KEY (mission_id, survivor_id),
    FOREIGN KEY (mission_id) REFERENCES mission(mission_id) ON DELETE CASCADE,
    FOREIGN KEY (survivor_id) REFERENCES survivor(survivor_id) ON DELETE CASCADE
);

-- medical records.
CREATE TABLE medical_record (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    survivor_id INT,
    diagnosis VARCHAR(100) NOT NULL,
    symptoms TEXT,
    treatment TEXT,
    medication_administered JSON,
    attending_medic INT,
    record_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    criticality ENUM('Low', 'Medium', 'High', 'Critical'),
    quarantine_required BOOLEAN DEFAULT FALSE,
    quarantine_end DATETIME,
    FOREIGN KEY (survivor_id) REFERENCES survivor(survivor_id) ON DELETE CASCADE,
    FOREIGN KEY (attending_medic) REFERENCES survivor(survivor_id)
);

-- energy management.
CREATE TABLE energy_source (
    source_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    source_type ENUM('Generator', 'Solar', 'Wind', 'Battery', 'Geothermal') NOT NULL,
    fuel_type VARCHAR(50),
    current_capacity DECIMAL(8,2),
    max_capacity DECIMAL(8,2),
    output_kw DECIMAL(8,2),
    last_maintenance DATE,
    maintenance_due DATE,
    operational_status ENUM('Online', 'Offline', 'Degraded'),
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE
);

-- environmental quality.
CREATE TABLE environmental_quality (
    reading_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    reading_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    air_quality_index INT,
    co2_level DECIMAL(6,2),
    radiation_level DECIMAL(8,4),
    water_purity DECIMAL(5,2) CHECK (water_purity BETWEEN 0 AND 100),
    temperature DECIMAL(5,2),
    humidity DECIMAL(5,2),
    pathogen_detected BOOLEAN,
    reading_location VARCHAR(50),
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE
);

-- hydroponics system.
CREATE TABLE hydroponics (
    pod_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    crop_type VARCHAR(50) NOT NULL,
    planting_date DATE NOT NULL,
    harvest_date DATE,
    growth_stage ENUM('Seedling', 'Vegetative', 'Flowering', 'Harvest'),
    nutrient_level DECIMAL(5,2),
    ph_level DECIMAL(3,1),
    yield_kg DECIMAL(5,2),
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE
);

-- communications log.
CREATE TABLE comm_log (
    comm_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    contact_name VARCHAR(100),
    frequency_mhz DECIMAL(8,3),
    direction ENUM('Incoming', 'Outgoing'),
    message_type ENUM('Distress', 'Status', 'Intel', 'Alliance'),
    message TEXT,
    timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    verified BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE
);

-- waste management.
CREATE TABLE waste_management (
    disposal_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    waste_type ENUM('Organic', 'Hazardous', 'Medical', 'General'),
    quantity_kg DECIMAL(8,2),
    disposal_method ENUM('Incineration', 'Chemical', 'Burial', 'Compost'),
    disposal_time DATETIME NOT NULL,
    handled_by INT,
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE,
    FOREIGN KEY (handled_by) REFERENCES survivor(survivor_id)
);

-- survivor skills.
CREATE TABLE survivor_skill (
    skill_id INT AUTO_INCREMENT PRIMARY KEY,
    survivor_id INT,
    skill_category ENUM('Combat', 'Medical', 'Technical', 'Survival', 'Leadership'),
    skill_name VARCHAR(100) NOT NULL,
    proficiency INT CHECK (proficiency BETWEEN 1 AND 5),
    certification TEXT,
    last_used DATE,
    FOREIGN KEY (survivor_id) REFERENCES survivor(survivor_id) ON DELETE CASCADE
);

-- bunker relations.
CREATE TABLE bunker_relations (
    relation_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker1_id INT,
    bunker2_id INT,
    relation_type ENUM('Allied', 'Neutral', 'Hostile', 'Trade Partner'),
    last_contact DATE,
    distance_km DECIMAL(6,2),
    FOREIGN KEY (bunker1_id) REFERENCES bunker(bunker_id),
    FOREIGN KEY (bunker2_id) REFERENCES bunker(bunker_id),
    CHECK (bunker1_id != bunker2_id)
);

-- weapons inventory.
CREATE TABLE weapon (
    weapon_id INT AUTO_INCREMENT PRIMARY KEY,
    bunker_id INT,
    weapon_type ENUM('Firearm', 'Melee', 'Explosive', 'Trap'),
    model VARCHAR(50) NOT NULL,
    caliber VARCHAR(20),
    quantity INT NOT NULL CHECK (quantity > 0),
    `condition` ENUM('New', 'Good', 'Worn', 'Damaged') DEFAULT 'Good',
    last_maintenance DATE,
    location VARCHAR(50),
    FOREIGN KEY (bunker_id) REFERENCES bunker(bunker_id) ON DELETE CASCADE
);

-- bunkers.
INSERT INTO bunker (name, latitude, longitude, construction_date, capacity, security_level, structural_integrity, last_inspection) 
VALUES 
('Alpha Refuge', 34.0522, -118.2437, '2023-01-15', 150, 'Maximum', 92, '2023-12-01'),
('Omega Stronghold', 40.7128, -74.0060, '2022-11-20', 200, 'High', 85, '2023-11-25'),
('Valkyrie Base', 41.8781, -87.6298, '2023-03-10', 80, 'Maximum', 95, '2023-12-03');

-- zombie types.
INSERT INTO zombie_type (classification, speed_class, strength_class, sensory_capabilities, infection_vector, avg_threat_level, known_weaknesses)
VALUES
('Walker', 'Slow', 'Weak', 'Hearing, Movement', 'Bodily Fluids', 3, 'Headshots, Fire'),
('Runner', 'Fast', 'Moderate', 'Hearing, Sight', 'Saliva', 7, 'Leg shots, Obstacles'),
('Bloater', 'Slow', 'Strong', 'Vibration Sense', 'Spores', 8, 'Fire, Explosives'),
('Screamer', 'Medium', 'Weak', 'Enhanced Hearing', 'Sonic Cry', 6, 'Silencing, Headshots'),
('Hunter', 'Extreme', 'Strong', 'Thermal Imaging', 'Claw Scratch', 9, 'Flashbangs, Traps');

-- survivors (alpha refuge).
INSERT INTO survivor (bunker_id, first_name, last_name, dob, gender, blood_type, infection_status, skill_tag, admission_date, last_medical_check, psychological_profile)
VALUES
(1, 'Rick', 'Grimes', '1978-05-15', 'Male', 'O+', 'Clean', 'Tactical Leadership', '2023-09-01', '2023-12-04 10:30:00', 'Stable'),
(1, 'Michonne', 'Hawthorne', '1985-03-14', 'Female', 'A-', 'Immune', 'Blade Specialist', '2023-08-22', '2023-12-03 14:15:00', 'Aggressive'),
(1, 'Eugene', 'Porter', '1980-11-30', 'Male', 'AB+', 'Exposed', 'Engineer', '2023-10-17', '2023-12-04 09:00:00', 'Anxious'),
(1, 'Rosita', 'Espinosa', '1992-09-18', 'Female', 'B+', 'Clean', 'Field Medic', '2023-11-01', '2023-12-02 16:45:00', 'Stable'),
(1, 'Daryl', 'Dixon', '1979-01-15', 'Male', 'O-', 'Clean', 'Tracker', '2023-07-10', '2023-12-01 11:20:00', 'Stable'),
(1, 'Carol', 'Peletier', '1980-08-12', 'Female', 'A+', 'Clean', 'Strategy', '2023-08-19', '2023-12-03 13:10:00', 'Depressed'),
(1, 'Glenn', 'Rhee', '1990-02-20', 'Male', 'B-', 'Infected', 'Scout', '2023-09-25', '2023-12-04 08:30:00', 'Despondent');

-- resources.
INSERT INTO resource (name, category, subcategory, unit, caloric_value, shelf_life_days, critical_threshold)
VALUES
('Canned Beans', 'Food', 'Non-perishable', 'cans', 250, 1825, 100),
('Bottled Water', 'Water', 'Purified', 'liters', NULL, 730, 500),
('Antibiotics - Amoxicillin', 'Medical', 'Pharmaceutical', 'doses', NULL, 365, 50),
('5.56mm NATO Rounds', 'Ammunition', 'Rifle', 'rounds', NULL, NULL, 2000),
('Diesel Fuel', 'Fuel', 'Liquid', 'liters', NULL, 180, 300),
('Suture Kit', 'Medical', 'Surgical', 'kits', NULL, NULL, 10),
('MRE Pack', 'Food', 'Emergency', 'packs', 1200, 1095, 200),
('Water Purification Tablets', 'Water', 'Treatment', 'tablets', NULL, 730, 1000);

-- inventory.
INSERT INTO inventory (bunker_id, resource_id, quantity, storage_location, storage_condition, batch_number, expiry_date, last_audit)
VALUES
(1, 1, 420, 'Pantry A3', 'Room Temp', 'CB-2023-Q3', '2028-06-30', '2023-12-01 14:00:00'),
(1, 2, 1200, 'Water Tank 2', 'Room Temp', 'BW-2023-10', '2025-10-01', '2023-12-02 10:30:00'),
(1, 3, 85, 'Med Cold Storage', 'Refrigerated', 'AMOX-2023-11', '2024-11-30', '2023-12-03 09:15:00'),
(1, 4, 3200, 'Armory Vault', 'Room Temp', 'NATO-2023-08', NULL, '2023-11-30 16:45:00'),
(1, 5, 280, 'Generator Room', 'Room Temp', 'DIES-2023-09', '2024-03-15', '2023-12-01 11:20:00'),
(1, 8, 750, 'Medical Cabinet 4', 'Room Temp', 'WPT-2023-12', '2025-12-31', '2023-12-04 08:00:00');

-- security systems.
INSERT INTO security_system (bunker_id, system_name, system_type, status, coverage_area, power_consumption, last_maintenance, maintenance_interval_days, criticality)
VALUES
(1, 'Main Gate Turret', 'Auto-Turret', 'Active', 'Main Entrance', 2.5, '2023-11-28', 14, 'High'),
(1, 'Perimeter Sensor Net', 'Motion Sensor', 'Active', 'Exterior Perimeter', 1.2, '2023-12-01', 7, 'Critical'),
(1, 'Bio-Air Filtration', 'Air Filtration', 'Active', 'All Interior', 5.8, '2023-11-25', 30, 'Critical'),
(1, 'Command Center CCTV', 'Camera', 'Maintenance', 'Command Center', 0.8, '2023-11-20', 60, 'Medium'),
(1, 'Radiation Shield', 'Radiation Detector', 'Active', 'All Exterior', 3.2, '2023-11-30', 30, 'High');

-- threat logs.
INSERT INTO threat_log (bunker_id, threat_type, zombie_type_id, severity, timestamp, duration_minutes, entry_point, casualties, resolved, resolution_method)
VALUES
(1, 'Zombie Horde', 1, 7, '2023-12-03 03:15:00', 45, 'Southeast Vent', 0, TRUE, 'Auto-turret suppression'),
(1, 'Internal Outbreak', 2, 9, '2023-11-28 19:30:00', 120, 'Barracks C', 2, TRUE, 'Containment protocol'),
(1, 'Infected Wildlife', 5, 6, '2023-12-01 14:20:00', 30, 'Waste Disposal', 1, TRUE, 'Fire team engagement'),
(1, 'Raiders', NULL, 8, '2023-11-25 22:45:00', 90, 'Main Gate', 0, TRUE, 'Negotiation + warning shots');

-- missions.
INSERT INTO mission (bunker_id, mission_code, mission_type, objective, leader_id, departure_time, planned_return, actual_return, success_level, casualties, resources_used, findings_report)
VALUES
(1, 'SR-1203', 'Supply Run', 'Retrieve medical supplies from downtown hospital', 1, '2023-12-02 04:00:00', '2023-12-02 12:00:00', '2023-12-02 14:30:00', 3, 1, 
 '{"fuel": "50 liters", "ammo": "120 rounds", "medical": "2 trauma kits"}', 
 'Hospital overrun by Runners. Partial supplies recovered. New zombie variant observed.'),
(1, 'REC-1204', 'Recon', 'Survey northern subway tunnels', 5, '2023-12-04 06:00:00', '2023-12-04 10:00:00', '2023-12-04 09:15:00', 4, 0, 
 '{"fuel": "20 liters", "ammo": "30 rounds"}',
 'Tunnel system clear. Potential expansion site located.'),
(1, 'RES-1205', 'Rescue', 'Extract survivors from university lab', 1, '2023-12-05 03:00:00', '2023-12-05 08:00:00', NULL, NULL, 0, 
 '{"fuel": "60 liters", "ammo": "200 rounds", "medical": "3 trauma kits"}', 
 NULL);

-- mission participants.
INSERT INTO mission_participant (mission_id, survivor_id, role, equipment_assigned, status)
VALUES
(1, 1, 'Team Leader', '{"primary": "M4 Carbine", "secondary": "9mm Pistol", "gear": "Night Vision"}', 'Returned'),
(1, 4, 'Medic', '{"primary": "Shotgun", "medical": "Trauma Kit"}', 'Returned'),
(1, 7, 'Scout', '{"primary": "SMG", "gear": "Binoculars"}', 'Deceased'),
(2, 5, 'Lead Scout', '{"primary": "Crossbow", "gear": "Infrared Goggles"}', 'Returned'),
(2, 6, 'Support', '{"primary": "Pistol", "gear": "Map Kit"}', 'Returned'),
(3, 1, 'Team Leader', '{"primary": "Assault Rifle", "gear": "Comms Headset"}', 'Assigned'),
(3, 2, 'Close Combat', '{"primary": "Katana", "secondary": "Pistol"}', 'Assigned'),
(3, 4, 'Medic', '{"medical": "Advanced Trauma Kit"}', 'Assigned');

-- medical records.
INSERT INTO medical_record (survivor_id, diagnosis, symptoms, treatment, medication_administered, attending_medic, record_time, criticality, quarantine_required, quarantine_end)
VALUES
(3, 'Zombie Exposure', 'Anxiety, elevated heart rate', 'Antiviral prophylaxis, observation', '["Antiviral-7", "Sedative"]', 4, '2023-12-01 16:20:00', 'High', TRUE, '2023-12-08 16:20:00'),
(7, 'Gunshot Wound', 'Chest trauma, blood loss', 'Emergency surgery, blood transfusion', '["Painkillers", "Antibiotics"]', 4, '2023-12-02 15:45:00', 'Critical', FALSE, NULL),
(6, 'Depressive Episode', 'Withdrawal, insomnia', 'Counseling, medication', '["Antidepressant-4"]', 4, '2023-12-03 11:30:00', 'Low', FALSE, NULL);

-- energy sources.
INSERT INTO energy_source (bunker_id, source_type, fuel_type, current_capacity, max_capacity, output_kw, last_maintenance, maintenance_due, operational_status)
VALUES
(1, 'Generator', 'Diesel', 280, 1000, 15.5, '2023-11-20', '2023-12-20', 'Online'),
(1, 'Solar', NULL, 420, 500, 8.2, '2023-11-25', '2024-02-25', 'Degraded'),
(1, 'Battery', NULL, 850, 1200, 12.0, '2023-11-28', '2024-05-28', 'Online');

-- environmental quality.
INSERT INTO environmental_quality (bunker_id, reading_time, air_quality_index, co2_level, radiation_level, water_purity, temperature, humidity, pathogen_detected, reading_location)
VALUES
(1, '2023-12-04 08:00:00', 45, 420.5, 0.12, 99.8, 21.5, 45.2, FALSE, 'Living Quarters'),
(1, '2023-12-04 08:00:00', 68, 650.2, 0.15, 98.7, 22.1, 50.3, FALSE, 'Medical Bay'),
(1, '2023-12-04 08:00:00', 85, 1200.7, 0.05, 99.2, 20.8, 48.7, TRUE, 'Waste Processing');

-- hydroponics.
INSERT INTO hydroponics (bunker_id, crop_type, planting_date, harvest_date, growth_stage, nutrient_level, ph_level, yield_kg)
VALUES
(1, 'Lettuce', '2023-11-20', '2023-12-15', 'Vegetative', 85.2, 6.2, NULL),
(1, 'Tomatoes', '2023-11-15', '2023-12-20', 'Flowering', 78.5, 5.8, NULL),
(1, 'Potatoes', '2023-11-01', '2024-01-10', 'Vegetative', 92.0, 6.0, NULL);

-- communications.
INSERT INTO comm_log (bunker_id, contact_name, frequency_mhz, direction, message_type, message, timestamp, verified)
VALUES
(1, 'Refuge Camp Gamma', 38.500, 'Incoming', 'Status', 'Supplies enroute ETA 48h', '2023-12-03 14:22:10', TRUE),
(1, 'Military Outpost 7', 104.200, 'Incoming', 'Intel', 'Vaccine research stolen by raiders', '2023-12-04 03:45:33', FALSE),
(1, NULL, 120.100, 'Outgoing', 'Distress', 'SOS - Under heavy attack at university', '2023-12-05 04:30:15', TRUE);

-- waste management.
INSERT INTO waste_management (bunker_id, waste_type, quantity_kg, disposal_method, disposal_time, handled_by)
VALUES
(1, 'Medical', 8.5, 'Incineration', '2023-12-04 09:30:00', 4),
(1, 'Organic', 25.3, 'Compost', '2023-12-04 10:15:00', 6),
(1, 'Hazardous', 3.2, 'Chemical', '2023-12-03 16:45:00', 3);

-- skills.
INSERT INTO survivor_skill (survivor_id, skill_category, skill_name, proficiency, certification, last_used)
VALUES
(1, 'Leadership', 'Crisis Management', 5, 'Police Academy', '2023-12-05'),
(1, 'Combat', 'Firearms', 4, 'SWAT Training', '2023-12-02'),
(2, 'Combat', 'Bladed Weapons', 5, NULL, '2023-12-01'),
(3, 'Technical', 'Electrical Engineering', 4, 'PhD Electrical Eng', '2023-11-30'),
(4, 'Medical', 'Trauma Surgery', 5, 'MD General Surgery', '2023-12-02'),
(5, 'Survival', 'Tracking', 5, NULL, '2023-12-04'),
(6, 'Leadership', 'Strategy', 4, NULL, '2023-11-28');

-- bunker relations.
INSERT INTO bunker_relations (bunker1_id, bunker2_id, relation_type, last_contact, distance_km)
VALUES
(1, 2, 'Allied', '2023-12-01', 3940.2),
(1, 3, 'Trade Partner', '2023-11-28', 3210.5),
(2, 3, 'Neutral', '2023-11-25', 1265.8);

-- weapons.
INSERT INTO weapon (bunker_id, weapon_type, model, caliber, quantity, `condition`, last_maintenance, location)
VALUES
(1, 'Firearm', 'AR-15', '5.56mm', 12, 'Good', '2023-12-01', 'Armory Rack A'),
(1, 'Melee', 'Fire Axe', NULL, 8, 'Worn', NULL, 'Barracks C'),
(1, 'Explosive', 'Frag Grenade', NULL, 24, 'New', NULL, 'Secure Locker 7'),
(1, 'Trap', 'Motion-Activated Net', NULL, 5, 'Good', '2023-11-30', 'Storage Room 3');