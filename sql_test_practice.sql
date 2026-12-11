-- 01  Salary shortlist EASY
/* List employee ID, full name and salary for employees in department 60 earning more than 5,000. Sort by
salary descending.
*/

USE HR;
SELECT EMPLOYEE_ID, CONCAT(FIRST_NAME, ' ',LAST_NAME) AS FULL_NAME, SALARY, DEPARTMENT_ID
FROM EMPLOYEES
WHERE DEPARTMENT_ID=60 AND SALARY> 5000
ORDER BY SALARY DESC;

--  02 Recruitment records EASY
/* Find employees hired during 1997 who do not receive a recorded commission. Display employee ID,
name and hire date.
*/

SELECT EMPLOYEE_ID, FIRST_NAME, HIRE_DATE
FROM EMPLOYEES
WHERE COMMISSION_PCT IS NULL AND HIRE_DATE BETWEEN '1997-01-01'AND'1997-12-31'
ORDER BY HIRE_DATE ASC;

-- 03 / Department payroll MODERATE
/* For each assigned department, display employee count, total salary and average salary. Include only
departments with at least five employees.
*/

SELECT DEPARTMENT_ID, COUNT(EMPLOYEE_ID) AS TOTAL_COUNT, SUM(SALARY) AS TOTAL_SALARY, AVG(SALARY) AS AVG_SALARY
FROM EMPLOYEES
WHERE DEPARTMENT_ID IS NOT NULL
GROUP BY DEPARTMENT_ID
HAVING COUNT(EMPLOYEE_ID)>=5;

-- 04 / Hiring trend MODERATE
/* Show the number of employees hired in each calendar year from 1995 to 2000, including only years with
recorded hires. Sort chronologically.
*/

SELECT YEAR(HIRE_DATE) AS HIRE_YEAR, COUNT(EMPLOYEE_ID) AS EMP_COUNT
FROM EMPLOYEES
WHERE HIRE_DATE>='1995-01-01' AND HIRE_DATE<'2000-12-31'
GROUP BY YEAR(HIRE_DATE)
ORDER BY HIRE_YEAR;

-- 05 / Salary band distribution HARD
/* For each assigned department, count employees in three salary bands: below 5,000; 5,000 to below
10,000; and 10,000 or above. Also display the percentage in the highest band, rounded to two decimals.
*/

SELECT DEPARTMENT_ID, 
COUNT(CASE WHEN SALARY<5000 THEN 1 END) AS BELOW_5000,
COUNT(CASE WHEN SALARY>=5000 AND SALARY<10000 THEN 1 END) AS BELOW_5000_TO_10000,
COUNT(CASE WHEN SALARY>=10000 THEN 1 END) AS ABOVE_10000,
ROUND(COUNT(CASE WHEN SALARY>=10000 THEN 1 END)*100/COUNT(*),2) AS HIGHEST_BAND
FROM EMPLOYEES
WHERE DEPARTMENT_ID IS NOT NULL
GROUP BY DEPARTMENT_ID
ORDER BY DEPARTMENT_ID;

-- 06 / Employee directory EASY
/* Display employee ID, full name and department name for every employee with an assigned department.
*/

SELECT E.EMPLOYEE_ID, CONCAT(E.FIRST_NAME,' ',E.LAST_NAME)AS FULL_NAME,D.DEPARTMENT_NAME AS DEPT_NAME,D.DEPARTMENT_ID
FROM EMPLOYEES AS E
JOIN DEPARTMENTS AS D
ON E.DEPARTMENT_ID=D.DEPARTMENT_ID;

-- 07 / Job profile EASY
/* Display each employee’s name, job title, salary and the minimum and maximum salary defined for that
job.
*/

SELECT* FROM JOBS;
SELECT * FROM EMPLOYEES;
SELECT CONCAT(E.FIRST_NAME,' ',E.LAST_NAME) AS EMP_NAME, E.SALARY,J.JOB_TITLE,J.MIN_SALARY,J.MAX_SALARY
FROM EMPLOYEES AS E
LEFT JOIN JOBS AS J
ON E.JOB_ID=J.JOB_ID;

-- 08 / Department staffing MODERATE
-- Display every department name and its employee count, including departments with no employees.

SELECT COUNT(E.EMPLOYEE_ID) AS EMP_COUNT,D.DEPARTMENT_NAME
FROM EMPLOYEES AS E
RIGHT JOIN DEPARTMENTS AS D
ON E.DEPARTMENT_ID=D.DEPARTMENT_ID
GROUP BY D.DEPARTMENT_ID,D.DEPARTMENT_NAME
ORDER BY EMP_COUNT DESC,D.DEPARTMENT_NAME ASC;

