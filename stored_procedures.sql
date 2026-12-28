-- ============================================================================
-- Day 28: MySQL Stored Procedures - Complete Examples
-- ============================================================================

-- 1. Setup Sample Database & Tables
CREATE DATABASE IF NOT EXISTS company_db;
USE company_db;

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(100) NOT NULL,
    dept_id INT,
    salary DECIMAL(10, 2) NOT NULL,
    hire_date DATE NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

INSERT INTO departments (dept_name) VALUES
('Engineering'),
('Marketing'),
('Human Resources'),
('Finance');

INSERT INTO employees (emp_name, dept_id, salary, hire_date) VALUES
('Alice Johnson', 1, 95000.00, '2022-03-15'),
('Bob Smith', 1, 88000.00, '2023-01-10'),
('Charlie Brown', 2, 65000.00, '2021-07-22'),
('Diana Prince', 3, 72000.00, '2020-11-05'),
('Evan Wright', 4, 81000.00, '2023-06-01');


-- ============================================================================
-- 2. Basic Stored Procedure (No Parameters)
-- ============================================================================
DROP PROCEDURE IF EXISTS get_all_employees;

DELIMITER //
CREATE PROCEDURE get_all_employees()
BEGIN
    SELECT e.emp_id, e.emp_name, d.dept_name, e.salary, e.hire_date
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
    ORDER BY e.emp_id;
END //
DELIMITER ;

CALL get_all_employees();


-- ============================================================================
-- 3. Stored Procedure with IN Parameter
-- ============================================================================
DROP PROCEDURE IF EXISTS get_employees_by_dept;

DELIMITER //
CREATE PROCEDURE get_employees_by_dept(IN p_dept_name VARCHAR(50))
BEGIN
    SELECT e.emp_id, e.emp_name, e.salary, e.hire_date
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
    WHERE d.dept_name = p_dept_name;
END //
DELIMITER ;

CALL get_employees_by_dept('Engineering');


-- ============================================================================
-- 4. Stored Procedure with OUT Parameter
-- ============================================================================
DROP PROCEDURE IF EXISTS get_employee_count;

DELIMITER //
CREATE PROCEDURE get_employee_count(OUT p_total INT)
BEGIN
    SELECT COUNT(*) INTO p_total FROM employees;
END //
DELIMITER ;

CALL get_employee_count(@total_emps);
SELECT @total_emps AS total_employees;


-- ============================================================================
-- 5. Stored Procedure with INOUT Parameter
-- ============================================================================
DROP PROCEDURE IF EXISTS apply_bonus;

DELIMITER //
CREATE PROCEDURE apply_bonus(INOUT p_salary DECIMAL(10, 2), IN p_bonus_pct DECIMAL(5, 2))
BEGIN
    SET p_salary = p_salary + (p_salary * (p_bonus_pct / 100));
END //
DELIMITER ;

SET @current_salary = 80000.00;
CALL apply_bonus(@current_salary, 10.00);
SELECT @current_salary AS updated_salary;


-- ============================================================================
-- 6. Control Flow: IF / ELSEIF / ELSE
-- ============================================================================
DROP PROCEDURE IF EXISTS classify_salary;

DELIMITER //
CREATE PROCEDURE classify_salary(IN p_emp_id INT, OUT p_tier VARCHAR(20))
BEGIN
    DECLARE v_salary DECIMAL(10, 2);

    SELECT salary INTO v_salary
    FROM employees
    WHERE emp_id = p_emp_id;

    IF v_salary >= 90000 THEN
        SET p_tier = 'Senior';
    ELSEIF v_salary >= 70000 THEN
        SET p_tier = 'Mid-Level';
    ELSE
        SET p_tier = 'Junior';
    END IF;
END //
DELIMITER ;

CALL classify_salary(1, @emp_tier);
SELECT @emp_tier AS salary_tier;


-- ============================================================================
-- 7. Control Flow: CASE Statement
-- ============================================================================
DROP PROCEDURE IF EXISTS get_dept_budget_note;

DELIMITER //
CREATE PROCEDURE get_dept_budget_note(IN p_dept_name VARCHAR(50))
BEGIN
    CASE p_dept_name
        WHEN 'Engineering' THEN SELECT 'High R&D budget' AS budget_note;
        WHEN 'Marketing' THEN SELECT 'Campaign-driven budget' AS budget_note;
        WHEN 'Finance' THEN SELECT 'Audit & compliance budget' AS budget_note;
        ELSE SELECT 'Standard operational budget' AS budget_note;
    END CASE;
END //
DELIMITER ;

CALL get_dept_budget_note('Engineering');


-- ============================================================================
-- 8. Loop Example: WHILE Loop
-- ============================================================================
DROP PROCEDURE IF EXISTS generate_numbers;

DELIMITER //
CREATE PROCEDURE generate_numbers(IN p_limit INT)
BEGIN
    DECLARE v_counter INT DEFAULT 1;
    DECLARE v_result VARCHAR(255) DEFAULT '';

    WHILE v_counter <= p_limit DO
        SET v_result = CONCAT(v_result, v_counter, IF(v_counter < p_limit, ', ', ''));
        SET v_counter = v_counter + 1;
    END WHILE;

    SELECT v_result AS numbers;
END //
DELIMITER ;

CALL generate_numbers(5);


-- ============================================================================
-- 9. Error Handling with DECLARE EXIT HANDLER
-- ============================================================================
DROP PROCEDURE IF EXISTS safe_insert_employee;

DELIMITER //
CREATE PROCEDURE safe_insert_employee(
    IN p_name VARCHAR(100),
    IN p_dept_id INT,
    IN p_salary DECIMAL(10, 2),
    IN p_hire_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Error: Could not insert employee. Check department ID or data types.' AS status;
    END;

    START TRANSACTION;
        INSERT INTO employees (emp_name, dept_id, salary, hire_date)
        VALUES (p_name, p_dept_id, p_salary, p_hire_date);
    COMMIT;

    SELECT 'Employee inserted successfully.' AS status;
END //
DELIMITER ;

-- Valid insert
CALL safe_insert_employee('Frank Miller', 2, 68000.00, '2024-02-01');

-- Invalid insert (non-existent dept_id triggers SQLEXCEPTION handler)
CALL safe_insert_employee('Grace Hopper', 999, 99000.00, '2024-02-01');


-- ============================================================================
-- 10. Inspecting Stored Procedures
-- ============================================================================
SHOW PROCEDURE STATUS WHERE Db = 'company_db';
