SELECT 'dim_country' AS table_name, COUNT(*) AS row_count
FROM core_data_model.dim_country

UNION ALL
SELECT 'dim_device', COUNT(*)
FROM core_data_model.dim_device

UNION ALL
SELECT 'dim_developer', COUNT(*)
FROM core_data_model.dim_developer

UNION ALL
SELECT 'dim_game', COUNT(*)
FROM core_data_model.dim_game

UNION ALL
SELECT 'dim_user', COUNT(*)
FROM core_data_model.dim_user

UNION ALL
SELECT 'dim_date', COUNT(*)
FROM core_data_model.dim_date

UNION ALL
SELECT 'fact_transaction', COUNT(*)
FROM core_data_model.fact_transaction

UNION ALL
SELECT 'fact_install', COUNT(*)
FROM core_data_model.fact_install

UNION ALL
SELECT 'fact_session', COUNT(*)
FROM core_data_model.fact_session

UNION ALL
SELECT 'fact_pipeline_run', COUNT(*)
FROM core_data_model.fact_pipeline_run;