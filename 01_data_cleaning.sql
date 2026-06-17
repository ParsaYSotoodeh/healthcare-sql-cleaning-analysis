/* ============================================================
   1. CREATE STAGING TABLE
   - Create a copy of the original dataset for cleaning
============================================================ */

CREATE TABLE healthcare_dataset_staging
LIKE healthcare_dataset;

INSERT INTO healthcare_dataset_staging
SELECT * FROM healthcare_dataset;

SELECT * FROM healthcare_dataset_staging;


/* ============================================================
   2. RENAME COLUMNS
   - Replace column names with cleaner and SQL-friendly names
============================================================ */

ALTER TABLE healthcare_dataset_staging
RENAME COLUMN `Name` TO patient_name,
RENAME COLUMN `Date Of Admission` TO admission_date,
RENAME COLUMN `Gender` TO patient_gender,
RENAME COLUMN `Age` TO patient_age,
RENAME COLUMN `Blood Type` TO blood_type,
RENAME COLUMN `Medical Condition` TO medical_condition,
RENAME COLUMN `Doctor` TO doctor,
RENAME COLUMN `Hospital` TO hospital,
RENAME COLUMN `Insurance Provider` TO insurance_provider,
RENAME COLUMN `Room Number` TO room_number,
RENAME COLUMN `Admission Type` TO admission_type,
RENAME COLUMN `Discharge Date` TO discharge_date,
RENAME COLUMN `Medication` TO medication,
RENAME COLUMN `Test Results` TO test_results,
RENAME COLUMN `Billing Amount` TO billing_amount;


/* ============================================================
   3. IDENTIFY DUPLICATE RECORDS
============================================================ */

WITH duplicate_cte AS
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY patient_name, patient_age, patient_gender,
                            blood_type, medical_condition,
                            admission_date, doctor, hospital,
                            insurance_provider, billing_amount,
                            room_number, admission_type,
                            discharge_date, medication,
                            test_results
           ) AS row_num
    FROM healthcare_dataset_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;


/* ============================================================
   4. CREATE SECOND STAGING TABLE
   - Store row numbers to remove duplicates
============================================================ */

CREATE TABLE healthcare_dataset_staging2 (
    patient_name TEXT,
    patient_age INT DEFAULT NULL,
    patient_gender TEXT,
    blood_type TEXT,
    medical_condition TEXT,
    admission_date TEXT,
    doctor TEXT,
    hospital TEXT,
    insurance_provider TEXT,
    billing_amount DOUBLE DEFAULT NULL,
    room_number INT DEFAULT NULL,
    admission_type TEXT,
    discharge_date TEXT,
    medication TEXT,
    test_results TEXT,
    row_num INT
);

INSERT INTO healthcare_dataset_staging2
SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY patient_name, patient_age, patient_gender,
                        blood_type, medical_condition,
                        admission_date, doctor, hospital,
                        insurance_provider, billing_amount,
                        room_number, admission_type,
                        discharge_date, medication,
                        test_results
       ) AS row_num
FROM healthcare_dataset_staging;


/* ============================================================
   5. REMOVE DUPLICATE RECORDS
============================================================ */

DELETE
FROM healthcare_dataset_staging2
WHERE row_num > 1;

SELECT *
FROM healthcare_dataset_staging2
WHERE row_num > 1;


/* ============================================================
   6. STANDARDIZE TEXT VALUES
   - Remove extra spaces
   - Convert categories to lowercase
   - Keep blood types uppercase
============================================================ */

UPDATE healthcare_dataset_staging2
SET patient_name = LOWER(TRIM(patient_name)),
    patient_gender = LOWER(TRIM(patient_gender)),
    medical_condition = LOWER(TRIM(medical_condition)),
    admission_type = LOWER(TRIM(admission_type)),
    test_results = LOWER(TRIM(test_results)),
    insurance_provider = LOWER(TRIM(insurance_provider)),
    blood_type = UPPER(TRIM(blood_type)),
    hospital = TRIM(hospital);


/* ============================================================
   7. CLEAN DOCTOR NAMES
   - Remove prefixes such as Dr., Mr., and Ms.
============================================================ */

UPDATE healthcare_dataset_staging2
SET doctor = TRIM(
                REPLACE(
                    REPLACE(
                        REPLACE(doctor, 'Dr.', ''),
                    'Mr.', ''),
                'Ms.', '')
             );


/* ============================================================
   8. STANDARDIZE DATE COLUMNS
============================================================ */

UPDATE healthcare_dataset_staging2
SET admission_date = STR_TO_DATE(admission_date, '%Y-%m-%d'),
    discharge_date = STR_TO_DATE(discharge_date, '%Y-%m-%d');

ALTER TABLE healthcare_dataset_staging2
MODIFY COLUMN admission_date DATE,
MODIFY COLUMN discharge_date DATE;


/* ============================================================
   9. VALIDATE CATEGORICAL VALUES
============================================================ */

