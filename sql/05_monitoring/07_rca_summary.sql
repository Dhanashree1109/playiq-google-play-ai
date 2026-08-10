-- =====================================================
-- RCA SUMMARY
-- Consolidates KPI anomalies + operational evidence
-- =====================================================

DROP TABLE IF EXISTS monitoring.rca_summary;


CREATE TABLE monitoring.rca_summary AS

WITH transaction_signals AS (

    SELECT
        date_key,

        COUNT(*) AS total_transactions,

        COUNT(*) FILTER (
            WHERE transaction_status = 'FAILED'
        ) AS failed_transactions,

        COUNT(*) FILTER (
            WHERE transaction_status = 'REFUNDED'
        ) AS refunded_transactions,

        ROUND(
            100.0 *
            COUNT(*) FILTER (
                WHERE transaction_status = 'FAILED'
            )
            / NULLIF(COUNT(*), 0),
            2
        ) AS transaction_failure_rate

    FROM core_data_model.fact_transaction

    GROUP BY date_key
),


install_signals AS (

    SELECT
        date_key,

        COUNT(*) AS total_installs,

        COUNT(*) FILTER (
            WHERE install_status = 'FAILED'
        ) AS failed_installs,

        ROUND(
            100.0 *
            COUNT(*) FILTER (
                WHERE install_status = 'FAILED'
            )
            / NULLIF(COUNT(*), 0),
            2
        ) AS install_failure_rate

    FROM core_data_model.fact_install

    GROUP BY date_key
),


session_signals AS (

    SELECT
        date_key,

        COUNT(*) AS total_sessions,

        COUNT(*) FILTER (
            WHERE crash_flag = 'Y'
        ) AS crashes,

        ROUND(
            100.0 *
            COUNT(*) FILTER (
                WHERE crash_flag = 'Y'
            )
            / NULLIF(COUNT(*), 0),
            2
        ) AS crash_rate

    FROM core_data_model.fact_session

    GROUP BY date_key
),


pipeline_signals AS (

    SELECT
        date_key,

        COUNT(*) FILTER (
            WHERE run_status = 'FAILED'
        ) AS failed_pipeline_runs,

        COUNT(*) FILTER (
            WHERE sla_breached = 'Y'
        ) AS sla_breaches,

        MAX(freshness_delay_minutes)
            AS maximum_freshness_delay_minutes

    FROM core_data_model.fact_pipeline_run

    GROUP BY date_key
)


SELECT
    kpi.date_key,

    date_dimension.full_date,

    kpi.total_buyers,
    kpi.previous_day_buyers,
    kpi.buyer_change,
    kpi.buyer_change_percentage,

    kpi.total_spend_usd,
    kpi.previous_day_spend_usd,
    kpi.spend_change_usd,
    kpi.spend_change_percentage,

    kpi.anomaly_status,

    COALESCE(
        transaction_signals.failed_transactions,
        0
    ) AS failed_transactions,

    COALESCE(
        transaction_signals.refunded_transactions,
        0
    ) AS refunded_transactions,

    COALESCE(
        transaction_signals.transaction_failure_rate,
        0
    ) AS transaction_failure_rate,

    COALESCE(
        install_signals.failed_installs,
        0
    ) AS failed_installs,

    COALESCE(
        install_signals.install_failure_rate,
        0
    ) AS install_failure_rate,

    COALESCE(
        session_signals.crashes,
        0
    ) AS crashes,

    COALESCE(
        session_signals.crash_rate,
        0
    ) AS crash_rate,

    COALESCE(
        pipeline_signals.failed_pipeline_runs,
        0
    ) AS failed_pipeline_runs,

    COALESCE(
        pipeline_signals.sla_breaches,
        0
    ) AS sla_breaches,

    COALESCE(
        pipeline_signals.maximum_freshness_delay_minutes,
        0
    ) AS maximum_freshness_delay_minutes,


    CASE

        WHEN COALESCE(
            pipeline_signals.failed_pipeline_runs,
            0
        ) > 0

        OR COALESCE(
            pipeline_signals.sla_breaches,
            0
        ) > 0

        OR COALESCE(
            pipeline_signals.maximum_freshness_delay_minutes,
            0
        ) > 60

        THEN 'DATA_PIPELINE_ISSUE'


        WHEN COALESCE(
            transaction_signals.transaction_failure_rate,
            0
        ) >= 10

        THEN 'TRANSACTION_ISSUE'


        WHEN COALESCE(
            install_signals.install_failure_rate,
            0
        ) >= 15

        THEN 'INSTALL_ISSUE'


        WHEN COALESCE(
            session_signals.crash_rate,
            0
        ) >= 10

        THEN 'APPLICATION_STABILITY_ISSUE'


        ELSE 'BUSINESS_MOVEMENT_REQUIRES_DIMENSION_RCA'

    END AS preliminary_root_cause_category,


    CASE

        WHEN COALESCE(
            pipeline_signals.failed_pipeline_runs,
            0
        ) = 0

        AND COALESCE(
            pipeline_signals.sla_breaches,
            0
        ) = 0

        AND COALESCE(
            pipeline_signals.maximum_freshness_delay_minutes,
            0
        ) <= 60

        THEN 'YES'

        ELSE 'NO'

    END AS business_rca_ready


FROM monitoring.kpi_daily_change AS kpi

JOIN core_data_model.dim_date AS date_dimension
    ON kpi.date_key = date_dimension.date_key

LEFT JOIN transaction_signals
    ON kpi.date_key = transaction_signals.date_key

LEFT JOIN install_signals
    ON kpi.date_key = install_signals.date_key

LEFT JOIN session_signals
    ON kpi.date_key = session_signals.date_key

LEFT JOIN pipeline_signals
    ON kpi.date_key = pipeline_signals.date_key

WHERE kpi.anomaly_status = 'ANOMALY';