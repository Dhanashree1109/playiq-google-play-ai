-- =====================================================
-- SPEND DIMENSION ROOT CAUSE ANALYSIS
-- =====================================================


-- -----------------------------------------------------
-- 1. SPEND CHANGE BY COUNTRY
-- -----------------------------------------------------

WITH country_spend AS (

    SELECT
        date_key,
        country_key,
        SUM(successful_spend_usd) AS total_spend_usd

    FROM business_marts.spend_daily

    GROUP BY
        date_key,
        country_key
),

spend_comparison AS (

    SELECT
        date_key,
        country_key,
        total_spend_usd,

        LAG(total_spend_usd)
        OVER (
            PARTITION BY country_key
            ORDER BY date_key
        ) AS previous_day_spend_usd

    FROM country_spend
)

SELECT
    spend_comparison.date_key,
    country.country_name,

    ROUND(
        spend_comparison.total_spend_usd,
        2
    ) AS current_day_spend_usd,

    ROUND(
        spend_comparison.previous_day_spend_usd,
        2
    ) AS previous_day_spend_usd,

    ROUND(
        spend_comparison.total_spend_usd
        - spend_comparison.previous_day_spend_usd,
        2
    ) AS spend_change_usd,

    ROUND(
        100.0 *
        (
            spend_comparison.total_spend_usd
            - spend_comparison.previous_day_spend_usd
        )
        / NULLIF(
            spend_comparison.previous_day_spend_usd,
            0
        ),
        2
    ) AS spend_change_percentage

FROM spend_comparison

JOIN core_data_model.dim_country AS country
    ON spend_comparison.country_key = country.country_key

WHERE spend_comparison.previous_day_spend_usd IS NOT NULL

ORDER BY spend_change_usd ASC

LIMIT 20;


-- -----------------------------------------------------
-- 2. SPEND CHANGE BY DEVICE
-- -----------------------------------------------------

WITH device_spend AS (

    SELECT
        date_key,
        device_key,
        SUM(successful_spend_usd) AS total_spend_usd

    FROM business_marts.spend_daily

    GROUP BY
        date_key,
        device_key
),

spend_comparison AS (

    SELECT
        date_key,
        device_key,
        total_spend_usd,

        LAG(total_spend_usd)
        OVER (
            PARTITION BY device_key
            ORDER BY date_key
        ) AS previous_day_spend_usd

    FROM device_spend
)

SELECT
    spend_comparison.date_key,
    device.device_name,

    ROUND(
        spend_comparison.total_spend_usd,
        2
    ) AS current_day_spend_usd,

    ROUND(
        spend_comparison.previous_day_spend_usd,
        2
    ) AS previous_day_spend_usd,

    ROUND(
        spend_comparison.total_spend_usd
        - spend_comparison.previous_day_spend_usd,
        2
    ) AS spend_change_usd,

    ROUND(
        100.0 *
        (
            spend_comparison.total_spend_usd
            - spend_comparison.previous_day_spend_usd
        )
        / NULLIF(
            spend_comparison.previous_day_spend_usd,
            0
        ),
        2
    ) AS spend_change_percentage

FROM spend_comparison

JOIN core_data_model.dim_device AS device
    ON spend_comparison.device_key = device.device_key

WHERE spend_comparison.previous_day_spend_usd IS NOT NULL

ORDER BY spend_change_usd ASC

LIMIT 20;