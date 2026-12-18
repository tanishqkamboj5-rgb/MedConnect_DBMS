# Phase 4 — Applied Stored Programs in MySQL

## Objective
Phase 4 extends the normalized Phase 3 schema with stored SQL programs that automate reporting, validation, and updates.

## Required Programs

| Category | Program | Purpose |
|---|---|---|
| Cursor procedure | `cur_completed_appointment_report` | Iterates through completed appointments and prepares a report. |
| Cursor procedure | `cur_active_nutrition_plan_report` | Iterates through active nutrition plans and prepares a report. |
| Stored procedure | `sp_record_appointment_payment` | Validates payment details and records an appointment payment. |
| Stored procedure | `sp_complete_expired_nutrition_plans` | Marks active plans whose end date has passed as Completed. |
| Function | `fn_patient_age` | Calculates patient age from date of birth. |
| Function | `fn_doctor_average_rating` | Calculates a doctor's average published review rating. |
| Trigger | `trg_validate_medical_record_insert` | Validates the appointment and patient before inserting a medical record. |
| Trigger | `trg_prevent_confirmed_appointment_clash` | Prevents a conflicting confirmed appointment for the same doctor/date/time. |

## Cursor Concepts
The cursor procedures demonstrate:
- DECLARE CURSOR
- OPEN
- FETCH
- CLOSE
- NOT FOUND handler to terminate the fetch loop
- Temporary tables to assemble report rows
- SQLEXCEPTION handler and RESIGNAL for error propagation

## Stored Procedure Concepts
- Input and output parameters (IN and OUT)
- Multiple SQL statements and validation checks
- SIGNAL SQLSTATE '45000' for custom business-rule errors
- START TRANSACTION, COMMIT, and ROLLBACK in the payment procedure
- ROW_COUNT() to return the number of plans updated

## Function Concepts
- Functions accept parameters and return values.
- Patient age uses TIMESTAMPDIFF(YEAR, DOB, CURDATE()).
- Doctor average rating uses AVG(), ROUND(), and COALESCE().
- NULL or invalid identifiers/dates are validated with SIGNAL.

## Trigger Concepts
- **BEFORE INSERT** trigger validates that a medical record references an existing completed appointment and the same patient.
- **BEFORE UPDATE** trigger checks whether confirming an appointment would clash with another confirmed appointment for the same doctor at the same date and time.
- NEW refers to the proposed row values; OLD refers to the existing row values.
- SIGNAL SQLSTATE '45000' rejects invalid operations.

## Error Handling
- NOT FOUND handlers manage cursor completion or missing rows.
- SQLEXCEPTION handlers perform cleanup or rollback where required.
- RESIGNAL propagates an error to the caller.
- SIGNAL raises a custom error message.

## Execution Order
1. Run Phase 3 schema and sample data script first.
2. Select `MedConnect_DBMS_Viva`.
3. Create the two cursor procedures.
4. Create the two operational procedures.
5. Create the two functions.
6. Create the two triggers.
7. Verify objects using SHOW PROCEDURE STATUS, SHOW FUNCTION STATUS, and SHOW TRIGGERS.

The complete runnable code is in `MedConnect_Phase4.sql`.
