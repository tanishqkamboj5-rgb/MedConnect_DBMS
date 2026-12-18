-- MEDCONNECT DBMS PHASE 3
-- MySQL 8.0
-- Run this file first. It creates the isolated DBMS database, 13 tables, and sample records.
-- Existing Java/React project database is not modified.
-- Do not blindly rerun after inserting sample data; duplicate-key errors can occur.

CREATE DATABASE IF NOT EXISTS MedConnect_DBMS_Viva;
USE MedConnect_DBMS_Viva;

CREATE TABLE Patient (
    Patient_ID INT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Gender VARCHAR(20),
    Email VARCHAR(120) UNIQUE,
    Phone VARCHAR(20),
    Address VARCHAR(255),
    Emergency_Contact VARCHAR(100)
);

CREATE TABLE Patient_Contact (
    Patient_ID INT NOT NULL,
    Contact_No VARCHAR(20) NOT NULL,
    PRIMARY KEY (Patient_ID, Contact_No),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID) ON DELETE CASCADE
);

CREATE TABLE Specialization (
    Specialization_ID INT PRIMARY KEY,
    Specialization_Name VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(255)
);

CREATE TABLE Doctor (
    Doctor_ID INT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Qualification VARCHAR(100) NOT NULL,
    Experience INT NOT NULL CHECK (Experience >= 0),
    Consultation_Fee DECIMAL(10,2) NOT NULL CHECK (Consultation_Fee >= 0),
    Email VARCHAR(120) UNIQUE,
    Phone VARCHAR(20),
    Availability_Status VARCHAR(20) NOT NULL
        CHECK (Availability_Status IN ('Available','Unavailable')),
    Specialization_ID INT NOT NULL,
    FOREIGN KEY (Specialization_ID) REFERENCES Specialization(Specialization_ID)
);

CREATE TABLE Appointment (
    Appointment_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_Date DATE NOT NULL,
    Appointment_Time TIME NOT NULL,
    Consultation_Type VARCHAR(20) NOT NULL
        CHECK (Consultation_Type IN ('Online','In-Person')),
    Reason VARCHAR(255),
    Status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (Status IN ('Pending','Confirmed','Completed','Cancelled','No-Show')),
    Notes VARCHAR(500),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Medical_Record (
    Record_ID INT PRIMARY KEY,
    Appointment_ID INT NOT NULL UNIQUE,
    Patient_ID INT NOT NULL,
    Record_Date DATE NOT NULL,
    Symptoms VARCHAR(1000),
    Diagnosis VARCHAR(1000),
    Treatment_Notes VARCHAR(2000),
    FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Prescription (
    Prescription_ID INT PRIMARY KEY,
    Record_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Prescription_Date DATE NOT NULL,
    Instructions VARCHAR(1000),
    Notes VARCHAR(1000),
    FOREIGN KEY (Record_ID) REFERENCES Medical_Record(Record_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Medicine (
    Medicine_ID INT PRIMARY KEY,
    Medicine_Name VARCHAR(120) NOT NULL,
    Manufacturer VARCHAR(120),
    Medicine_Type VARCHAR(50),
    Description VARCHAR(500)
);

CREATE TABLE Prescription_Item (
    Prescription_ID INT NOT NULL,
    Item_No INT NOT NULL CHECK (Item_No > 0),
    Medicine_ID INT NOT NULL,
    Dosage VARCHAR(100) NOT NULL,
    Frequency VARCHAR(100) NOT NULL,
    Duration VARCHAR(100) NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    Instructions VARCHAR(500),
    PRIMARY KEY (Prescription_ID, Item_No),
    FOREIGN KEY (Prescription_ID) REFERENCES Prescription(Prescription_ID) ON DELETE CASCADE,
    FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
);

CREATE TABLE Nutritionist (
    Nutritionist_ID INT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Qualification VARCHAR(100) NOT NULL,
    Experience INT NOT NULL CHECK (Experience >= 0),
    Fee DECIMAL(10,2) NOT NULL CHECK (Fee >= 0),
    Email VARCHAR(120) UNIQUE,
    Phone VARCHAR(20)
);

CREATE TABLE Nutrition_Plan (
    Plan_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Nutritionist_ID INT NOT NULL,
    Plan_Name VARCHAR(120) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE,
    Calorie_Target INT CHECK (Calorie_Target > 0),
    Recommendations VARCHAR(2000),
    Restrictions VARCHAR(1000),
    Status VARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (Status IN ('Active','Completed','Cancelled')),
    CHECK (End_Date IS NULL OR End_Date >= Start_Date),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Nutritionist_ID) REFERENCES Nutritionist(Nutritionist_ID)
);

CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY,
    Appointment_ID INT NOT NULL UNIQUE,
    Payment_Date DATE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    Payment_Method VARCHAR(30),
    Payment_Status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (Payment_Status IN ('Pending','Paid','Failed','Refunded')),
    Transaction_Reference VARCHAR(120) UNIQUE,
    FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID)
);

CREATE TABLE Review (
    Review_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_ID INT NOT NULL UNIQUE,
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment VARCHAR(1000),
    Review_Date DATE NOT NULL,
    Review_Status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (Review_Status IN ('Pending','Published','Removed')),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID)
);