SELECT DISTINCT blood_type FROM healthcare_dataset_staging2;
SELECT DISTINCT medical_condition FROM healthcare_dataset_staging2;
SELECT DISTINCT admission_type FROM healthcare_dataset_staging2;
SELECT DISTINCT test_results FROM healthcare_dataset_staging2;
SELECT DISTINCT insurance_provider FROM healthcare_dataset_staging2;


/* ============================================================
   10. CHECK NUMERIC RANGES
============================================================ */

SELECT MIN(patient_age), MAX(patient_age)
FROM healthcare_dataset_staging2;

SELECT MIN(billing_amount), MAX(billing_amount)
FROM healthcare_dataset_staging2;

SELECT MIN(room_number), MAX(room_number)
FROM healthcare_dataset_staging2;


/* ============================================================
   11. VALIDATE DATE LOGIC
   - Discharge date should not occur before admission
============================================================ */

SELECT *
FROM healthcare_dataset_staging2
WHERE discharge_date < admission_date;


/* ============================================================
   12. REMOVE INVALID BILLING VALUES
============================================================ */

DELETE
FROM healthcare_dataset_staging2
WHERE billing_amount < 0;


/* ============================================================
   13. DETECT AGE INCONSISTENCIES
   - Same visit but conflicting patient ages
============================================================ */

SELECT patient_name,
       patient_gender,
       blood_type,
       medical_condition,
       admission_date,
       doctor,
       hospital,
       insurance_provider,
       billing_amount,
       room_number,
       admission_type,
       discharge_date,
       medication,
       test_results,
       COUNT(DISTINCT patient_age) AS inconsistency,
       MIN(patient_age) AS min_age,
       MAX(patient_age) AS max_age,
       AVG(patient_age) AS avg_age
FROM healthcare_dataset_staging2
GROUP BY patient_name,
         patient_gender,
         blood_type,
         medical_condition,
         admission_date,
         doctor,
         hospital,
         insurance_provider,
         billing_amount,
         room_number,
         admission_type,
         discharge_date,
         medication,
         test_results
HAVING inconsistency > 1
ORDER BY patient_name;


/* ============================================================
   14. CREATE THIRD STAGING TABLE
   - Store minimum and maximum ages for each visit
============================================================ */

CREATE TABLE healthcare_dataset_staging3 AS
SELECT *,
       MIN(patient_age) OVER (
           PARTITION BY patient_name, patient_gender,
                        blood_type, medical_condition,
                        admission_date, doctor, hospital,
                        insurance_provider, billing_amount,
                        room_number, admission_type,
                        discharge_date, medication,
                        test_results
       ) AS min_age,

       MAX(patient_age) OVER (
           PARTITION BY patient_name, patient_gender,
                        blood_type, medical_condition,
                        admission_date, doctor, hospital,
                        insurance_provider, billing_amount,
                        room_number, admission_type,
                        discharge_date, medication,
                        test_results
       ) AS max_age
FROM healthcare_dataset_staging2;


/* ============================================================
   15. NULLIFY CONFLICTING AGE VALUES
============================================================ */

UPDATE healthcare_dataset_staging3
SET patient_age = NULL
WHERE min_age <> max_age;


/* ============================================================
   16. REMOVE DUPLICATES AFTER AGE CLEANING
============================================================ */

CREATE TABLE healthcare_dataset_staging4 AS
SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY patient_name, patient_age,
                        patient_gender, blood_type,
                        medical_condition, admission_date,
                        doctor, hospital,
                        insurance_provider,
                        billing_amount,
                        room_number,
                        admission_type,
                        discharge_date,
                        medication,
                        test_results
           ORDER BY patient_name
       ) AS row_num2
FROM healthcare_dataset_staging3;

DELETE
FROM healthcare_dataset_staging4
WHERE row_num2 > 1;


/* ============================================================
   17. DROP TEMPORARY HELPER COLUMNS
============================================================ */

ALTER TABLE healthcare_dataset_staging4
DROP COLUMN row_num,
DROP COLUMN min_age,
DROP COLUMN max_age,
DROP COLUMN row_num2;


/* ============================================================
   18. FINAL DUPLICATE VALIDATION
============================================================ */

SELECT *,
       COUNT(*) AS duplicate_count
FROM healthcare_dataset_staging4
GROUP BY patient_name,
         patient_age,
         patient_gender,
         blood_type,
         medical_condition,
         admission_date,
         doctor,
         hospital,
         insurance_provider,
         billing_amount,
         room_number,
         admission_type,
         discharge_date,
         medication,
         test_results
HAVING COUNT(*) > 1;


/* ============================================================
   19. COMPARE ORIGINAL VS CLEANED DATASET
============================================================ */

SELECT COUNT(*) AS original_rows
FROM healthcare_dataset;

SELECT COUNT(*) AS cleaned_rows
FROM healthcare_dataset_staging4;


/* ============================================================
   20. CHECK FOR ZERO AGE VALUES
============================================================ */

SELECT *
FROM healthcare_dataset_staging4
WHERE patient_age = 0;


