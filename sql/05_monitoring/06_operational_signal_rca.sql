-- =====================================================
-- OPERATIONAL SIGNAL ROOT CAUSE ANALYSIS
-- =====================================================


-- -----------------------------------------------------
-- 1. TRANSACTION FAILURE SIGNAL
-- -----------------------------------------------------

WITH transaction_status_daily AS (

    SELECT
        date_key,

        COUNT(*) AS total_transactions,

        COUNT(*)
            FILTER (WHERE transaction_status = 'FAILED')
            AS failed_transactions,

        COUNT(*)
            FILTER (WHERE transaction_status = 'REFUNDED')
            AS refunded_transactions

    FROM core_data_model.fact_transaction

    GROUP BY date_key
),

transaction_comparison AS (

    SELECT
        date_key,
        total_transactions,
        failed_transactions,
        refunded_transactions,

        LAG(failed_transactions)
        OVER (ORDER BY date_key)
        AS previous_day_failed_transactions,

        LAG(refunded_transactions)
        OVER (ORDER BY date_key)
        AS previous_day_refunded_transactions

    FROM transaction_status_daily
)

SELECT
    date_key,
    total_transactions,
    failed_transactions,
    previous_day_failed_transactions,

    failed_transactions
        - previous_day_failed_transactions
        AS failed_transaction_change,

    refunded_transactions,
    previous_day_refunded_transactions,

    refunded_transactions
        - previous_day_refunded_transactions
        AS refunded_transaction_change

FROM transaction_comparison

WHERE previous_day_failed_transactions IS NOT NULL

ORDER BY failed_transaction_change DESC

LIMIT 20;


-- -----------------------------------------------------
-- 2. INSTALL FAILURE SIGNAL
-- -----------------------------------------------------

WITH install_daily AS (

    SELECT
        date_key,

        COUNT(*) AS total_installs,

        COUNT(*)
            FILTER (WHERE install_status = 'FAILED')
            AS failed_installs

    FROM core_data_model.fact_install

    GROUP BY date_key
),

install_comparison AS (

    SELECT
        date_key,
        total_installs,
        failed_installs,

        LAG(failed_installs)
        OVER (ORDER BY date_key)
        AS previous_day_failed_installs

    FROM install_daily
)

SELECT
    date_key,
    total_installs,
    failed_installs,
    previous_day_failed_installs,

    failed_installs
        - previous_day_failed_installs
        AS failed_install_change,

    ROUND(
        100.0 *
        failed_installs
        / NULLIF(total_installs, 0),
        2
    ) AS install_failure_rate

FROM install_comparison

WHERE previous_day_failed_installs IS NOT NULL

ORDER BY failed_install_change DESC

LIMIT 20;


-- -----------------------------------------------------
-- 3. CRASH SIGNAL
-- -----------------------------------------------------

WITH crash_daily AS (

    SELECT
        date_key,

        COUNT(*) AS total_sessions,

        COUNT(*)
            FILTER (WHERE crash_flag = 'Y')
            AS crashes

    FROM core_data_model.fact_session

    GROUP BY date_key
),

crash_comparison AS (

    SELECT
        date_key,
        total_sessions,
        crashes,

        LAG(crashes)
        OVER (ORDER BY date_key)
        AS previous_day_crashes

    FROM crash_daily
)

SELECT
    date_key,
    total_sessions,
    crashes,
    previous_day_crashes,

    crashes
        - previous_day_crashes
        AS crash_change,

    ROUND(
        100.0 *
        crashes
        / NULLIF(total_sessions, 0),
        2
    ) AS crash_rate

FROM crash_comparison

WHERE previous_day_crashes IS NOT NULL

ORDER BY crash_change DESC

LIMIT 20;


-- -----------------------------------------------------
-- 4. PIPELINE / SLA SIGNAL
-- -----------------------------------------------------

SELECT
    date_key,
    pipeline_name,
    run_status,
    runtime_seconds,
    freshness_delay_minutes,
    sla_breached,
    failure_reason

FROM core_data_model.fact_pipeline_run

WHERE run_status = 'FAILED'
   OR sla_breached = 'Y'
   OR freshness_delay_minutes > 60

ORDER BY
    date_key DESC,
    freshness_delay_minutes DESC;