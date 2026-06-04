CREATE DATABASE Order_Detail_Database;
CREATE SCHEMA ODD;
CREATE TABLE ODD.employees (
       emp_id SERIAL PRIMARY KEY,
       emp_name VARCHAR(100),
       job_level INT,
       salary NUMERIC(15,2)
);

INSERT INTO ODD.employees (emp_name, job_level, salary) VALUES
        ('Phạm Thị D', 2, 8000000),
        ('Hoàng Văn E', 1, 5500000),
        ('Đặng Thị F', 3, 12000000),
        ('Bùi Văn G', 4, 15000000),
        ('Vũ Thị H', 2, 7500000);


CREATE OR REPLACE PROCEDURE ODD.adjust_salary(
    IN p_emp_id INT,
    OUT p_new_salary NUMERIC
)

    language plpgsql

as $$
DECLARE
    v_job_level INT;
    v_current_salary NUMERIC;
    v_increase_rate NUMERIC;
BEGIN
    SELECT job_level, salary
    INTO v_job_level, v_current_salary
    FROM ODD.employees
    WHERE emp_id = p_emp_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy nhân viên có ID: %', p_emp_id;
    END IF;

    CASE v_job_level
        WHEN 1 THEN
            v_increase_rate := 0.05;
        WHEN 2 THEN
            v_increase_rate := 0.10;
        WHEN 3 THEN
            v_increase_rate := 0.15;
        ELSE
            RAISE EXCEPTION 'Job level % không được hỗ trợ', v_job_level;
        END CASE;

    p_new_salary := v_current_salary * (1 + v_increase_rate);

    UPDATE ODD.employees
    SET salary = p_new_salary
    WHERE emp_id = p_emp_id;

    RAISE NOTICE 'Nhân viên ID: %, Level: %, Lương cũ: %, Lương mới: %',
        p_emp_id, v_job_level, v_current_salary, p_new_salary;
end;
$$;

DO $$
    DECLARE
        new_salary NUMERIC;
    BEGIN
        CALL ODD.adjust_salary(1, new_salary);
        RAISE NOTICE 'Lương mới của nhân viên ID 1 là: %', new_salary;
        CALL ODD.adjust_salary(2, new_salary);
        RAISE NOTICE 'Lương mới của nhân viên ID 2 là: %', new_salary;
        CALL ODD.adjust_salary(3, new_salary);
        RAISE NOTICE 'Lương mới của nhân viên ID 3 là: %', new_salary;
    END $$;

SELECT emp_id, emp_name, job_level, salary
FROM ODD.employees
ORDER BY emp_id;