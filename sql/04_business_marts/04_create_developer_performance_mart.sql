CREATE TABLE business_marts.developer_performance_daily AS

SELECT
    game_performance.date_key,
    developer.developer_key,

    COUNT(DISTINCT game.game_key) AS active_games,

    SUM(game_performance.buyers) AS total_buyers,

    SUM(game_performance.successful_transactions)
        AS successful_transactions,

    ROUND(
        SUM(game_performance.revenue_usd),
        2
    ) AS revenue_usd,

    SUM(game_performance.total_installs)
        AS total_installs,

    SUM(game_performance.failed_installs)
        AS failed_installs,

    ROUND(
        100.0 * SUM(game_performance.failed_installs)
        / NULLIF(SUM(game_performance.total_installs), 0),
        2
    ) AS install_failure_rate,

    SUM(game_performance.total_sessions)
        AS total_sessions,

    SUM(game_performance.crashes)
        AS total_crashes,

    ROUND(
        100.0 * SUM(game_performance.crashes)
        / NULLIF(SUM(game_performance.total_sessions), 0),
        2
    ) AS crash_rate

FROM business_marts.game_performance_daily AS game_performance

JOIN core_data_model.dim_game AS game
    ON game_performance.game_key = game.game_key

JOIN core_data_model.dim_developer AS developer
    ON game.developer_id = developer.developer_id

GROUP BY
    game_performance.date_key,
    developer.developer_key;