-- Smart City Management System | PostgreSQL
-- Create the project schema and its nine tables in a fresh database.
CREATE SCHEMA IF NOT EXISTS smart_city;
SET search_path TO smart_city;

-- Each foreign key links a child to one parent.
-- A parent can have zero or many children.
-- Departments have staff and issue types.

-- 1. Residents, locations and municipal services
CREATE TABLE residents (
    resident_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL CHECK (TRIM(full_name) <> ''),
    email VARCHAR(100) UNIQUE NOT NULL CHECK (TRIM(email) <> ''),
    phone_number VARCHAR(25) NOT NULL CHECK (TRIM(phone_number) <> '')
);

CREATE TABLE addresses (
    address_id SERIAL PRIMARY KEY,
    city VARCHAR(100) NOT NULL CHECK (TRIM(city) <> ''),
    district VARCHAR(100) NOT NULL CHECK (TRIM(district) <> ''),
    street_name VARCHAR(100) NOT NULL CHECK (TRIM(street_name) <> ''),
    landmark VARCHAR(255) NOT NULL CHECK (TRIM(landmark) <> '')
);

CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) UNIQUE NOT NULL
        CHECK (TRIM(department_name) <> '')
);

CREATE TABLE issue_types (
    issue_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(100) NOT NULL CHECK (TRIM(type_name) <> ''),
    department_id INTEGER NOT NULL
        REFERENCES departments(department_id),
    target_hours INTEGER NOT NULL CHECK (target_hours > 0)
);

CREATE TABLE staff (
    staff_id SERIAL PRIMARY KEY,
    department_id INTEGER NOT NULL
        REFERENCES departments(department_id),
    full_name VARCHAR(255) NOT NULL CHECK (TRIM(full_name) <> ''),
    work_email VARCHAR(100) UNIQUE NOT NULL CHECK (TRIM(work_email) <> '')
);

-- 2. Requests, notes, crew assignments and status history
-- Each request has one resident, one address and one issue type.
-- Assignments link many staff to many requests, once per pair.
-- Each note has one author and one request. Each event has one request.
-- Insert later milestones in history. Update the current status in the same transaction.
-- The reporting and activity times use local time in Nicosia.
CREATE TABLE service_requests (
    request_id SERIAL PRIMARY KEY,
    resident_id INTEGER NOT NULL
        REFERENCES residents(resident_id),
    address_id INTEGER NOT NULL
        REFERENCES addresses(address_id),
    issue_type_id INTEGER NOT NULL
        REFERENCES issue_types(issue_type_id),
    description TEXT NOT NULL CHECK (TRIM(description) <> ''),
    reported_at TIMESTAMP NOT NULL DEFAULT (now() AT TIME ZONE 'Asia/Nicosia'),
    status VARCHAR(50) NOT NULL DEFAULT 'Open'
        CHECK (status IN ('Open', 'In Progress', 'Resolved', 'Closed'))
);

CREATE TABLE request_notes (
    note_id SERIAL PRIMARY KEY,
    request_id INTEGER NOT NULL
        REFERENCES service_requests(request_id),
    staff_id INTEGER NOT NULL
        REFERENCES staff(staff_id),
    note_text TEXT NOT NULL CHECK (TRIM(note_text) <> ''),
    created_at TIMESTAMP NOT NULL DEFAULT (now() AT TIME ZONE 'Asia/Nicosia')
);

CREATE TABLE request_assignments (
    assignment_id SERIAL PRIMARY KEY,
    request_id INTEGER NOT NULL
        REFERENCES service_requests(request_id),
    staff_id INTEGER NOT NULL
        REFERENCES staff(staff_id),
    assigned_at TIMESTAMP NOT NULL DEFAULT (now() AT TIME ZONE 'Asia/Nicosia'),
    released_at TIMESTAMP,
    UNIQUE (request_id, staff_id),
    CHECK (released_at >= assigned_at)
);

CREATE TABLE request_status_history (
    history_id SERIAL PRIMARY KEY,
    request_id INTEGER NOT NULL
        REFERENCES service_requests(request_id),
    status VARCHAR(50) NOT NULL
        CHECK (status IN ('Open', 'In Progress', 'Resolved', 'Closed')),
    changed_at TIMESTAMP NOT NULL,
    UNIQUE (request_id, status),
    UNIQUE (request_id, changed_at)
);

-- 3. Two indexes and a view for management reports
CREATE INDEX idx_assignments_staff ON request_assignments (staff_id);
CREATE INDEX idx_notes_request ON request_notes (request_id);

-- One row per repair, even when several employees worked on it.
CREATE VIEW resolved_repairs AS
SELECT r.request_id, d.department_name, t.target_hours,
       EXTRACT(EPOCH FROM (h.changed_at - r.reported_at)) / 3600
           AS repair_hours
FROM service_requests AS r
JOIN issue_types AS t ON t.issue_type_id = r.issue_type_id
JOIN departments AS d ON d.department_id = t.department_id
JOIN request_status_history AS h ON h.request_id = r.request_id
WHERE h.status = 'Resolved' AND r.status IN ('Resolved', 'Closed');

-- Save the first event automatically when a resident reports a fault.
CREATE FUNCTION open_request() RETURNS TRIGGER
LANGUAGE plpgsql SET search_path = smart_city AS $$
BEGIN
    IF NEW.status <> 'Open' THEN
        RAISE EXCEPTION 'A request must start as Open';
    END IF;
    INSERT INTO request_status_history (request_id, status, changed_at)
    VALUES (NEW.request_id, 'Open', NEW.reported_at);
    RETURN NEW;
END;
$$;

CREATE TRIGGER record_opening
AFTER INSERT ON service_requests
FOR EACH ROW EXECUTE FUNCTION open_request();
