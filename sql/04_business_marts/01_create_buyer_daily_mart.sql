CREATE TABLE business_marts.buyer_daily AS

WITH first_purchase AS (

    SELECT
        user_key,
        MIN(DATE(transaction_timestamp)) AS first_purchase_date

    FROM core_data_model.fact_transaction

    WHERE transaction_status = 'SUCCESS'
      AND amount_usd > 0

    GROUP BY user_key
)

SELECT
    transaction.date_key,
    transaction.country_key,
    transaction.device_key,

    COUNT(DISTINCT transaction.user_key) AS total_buyers,

    COUNT(*) AS total_transactions,

    ROUND(
        SUM(transaction.amount_usd),
        2
    ) AS total_spend_usd,

    ROUND(
        SUM(transaction.amount_usd)
        / NULLIF(COUNT(DISTINCT transaction.user_key), 0),
        2
    ) AS average_spend_per_buyer,

    ROUND(
        SUM(transaction.amount_usd)
        / NULLIF(COUNT(*), 0),
        2
    ) AS average_transaction_value,

    COUNT(
        DISTINCT CASE
            WHEN DATE(transaction.transaction_timestamp)
                 = first_purchase.first_purchase_date
            THEN transaction.user_key
        END
    ) AS new_buyers,

    COUNT(
        DISTINCT CASE
            WHEN DATE(transaction.transaction_timestamp)
                 > first_purchase.first_purchase_date
            THEN transaction.user_key
        END
    ) AS returning_buyers

FROM core_data_model.fact_transaction AS transaction

JOIN first_purchase
    ON transaction.user_key = first_purchase.user_key

WHERE transaction.transaction_status = 'SUCCESS'
  AND transaction.amount_usd > 0

GROUP BY
    transaction.date_key,
    transaction.country_key,
    transaction.device_key;