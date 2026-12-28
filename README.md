# Day 28: MySQL Stored Procedures

A **Stored Procedure** is a prepared SQL code block saved inside the database that you can reuse over and over again. Instead of writing the same complex queries repeatedly in your application code, you can encapsulate them in a stored procedure and invoke them with a single `CALL` statement.

---

## 1. Why Use Stored Procedures?

### Advantages
- **Reusability & Modularity:** Write the logic once in the database and call it from multiple applications or queries.
- **Reduced Network Traffic:** Instead of sending multiple SQL statements over the network, the client sends only the procedure name and parameters.
- **Security:** You can grant users `EXECUTE` permission on a stored procedure without giving them direct `SELECT`, `INSERT`, `UPDATE`, or `DELETE` access to the underlying tables.
- **Maintainability:** Business logic centralized in the database can be updated in one place without redeploying application code.
- **Performance:** MySQL caches execution plans for stored procedures, which can reduce parsing overhead on repeated calls.

### Limitations
- **Debugging:** MySQL does not have a built-in step-by-step debugger like application IDEs.
- **Version Control & Portability:** Stored procedure syntax varies across SQL dialects (MySQL, PostgreSQL, SQL Server), making database migration harder.
- **Database Server Load:** Heavy procedural logic runs on the database server rather than scaling out across application servers.

---

## 2. Basic Syntax & `DELIMITER`

By default, MySQL uses `;` as the statement delimiter. Because a stored procedure body contains multiple SQL statements ending with `;`, you must temporarily change the delimiter (commonly to `//` or `$$`) so MySQL does not stop parsing at the first `;` inside the procedure.

```sql
DELIMITER //

CREATE PROCEDURE procedure_name()
BEGIN
    -- SQL statements go here
END //

DELIMITER ;
```

To execute a stored procedure:
```sql
CALL procedure_name();
```

---

## 3. Parameters (`IN`, `OUT`, `INOUT`)

Stored procedures can accept and return values using three parameter modes:

| Mode | Description |
| :--- | :--- |
| `IN` | Default mode. Passes a value **into** the procedure. Changes inside the procedure do not affect the caller's variable. |
| `OUT` | Passes a value **out** of the procedure to the caller. Its initial value inside the procedure is `NULL`. |
| `INOUT` | Passes a value **into** the procedure, allows the procedure to modify it, and returns the updated value to the caller. |

---

## 4. Variables

- **Local Variables** (inside `BEGIN ... END`): Declared with `DECLARE` and assigned with `SET` or `SELECT ... INTO`.
  ```sql
  DECLARE total_count INT DEFAULT 0;
  SET total_count = 10;
  ```
- **Session Variables** (outside or passed to `OUT`/`INOUT`): Prefixed with `@`.
  ```sql
  CALL get_employee_count(@emp_count);
  SELECT @emp_count;
  ```

---

## 5. Control Flow Statements

- **Conditional:** `IF ... THEN ... ELSEIF ... ELSE ... END IF;` and `CASE ... WHEN ... THEN ... ELSE ... END CASE;`
- **Loops:** `WHILE ... DO ... END WHILE;`, `REPEAT ... UNTIL ... END REPEAT;`, and `LOOP ... LEAVE ... END LOOP;`

---

## 6. Error Handling

Use `DECLARE ... HANDLER` to gracefully catch SQL errors or `NOT FOUND` conditions:
```sql
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
    ROLLBACK;
    SELECT 'An error occurred. Transaction rolled back.' AS message;
END;
```

---

## 7. Managing Stored Procedures

```sql
-- List all stored procedures in a database
SHOW PROCEDURE STATUS WHERE Db = 'company_db';

-- View the definition of a stored procedure
SHOW CREATE PROCEDURE get_all_employees;

-- Delete a stored procedure
DROP PROCEDURE IF EXISTS get_all_employees;
```

---

## Files in This Repository
- [`stored_procedures.sql`](./stored_procedures.sql) — Complete runnable SQL script with schema setup, sample data, and stored procedure examples.
