# Phase 3 — Normalization and Schema Implementation

## Objective
Phase 3 applies normalization to reduce unnecessary data duplication and prevent insertion, update, and deletion anomalies. The final schema is implemented using MySQL 8.0.

## Normalization
- **1NF (First Normal Form):** Attributes contain atomic values; repeating or multivalued groups are separated. Patient contact numbers are represented in Patient_Contact, and prescription medicine lines are represented in Prescription_Item.
- **2NF (Second Normal Form):** The relation is in 1NF and non-key attributes depend on the whole candidate key, not only part of a composite key. In Prescription_Item, item details depend on the complete key (Prescription_ID, Item_No).
- **3NF (Third Normal Form):** The relation is in 2NF and transitive dependencies of non-key attributes are removed. For example, specialization details are stored in Specialization rather than being repeated for every doctor.
- **BCNF (Boyce-Codd Normal Form):** For every non-trivial functional dependency, the determinant is a superkey, based on the functional dependencies and uniqueness constraints documented in the report.

## Important Design Decisions
1. Patient age is derived from Date_of_Birth and is not stored as a separate permanent attribute.
2. Patient contact numbers can be stored as multiple rows in Patient_Contact.
3. Prescription_Item resolves the Prescription–Medicine M:N relationship.
4. Medical_Record.Appointment_ID is both a foreign key and UNIQUE, enforcing at most one medical record per appointment.
5. Payment.Appointment_ID is UNIQUE, enforcing at most one payment per appointment.
6. UNIQUE constraints are used for candidate/alternate identifiers such as suitable email and transaction reference values.

## Final 13 Relations
1. Patient
2. Patient_Contact
3. Specialization
4. Doctor
5. Appointment
6. Medical_Record
7. Prescription
8. Medicine
9. Prescription_Item
10. Nutritionist
11. Nutrition_Plan
12. Payment
13. Review

## Keys and Constraints
- Primary keys identify each row.
- Foreign keys maintain referential integrity.
- Composite primary key: (Prescription_ID, Item_No) in Prescription_Item.
- CHECK constraints validate values such as non-negative experience/fees, positive payment amounts, allowed statuses, valid date order, and review rating from 1 to 5.
- UNIQUE constraints prevent duplicate values where required.

## Anomalies Addressed
- **Insertion anomaly:** Difficulty inserting one fact without unrelated facts.
- **Update anomaly:** The same fact must be changed in multiple places.
- **Deletion anomaly:** Deleting one row unintentionally removes another useful fact.

Normalization reduces repeated facts and improves consistency.

## SQL Implementation
The accompanying `MedConnect_Phase3.sql` script:
- Creates the isolated schema `MedConnect_DBMS_Viva`.
- Creates all 13 tables in dependency order.
- Adds primary keys, foreign keys, UNIQUE and CHECK constraints.
- Inserts linked sample data in parent-before-child order.

## Important
The separate schema name `MedConnect_DBMS_Viva` is used for this repository's runnable SQL script to avoid mixing with a separate Java/React project's `medconnect` database.