-- SAMPLE DATA: parent records are inserted before dependent records.
INSERT INTO Patient VALUES
(1,'Aarav','Sharma','2001-04-12','Male','aarav@example.com','9876500001','Rajpura','9876500002'),
(2,'Meera','Kaur','1998-09-20','Female','meera@example.com','9876500003','Patiala','9876500004');

INSERT INTO Patient_Contact VALUES
(1,'9876500005'),(1,'9876500006'),(2,'9876500007');

INSERT INTO Specialization VALUES
(10,'Cardiology','Heart and cardiovascular care'),
(20,'Dermatology','Skin, hair and nail care');

INSERT INTO Doctor VALUES
(101,'Rohan','Mehta','MBBS, MD',8,800.00,'rohan@example.com','9811100001','Available',10),
(102,'Simran','Gill','MBBS, MD',5,600.00,'simran@example.com','9811100002','Available',20);

INSERT INTO Appointment VALUES
(1001,1,101,'2026-11-10','10:30:00','In-Person','Chest discomfort','Completed','First consultation'),
(1002,2,102,'2026-11-11','12:00:00','Online','Skin irritation','Completed','Follow-up consultation');

INSERT INTO Medical_Record VALUES
(2001,1001,1,'2026-11-10','Mild chest discomfort','Needs further evaluation','Lifestyle advice provided'),
(2002,1002,2,'2026-11-11','Skin irritation','Contact dermatitis suspected','Avoid identified irritant');

INSERT INTO Prescription VALUES
(3001,2001,101,'2026-11-10','Take as directed','Review after one week'),
(3002,2002,102,'2026-11-11','Use as directed','Stop if irritation worsens');

INSERT INTO Medicine VALUES
(401,'Example Medicine A','ABC Pharma','Tablet','Sample catalogue entry'),
(402,'Example Medicine B','XYZ Labs','Cream','Sample catalogue entry');

INSERT INTO Prescription_Item VALUES
(3001,1,401,'1 tablet','Once daily','5 days',5,'After food'),
(3002,1,402,'Thin layer','Twice daily','7 days',1,'External use only');

INSERT INTO Nutritionist VALUES
(501,'Kavya','Arora','MSc Nutrition',4,500.00,'kavya@example.com','9899900001');

INSERT INTO Nutrition_Plan VALUES
(6001,1,501,'Heart Healthy Plan','2026-11-12','2026-12-12',1800,
'Balanced meals and regular hydration','Limit excess salt','Active');

INSERT INTO Payment VALUES
(7001,1001,'2026-11-10',800.00,'UPI','Paid','TXN-MC-7001');

INSERT INTO Review VALUES
(8001,1,101,1001,5,'Clear explanation and helpful consultation',
'2026-11-12','Published');
