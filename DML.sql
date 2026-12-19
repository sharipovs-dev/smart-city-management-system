-- Smart City Management System | PostgreSQL and Supabase
-- Run once after DDL.sql on newly created, empty smart_city tables.
-- SERIAL assigns IDs starting at 1 in the order shown below.
-- Fictional data for Nicosia as of 15 December 2026 at 18:00.

SET search_path TO smart_city;
BEGIN;

-- 1. Residents and addresses
-- Maya Ali is resident 1. Some residents have yet to report a fault.
INSERT INTO residents (full_name, email, phone_number)
VALUES
    ('Maya Ali',       'maya@example.com',    '+357 00 341201'),
    ('Amina Nouri',    'amina@example.com',   '+357 00 341202'),
    ('Andreas Petrou', 'andreas@example.com', '+357 00 341203'),
    ('Leyla Aydin',    'leyla@example.com',   '+357 00 341204'),
    ('Owen Reed',      'owen@example.com',    '+357 00 341205'),
    ('Eleni Costa',    'eleni@example.com',   '+357 00 341206'),
    ('Tariq Mansour',  'tariq@example.com',   '+357 00 341207'),
    ('Cem Arda',       'cem@example.com',     '+357 00 341208'),
    ('Iris Nicolaou',  'iris@example.com',    '+357 00 341209'),
    ('Grace Cole',     'grace@example.com',   '+357 00 341210'),
    ('Sofia Markou',   'sofia@example.com',   '+357 00 341211'),
    ('Ali Deniz',      'ali@example.com',     '+357 00 341212'),
    ('Mina Aziz',      'mina@example.com',    '+357 00 341213'),
    ('Leo Georgiou',   'leo@example.com',     '+357 00 341214'),
    ('Lara Kaya',      'lara@example.com',    '+357 00 341215');

INSERT INTO addresses (city, district, street_name, landmark)
VALUES
    ('Nicosia', 'City Centre',    'Library Street', 'Library entrance'),
    ('Nicosia', 'City Centre',    'Olive Avenue',   'Central square'),
    ('Nicosia', 'Kaimakli',       'Mill Street',    'Bus shelter'),
    ('Nicosia', 'Kaimakli',       'Myrtle Walk',    'Orchard park'),
    ('Nicosia', 'Pallouriotissa', 'Atlas Street',   'Pharmacy'),
    ('Nicosia', 'Pallouriotissa', 'Maple Path',     'Playground gate'),
    ('Nicosia', 'Lykavitos',      'Cedar Road',     'College crossing'),
    ('Nicosia', 'Lykavitos',      'Elm Road',       'Health centre'),
    ('Nicosia', 'Faneromeni',     'Fig Street',     'Shopping arcade'),
    ('Nicosia', 'Faneromeni',     'Orange Walk',    'Pocket park'),
    ('Nicosia', 'City Centre',    'Palm Road',      'Market hall'),
    ('Nicosia', 'Kaimakli',       'Oak Lane',       'School gate'),
    ('Nicosia', 'Lykavitos',      'Pine Avenue',    'Sports centre'),
    ('Nicosia', 'Faneromeni',     'Rose Lane',      'Bus stop'),
    ('Nicosia', 'Pallouriotissa', 'Garden Road',    'Car park');

-- 2. Departments and issue types
INSERT INTO departments (department_name)
VALUES
    ('Public Works'),
    ('Water Supply'),
    ('Waste Collection'),
    ('Parks and Trees'),
    ('Traffic Signals'),
    ('Street Cleaning'),
    ('Stormwater Drainage'),
    ('Parking Services'),
    ('Public Transport'),
    ('Animal Welfare'),
    ('Building Maintenance'),
    ('Sports Facilities'),
    ('Market Services'),
    ('Environmental Health'),
    ('Accessibility Services');

