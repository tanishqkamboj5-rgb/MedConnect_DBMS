# MedConnect — Healthcare Management System (DBMS Project)

A database-design and SQL implementation project built with **MySQL 8.0**. MedConnect models core healthcare information and workflows involving patients, doctors, specializations, appointments, medical records, prescriptions, medicines, nutrition plans, payments, and reviews.

> This repository contains the DBMS case study, modelling notes, normalization work, and MySQL scripts. It is a database project—not a deployed hospital application or a live appointment/payment service.

## Project Abstract

MedConnect is a Healthcare Management System developed using MySQL 8.0 to organize and manage healthcare-related information efficiently. The system maintains records of patients, doctors, medical specializations, appointments, medical records, prescriptions, medicines, nutritionists, nutrition plans, payments, and patient reviews. Its primary objective is to reduce data redundancy, maintain data consistency, and ensure data integrity through a structured relational database. The project involves designing an Entity-Relationship (ER) model, converting it into relational tables, and applying normalization techniques up to BCNF. It also implements SQL stored programs, including cursors, stored procedures, functions, and triggers, to automate database operations and enforce business rules.

## Technology

- MySQL 8.0
- MySQL Workbench
- SQL: DDL, DML, constraints, cursors, stored procedures, functions, triggers, handlers, and transactions

## Repository Structure

```text
MedConnect_DBMS/
├── README.md
├── Project_Abstract.md
├── Phase-1/
│   └── Case_Study_Summary.md
├── Phase-2/
│   └── ER_and_Relational_Mapping.md
├── Phase-3/
│   ├── Normalization_Summary.md
│   └── MedConnect_Phase3.sql
└── Phase-4/
    ├── Stored_Programs_Summary.md
    └── MedConnect_Phase4.sql
```

## Project Phases

1. **Phase 1 — Case Study:** Defines the system purpose, users, scope, reference platforms, entities, attributes, relationships, assumptions, and business rules.
2. **Phase 2 — ER Diagram and Relational Mapping:** Models entities and relationships, cardinalities and participation constraints, then maps the ER model to relational tables with keys and constraints.
3. **Phase 3 — Normalization and Schema Implementation:** Applies 1NF, 2NF, 3NF, and BCNF reasoning and implements the final 13 relations.
4. **Phase 4 — Applied Stored Programs:** Implements two cursor-based reports, two stored procedures, two functions, and two triggers with validation and exception handling.

## Final Database Tables

The final schema contains 13 relations:

- `Patient`
- `Patient_Contact`
- `Specialization`
- `Doctor`
- `Appointment`
- `Medical_Record`
- `Prescription`
- `Medicine`
- `Prescription_Item`
- `Nutritionist`
- `Nutrition_Plan`
- `Payment`
- `Review`

## Phase 4 Stored Programs

| Type | Program | Purpose |
|---|---|---|
| Cursor procedure | `cur_completed_appointment_report` | Reports completed appointments. |
| Cursor procedure | `cur_active_nutrition_plan_report` | Reports active nutrition plans. |
| Stored procedure | `sp_record_appointment_payment` | Validates and records an appointment payment. |
| Stored procedure | `sp_complete_expired_nutrition_plans` | Marks expired active nutrition plans as completed. |
| Function | `fn_patient_age` | Calculates age from date of birth. |
| Function | `fn_doctor_average_rating` | Calculates a doctor's average published review rating. |
| Trigger | `trg_validate_medical_record_insert` | Allows a medical record only for a completed appointment belonging to the same patient. |
| Trigger | `trg_prevent_confirmed_appointment_clash` | Prevents conflicting confirmed appointments for the same doctor and date/time. |

## How to Run

1. Install MySQL 8.0 and open MySQL Workbench.
2. Open `Phase-3/MedConnect_Phase3.sql` and execute it first. It creates the isolated schema `MedConnect_DBMS_Viva`, the 13 tables, and sample records.
3. Open `Phase-4/MedConnect_Phase4.sql` and execute it after Phase 3 succeeds.
4. Run the verification statements at the end of the Phase 4 script to inspect stored procedures, functions, and triggers.

**Important:** The scripts use the separate schema name `MedConnect_DBMS_Viva` so this DBMS exercise does not mix with a separate Java/React project's `medconnect` database. Do not blindly rerun Phase 3 over existing sample data; duplicate-key errors can occur.

## Concepts Demonstrated

- ER modelling: entities, attributes, relationships, cardinality, and participation
- Relational mapping, primary keys, foreign keys, composite keys, and constraints
- Normalization: 1NF, 2NF, 3NF, and BCNF
- SQL table creation and sample data insertion
- Stored procedures, functions, cursors, triggers, exception handlers, `SIGNAL`, `COMMIT`, and `ROLLBACK`

## Academic Project Scope

The project focuses on the database design and the SQL functionality documented in its phases. Hospital infrastructure, ambulance operations, laboratory inventory, pharmacy stock/delivery, insurance claims, and emergency services are outside the stated scope.
