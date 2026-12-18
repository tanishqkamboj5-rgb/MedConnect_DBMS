# Phase 2 — ER Diagram and Relational Mapping

## Objective
Phase 2 converts the Phase 1 case study into an integrated Entity-Relationship model and relational schema. It records relationship cardinalities, participation constraints, primary keys, foreign keys, and other constraints.

## ER Terminology
- **Entity:** A real-world object about which data is stored.
- **Attribute:** A property of an entity.
- **Relationship:** An association between entities.
- **Cardinality:** The number of records that may be associated across a relationship.
- **Total participation:** Participation is mandatory.
- **Partial participation:** Participation is optional.
- **PK:** Primary key.
- **FK:** Foreign key.
- **UQ:** Unique constraint.

## Main Relationships and Mapping

| Relationship | Cardinality | Relational implementation |
|---|---:|---|
| Specialization — Doctor | 1:N | Doctor.Specialization_ID FK |
| Patient — Appointment | 1:N | Appointment.Patient_ID FK |
| Doctor — Appointment | 1:N | Appointment.Doctor_ID FK |
| Appointment — Medical Record | 1:0..1 | Medical_Record.Appointment_ID FK + UNIQUE |
| Patient — Medical Record | 1:N | Medical_Record.Patient_ID FK |
| Medical Record — Prescription | 1:N | Prescription.Record_ID FK |
| Doctor — Prescription | 1:N | Prescription.Doctor_ID FK |
| Prescription — Medicine | M:N | Resolved through Prescription_Item |
| Nutritionist — Nutrition Plan | 1:N | Nutrition_Plan.Nutritionist_ID FK |
| Patient — Nutrition Plan | 1:N | Nutrition_Plan.Patient_ID FK |
| Appointment — Payment | 1:0..1 | Payment.Appointment_ID FK + UNIQUE |
| Patient — Review | 1:N | Review.Patient_ID FK |
| Doctor — Review | 1:N | Review.Doctor_ID FK |
| Patient — Patient Contact | 1:N | Patient_Contact composite PK and FK |

## Participation Examples
- A patient may have zero or many appointments (partial participation on Patient side); every appointment must belong to a patient (total participation on Appointment side).
- A doctor may have zero or many appointments; every appointment must reference one doctor.
- A specialization may classify zero or many doctors; every doctor must have one specialization.
- An appointment may generate zero or one medical record; every medical record must belong to one appointment.

## Many-to-Many Mapping
Prescription and Medicine have an M:N relationship:
- One prescription may contain multiple medicines.
- One medicine may occur in multiple prescriptions.
- The associative/weak entity **Prescription_Item** resolves this relationship.
- Its composite primary key is (Prescription_ID, Item_No).
- It also references Medicine_ID and stores Dosage, Frequency, Duration, Quantity, and Instructions.

## Important Constraints
- Every appointment must reference one existing patient and one existing doctor.
- A doctor cannot have two confirmed appointments at the same date and time.
- Only completed appointments may generate medical records.
- Medical_Record.Appointment_ID is UNIQUE, so an appointment produces at most one medical record.
- Every nutrition plan references one patient and one nutritionist.
- Payment.Appointment_ID is UNIQUE, allowing at most one payment per appointment.
- Review rating must be between 1 and 5.
- Patient medical information should be accessible only to authorized users.

## Relational Mapping Outcome
The conceptual model contains 12 main entities. Patient_Contact is added as a separate relation to represent the multivalued patient contact-number attribute, resulting in 13 relations in the final schema.

## Conclusion
Phase 2 provides the ER model and maps it into relational tables. Primary keys identify records, foreign keys preserve relationships, and UNIQUE/CHECK/NOT NULL constraints encode business rules. Rules that compare multiple rows require trigger or application-level validation.
