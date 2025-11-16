SELECT
	id,
	first_name || ' ' || last_name as "Full Name",
	job_title as "Job Title"
FROM employees;

SELECT
	id,
	first_name || ' ' || last_name  as full_name,
	job_title,
	salary
FROM employees
WHERE salary > 1000
ORDER BY id ASC;

SELECT * FROM employees
WHERE department_id = 4 AND salary >= 1000
ORDER BY id ASC;

INSERT INTO employees(
	first_name,
	last_name,
	job_title,
	department_id,
	salary
)
VALUES ('Samantha','Young','Housekeeping',4,900),
	('Roger','Palmer','Waiter',3,928.33)
SELECT * FROM employees;

UPDATE employees
SET salary = salary + 100
WHERE job_title = 'Manager';

SELECT * FROM employees
WHERE job_title = 'Manager';

DELETE FROM employees
WHERE department_id IN (1,2);

SELECT * FROM employees
ORDER BY id;

CREATE VIEW TopPaidEmployee AS
SELECT *
FROM employees
WHERE salary = (
    SELECT MAX(salary) FROM employees
);

SELECT * FROM TopPaidEmployee;