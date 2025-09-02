CREATE DATABASE leave_app;
show databases;
USE leave_app;
CREATE TABLE users1 (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    register_number VARCHAR(50) NOT NULL,
    department VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'student'
);
DROP TABLE IF EXISTS leave_requests;

CREATE TABLE leave_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    register_number VARCHAR(50) NOT NULL,
    branch VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    semester VARCHAR(10),
    year VARCHAR(20),
    from_date DATE NOT NULL,
    to_date DATE NOT NULL,
    to_class_teacher VARCHAR(100),
    to_director VARCHAR(100),
    reason TEXT NOT NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
show tables;
describe leave_requests;

CREATE TABLE IF NOT EXISTS leave_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    reason TEXT NOT NULL,
    status ENUM('pending','approved','rejected') DEFAULT 'pending',
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users1(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
ALTER TABLE leave_requests
DROP FOREIGN KEY IF EXISTS leave_requests_ibfk_1;
ALTER TABLE leave_requests
DROP COLUMN user_id,
DROP COLUMN start_date,
DROP COLUMN end_date,
DROP COLUMN status,
DROP COLUMN applied_at;

ALTER TABLE leave_requests
ADD COLUMN IF NOT EXISTS name VARCHAR(100) NOT NULL,
ADD COLUMN IF NOT EXISTS register_number VARCHAR(50) NOT NULL,
ADD COLUMN IF NOT EXISTS branch VARCHAR(50) NOT NULL,
ADD COLUMN IF NOT EXISTS email VARCHAR(100) NOT NULL,
ADD COLUMN IF NOT EXISTS semester VARCHAR(10),
ADD COLUMN IF NOT EXISTS year VARCHAR(20),
ADD COLUMN IF NOT EXISTS from_date DATE NOT NULL,
ADD COLUMN IF NOT EXISTS to_date DATE NOT NULL,
ADD COLUMN IF NOT EXISTS to_class_teacher VARCHAR(100),
ADD COLUMN IF NOT EXISTS to_director VARCHAR(100),
ADD COLUMN IF NOT EXISTS submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

show tables;
DESCRIBE leave_requests;
SELECT * FROM leave_requests;
SELECT * FROM users1;
SELECT * FROM leave_requests;
describe leave_requests;

INSERT INTO users1 (name, register_number, department, email, password, role) VALUES
('Faman Bushra', 'P03ME23S126001', 'MCA', 'faman.mca@23suranacollege.edu.in', 'Faman@123', 'student'),
('Owais Khan', 'P03ME23S126002', 'MCA', 'owais.khan@23suranacollege.edu.in', 'Owais#456', 'student'),
('Faman','P03ME23S126000','MCA','faman.bushra@gmail.com','Faman#123','student'),
('Ayesha Khan', 'P03ME23S126003', 'MCA', 'ayesha.khan@23suranacollege.edu.in', 'Ayesha@111', 'student'),
('Rahul Verma', 'P03ME23S126004', 'MCA', 'rahul.verma@23suranacollege.edu.in', 'Rahul@222', 'student'),
('Sneha Reddy', 'P03ME23S126005', 'MCA', 'sneha.reddy@23suranacollege.edu.in', 'Sneha@333', 'student'),
('Arjun Nair', 'P03ME23S126006', 'MCA', 'arjun.nair@23suranacollege.edu.in', 'Arjun@444', 'student'),
('Fatima Shaikh', 'P03ME23S126007', 'MCA', 'fatima.shaikh@23suranacollege.edu.in', 'Fatima@555', 'student'),
('Rohit Sharma', 'P03ME23S126008', 'MCA', 'rohit.sharma@23suranacollege.edu.in', 'Rohit@666', 'student'),
('Priya Mehta', 'P03ME23S126009', 'MCA', 'priya.mehta@23suranacollege.edu.in', 'Priya@777', 'student'),
('Mohammed Ali', 'P03ME23S126010', 'MCA', 'mohammed.ali@23suranacollege.edu.in', 'Ali@888', 'student'),
('Divya Patel', 'P03ME23S126011', 'MCA', 'divya.patel@23suranacollege.edu.in', 'Divya@999', 'student'),
('Sandeep Rao', 'P03ME23S126012', 'MCA', 'sandeep.rao@23suranacollege.edu.in', 'Sandeep@1010', 'student'),
('Kavya Iyer', 'P03ME23S126013', 'MCA', 'kavya.iyer@23suranacollege.edu.in', 'Kavya@1111', 'student'),
('Nikhil Jain', 'P03ME23S126014', 'MCA', 'nikhil.jain@23suranacollege.edu.in', 'Nikhil@1212', 'student'),
('Pooja Singh', 'P03ME23S126015', 'MCA', 'pooja.singh@23suranacollege.edu.in', 'Pooja@1313', 'student'),
('Manish Gupta', 'P03ME23S126016', 'MCA', 'manish.gupta@23suranacollege.edu.in', 'Manish@1414', 'student'),
('Shreya Das', 'P03ME23S126017', 'MCA', 'shreya.das@23suranacollege.edu.in', 'Shreya@1515', 'student'),
('Vikram Reddy', 'P03ME23S126018', 'MCA', 'vikram.reddy@23suranacollege.edu.in', 'Vikram@1616', 'student'),
('Anjali Menon', 'P03ME23S126019', 'MCA', 'anjali.menon@23suranacollege.edu.in', 'Anjali@1717', 'student'),
('Aditya Kumar', 'P03ME23S126020', 'MCA', 'aditya.kumar@23suranacollege.edu.in', 'Aditya@2020', 'student');
select * from users1;

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Faman Bushra', 'REG101', 'MCA', 'faman101@example.com', '4th', '4th Year', '2025-09-05', '2025-09-07', 'teacher1@surana.edu', 'director@surana.edu', 'Medical leave due to illness');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Ayesha Khan', 'REG102', 'MBA', 'ayesha.k@example.com', '2nd', '2nd Year', '2025-09-10', '2025-09-12', 'teacher2@surana.edu', 'director@surana.edu', 'Family function');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Rahul Sharma', 'REG103', 'MCA', 'rahul.s@example.com', '3rd', '3rd Year', '2025-09-08', '2025-09-09', 'teacher3@surana.edu', 'director@surana.edu', 'Medical appointment');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Sneha Gupta', 'REG104', 'M.Com', 'sneha.g@example.com', '1st', '1st Year', '2025-09-15', '2025-09-18', 'teacher4@surana.edu', 'director@surana.edu', 'Personal work');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Arjun Rao', 'REG105', 'M.Sc', 'arjun.r@example.com', '2nd', '2nd Year', '2025-09-20', '2025-09-22', 'teacher5@surana.edu', 'director@surana.edu', 'Medical leave');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Priya Singh', 'REG106', 'MBA', 'priya.s@example.com', '1st', '1st Year', '2025-09-25', '2025-09-26', 'teacher6@surana.edu', 'director@surana.edu', 'Traveling for family event');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Vikram Patel', 'REG107', 'MCA', 'vikram.p@example.com', '4th', '4th Year', '2025-09-28', '2025-09-30', 'teacher1@surana.edu', 'director@surana.edu', 'Sick leave');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Ananya Mehta', 'REG108', 'M.Sc', 'ananya.m@example.com', '3rd', '3rd Year', '2025-10-01', '2025-10-03', 'teacher4@surana.edu', 'director@surana.edu', 'Medical checkup');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Rohan Iyer', 'REG109', 'M.Com', 'rohan.i@example.com', '2nd', '2nd Year', '2025-10-05', '2025-10-07', 'teacher2@surana.edu', 'director@surana.edu', 'Personal work');

