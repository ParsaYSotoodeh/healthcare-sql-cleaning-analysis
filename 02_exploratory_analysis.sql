-- ==========================================================
-- 1. Top Hospitals by Revenue Contribution
-- Business Question:
-- Which hospitals generate the highest share of total revenue?
-- ==========================================================

WITH revenue_cte AS (
    SELECT
        hospital,
        SUM(billing_amount) AS total_revenue
    FROM healthcare_dataset_staging4
    GROUP BY hospital
),

revenue_ranking_cte AS (
    SELECT
        hospital,
        ROUND(total_revenue, 2) AS total_revenue,
        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank,
        ROUND(
            total_revenue * 100 / SUM(total_revenue) OVER (),
            2
        ) AS revenue_percentage
    FROM revenue_cte
)

SELECT *
FROM revenue_ranking_cte
ORDER BY revenue_rank
LIMIT 20;


-- ==========================================================
-- 2. Rank Medical Conditions by Average Billing
-- Within Each Admission Type
-- Business Question:
-- Which diseases generate the highest average treatment
-- cost within each admission type?
-- ==========================================================

WITH avg_billing_by_condition_cte AS (
    SELECT
        medical_condition,
        admission_type,
        ROUND(AVG(billing_amount), 2) AS average_billing
    FROM healthcare_dataset_staging4
    GROUP BY medical_condition, admission_type
),

condition_billing_rank_cte AS (
    SELECT
        medical_condition,
        admission_type,
        average_billing,
        DENSE_RANK() OVER (
            PARTITION BY admission_type
            ORDER BY average_billing DESC
        ) AS admission_type_rank
    FROM avg_billing_by_condition_cte
)

SELECT *
FROM condition_billing_rank_cte
ORDER BY admission_type,
         admission_type_rank,
         medical_condition;
         
         
-- ==========================================================
-- 3. Disease Groups With Above-Average Treatment Duration
-- Business Question:
-- Which disease-admission groups stay longer than the
-- average treatment duration of their disease?
-- ==========================================================

WITH condition_admission_cte AS (
    SELECT
        medical_condition,
        admission_type,
        AVG(
            DATEDIFF(discharge_date, admission_date)
        ) AS avg_treatment_duration
    FROM healthcare_dataset_staging4
    GROUP BY medical_condition, admission_type
),

condition_avg_cte AS (
    SELECT
        medical_condition,
        AVG(
            DATEDIFF(discharge_date, admission_date)
        ) AS overall_avg_duration
    FROM healthcare_dataset_staging4
    GROUP BY medical_condition
)

SELECT
    c.medical_condition,
    c.admission_type,
    ROUND(c.avg_treatment_duration, 2) AS avg_treatment_duration,
    ROUND(a.overall_avg_duration, 2) AS overall_avg_duration,
    ROUND(
        c.avg_treatment_duration - a.overall_avg_duration,
        2
    ) AS duration_difference
FROM condition_admission_cte c
JOIN condition_avg_cte a
    ON c.medical_condition = a.medical_condition
WHERE c.avg_treatment_duration > a.overall_avg_duration
ORDER BY c.medical_condition,
         duration_difference DESC;
         

-- ==========================================================
-- 4. Top 5 Revenue-Generating Disease Groups Per Year
-- Business Question:
-- Which disease-admission groups generate the highest
-- healthcare spending each year?
-- ==========================================================

WITH total_cost_cte AS (
    SELECT
        medical_condition,
        admission_type,
        YEAR(admission_date) AS admission_year,
        COUNT(*) AS patient_count,
        ROUND(AVG(billing_amount), 2) AS avg_billing_amount,
        ROUND(SUM(billing_amount), 2) AS total_billing_amount
    FROM healthcare_dataset_staging4
    GROUP BY
        medical_condition,
        admission_type,
        YEAR(admission_date)
),

ranked_revenue_cte AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY admission_year
            ORDER BY total_billing_amount DESC
        ) AS revenue_rank
    FROM total_cost_cte
)

SELECT *
FROM ranked_revenue_cte
WHERE revenue_rank <= 5
ORDER BY admission_year,
         revenue_rank;
         

-- ==========================================================
-- 5. Disease Complexity Ranking
-- Business Question:
-- Which disease-admission groups consume the most
-- healthcare resources based on treatment cost and
-- treatment duration?
-- ==========================================================

WITH foundation_cte AS (
    SELECT
        medical_condition,
        admission_type,
        ROUND(AVG(billing_amount), 2) AS avg_billing_amount,
        ROUND(
            AVG(
                DATEDIFF(discharge_date, admission_date)
            ),
            2
        ) AS treatment_duration
    FROM healthcare_dataset_staging4
    GROUP BY medical_condition, admission_type
)

SELECT *,
       ROUND(
           avg_billing_amount * treatment_duration,
           2
       ) AS complexity_score
FROM foundation_cte
ORDER BY complexity_score DESC;