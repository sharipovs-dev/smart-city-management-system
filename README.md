# Smart City Management System

CMPE343 • Cyprus International University • PostgreSQL / Supabase

This database tracks municipal faults in Nicosia. Each request links a resident and an incident address to an issue type. The issue type determines the department and the deadline. Staff assignments, notes and status changes share the same request ID.

## Run the project

Use a fresh PostgreSQL database or a new Supabase project. The scripts use the smart_city schema and expect newly generated IDs starting at 1. They do not remove an existing installation. If an earlier version is already loaded, keep it and use a separate empty database for this version.

1. Run [DDL.sql](DDL.sql) in full. It creates nine tables, two additional indexes, one view and one opening trigger with its PostgreSQL function.
2. Run [DML.sql](DML.sql) once in full. It loads fictional data, updates assignments and removes three data-entry mistakes. The tests at the end are commented out.
3. Run each numbered query in [Queries.sql](Queries.sql) separately. Include the following line in the same execution when using an SQL editor.

```sql
SET search_path TO smart_city;
```

With psql connected to the intended empty database, the equivalent commands are

```sql
\set ON_ERROR_STOP on
\i DDL.sql
\i DML.sql
\i Queries.sql
```

## How staff record work

1. Insert the request with its default Open status. The record_opening trigger creates the first history entry using the reporting time.
2. Assign one or more employees from the responsible department. An empty release time means that the employee is still assigned.
3. Insert each later event into request_status_history and update service_requests.status in the same transaction. Follow Open → In Progress → Resolved → Closed. Staff check the event order and time. The database prevents duplicate stages and duplicate event times for the same request.
4. At resolution, set released_at for the active assignments in the same transaction. Close the case after confirmation. A new fault gets a new request ID.

Use the notes table for staff observations. The two indexes support looking up employees’ assignments and notes on a request. Queries 13 and 15 use resolved_repairs so the office confirmation delay and multiple crew members do not inflate repair times.

## Check the results

The sample uses local Nicosia time at 18:00 on 15 December 2026. Query 12 uses this fixed cutoff for reproducible results.

| Table | Rows |
|---|---:|
| residents | 15 |
| addresses | 15 |
| departments | 15 |
| issue_types | 20 |
| staff | 20 |
| service_requests | 15 |
| request_assignments | 16 |
| request_notes | 20 |
| request_status_history | 36 |
| Total | 172 |

- Four Open, four In Progress, four Resolved and three Closed requests.
- Requests 8 and 15 need staff. Requests 5, 11 and 7 are overdue.
- Aylin Ersoy has two active assignments, the largest workload.
- Seven completed repairs average 17 hours. Six met their targets.
- Query 15 compares five departments with at least one repair. The sample is too small to establish a long-term ranking.

Run each optional test separately on the unchanged sample with the schema selection line. Expected errors are 23514 for the invalid target, 23505 for the duplicate assignment, 23503 for the missing employee and 23505 for repeating an opening event. The last test leaves request 8 Open.

## Project files

- [Chen ER diagram](Chen%20ERD.png) and [relational schema](Relational%20schema.png)
- [Scenario and diagrams in the report](Smart_City_Management_System_Report.pdf#page=2)
- [Project report](Smart_City_Management_System_Report.pdf)

## Presentation example

Trace request 1 using query 10. Maya reported the light on Library Street. Aylin and Kerem shared the repair. The job counted once for Public Works and once per employee while assigned. It took 42 hours against a 48-hour target. Closure came later, so query 13 uses the resolution event.