INSERT INTO leave_requests 
(name, register_number, branch, email, semester, year, from_date, to_date, to_class_teacher, to_director, reason)
VALUES 
('Megha Joshi', 'REG110', 'MBA', 'megha.j@example.com', '1st', '1st Year', '2025-10-08', '2025-10-09', 'teacher6@surana.edu', 'director@surana.edu', 'Family emergency');
select * from leave_requests;
DELETE FROM users1 WHERE name='Debug';
SELECT id, name FROM users1 WHERE name='Debug';
DELETE FROM users1 WHERE id=123;
SET SQL_SAFE_UPDATES = 0;
DELETE FROM users1 WHERE name='Debug';
SET SQL_SAFE_UPDATES = 1;  
SELECT id, name FROM users1 WHERE name='Debug';
SELECT id, name FROM users1 WHERE name LIKE '%Debug%';
DELETE FROM users1 WHERE id = 123;
SELECT id, name, email FROM users1
WHERE name LIKE '%Debug%' OR name IS NULL OR name='faman';
DELETE FROM users1 
WHERE id IN (
    SELECT id FROM (SELECT id FROM users1 WHERE name LIKE '%Debug%' OR name IS NULL OR name='') AS temp
);
SET SQL_SAFE_UPDATES = 0;
DELETE FROM users1 WHERE name='Debug';
SET SQL_SAFE_UPDATES = 1;