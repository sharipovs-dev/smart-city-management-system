-- Smart City Management System | Management queries for PostgreSQL
-- Run DDL.sql and DML.sql once in a fresh database before using this file.
-- For each screenshot, run the SET line with one complete numbered query.
SET search_path TO smart_city;

-- 1. Which unfinished requests have waited longest?
-- Start with the oldest report so dispatchers can review the backlog.
SELECT r.request_id, t.type_name, r.status, r.reported_at
FROM service_requests AS r
JOIN issue_types AS t ON t.issue_type_id = r.issue_type_id
WHERE r.status IN ('Open', 'In Progress')
ORDER BY r.reported_at, r.request_id;

-- 2. Who reported each issue and where should the crew go?
-- The landmark helps distinguish locations on the same street.
SELECT r.request_id, p.full_name, a.district, a.street_name, a.landmark
FROM service_requests AS r
JOIN residents AS p ON p.resident_id = r.resident_id
JOIN addresses AS a ON a.address_id = r.address_id
ORDER BY r.request_id;

-- 3. Which reports mention a light?
-- Search descriptions across issue types, including pedestrian signals.
SELECT r.request_id, t.type_name, r.description, r.status
FROM service_requests AS r
JOIN issue_types AS t ON t.issue_type_id = r.issue_type_id
WHERE LOWER(r.description) LIKE '%light%'
ORDER BY r.request_id;

-- 4. Which districts generate the most requests?
-- Count request IDs so a district with no reports gets a zero.
SELECT a.district, COUNT(r.request_id) AS total_requests
FROM addresses AS a
LEFT JOIN service_requests AS r ON r.address_id = a.address_id
GROUP BY a.district
ORDER BY total_requests DESC, a.district;

-- 5. Which residents have submitted multiple requests?
-- Group by resident ID to keep people with the same name separate.
SELECT p.resident_id, p.full_name, COUNT(*) AS reports
FROM residents AS p
JOIN service_requests AS r ON r.resident_id = p.resident_id
GROUP BY p.resident_id, p.full_name
HAVING COUNT(*) > 1
ORDER BY reports DESC, p.resident_id;

-- 6. How many requests arrived each month?
-- Use the first day of each month to keep different years separate.
SELECT CAST(DATE_TRUNC('month', reported_at) AS DATE) AS month_start,
       COUNT(*) AS requests_received
FROM service_requests
GROUP BY month_start
ORDER BY month_start;

-- 7. Which unfinished requests still need an employee?
-- A released assignment does not count as current coverage.
SELECT r.request_id, d.department_name, t.type_name, r.reported_at
FROM service_requests AS r
JOIN issue_types AS t ON t.issue_type_id = r.issue_type_id
JOIN departments AS d ON d.department_id = t.department_id
WHERE r.status IN ('Open', 'In Progress')
  AND NOT EXISTS (
      SELECT 1
      FROM request_assignments AS a
      WHERE a.request_id = r.request_id AND a.released_at IS NULL
  )
ORDER BY r.reported_at, r.request_id;

-- 8. How much work is assigned to each employee?
-- Keep the release check in the join so idle staff appear with zero jobs.
SELECT s.staff_id, s.full_name, d.department_name,
       COUNT(a.assignment_id) AS active_jobs
FROM staff AS s
JOIN departments AS d ON d.department_id = s.department_id
LEFT JOIN request_assignments AS a
       ON a.staff_id = s.staff_id AND a.released_at IS NULL
GROUP BY s.staff_id, s.full_name, d.department_name
ORDER BY active_jobs DESC, s.staff_id;

-- 9. Who has the highest active workload?
-- A count at least as large as every other count wins, including ties.
SELECT s.staff_id, s.full_name, COUNT(*) AS active_jobs
FROM staff AS s
JOIN request_assignments AS a ON a.staff_id = s.staff_id
WHERE a.released_at IS NULL
GROUP BY s.staff_id, s.full_name
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*)
    FROM request_assignments
    WHERE released_at IS NULL
    GROUP BY staff_id
)
ORDER BY s.staff_id;

-- 10. How did the library streetlight request progress?
-- Change request_id to review another case from opening to its latest event.
SELECT request_id, status, changed_at
FROM request_status_history
WHERE request_id = 1
ORDER BY changed_at;

-- 11. Which unfinished requests need a staff update first?
-- Show cases without notes first, then the oldest last note.
SELECT r.request_id, r.reported_at, COUNT(n.note_id) AS notes,
       MAX(n.created_at) AS latest_note
FROM service_requests AS r
LEFT JOIN request_notes AS n ON n.request_id = r.request_id
WHERE r.status IN ('Open', 'In Progress')
GROUP BY r.request_id, r.reported_at
ORDER BY latest_note NULLS FIRST, r.reported_at, r.request_id;

-- 12. Which unfinished requests are overdue?
-- Use the sample date in DML.sql. For live data use Nicosia local time.
-- Each issue type has its own target measured in hours after reporting.
SELECT r.request_id, d.department_name, t.type_name, t.target_hours,
       r.reported_at + t.target_hours * INTERVAL '1 hour' AS due_at
FROM service_requests AS r
JOIN issue_types AS t ON t.issue_type_id = r.issue_type_id
JOIN departments AS d ON d.department_id = t.department_id
WHERE r.status IN ('Open', 'In Progress')
  AND r.reported_at + t.target_hours * INTERVAL '1 hour'
      < TIMESTAMP '2026-12-15 18:00'
ORDER BY due_at, r.request_id;

-- 13. How long do completed requests take to resolve?
-- The view measures the time up to repair, excluding office confirmation.
SELECT COUNT(*) AS completed_requests,
       ROUND(AVG(repair_hours), 2) AS average_hours,
       SUM(CASE WHEN repair_hours <= target_hours THEN 1 ELSE 0 END)
           AS within_target
FROM resolved_repairs;

-- 14. How do departments compare on completed work?
-- Include departments with no requests. Count each request only once.
SELECT d.department_name, COUNT(r.request_id) AS total,
       SUM(CASE WHEN r.status IN ('Resolved', 'Closed')
                THEN 1 ELSE 0 END) AS completed,
       SUM(CASE WHEN r.status IN ('Open', 'In Progress')
                THEN 1 ELSE 0 END) AS pending
FROM departments AS d
LEFT JOIN issue_types AS t ON t.department_id = d.department_id
LEFT JOIN service_requests AS r ON r.issue_type_id = t.issue_type_id
GROUP BY d.department_id, d.department_name
ORDER BY completed DESC, total DESC, d.department_name;

-- 15. Which departments resolve cases faster than the city average?
-- The subquery calculates one average across all completed repairs.
SELECT department_name, COUNT(*) AS completed,
       ROUND(AVG(repair_hours), 2) AS department_hours,
       ROUND(city.average_hours, 2) AS city_hours,
       CASE WHEN AVG(repair_hours) < city.average_hours THEN 'Faster'
            WHEN AVG(repair_hours) > city.average_hours THEN 'Slower'
            ELSE 'At average' END AS comparison
FROM resolved_repairs
CROSS JOIN (
    SELECT AVG(repair_hours) AS average_hours
    FROM resolved_repairs
) AS city
GROUP BY department_name, city.average_hours
ORDER BY department_hours, department_name;