-- 09 / Manager directory MODERATE
/* Display every employee’s name and immediate manager’s name, including employees without a
manager.
*/

SELECT E.EMPLOYEE_ID, CONCAT(E.FIRST_NAME,' ',E.LAST_NAME) AS EMPLOYEE_NAME, M.MANAGER_ID,
COALESCE(CONCAT(M.FIRST_NAME,' ',M.LAST_NAME),'NO MANAGER') AS MANAGER_NAME
FROM EMPLOYEES AS E
LEFT JOIN EMPLOYEES AS M
ON E.MANAGER_ID=M.EMPLOYEE_ID
ORDER BY EMPLOYEE_NAME ASC;

-- 10 / Geographical workforce report HARD
/*
For each region with at least one assigned employee, report region name, number of distinct staffed
departments, employee count and average employee salary. Sort by employee count descending.
*/

SELECT * FROM REGIONS;
SELECT * FROM LOCATIONS;

SELECT R.REGION_NAME, 
COUNT(DISTINCT E.DEPARTMENT_ID) AS STAFFED_DEPT,
COUNT(E.EMPLOYEE_ID) AS EMP_COUNT,
ROUND(AVG(E.SALARY),2)AS AVG_SALARY
FROM EMPLOYEES AS E
JOIN DEPARTMENTS AS D
ON D.DEPARTMENT_ID=E.DEPARTMENT_ID
JOIN LOCATIONS AS L
ON D.LOCATION_ID=L.LOCATION_ID
JOIN COUNTRIES AS C
ON L.COUNTRY_ID=C.COUNTRY_ID
JOIN REGIONS AS R
ON C.REGION_ID=R.REGION_ID
GROUP BY R.REGION_ID,R.REGION_NAME
ORDER BY EMP_COUNT DESC;

-- 11 / Above-average earners EASY
-- Find employees earning more than the overall company average salary. Display name and salary.

SELECT FIRST_NAME AS NAME, SALARY
FROM EMPLOYEES
WHERE SALARY>(SELECT AVG(SALARY)FROM EMPLOYEES);

-- 12 / IT employee list EASY
-- Retrieve employee ID, name and salary for employees in the department named IT, without using a join.

SELECT EMPLOYEE_ID, CONCAT(FIRST_NAME,' ',LAST_NAME) AS NAME, SALARY
FROM EMPLOYEES
WHERE DEPARTMENT_ID IN
(SELECT DEPARTMENT_ID
FROM DEPARTMENTS
WHERE DEPARTMENT_NAME = 'IT');

-- 13 / Department salary benchmark MODERATE
/* Find employees earning more than the average salary of their own department. Exclude employees
without a department.
*/

SELECT E.EMPLOYEE_ID, E.FIRST_NAME, E.LAST_NAME, E.DEPARTMENT_ID, E.SALARY
FROM EMPLOYEES AS E
WHERE E.DEPARTMENT_ID IS NOT NULL AND E.SALARY >
(SELECT AVG(E1.SALARY)AS AVG_SALARY
FROM EMPLOYEES AS E1
WHERE E1.DEPARTMENT_ID=E.DEPARTMENT_ID);

-- 14 / No recorded job history MODERATE
 -- Identify employees who have no records in job_history. Display employee ID and full name
 
 SELECT E.EMPLOYEE_ID, CONCAT(E.FIRST_NAME,' ',E.LAST_NAME) AS FULL_NAME
 FROM EMPLOYEES AS E
 WHERE NOT EXISTS(SELECT 1 FROM JOB_HISTORY AS J
 WHERE J.EMPLOYEE_ID=E.EMPLOYEE_ID);
 
 -- 15 Second-highest departmental salary HARD
/* Find employees receiving the second-highest distinct salary in their assigned department. Include ties
and omit departments with fewer than two distinct salaries.
*/

SELECT E.EMPLOYEE_ID, E.FIRST_NAME AS NAME,E.DEPARTMENT_ID, E.SALARY
FROM EMPLOYEES AS E
WHERE E.DEPARTMENT_ID IS NOT NULL AND 1 =
(SELECT COUNT(DISTINCT E1.SALARY) 
FROM EMPLOYEES AS E1
WHERE E1.DEPARTMENT_ID=E.DEPARTMENT_ID AND E1.SALARY>E.SALARY);












 




