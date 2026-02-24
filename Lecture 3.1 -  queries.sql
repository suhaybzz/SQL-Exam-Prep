-- drop database mycollege;

CREATE DATABASE mycollege;

use mycollege;

-- Create tables
drop table IF EXISTS enrolments;
drop table IF EXISTS assignment_submissions;
drop table IF EXISTS contact_details;
drop table IF EXISTS students;
drop table IF EXISTS modules;

CREATE TABLE students (
  student_id INT NOT NULL UNIQUE AUTO_INCREMENT,
  student_name VARCHAR(20) NOT NULL,
  PRIMARY KEY(student_id)
);

CREATE TABLE contact_details (
  student_id INT NOT NULL UNIQUE,
  address VARCHAR(20),
  town VARCHAR(20),
  postcode VARCHAR(10),
  phone VARCHAR(15),
  PRIMARY KEY(student_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id)
);

CREATE TABLE modules (
  module_id INT NOT NULL UNIQUE AUTO_INCREMENT,
  module_name VARCHAR(30) NOT NULL UNIQUE,
  PRIMARY KEY(module_id)
);

CREATE TABLE enrolments (
  student_id INT NOT NULL,
  module_id INT NOT NULL,
  enrolment_date DATE,
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (module_id) REFERENCES modules(module_id)
);

CREATE TABLE assignment_submissions (
  student_id INT NOT NULL,
  assignment_code INT NOT NULL,
  grade INT,
  FOREIGN KEY (student_id) REFERENCES students(student_id)
);

-- Insert test data
INSERT INTO students (student_name) 
VALUES ("Roasanne Tasker"), 
       ("Aron Schulze"), 
	   ("Baldwin Romano"),
       ("Cate Irvine");

INSERT INTO contact_details (student_id, address, town, postcode, phone) 
VALUES (1, "290 Victoria Road", "London", "E04 9EK", "07857263742"),
       (2, "806 Kings Road", "London", "WC92 6AW", "020845738743"),
       (3, "52 Grange Road", "London", "N21 9VO", "07932876238"),
       (4, "7 Manor Road", "London", "N12 6GS", "07829837982");

INSERT INTO modules (module_name) 
VALUES ("AI"), 
       ("Data Programming"), 
       ("Introduction to Programming"), 
       ("Web Development"), 
       ("Statistics");

INSERT INTO enrolments (student_id, module_id, enrolment_date) 
VALUES (1,1,20211001), 
       (2,1,20211001), 
       (3,1,20211012), 
       (2,3,20211106), 
       (3,4,20211004);

INSERT INTO assignment_submissions (student_id, assignment_code, grade) 
VALUES (1, 107, 72), 
       (2, 107, 56), 
       (3, 107, 78), 
       (1, 248, 87), 
       (3, 396, 45);

INSERT INTO students (student_name) 
VALUES ("Abdul Ali");

INSERT INTO contact_details (student_id, address, town) 
VALUES (5, "99 Selby Rd", "London");

INSERT INTO assignment_submissions (student_id, assignment_code, grade) 
VALUES (5, 248, null);


/* Doesn't work */
INSERT INTO modules (module_name) VALUES ("AI");
INSERT INTO enrolments (student_id, module_id, enrolment_date) VALUES (4, 1, 20211004);

-- Select from single tables    
SELECT * FROM students;
SELECT * FROM contact_details;
SELECT * FROM modules;
SELECT * FROM enrolments;
SELECT * FROM assignment_submissions;

-- Select from multiple tables
SELECT *
FROM   students
JOIN   contact_details
ON     students.student_id = contact_details.student_id;



-- ---------------------------------------------------------------------------
-- ORDER
SELECT * FROM students ORDER BY student_name;

SELECT * FROM students ORDER BY student_name DESC;

SELECT * FROM students ORDER BY 1;

SELECT * FROM students ORDER BY 2;


-- -----------------------------------------------------------------------------
-- WHERE
SELECT * 
FROM   modules
WHERE  module_name = "AI";

SELECT * 
FROM   modules
WHERE  module_name LIKE "%Programming";

SELECT * 
FROM   modules
WHERE  module_name LIKE "%ti%";

SELECT * 
FROM   modules
WHERE  module_name LIKE "%";

SELECT * 
FROM   modules
WHERE  module_id = 4;

SELECT * 
FROM   modules
WHERE  module_name = "Networks";

SELECT * 
FROM   modules
WHERE  module_id IN (1, 3, 5);

SELECT * 
FROM   modules
WHERE  module_name LIKE "%Programming" AND module_id<3;

SELECT * 
FROM   modules
WHERE  module_name NOT LIKE "%Programming";


-- -----------------------------------------------------------------------------
-- Aggregations

SELECT * FROM assignment_submissions;

SELECT SUM(grade) FROM assignment_submissions;

SELECT AVG(grade) FROM assignment_submissions;