-- Each issue type has a responsible department and a target in hours.
INSERT INTO issue_types (type_name, department_id, target_hours)
VALUES
    ('Broken streetlight', 1, 48),
    ('Pothole', 1, 72),
    ('Water main leak', 2, 12),
    ('Low water pressure', 2, 24),
    ('Missed collection', 3, 24),
    ('Overflowing recycling bin', 3, 24),
    ('Fallen branch', 4, 12),
    ('Damaged playground seat', 4, 48),
    ('Pedestrian signal fault', 5, 12),
    ('Crossing button fault', 5, 24),
    ('Litter on pavement', 6, 24),
    ('Blocked storm drain', 7, 12),
    ('Parking meter fault', 8, 48),
    ('Damaged bus shelter', 9, 72),
    ('Stray dog report', 10, 8),
    ('Leaking roof', 11, 48),
    ('Damaged court fence', 12, 72),
    ('Broken market stall', 13, 48),
    ('Noise complaint', 14, 24),
    ('Obstructed access ramp', 15, 8);

-- 3. Staff and service requests
INSERT INTO staff (department_id, full_name, work_email)
VALUES
    (1, 'Aylin Ersoy',      'aylin@city.example'),
    (1, 'Kerem Aydin',      'kerem@city.example'),
    (2, 'Melis Aksoy',      'melis@city.example'),
    (2, 'Panayiotis Neou',  'panayiotis@city.example'),
    (3, 'Hakan Serin',      'hakan@city.example'),
    (3, 'Zara Ozturk',      'zara@city.example'),
    (4, 'Dilan Yilmaz',     'dilan@city.example'),
    (4, 'Elias Demetriou',  'elias@city.example'),
    (5, 'Eren Kara',        'eren@city.example'),
    (5, 'Melina Stavrou',   'melina@city.example'),
    (6, 'Anna Loizou',      'anna@city.example'),
    (7, 'Rami Musa',        'rami@city.example'),
    (8, 'Elif Kaya',        'elif@city.example'),
    (9, 'Maria Andreou',    'maria@city.example'),
    (10, 'Can Demir',       'can@city.example'),
    (11, 'Nikos Georgiou',  'nikos@city.example'),
    (12, 'Alex Petrou',     'alex@city.example'),
    (13, 'Ada Yildiz',      'ada@city.example'),
    (14, 'Hana Salem',      'hana@city.example'),
    (15, 'Theo Kyriacou',   'theo@city.example');

-- Each request starts with the default status Open.
-- Requests 1 and 7 share a resident and an address but describe different faults.
INSERT INTO service_requests
    (resident_id, address_id, issue_type_id, description, reported_at)
VALUES
    (1, 1, 1, 'Streetlight flickers outside the library.', '2026-11-20 18:30'),
    (2, 3, 3, 'Water is leaking near the bus shelter.',    '2026-10-16 07:00'),
    (3, 2, 5, 'The collection truck missed two bins.',     '2026-12-14 09:00'),
    (4, 6, 8, 'A playground swing seat is cracked.',       '2026-12-14 10:00'),
    (5, 5, 2, 'Deep pothole in front of the pharmacy.',    '2026-12-11 08:00'),
    (2, 8, 4, 'Water pressure is low at the clinic.',      '2026-12-15 07:00'),
    (1, 1, 2, 'Pothole in the library access road.',       '2026-12-12 09:00'),
    (6, 7, 6, 'The recycling bin is overflowing.',         '2026-12-15 11:30'),
    (7, 4, 1, 'Park entrance light stays on all day.',     '2026-12-15 14:00'),
    (8, 12, 9, 'The crossing light is dark.',              '2026-12-15 12:00'),
    (9, 9, 11, 'Litter covers the arcade entrance.',       '2026-12-14 08:00'),
    (10, 10, 12, 'Leaves are blocking a drain.',           '2026-12-15 09:00'),
    (11, 15, 13, 'Meter 12 rejects all coins.',            '2026-12-14 08:00'),
    (12, 14, 14, 'A shelter panel is cracked.',            '2026-12-15 16:00'),
    (13, 11, 20, 'Boxes block the market access ramp.',    '2026-12-15 17:30');

