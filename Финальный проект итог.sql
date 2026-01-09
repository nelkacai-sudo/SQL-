SELECT
    t.Id_client,
    SUM(t.Sum_payment) / COUNT(t.Id_check) AS avg_order_value,
    SUM(t.Sum_payment) / 12 AS avg_monthly_amount,
    COUNT(t.Id_check) AS total_transactions

FROM transactions t
JOIN (
    SELECT
        Id_client
    FROM transactions
    WHERE date_new >= '2015-06-01'
      AND date_new <  '2016-06-01'
    GROUP BY Id_client
    HAVING COUNT(DISTINCT
        YEAR(date_new) * 100 + MONTH(date_new)
    ) = 12
) active_clients
ON t.Id_client = active_clients.Id_client

WHERE date_new >= '2015-06-01'
  AND date_new <  '2016-06-01'

GROUP BY t.Id_client;


SELECT
    YEAR(t.date_new)  AS year,
    MONTH(t.date_new) AS month,
    SUM(t.Sum_payment) / COUNT(t.Id_check) AS avg_check_amount,
    COUNT(t.Id_check) AS total_operations,
    COUNT(DISTINCT t.Id_client) AS unique_clients,
    COUNT(t.Id_check) * 1.0 /
    (
        SELECT COUNT(Id_check)
        FROM transactions
        WHERE date_new >= '2015-06-01'
          AND date_new <  '2016-06-01'
    ) AS operations_share_year,
    SUM(t.Sum_payment) * 1.0 /
    (
        SELECT SUM(Sum_payment)
        FROM transactions
        WHERE date_new >= '2015-06-01'
          AND date_new <  '2016-06-01'
    ) AS revenue_share_year

FROM transactions t
WHERE t.date_new >= '2015-06-01'
  AND t.date_new <  '2016-06-01'
GROUP BY YEAR(t.date_new), MONTH(t.date_new)
ORDER BY year, month;


SELECT
    YEAR(t.date_new)  AS year,
    MONTH(t.date_new) AS month,
    SUM(CASE WHEN c.Gender = 'M' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS pct_male,
    SUM(CASE WHEN c.Gender = 'F' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS pct_female,
    SUM(CASE WHEN c.Gender IS NULL OR c.Gender = '' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS pct_na,
    SUM(CASE WHEN c.Gender = 'M' THEN t.Sum_payment ELSE 0 END) * 100.0 / SUM(t.Sum_payment) AS spend_male_pct,
    SUM(CASE WHEN c.Gender = 'F' THEN t.Sum_payment ELSE 0 END) * 100.0 / SUM(t.Sum_payment) AS spend_female_pct,
    SUM(CASE WHEN c.Gender IS NULL OR c.Gender = '' THEN t.Sum_payment ELSE 0 END) * 100.0 / SUM(t.Sum_payment) AS spend_na_pct
FROM transactions t
LEFT JOIN customers c
    ON t.Id_client = c.Id_client
WHERE t.date_new >= '2015-06-01'
  AND t.date_new <  '2016-06-01'
GROUP BY YEAR(t.date_new), MONTH(t.date_new)
ORDER BY year, month;


SELECT
    YEAR(date_new) AS year,
    QUARTER(date_new) AS quarter,
    SUM(Sum_payment) AS total_revenue,
    COUNT(Id_check) AS total_operations
FROM transactions
GROUP BY YEAR(date_new), QUARTER(date_new);


SELECT
    q.year,
    q.quarter,
    q.age_group,
    q.avg_payment,
    q.avg_operations,
    q.total_amount * 100.0 / qt.total_revenue AS revenue_pct,
    q.total_operations * 100.0 / qt.total_operations AS operations_pct

FROM (
    SELECT
        YEAR(t.date_new) AS year,
        QUARTER(t.date_new) AS quarter,
        CASE
            WHEN c.Age IS NULL THEN 'NA'
            WHEN c.Age < 10 THEN '0-9'
            WHEN c.Age BETWEEN 10 AND 19 THEN '10-19'
            WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
            WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
            WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
            WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
            WHEN c.Age BETWEEN 60 AND 69 THEN '60-69'
            ELSE '70+'
        END AS age_group,
        AVG(t.Sum_payment) AS avg_payment,
        COUNT(t.Id_check) / COUNT(DISTINCT t.Id_client) AS avg_operations,
        SUM(t.Sum_payment) AS total_amount,
        COUNT(t.Id_check) AS total_operations
    FROM transactions t
    LEFT JOIN customers c
        ON t.Id_client = c.Id_client
    GROUP BY
        YEAR(t.date_new),
        QUARTER(t.date_new),
        age_group
) q

JOIN (
    SELECT
        YEAR(date_new) AS year,
        QUARTER(date_new) AS quarter,
        SUM(Sum_payment) AS total_revenue,
        COUNT(Id_check) AS total_operations
    FROM transactions
    GROUP BY YEAR(date_new), QUARTER(date_new)
) qt
ON q.year = qt.year
AND q.quarter = qt.quarter
ORDER BY q.year, q.quarter, q.age_group;