SELECT assignment_code,AVG(grade) 
FROM assignment_submissions 
GROUP BY assignment_code;

-- This doesn't work as there is no group by
SELECT assignment_code, AVG(grade) 
FROM assignment_submissions;

SELECT COUNT(*)
FROM students;

SELECT COUNT(student_id)
FROM students;

SELECT assignment_code, COUNT(*)
FROM assignment_submissions 
GROUP BY assignment_code;

-- -----------------------------------------------------------------------------
-- Nulls

-- This doesn't work because NULL is not a valie
SELECT * 
FROM   contact_details 
WHERE  phone = NULL;

SELECT * 
FROM   contact_details 
WHERE  phone IS NULL;

SELECT COUNT(grade) 
FROM   assignment_submissions;

SELECT COUNT(*) 
FROM   assignment_submissions;

SELECT student_id, assignment_code, COALESCE(grade,0)
FROM assignment_submissions;

SELECT student_id, assignment_code, IFNULL(grade,0)
FROM assignment_submissions;

SELECT grade+3 FROM assignment_submissions;

-- Three-valued logic
SELECT TRUE OR NULL;
SELECT NULL OR TRUE;
SELECT true AND NULL;
SELECT false AND null;
SELECT NULL AND false;


-- -----------------------------------------------------------------------------
-- JOIN

SELECT *
FROM   students
JOIN   contact_details
ON     students.student_id = contact_details.student_id;

SELECT * FROM assignment_submissions;

SELECT *
FROM   students s
JOIN   assignment_submissions a
ON     s.student_id = a.student_id;

SELECT *
FROM        students
LEFT JOIN   assignment_submissions
ON          students.student_id = assignment_submissions.student_id;

SELECT *
FROM   students s
JOIN   contact_details c
ON     s.student_id = c.student_id;


# Students and their enrolments
SELECT      students.student_name, modules.module_name, enrolments.enrolment_date
FROM   		students
LEFT JOIN   enrolments
ON     		enrolments.student_id = students.student_id
LEFT JOIN   modules 
ON          modules.module_id = enrolments.module_id
ORDER BY    1,2;

# Modules and their enrolments
SELECT      modules.module_name, students.student_name, enrolments.enrolment_date
FROM        modules
LEFT JOIN   enrolments
ON          enrolments.module_id =  modules.module_id
LEFT JOIN   students
ON          students.student_id = enrolments.student_id
ORDER BY    1,2;

-- -----------------------------------------------------------------------------
-- Combining techniques

# What if we want avg grades by student?
SELECT student_name, AVG(grade)
FROM   students s
LEFT JOIN   assignment_submissions a
ON     a.student_id = s.student_id
GROUP BY student_name
ORDER BY 1;

SELECT student_name, AVG(grade)
FROM   students s
LEFT JOIN   assignment_submissions a
ON     a.student_id = s.student_id
GROUP BY student_name
HAVING AVG(grade)<70
ORDER BY 1;


-- -----------------------------------------------------------------------------
-- SQL JOINS

DROP TABLE IF EXISTS person;
DROP TABLE IF EXISTS pet;

CREATE TABLE person (
  person_id INT NOT NULL,
  name      VARCHAR(20)
);

CREATE TABLE pet (
  pet_id INT NOT NULL,
  name VARCHAR(20),
  person_id INT
);

INSERT INTO person(person_id, name) VALUES (1, 'Bob'), (2, 'Sally'), (3, ' Fred'), (4, 'Meryl');
INSERT INTO pet(pet_id, name, person_id) VALUES (1, 'Tiddles', 2), (2, 'Rover', 3), (3, 'Tiger', 3), (4, 'Fluffy', 4), (5, 'Shep', NULL);

SELECT * FROM person;
SELECT * FROM pet;

-- Inner join
SELECT * 
FROM   person 
JOIN   pet 
   ON  person.person_id=pet.person_id;

   
-- Left join
SELECT    * 
FROM      person 
LEFT JOIN pet 
   ON     person.person_id=pet.person_id;

   
-- Right join
SELECT     * 
FROM       person 
RIGHT JOIN pet 
   ON      person.person_id=pet.person_id;


-- Full outer join
SELECT    * 
FROM      person 
LEFT JOIN pet
   ON     person.person_id=pet.person_id 
UNION 
SELECT     * 
FROM       person 
RIGHT JOIN pet
   ON      person.person_id=pet.person_id;


-- Left only
SELECT    * 
FROM      person 
LEFT JOIN pet 
   ON     person.person_id=pet.person_id
WHERE     pet.pet_id IS NULL;


-- Right only
SELECT     * 
FROM       person 
RIGHT JOIN pet 
   ON      person.person_id=pet.person_id
WHERE      person.person_id IS NULL;


-- Natural join
SELECT         * 
FROM           person 
NATURAL JOIN   pet;

-- Cross join
SELECT *
FROM   person
CROSS JOIN pet;














