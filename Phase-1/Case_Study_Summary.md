# Phase 1 — Case Study

## Project
**MedConnect Healthcare Management System**  
Domain: Healthcare Management System

## Purpose
MedConnect is designed to maintain and manage information about patients, doctors, appointments, consultations, medical records, prescriptions, medicines, nutrition plans, payments, and patient reviews.

## Users
- **Patients:** Search for doctors, request appointments, follow nutrition plans, and submit feedback.
- **Doctors:** Conduct consultations and maintain patient medical information, records, and prescriptions.
- **Nutritionists:** Create nutrition plans for patients.
- **System Administrator:** Oversees the system and authorized access.

## Main Activities
1. Patients find suitable doctors and request appointments.
2. Doctors conduct consultations and maintain medical information.
3. Completed consultations may generate medical records and prescriptions.
4. Prescriptions contain medicines, dosage, frequency, duration, quantity, and instructions.
5. Nutritionists create plans for patients.
6. Appointment payments and their statuses are recorded.
7. Patients can submit feedback for completed appointments.

## Scope

### Included
- Doctor and patient management
- Specialization management
- Appointment management
- Medical record management
- Prescription and medicine information
- Nutrition plan management
- Payment tracking
- Patient feedback and reviews

### Excluded
- Hospital infrastructure management
- Ambulance management
- Laboratory inventory
- Pharmacy stock and medicine delivery
- Insurance claim processing
- Emergency services

## Real-World Functional References
- **Practo:** Doctor search, specialization, appointment booking, online consultations, medical records, digital prescriptions, and reviews.
- **Apollo 24|7:** Doctor and specialty search, appointment scheduling, online consultation, payment handling, and digital health records.

These platforms were studied for functional understanding only; their database designs were not copied.

## Entities and Main Identifiers
| Entity | Main identifier | Purpose |
|---|---|---|
| Patient | Patient_ID | Patient personal and contact information |
| Doctor | Doctor_ID | Doctor professional information |
| Specialization | Specialization_ID | Medical fields |
| Appointment | Appointment_ID | Patient-doctor booking |
| Medical Record | Record_ID | Symptoms, diagnosis, treatment notes |
| Prescription | Prescription_ID | Prescription instructions |
| Medicine | Medicine_ID | Medicine catalogue information |
| Prescription Item | Item_No within Prescription | Medicines included in a prescription |
| Nutritionist | Nutritionist_ID | Nutritionist information |
| Nutrition Plan | Plan_ID | Patient diet plan |
| Payment | Payment_ID | Appointment payment |
| Review | Review_ID | Patient feedback and rating |

## Important Business Rules
- Every doctor must belong to one specialization.
- Every appointment belongs to exactly one patient and one doctor.
- A doctor cannot have two confirmed appointments at the same date and time.
- Only completed consultations may generate medical records.
- A medical record must belong to the patient linked to its appointment.
- A prescription must be associated with a medical record and a doctor.
- Every nutrition plan belongs to one patient and one nutritionist.
- A payment belongs to an appointment; an appointment may have zero or one payment.
- Review rating must be between 1 and 5.
- Cancelled or no-show appointments must not generate completed consultation records or prescriptions.
- Medical and personal information should be accessible only to authorized users.

## Special Attribute Concepts
- **Composite attribute:** Full Name can be divided into First Name and Last Name.
- **Derived attribute:** Patient Age is calculated from Date of Birth.
- **Multivalued attribute:** A patient may have multiple contact numbers.
- **Weak entity:** Prescription Item depends on Prescription; Item_No is unique only within a particular prescription.
- **Status constraints:** Appointment, Payment, Nutrition Plan, and Review have defined allowed status values.

## Conclusion
Phase 1 defines the requirements, scope, entities, attributes, relationships, and business rules that guide the ER model, relational mapping, normalization, and SQL implementation in the later phases.
