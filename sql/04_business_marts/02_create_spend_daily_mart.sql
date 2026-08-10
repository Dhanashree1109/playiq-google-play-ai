CREATE TABLE business_marts.spend_daily AS

SELECT
    date_key,
    country_key,
    device_key,

    COUNT(*) AS total_transaction_attempts,

    ROUND(
        SUM(amount_usd),
        2
    ) AS gross_transaction_amount_usd,

    ROUND(
        SUM(
            CASE
                WHEN transaction_status = 'SUCCESS'
                THEN amount_usd
                ELSE 0
            END
        ),
        2
    ) AS successful_spend_usd,

    ROUND(
        SUM(
            CASE
                WHEN transaction_status = 'REFUNDED'
                THEN amount_usd
                ELSE 0
            END
        ),
        2
    ) AS refunded_amount_usd,

    COUNT(
        CASE
            WHEN transaction_status = 'SUCCESS'
            THEN 1
        END
    ) AS successful_transactions,

    COUNT(
        CASE
            WHEN transaction_status = 'FAILED'
            THEN 1
        END
    ) AS failed_transactions,

    COUNT(
        CASE
            WHEN transaction_status = 'REFUNDED'
            THEN 1
        END
    ) AS refunded_transactions,

    ROUND(
        100.0 *
        COUNT(CASE WHEN transaction_status = 'SUCCESS' THEN 1 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS transaction_success_rate,

    ROUND(
        100.0 *
        COUNT(CASE WHEN transaction_status = 'REFUNDED' THEN 1 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS refund_rate

FROM core_data_model.fact_transaction

GROUP BY
    date_key,
    country_key,
    device_key;