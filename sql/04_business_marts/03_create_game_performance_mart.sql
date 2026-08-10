CREATE TABLE business_marts.game_performance_daily AS

WITH transaction_metrics AS (

    SELECT
        date_key,
        game_key,

        COUNT(DISTINCT user_key)
            FILTER (WHERE transaction_status = 'SUCCESS'
                    AND amount_usd > 0)
            AS buyers,

        COUNT(*)
            FILTER (WHERE transaction_status = 'SUCCESS')
            AS successful_transactions,

        ROUND(
            SUM(amount_usd)
                FILTER (WHERE transaction_status = 'SUCCESS'),
            2
        ) AS revenue_usd

    FROM core_data_model.fact_transaction

    GROUP BY date_key, game_key
),

install_metrics AS (

    SELECT
        date_key,
        game_key,

        COUNT(*) AS total_installs,

        COUNT(*)
            FILTER (WHERE install_status = 'SUCCESS')
            AS successful_installs,

        COUNT(*)
            FILTER (WHERE install_status = 'FAILED')
            AS failed_installs,

        ROUND(
            100.0 *
            COUNT(*) FILTER (WHERE install_status = 'FAILED')
            / NULLIF(COUNT(*), 0),
            2
        ) AS install_failure_rate

    FROM core_data_model.fact_install

    GROUP BY date_key, game_key
),

session_metrics AS (

    SELECT
        date_key,
        game_key,

        COUNT(*) AS total_sessions,

        ROUND(
            AVG(session_duration_minutes),
            2
        ) AS average_session_duration_minutes,

        COUNT(*)
            FILTER (WHERE crash_flag = 'Y')
            AS crashes,

        ROUND(
            100.0 *
            COUNT(*) FILTER (WHERE crash_flag = 'Y')
            / NULLIF(COUNT(*), 0),
            2
        ) AS crash_rate

    FROM core_data_model.fact_session

    GROUP BY date_key, game_key
),

all_game_dates AS (

    SELECT date_key, game_key FROM transaction_metrics

    UNION

    SELECT date_key, game_key FROM install_metrics

    UNION

    SELECT date_key, game_key FROM session_metrics
)

SELECT
    game_date.date_key,
    game_date.game_key,

    COALESCE(transaction.buyers, 0)
        AS buyers,

    COALESCE(transaction.successful_transactions, 0)
        AS successful_transactions,

    COALESCE(transaction.revenue_usd, 0)
        AS revenue_usd,

    COALESCE(install.total_installs, 0)
        AS total_installs,

    COALESCE(install.successful_installs, 0)
        AS successful_installs,

    COALESCE(install.failed_installs, 0)
        AS failed_installs,

    COALESCE(install.install_failure_rate, 0)
        AS install_failure_rate,

    COALESCE(session.total_sessions, 0)
        AS total_sessions,

    COALESCE(session.average_session_duration_minutes, 0)
        AS average_session_duration_minutes,

    COALESCE(session.crashes, 0)
        AS crashes,

    COALESCE(session.crash_rate, 0)
        AS crash_rate

FROM all_game_dates AS game_date

LEFT JOIN transaction_metrics AS transaction
    ON game_date.date_key = transaction.date_key
    AND game_date.game_key = transaction.game_key

LEFT JOIN install_metrics AS install
    ON game_date.date_key = install.date_key
    AND game_date.game_key = install.game_key

LEFT JOIN session_metrics AS session
    ON game_date.date_key = session.date_key
    AND game_date.game_key = session.game_key;