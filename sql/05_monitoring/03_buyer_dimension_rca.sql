-- =====================================================
-- BUYER DIMENSION ROOT CAUSE ANALYSIS
-- =====================================================

-- -----------------------------------------------------
-- 1. BUYER CHANGE BY COUNTRY
-- -----------------------------------------------------

WITH country_buyers AS (

    SELECT
        date_key,
        country_key,
        SUM(total_buyers) AS total_buyers

    FROM business_marts.buyer_daily

    GROUP BY
        date_key,
        country_key
),

buyer_comparison AS (

    SELECT
        date_key,
        country_key,
        total_buyers,

        LAG(total_buyers)
        OVER (
            PARTITION BY country_key
            ORDER BY date_key
        ) AS previous_day_buyers

    FROM country_buyers
)

SELECT
    buyer_comparison.date_key,
    country.country_name,

    buyer_comparison.total_buyers,
    buyer_comparison.previous_day_buyers,

    buyer_comparison.total_buyers
        - buyer_comparison.previous_day_buyers
        AS buyer_change,

    ROUND(
        100.0 *
        (
            buyer_comparison.total_buyers
            - buyer_comparison.previous_day_buyers
        )
        / NULLIF(buyer_comparison.previous_day_buyers, 0),
        2
    ) AS buyer_change_percentage

FROM buyer_comparison

JOIN core_data_model.dim_country AS country
    ON buyer_comparison.country_key = country.country_key

WHERE buyer_comparison.previous_day_buyers IS NOT NULL

ORDER BY buyer_change ASC

LIMIT 20;


-- -----------------------------------------------------
-- 2. BUYER CHANGE BY DEVICE
-- -----------------------------------------------------

WITH device_buyers AS (

    SELECT
        date_key,
        device_key,
        SUM(total_buyers) AS total_buyers

    FROM business_marts.buyer_daily

    GROUP BY
        date_key,
        device_key
),

buyer_comparison AS (

    SELECT
        date_key,
        device_key,
        total_buyers,

        LAG(total_buyers)
        OVER (
            PARTITION BY device_key
            ORDER BY date_key
        ) AS previous_day_buyers

    FROM device_buyers
)

SELECT
    buyer_comparison.date_key,
    device.device_name,

    buyer_comparison.total_buyers,
    buyer_comparison.previous_day_buyers,

    buyer_comparison.total_buyers
        - buyer_comparison.previous_day_buyers
        AS buyer_change,

    ROUND(
        100.0 *
        (
            buyer_comparison.total_buyers
            - buyer_comparison.previous_day_buyers
        )
        / NULLIF(buyer_comparison.previous_day_buyers, 0),
        2
    ) AS buyer_change_percentage

FROM buyer_comparison

JOIN core_data_model.dim_device AS device
    ON buyer_comparison.device_key = device.device_key

WHERE buyer_comparison.previous_day_buyers IS NOT NULL

ORDER BY buyer_change ASC

LIMIT 20;