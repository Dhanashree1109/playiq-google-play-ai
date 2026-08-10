SELECT 'buyer_daily' AS mart_name, COUNT(*) AS row_count
FROM business_marts.buyer_daily

UNION ALL

SELECT 'spend_daily', COUNT(*)
FROM business_marts.spend_daily

UNION ALL

SELECT 'game_performance_daily', COUNT(*)
FROM business_marts.game_performance_daily

UNION ALL

SELECT 'developer_performance_daily', COUNT(*)
FROM business_marts.developer_performance_daily

UNION ALL

SELECT 'user_loyalty', COUNT(*)
FROM business_marts.user_loyalty;