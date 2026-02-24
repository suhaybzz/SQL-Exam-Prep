#CREATE database test;

-- One-to-one
DROP TABLE passport;
DROP TABLE person;

CREATE TABLE person (
    person_id    INT AUTO_INCREMENT,
    person_name  VARCHAR(50),
    PRIMARY KEY (person_id));

CREATE TABLE passport(
    person_id        INT,
    passport_number  VARCHAR(50),
    PRIMARY KEY (person_id),
    FOREIGN KEY (person_id) REFERENCES person(person_id)
       ON DELETE CASCADE);

-- Insert row into both tables
INSERT INTO person(person_name) VALUES ('Bob');
INSERT INTO passport(person_id, passport_number) VALUES (LAST_INSERT_ID(), 'A123456');

-- Check
SELECT * FROM person;
SELECT * FROM passport;

-- This will delete from both tables due to the DELETE CASCADE
DELETE FROM person WHERE person_name='Bob';

-- This will delete from passport only
DELETE FROM passport WHERE passport_number='A123456';


DROP TABLE employee;
DROP TABLE department;


CREATE TABLE department (
    department_id   INT AUTO_INCREMENT,
    department_name VARCHAR(100),
    PRIMARY KEY (department_id));

CREATE TABLE employee (
    employee_id    INT AUTO_INCREMENT,
    employee_name  VARCHAR(100),
    department_id  INT NULL,
    PRIMARY KEY (employee_id),
    FOREIGN KEY (department_id) REFERENCES department(department_id));
    

INSERT INTO department(department_name) 
VALUES ('HR');

SET @department_id = LAST_INSERT_ID();

INSERT INTO employee(employee_name, department_id)
VALUES ('Bob', @department_id);
INSERT INTO employee(employee_name, department_id)
VALUES ('Alice', @department_id);

SELECT * FROM department;
SELECT * FROM employee;

-- This won't work as department_id is mandatory
INSERT INTO employee(employee_name)
VALUES ('Mary');

