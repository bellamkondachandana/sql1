-- Topic: Subqueries and CTEs
-- File: sql/queries.sql
-- Database: MySQL 8.0+
--
-- Assumed sample tables/columns from the training examples:
-- Customers(customer_id, first_name)
-- Orders(order_id, customer, amount)
-- EMP(empno, ename, sal, deptno)
-- DEPT(deptno, dname)
--

-- 1. INNER JOIN: Show customers who have placed orders.
SELECT
    c.customer_id,
    c.first_name,
    o.order_id,
    o.amount
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.customer_id = o.customer;

-- 2. LEFT JOIN: Show every customer, including customers without orders.
SELECT
    c.customer_id,
    c.first_name,
    o.order_id,
    o.amount
FROM Customers AS c
LEFT JOIN Orders AS o
    ON c.customer_id = o.customer;

-- 3. GROUP BY: Find the total amount spent by each customer.
SELECT
    c.customer_id,
    c.first_name,
    SUM(o.amount) AS total_amount
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.customer_id = o.customer
GROUP BY c.customer_id, c.first_name;

-- 4. GROUP BY with HAVING: Show customers whose total orders exceed 5000.
SELECT
    o.customer,
    SUM(o.amount) AS total_amount
FROM Orders AS o
GROUP BY o.customer
HAVING SUM(o.amount) > 5000;

-- 5. Single-row subquery: Find employees earning more than the average salary.
SELECT empno, ename, sal, deptno
FROM EMP
WHERE sal > (
    SELECT AVG(sal)
    FROM EMP
);

-- 6. Multi-row subquery: Display employees who work in the SALES or RESEARCH
-- departments. The inner query returns one or more department numbers.
SELECT empno, ename, sal, deptno
FROM EMP
WHERE deptno IN (
    SELECT deptno
    FROM DEPT
    WHERE dname IN ('SALES', 'RESEARCH')
);

-- 7. Correlated subquery: Find employees earning more than the average salary
-- in their own department.
SELECT e.empno, e.ename, e.sal, e.deptno
FROM EMP AS e
WHERE e.sal > (
    SELECT AVG(e2.sal)
    FROM EMP AS e2
    WHERE e2.deptno = e.deptno
);

-- 8. CTE: Calculate the total order amount for each customer.
WITH CustomerTotals AS (
    SELECT customer, SUM(amount) AS total_amount
    FROM Orders
    GROUP BY customer
)
SELECT customer, total_amount
FROM CustomerTotals
ORDER BY total_amount DESC;

-- 9. CTE with JOIN: Show department names and their average employee salaries.
WITH DepartmentAverages AS (
    SELECT deptno, AVG(sal) AS average_salary
    FROM EMP
    GROUP BY deptno
)
SELECT
    d.deptno,
    d.dname,
    da.average_salary
FROM DEPT AS d
INNER JOIN DepartmentAverages AS da
    ON d.deptno = da.deptno;

-- 10. CTE: Find departments whose average salary is greater than the
-- overall average salary of all employees.
WITH DepartmentAverages AS (
    SELECT deptno, AVG(sal) AS average_salary
    FROM EMP
    GROUP BY deptno
),
OverallAverage AS (
    SELECT AVG(sal) AS average_salary
    FROM EMP
)
SELECT
    d.deptno,
    d.dname,
    da.average_salary
FROM DepartmentAverages AS da
INNER JOIN DEPT AS d
    ON d.deptno = da.deptno
CROSS JOIN OverallAverage AS oa
WHERE da.average_salary > oa.average_salary;
