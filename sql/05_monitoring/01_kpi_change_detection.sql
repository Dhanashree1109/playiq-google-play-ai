-- ==========================================
-- CREATE KPI CHANGE DETECTION TABLE
-- ==========================================

CREATE TABLE monitoring.kpi_daily_change AS

WITH daily_metrics AS (

    SELECT
        date_key,

        SUM(total_buyers) AS total_buyers,

        ROUND(
            SUM(total_spend_usd),
            2
        ) AS total_spend_usd

    FROM business_marts.buyer_daily

    GROUP BY date_key
),

previous_day_metrics AS (

    SELECT
        date_key,
        total_buyers,
        total_spend_usd,

        LAG(total_buyers)
            OVER (ORDER BY date_key)
            AS previous_day_buyers,

        LAG(total_spend_usd)
            OVER (ORDER BY date_key)
            AS previous_day_spend_usd

    FROM daily_metrics
)

SELECT
    date_key,

    total_buyers,
    previous_day_buyers,

    total_buyers
        - previous_day_buyers
        AS buyer_change,

    ROUND(
        100.0 *
        (total_buyers - previous_day_buyers)
        / NULLIF(previous_day_buyers, 0),
        2
    ) AS buyer_change_percentage,

    total_spend_usd,
    previous_day_spend_usd,

    ROUND(
        total_spend_usd
        - previous_day_spend_usd,
        2
    ) AS spend_change_usd,

    ROUND(
        100.0 *
        (total_spend_usd - previous_day_spend_usd)
        / NULLIF(previous_day_spend_usd, 0),
        2
    ) AS spend_change_percentage,

    CASE

        WHEN ABS(
            100.0 *
            (total_buyers - previous_day_buyers)
            / NULLIF(previous_day_buyers, 0)
        ) >= 15

        OR ABS(
            100.0 *
            (total_spend_usd - previous_day_spend_usd)
            / NULLIF(previous_day_spend_usd, 0)
        ) >= 15

        THEN 'ANOMALY'

        ELSE 'NORMAL'

    END AS anomaly_status

FROM previous_day_metrics;

-- ==========================================
-- VALIDATION: DETECTED ANOMALIES
-- ==========================================

SELECT *
FROM monitoring.kpi_daily_change
WHERE anomaly_status = 'ANOMALY'
ORDER BY date_key DESC;


-- ==========================================
-- VALIDATION: LARGEST BUYER DECLINES
-- ==========================================

SELECT
    date_key,
    total_buyers,
    previous_day_buyers,
    buyer_change,
    buyer_change_percentage
FROM monitoring.kpi_daily_change
WHERE buyer_change_percentage < 0
ORDER BY buyer_change_percentage
LIMIT 10;


-- ==========================================
-- VALIDATION: LARGEST SPEND DECLINES
-- ==========================================

SELECT
    date_key,
    total_spend_usd,
    previous_day_spend_usd,
    spend_change_usd,
    spend_change_percentage
FROM monitoring.kpi_daily_change
WHERE spend_change_percentage < 0
ORDER BY spend_change_percentage
LIMIT 10;