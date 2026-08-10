SELECT 'countries' AS table_name, COUNT(*) AS row_count
FROM raw_data.countries

UNION ALL
SELECT 'devices', COUNT(*)
FROM raw_data.devices

UNION ALL
SELECT 'developers', COUNT(*)
FROM raw_data.developers

UNION ALL
SELECT 'games', COUNT(*)
FROM raw_data.games

UNION ALL
SELECT 'users', COUNT(*)
FROM raw_data.users

UNION ALL
SELECT 'transactions', COUNT(*)
FROM raw_data.transactions

UNION ALL
SELECT 'installs', COUNT(*)
FROM raw_data.installs

UNION ALL
SELECT 'sessions', COUNT(*)
FROM raw_data.sessions

UNION ALL
SELECT 'monitoring_events', COUNT(*)
FROM raw_data.monitoring_events;