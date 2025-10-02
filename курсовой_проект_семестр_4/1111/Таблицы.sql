CREATE TABLESPACE DATA_TS  
DATAFILE '/oracle/data/data_ts01.dbf' SIZE 500M  
AUTOEXTEND ON NEXT 100M MAXSIZE 2G;  

CREATE TABLESPACE INDEX_TS  
DATAFILE '/oracle/data/index_ts01.dbf' SIZE 300M  
AUTOEXTEND ON NEXT 50M MAXSIZE 1G;  

CREATE TEMPORARY TABLESPACE TEMP_TS  
TEMPFILE '/oracle/data/temp_ts01.dbf' SIZE 200M  
AUTOEXTEND ON NEXT 50M MAXSIZE 1G;  

CREATE UNDO TABLESPACE UNDO_TS  
DATAFILE '/oracle/data/undo_ts01.dbf' SIZE 200M  
AUTOEXTEND ON NEXT 50M MAXSIZE 1G;  

CREATE TABLE doctors (
    doctor_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR2(100) NOT NULL,
    specialization VARCHAR2(50) NOT NULL,
    qualification VARCHAR2(30),
    work_experience NUMBER(2),
    contact_phone VARCHAR2(20),
    email VARCHAR2(50),
    login VARCHAR2(30) UNIQUE NOT NULL,
    password VARCHAR2(100) NOT NULL
);

CREATE TABLE patients (
    patient_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR2(100) NOT NULL,
    birth_date DATE NOT NULL,
    gender CHAR(1) CHECK (gender IN ('M', 'Ж')),
    address VARCHAR2(200),
    phone VARCHAR2(20),
    medical_card_number VARCHAR2(20) UNIQUE NOT NULL,
    login VARCHAR2(30) UNIQUE NOT NULL,
    password VARCHAR2(100) NOT NULL
); 

CREATE TABLE available_tickets (
    ticket_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    doctor_id NUMBER NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time VARCHAR2(5) NOT NULL,
    cabinet_number VARCHAR2(10) NOT NULL,
    CONSTRAINT fk_avail_ticket_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
); 
CREATE TABLE booked_tickets (
    ticket_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id NUMBER NOT NULL,
    doctor_id NUMBER NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time VARCHAR2(5) NOT NULL,
    status VARCHAR2(20),
    creation_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_booked_ticket_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    CONSTRAINT fk_booked_ticket_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
); 

CREATE TABLE medical_history (
    record_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id NUMBER NOT NULL,
    doctor_id NUMBER NOT NULL,
    ticket_id NUMBER,
    visit_date DATE NOT NULL,
    diagnosis VARCHAR2(200),
    treatment CLOB,
    recommendations CLOB,
    prescriptions CLOB,
    CONSTRAINT fk_medhist_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    CONSTRAINT fk_medhist_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
CONSTRAINT fk_medhist_ticket FOREIGN KEY (ticket_id) REFERENCES booked_tickets(ticket_id) ); 

-- Таблица врачей
CREATE INDEX idx_doctors_specialization ON doctors(specialization);
CREATE INDEX idx_doctors_full_name ON doctors(full_name);

-- Таблица пациентов
CREATE INDEX idx_patients_full_name ON patients(full_name);
CREATE INDEX idx_patients_gender ON patients(gender);

-- Талоны и записи
CREATE INDEX idx_avail_tickets_doctor_date ON available_tickets(doctor_id, appointment_date);
CREATE INDEX idx_booked_tickets_patient ON booked_tickets(patient_id);
CREATE INDEX idx_booked_tickets_status ON booked_tickets(status);

-- Медицинские записи
CREATE INDEX idx_medhist_patient ON medical_history(patient_id);
CREATE INDEX idx_medhist_diagnosis ON medical_history(diagnosis);
