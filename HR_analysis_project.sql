create schema HR_project;

use HR_project;

DROP PROCEDURE IF EXISTS dimensiontable;
 
delimiter //
create procedure dimensiontable()
begin 


     -- Dim_Employee
     drop table if exists Dim_Employee;
     create table Dim_Employee(
     employee_id int primary key,
     employee_name varchar(100)   not null,
     age int 
     
     );
     
     INSERT INTO Dim_Employee (employee_id, employee_name, age)
     SELECT DISTINCT Employee_Id,Employee_name, age
     FROM hr_analysis;
     
     -- Dim_Job
     
     drop table if exists Dim_Job;
     create table Dim_Job(
     job_id  int auto_increment primary key,
     job_role varchar(100) unique not null
	 );
     
     insert into Dim_Job(job_role)
     select distinct JobRole
     from hr_analysis;
     
     -- Dim_Department
      drop table if exists Dim_Department;
     create table Dim_Department(
     department_id  int auto_increment primary key,
     department_name varchar(100) unique not null
     );
     
     insert into Dim_Department (department_name)
     select distinct Department
     from hr_analysis;
     
     -- Dim_Gender
     
     drop table if exists Dim_Gender ;
     create table Dim_Gender(
     gender_id  int auto_increment primary key,
     gender varchar(100) unique not null
     );
     
     insert into Dim_Gender (gender)
     select distinct Gender
     from hr_analysis;
     
     -- Dim_MaritalStatus
     
     drop table if exists Dim_MaritalStatus  ;
     create table Dim_MaritalStatus(
	 marital_id int auto_increment primary key,
     marital_status varchar(100) unique not null
     );
     
     insert into Dim_MaritalStatus (marital_status)
     select distinct MaritalStatus
     from hr_analysis;
     
 end //
 delimiter ;
 
 call dimensiontable();
 
 
 DROP PROCEDURE IF EXISTS facttable;
 -- fact table 
delimiter //

create procedure facttable()
begin 

drop table if exists fact_employee;

create table fact_employee(
fact_id int auto_increment primary key,
employee_id int ,
job_id int ,
department_id int ,
gender_id int ,
marital_status_id int ,
attrition varchar(20),
daily_rate int ,
hourly_rate int ,
monthly_income int ,
monthly_rate int ,
num_companies_worked int ,
percent_salary_hike int ,
total_working_years int ,
years_at_company int 
);


insert into fact_employee(
employee_id,
job_id,
department_id,
gender_id,
marital_status_id,
attrition,
daily_rate,
hourly_rate,
monthly_income,
monthly_rate,
num_companies_worked,
percent_salary_hike,
total_working_years,
years_at_company
)

select 
e.employee_id,
j.job_id,
d.department_id,
g.gender_id,
m.marital_id,
h.Attrition,
h.DailyRate,
h.HourlyRate,
h.MonthlyIncome,
h.MonthlyRate,
h.NumCompaniesWorked,
h.PercentSalaryHike,
h.TotalWorkingYears,
h.YearsAtCompany

from hr_analysis as h

join dim_employee as e 
on h.Employee_name = e.employee_name

join dim_job as j 
on h.JobRole = j.job_role

join dim_department as d 
on h.Department = d.department_name

join dim_gender as g 
on h.Gender = g.gender

join dim_maritalstatus as m 
on h.MaritalStatus = m.marital_status;

end //

delimiter ;

call facttable();

-- 1: Show all employees with their job roles. 
select e.employee_name,
       j.job_role
from dim_employee as e
join fact_employee as f on e.employee_id = f.employee_id
join dim_job as j on f.job_id = j.job_id;



-- 2. Show all employees with their job role and department.
select e.employee_name,
	   j.job_role,
       d.department_name
from fact_employee as f
join dim_employee as e on f.employee_id = e.employee_id
join dim_job as j on f.job_id = j.job_id
join dim_department as d on f.department_id = d.department_id;



-- 3: Count number of employees in each department.
select 
      d.department_name ,
      count(e.employee_id) as total_employess
from dim_employee as e
join fact_employee as f on e.employee_id = f.employee_id
join dim_department as d on f.department_id = d.department_id
group by d.department_name;


-- 4: Count employees per department using CTE.
with deptcount as (
    select 
          d.department_name ,
          count(e.employee_id) as total_employess
   from dim_employee as e
   join fact_employee as f on e.employee_id = f.employee_id
   join dim_department as d on f.department_id = d.department_id
   group by d.department_name
)
select * from deptcount
order by total_employess desc;


-- 5. Highest and lowest monthly income per department.
select  
      d.department_name,
      max(f.monthly_income) as Highest_income,
      min(f.monthly_income) as lowest_income
from fact_employee as f
join dim_department as d on f.department_id = d.department_id
group by d.department_name;



-- 6: Find top 5 employees with highest monthly income. 
select 
      e.employee_name,
	  f.monthly_income
from dim_employee as e
join fact_employee as f on e.employee_id = f.employee_id
order by f.monthly_income desc
limit 5;



-- 7: Show average monthly income by department. 
select 
      d.department_name,
      avg(f.monthly_income) as average_income
from fact_employee as f
join dim_department as d on f.department_id = d.department_id
group by d.department_name;



-- 8: List employees who have more than 5 years of total working experience
select 
      e.employee_name,
      f.total_working_years
from fact_employee as f
join dim_employee as e on f.employee_id = e.employee_id
where f.total_working_years > 5;


-- 9: Show all employees with monthly income > 10000 using CTE. 
with highincome as (
      select e.employee_name,
             f.monthly_income
	from fact_employee as f
    join dim_employee as e on f.employee_id = e.employee_id
)
select * from highincome
where monthly_income > 10000;



-- 10: Rank employees by monthly income within each department.
select 
      e.employee_name,
      d.department_name,
      f.monthly_income,
      rank() over(partition by d.department_name order by f.monthly_income desc) as income_rank
from dim_employee as e
join fact_employee as f on e.employee_id = f.employee_id
join dim_department as d on f.department_id = d.department_id;



-- 11: Show top 3 earners in each department using row number. 
with rankedemployee as (
     select 
           e.employee_name,
           d.department_name,
           f.monthly_income,
           row_number() over(partition by d.department_name order by f.monthly_income desc) as rn
	from dim_employee as e
    join fact_employee as f on e.employee_id = f.employee_id
    join dim_department as d on d.department_id = f.department_id
)
select * from rankedemployee
where rn <= 3;


-- 12: Show total and average monthly income by job role.
select 
      j.job_role,
      sum(f.monthly_income) as total_income,
      avg(f.monthly_income) as avg_income
from fact_employee as f
join dim_job as j on f.job_id = j.job_id
group by j.job_role;



-- 14: Count employees in each labeled age group (e.g., <30, 30-40, >40) 
select 
      case 
          when age<30 then 'Junior'
          when age between 30 and 40 then 'Mid_level'
          else 'Senior'
	  end as employee_level,
      count(employee_id) as num_employees
from dim_employee
group by employee_level;
                            
     
 
 
     
     
     
     
     