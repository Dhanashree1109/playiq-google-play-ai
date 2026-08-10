CREATE TABLE business_marts.user_loyalty AS

WITH successful_purchases AS (

    SELECT
        user_key,
        DATE(transaction_timestamp) AS purchase_date,
        amount_usd

    FROM core_data_model.fact_transaction

    WHERE transaction_status = 'SUCCESS'
      AND amount_usd > 0
),

user_purchase_summary AS (

    SELECT
        user_key,

        MIN(purchase_date) AS first_purchase_date,

        MAX(purchase_date) AS last_purchase_date,

        COUNT(*) AS total_purchases,

        COUNT(DISTINCT purchase_date) AS active_purchase_days,

        ROUND(
            SUM(amount_usd),
            2
        ) AS lifetime_spend_usd,

        ROUND(
            AVG(amount_usd),
            2
        ) AS average_purchase_value

    FROM successful_purchases

    GROUP BY user_key
)

SELECT
    dimension_user.user_key,

    user_purchase_summary.first_purchase_date,

    user_purchase_summary.last_purchase_date,

    COALESCE(
        user_purchase_summary.total_purchases,
        0
    ) AS total_purchases,

    COALESCE(
        user_purchase_summary.active_purchase_days,
        0
    ) AS active_purchase_days,

    COALESCE(
        user_purchase_summary.lifetime_spend_usd,
        0
    ) AS lifetime_spend_usd,

    COALESCE(
        user_purchase_summary.average_purchase_value,
        0
    ) AS average_purchase_value,

    CASE
        WHEN user_purchase_summary.first_purchase_date IS NOT NULL
        THEN
            user_purchase_summary.last_purchase_date
            - user_purchase_summary.first_purchase_date
        ELSE 0
    END AS customer_lifespan_days,

    CASE
        WHEN user_purchase_summary.last_purchase_date IS NOT NULL
        THEN
            DATE '2026-08-07'
            - user_purchase_summary.last_purchase_date
        ELSE NULL
    END AS days_since_last_purchase,

    CASE

        WHEN user_purchase_summary.total_purchases >= 3
         AND (
             user_purchase_summary.last_purchase_date
             - user_purchase_summary.first_purchase_date
         ) >= 30
        THEN 'LOYAL'

        WHEN user_purchase_summary.total_purchases >= 2
        THEN 'REPEAT'

        WHEN user_purchase_summary.total_purchases = 1
        THEN 'ONE_TIME'

        ELSE 'NON_BUYER'

    END AS loyalty_status

FROM core_data_model.dim_user AS dimension_user

LEFT JOIN user_purchase_summary
    ON dimension_user.user_key = user_purchase_summary.user_key;