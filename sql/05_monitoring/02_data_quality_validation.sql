-- =====================================================
-- RCA STEP 2: DATA QUALITY VALIDATION
-- Investigated date: 2026-05-23
-- =====================================================


-- 1. Check transaction volume around the anomaly

SELECT
    DATE(transaction_timestamp) AS transaction_date,
    COUNT(*) AS transaction_records
FROM core_data_model.fact_transaction
WHERE DATE(transaction_timestamp)
      BETWEEN DATE '2026-05-21' AND DATE '2026-05-25'
GROUP BY DATE(transaction_timestamp)
ORDER BY transaction_date;


-- 2. Check whether transaction IDs are duplicated

SELECT
    transaction_id,
    COUNT(*) AS duplicate_count
FROM core_data_model.fact_transaction
GROUP BY transaction_id
HAVING COUNT(*) > 1;


-- 3. Check critical NULL values

SELECT
    COUNT(*) AS records_with_missing_keys
FROM core_data_model.fact_transaction
WHERE date_key IS NULL
   OR user_key IS NULL
   OR game_key IS NULL
   OR country_key IS NULL
   OR device_key IS NULL;


-- 4. Check transaction status distribution around anomaly

SELECT
    DATE(transaction_timestamp) AS transaction_date,
    transaction_status,
    COUNT(*) AS transaction_count
FROM core_data_model.fact_transaction
WHERE DATE(transaction_timestamp)
      BETWEEN DATE '2026-05-21' AND DATE '2026-05-25'
GROUP BY
    DATE(transaction_timestamp),
    transaction_status
ORDER BY
    transaction_date,
    transaction_status;


-- 5. Check pipeline health on anomaly date

SELECT
    pipeline_name,
    run_status,
    freshness_delay_minutes,
    sla_breached,
    failure_reason
FROM core_data_model.fact_pipeline_run
WHERE date_key = 20260523
ORDER BY pipeline_name;