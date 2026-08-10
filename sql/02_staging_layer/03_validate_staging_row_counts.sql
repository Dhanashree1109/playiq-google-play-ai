SELECT 'transactions' AS table_name, COUNT(*) AS row_count
FROM staging_data.transactions

UNION ALL

SELECT 'installs', COUNT(*)
FROM staging_data.installs

UNION ALL

SELECT 'sessions', COUNT(*)
FROM staging_data.sessions

UNION ALL

SELECT 'monitoring_events', COUNT(*)
FROM staging_data.monitoring_events;