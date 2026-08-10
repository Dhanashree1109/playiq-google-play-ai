CREATE TABLE staging_data.transactions AS
SELECT
    TRIM(transaction_id) AS transaction_id,
    transaction_timestamp,
    TRIM(user_id) AS user_id,
    TRIM(game_id) AS game_id,
    TRIM(country_id) AS country_id,
    TRIM(device_id) AS device_id,
    amount_usd,
    TRIM(payment_method) AS payment_method,
    UPPER(TRIM(transaction_status)) AS transaction_status
FROM raw_data.transactions
WHERE transaction_id IS NOT NULL
  AND user_id IS NOT NULL
  AND game_id IS NOT NULL
  AND amount_usd >= 0;


CREATE TABLE staging_data.installs AS
SELECT
    TRIM(install_id) AS install_id,
    install_timestamp,
    TRIM(user_id) AS user_id,
    TRIM(game_id) AS game_id,
    TRIM(country_id) AS country_id,
    TRIM(device_id) AS device_id,
    UPPER(TRIM(install_status)) AS install_status,
    NULLIF(TRIM(failure_reason), '') AS failure_reason,
    install_duration_seconds
FROM raw_data.installs
WHERE install_id IS NOT NULL
  AND user_id IS NOT NULL
  AND game_id IS NOT NULL
  AND install_duration_seconds >= 0;


CREATE TABLE staging_data.sessions AS
SELECT
    TRIM(session_id) AS session_id,
    session_start,
    TRIM(user_id) AS user_id,
    TRIM(game_id) AS game_id,
    TRIM(country_id) AS country_id,
    TRIM(device_id) AS device_id,
    session_duration_minutes,
    UPPER(TRIM(purchase_during_session)) AS purchase_during_session,
    UPPER(TRIM(crash_flag)) AS crash_flag
FROM raw_data.sessions
WHERE session_id IS NOT NULL
  AND user_id IS NOT NULL
  AND game_id IS NOT NULL
  AND session_duration_minutes >= 0;


CREATE TABLE staging_data.monitoring_events AS
SELECT
    TRIM(monitoring_event_id) AS monitoring_event_id,
    event_timestamp,
    TRIM(pipeline_name) AS pipeline_name,
    UPPER(TRIM(run_status)) AS run_status,
    runtime_seconds,
    freshness_delay_minutes,
    UPPER(TRIM(sla_breached)) AS sla_breached,
    NULLIF(TRIM(failure_reason), '') AS failure_reason
FROM raw_data.monitoring_events
WHERE monitoring_event_id IS NOT NULL
  AND runtime_seconds >= 0
  AND freshness_delay_minutes >= 0;