-- 4. Assignments and staff notes
-- A NULL release time means the employee is still assigned.
-- Requests 8 and 15 are waiting for staff.
INSERT INTO request_assignments (request_id, staff_id, assigned_at)
VALUES
    (1, 1, '2026-11-20 18:50'),
    (1, 2, '2026-11-20 18:50'),
    (2, 3, '2026-10-16 07:15'),
    (3, 5, '2026-12-14 09:30'),
    (4, 7, '2026-12-14 10:20'),
    (5, 1, '2026-12-11 08:30'),
    (5, 2, '2026-12-11 08:30'),
    (6, 3, '2026-12-15 07:20'),
    (6, 4, '2026-12-15 07:20'),
    (7, 1, '2026-12-12 09:30'),
    (9, 2, '2026-12-15 14:15'),
    (10, 9, '2026-12-15 12:15'),
    (11, 11, '2026-12-14 08:30'),
    (12, 12, '2026-12-15 09:15'),
    (13, 13, '2026-12-14 08:30'),
    (14, 14, '2026-12-15 16:20');

-- Staff can record scheduling notes before field work begins.
INSERT INTO request_notes (request_id, staff_id, note_text, created_at)
VALUES
    (1, 1, 'Inspected the lamp and socket.',       '2026-11-21 08:30'),
    (1, 2, 'Replacement bulb ordered.',            '2026-11-21 14:00'),
    (1, 1, 'Fitted the bulb and tested the light.', '2026-11-22 12:30'),
    (2, 3, 'Located the leaking joint.',           '2026-10-16 07:45'),
    (2, 3, 'Sealed the joint and restored water.', '2026-10-16 15:00'),
    (3, 5, 'Waiting for a spare truck.',           '2026-12-14 10:00'),
    (4, 7, 'Requested the swing model number.',    '2026-12-14 11:00'),
    (5, 1, 'Measured the pothole for patching.', '2026-12-11 09:00'),
    (5, 2, 'Waiting for the asphalt delivery.',    '2026-12-14 13:00'),
    (6, 3, 'Clinic confirmed access to the meter.',   '2026-12-15 08:00'),
    (7, 1, 'Inspected the damaged road surface.',     '2026-12-12 10:00'),
    (10, 9, 'Started testing the crossing signal.',      '2026-12-15 12:20'),
    (11, 11, 'Started clearing the arcade entrance.',      '2026-12-14 08:50'),
    (12, 12, 'Drain crew due this evening.',       '2026-12-15 09:30'),
    (13, 13, 'Requested a spare coin reader.',     '2026-12-14 09:00'),
    (14, 14, 'Glass crew scheduled for tomorrow.', '2026-12-15 16:40'),
    (3, 5, 'Collected both bins on the return trip.', '2026-12-15 10:00'),
    (4, 7, 'Fitted and checked the new swing seat.', '2026-12-15 10:00'),
    (6, 3, 'Adjusted the valve and tested pressure.', '2026-12-15 13:00'),
    (9, 2, 'Reset the daylight sensor.', '2026-12-15 16:00');

-- 5. Record the work and release staff
-- Open events already exist. Update each group after inserting its events.
INSERT INTO request_status_history (request_id, status, changed_at)
VALUES
    (1, 'In Progress', '2026-11-21 08:30'),
    (2, 'In Progress', '2026-10-16 07:45'),
    (3, 'In Progress', '2026-12-14 10:00'),
    (4, 'In Progress', '2026-12-14 12:00'),
    (5, 'In Progress', '2026-12-11 09:00'),
    (6, 'In Progress', '2026-12-15 09:00'),
    (7, 'In Progress', '2026-12-12 10:00'),
    (9, 'In Progress', '2026-12-15 14:30'),
    (10, 'In Progress', '2026-12-15 12:20'),
    (11, 'In Progress', '2026-12-14 08:50'),
    (13, 'In Progress', '2026-12-14 09:00');

UPDATE service_requests SET status = 'In Progress'
WHERE request_id IN (1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 13);

