CREATE TABLE job_postinger (
    job_id INT,
    company_id INT,
    job_title_short VARCHAR(100),
    job_title VARCHAR(100),
    job_location VARCHAR(100),
    job_via VARCHAR(50),
    job_schedule_type VARCHAR(50),
    job_work_from_home VARCHAR(10),
    search_location VARCHAR(100),
    job_posted_date VARCHAR(50),      -- change to VARCHAR to allow timestamp
    job_no_degree_mention BOOLEAN,
    job_health_insurance BOOLEAN,
    job_country VARCHAR(50),
    salary_rate VARCHAR(20),          -- change to VARCHAR to allow empty values
    salary_year_avg VARCHAR(20),      -- change to VARCHAR
    salary_hour_avg VARCHAR(20)       -- change to VARCHAR
);


CREATE TABLE skill_list(
    skill_id INT, 
    skills VARCHAR(20));

ALTER TABLE skill_list
ADD COLUMN type VARCHAR(20);

CREATE TABLE skill_ids(
    job_id INT, 
    skill_id INT);

IMPORT INTO job_postinger (job_id,company_id,job_title_short,job_title,job_location,job_via,job_schedule_type,job_work_from_home,search_location,job_posted_date,job_no_degree_mention,job_health_insurance,job_country,salary_rate,salary_year_avg,salary_hour_avg)
CSV DATA ('https://storage.googleapis.com/job_data_q/job_postings_fact.csv')
WITH skip='1', DETACHED;

IMPORT INTO skill_list (skill_id, skills, "type")
CSV DATA ('https://storage.googleapis.com/job_data_q/skills_dim.csv')
WITH skip='1', DETACHED;

IMPORT INTO skill_ids (job_id, skill_id)
CSV DATA ('https://storage.googleapis.com/job_data_q/skills_job_dim.csv')
WITH skip='1', DETACHED;

--skills that increase salary the most

SELECT 
    sd.skills, 
    AVG(CAST(j.salary_year_avg AS FLOAT)) AS avg_salary --CAST because it is stored as a varchar but we cant averaghe that so we need it as a number.  this needs to be averaged because even though we already have the average of each job we want it by each skill so grouping it by skill_name does that
FROM 
    job_postinger AS j 
JOIN 
    skill_ids AS sjd ON j.job_id = sjd.job_id
JOIN 
    skill_list AS sd ON sjd.skill_id = sd.skill_id
WHERE 
    j.salary_year_avg IS NOT NULL
GROUP BY 
    sd.skills
ORDER BY 
    avg_salary DESC;


--which skills are most valuable for remote vs. onsite

SELECT 
    sd.skills, 
    AVG(CAST(j.salary_year_avg AS FLOAT)) AS avg_salary,
    j.job_work_from_home
FROM 
    job_postinger AS j 
JOIN 
    skill_ids AS sjd ON j.job_id = sjd.job_id
JOIN 
    skill_list AS sd ON sjd.skill_id = sd.skill_id
WHERE 
    j.salary_year_avg IS NOT NULL
GROUP BY 
    j.job_work_from_home, --add sd.skills
    sd.skills
ORDER BY 
    avg_salary DESC;