INSERT INTO request_status_history (request_id, status, changed_at)
VALUES
    (1, 'Resolved', '2026-11-22 12:30'),
    (2, 'Resolved', '2026-10-16 15:00'),
    (3, 'Resolved', '2026-12-15 10:00'),
    (4, 'Resolved', '2026-12-15 10:00'),
    (6, 'Resolved', '2026-12-15 13:00'),
    (9, 'Resolved', '2026-12-15 16:00'),
    (13, 'Resolved', '2026-12-14 20:00');

UPDATE service_requests SET status = 'Resolved'
WHERE request_id IN (1, 2, 3, 4, 6, 9, 13);

-- End each assignment at resolution, including both crew members.
UPDATE request_assignments SET released_at = '2026-11-22 12:30'
WHERE request_id = 1;
UPDATE request_assignments SET released_at = '2026-10-16 15:00'
WHERE request_id = 2;
UPDATE request_assignments SET released_at = '2026-12-15 10:00'
WHERE request_id IN (3, 4);
UPDATE request_assignments SET released_at = '2026-12-15 13:00'
WHERE request_id = 6;
UPDATE request_assignments SET released_at = '2026-12-15 16:00'
WHERE request_id = 9;
UPDATE request_assignments SET released_at = '2026-12-14 20:00'
WHERE request_id = 13;

-- 6. Confirm repairs and correct three entry mistakes
INSERT INTO request_status_history (request_id, status, changed_at)
VALUES
    (1, 'Closed', '2026-11-23 09:00'),
    (2, 'Closed', '2026-10-17 09:00'),
    (3, 'Closed', '2026-12-15 15:00');

UPDATE service_requests SET status = 'Closed'
WHERE request_id IN (1, 2, 3);

-- Remove a note entered on the wrong request.
INSERT INTO request_notes (request_id, staff_id, note_text, created_at)
VALUES (1, 2, 'Playground seat replaced.', '2026-11-21 14:05');

DELETE FROM request_notes
WHERE request_id = 1 AND staff_id = 2
  AND note_text = 'Playground seat replaced.'
  AND created_at = '2026-11-21 14:05';

-- Cancel a second assignment entered by mistake. Staff 9 stays assigned.
INSERT INTO request_assignments (request_id, staff_id, assigned_at)
VALUES (10, 10, '2026-12-15 12:16');

DELETE FROM request_assignments
WHERE request_id = 10 AND staff_id = 10;

-- Remove an unused resident record with a mistyped email address.
INSERT INTO residents (full_name, email, phone_number)
VALUES ('Maya Ali', 'maay@example.com', '+357 00 341201');

DELETE FROM residents WHERE email = 'maay@example.com';

COMMIT;

-- 7. Check the final records and constraints
-- Include SET with each SELECT if running them separately.
SET search_path TO smart_city;
SELECT * FROM residents ORDER BY resident_id;
SELECT * FROM addresses ORDER BY address_id;
SELECT * FROM departments ORDER BY department_id;
SELECT * FROM issue_types ORDER BY issue_type_id;
SELECT * FROM staff ORDER BY staff_id;
SELECT * FROM service_requests ORDER BY request_id;
SELECT * FROM request_assignments ORDER BY assignment_id;
SELECT * FROM request_notes ORDER BY note_id;
-- Split the history into two readable results for the report.
SELECT * FROM request_status_history
WHERE request_id <= 6 ORDER BY request_id, changed_at;
SELECT * FROM request_status_history
WHERE request_id > 6 ORDER BY request_id, changed_at;

-- Optional constraint tests for the presentation
-- Run SET search_path TO smart_city with each uncommented test.
-- Each statement should fail. The original rows should stay intact.

-- A. Invalid value. A repair target must be positive.
-- UPDATE issue_types SET target_hours = 0 WHERE issue_type_id = 10;

-- B. Duplicate assignment. Aylin is already assigned to request 1.
-- UPDATE request_assignments SET staff_id = 1
-- WHERE request_id = 1 AND staff_id = 2;

-- C. Invalid foreign key. Employee 999 does not exist.
-- UPDATE request_notes SET staff_id = 999 WHERE note_id = 1;

-- D. Request 8 already has an Open event.
-- INSERT INTO request_status_history (request_id, status, changed_at)
-- VALUES (8, 'Open', '2026-12-15 17:00');
