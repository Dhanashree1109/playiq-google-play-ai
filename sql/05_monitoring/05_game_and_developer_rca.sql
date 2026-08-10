-- =====================================================
-- GAME AND DEVELOPER ROOT CAUSE ANALYSIS
-- =====================================================


-- -----------------------------------------------------
-- 1. GAME-LEVEL REVENUE CHANGE
-- -----------------------------------------------------

WITH game_revenue AS (

    SELECT
        date_key,
        game_key,
        revenue_usd

    FROM business_marts.game_performance_daily
),

game_comparison AS (

    SELECT
        date_key,
        game_key,
        revenue_usd,

        LAG(revenue_usd)
        OVER (
            PARTITION BY game_key
            ORDER BY date_key
        ) AS previous_day_revenue_usd

    FROM game_revenue
)

SELECT
    game_comparison.date_key,
    game.game_name,

    ROUND(
        game_comparison.revenue_usd,
        2
    ) AS current_day_revenue_usd,

    ROUND(
        game_comparison.previous_day_revenue_usd,
        2
    ) AS previous_day_revenue_usd,

    ROUND(
        game_comparison.revenue_usd
        - game_comparison.previous_day_revenue_usd,
        2
    ) AS revenue_change_usd,

    ROUND(
        100.0 *
        (
            game_comparison.revenue_usd
            - game_comparison.previous_day_revenue_usd
        )
        / NULLIF(
            game_comparison.previous_day_revenue_usd,
            0
        ),
        2
    ) AS revenue_change_percentage

FROM game_comparison

JOIN core_data_model.dim_game AS game
    ON game_comparison.game_key = game.game_key

WHERE game_comparison.previous_day_revenue_usd IS NOT NULL

ORDER BY revenue_change_usd ASC

LIMIT 20;


-- -----------------------------------------------------
-- 2. GAME-LEVEL BUYER CHANGE
-- -----------------------------------------------------

WITH game_buyers AS (

    SELECT
        date_key,
        game_key,
        buyers

    FROM business_marts.game_performance_daily
),

buyer_comparison AS (

    SELECT
        date_key,
        game_key,
        buyers,

        LAG(buyers)
        OVER (
            PARTITION BY game_key
            ORDER BY date_key
        ) AS previous_day_buyers

    FROM game_buyers
)

SELECT
    buyer_comparison.date_key,
    game.game_name,

    buyer_comparison.buyers
        AS current_day_buyers,

    buyer_comparison.previous_day_buyers,

    buyer_comparison.buyers
        - buyer_comparison.previous_day_buyers
        AS buyer_change,

    ROUND(
        100.0 *
        (
            buyer_comparison.buyers
            - buyer_comparison.previous_day_buyers
        )
        / NULLIF(
            buyer_comparison.previous_day_buyers,
            0
        ),
        2
    ) AS buyer_change_percentage

FROM buyer_comparison

JOIN core_data_model.dim_game AS game
    ON buyer_comparison.game_key = game.game_key

WHERE buyer_comparison.previous_day_buyers IS NOT NULL

ORDER BY buyer_change ASC

LIMIT 20;


-- -----------------------------------------------------
-- 3. DEVELOPER-LEVEL REVENUE CHANGE
-- -----------------------------------------------------

WITH developer_revenue AS (

    SELECT
        date_key,
        developer_key,
        revenue_usd

    FROM business_marts.developer_performance_daily
),

developer_comparison AS (

    SELECT
        date_key,
        developer_key,
        revenue_usd,

        LAG(revenue_usd)
        OVER (
            PARTITION BY developer_key
            ORDER BY date_key
        ) AS previous_day_revenue_usd

    FROM developer_revenue
)

SELECT
    developer_comparison.date_key,
    developer.developer_name,

    ROUND(
        developer_comparison.revenue_usd,
        2
    ) AS current_day_revenue_usd,

    ROUND(
        developer_comparison.previous_day_revenue_usd,
        2
    ) AS previous_day_revenue_usd,

    ROUND(
        developer_comparison.revenue_usd
        - developer_comparison.previous_day_revenue_usd,
        2
    ) AS revenue_change_usd,

    ROUND(
        100.0 *
        (
            developer_comparison.revenue_usd
            - developer_comparison.previous_day_revenue_usd
        )
        / NULLIF(
            developer_comparison.previous_day_revenue_usd,
            0
        ),
        2
    ) AS revenue_change_percentage

FROM developer_comparison

JOIN core_data_model.dim_developer AS developer
    ON developer_comparison.developer_key = developer.developer_key

WHERE developer_comparison.previous_day_revenue_usd IS NOT NULL

ORDER BY revenue_change_usd ASC

LIMIT 20;


-- -----------------------------------------------------
-- 4. DEVELOPER-LEVEL BUYER CHANGE
-- -----------------------------------------------------

WITH developer_buyers AS (

    SELECT
        date_key,
        developer_key,
        total_buyers

    FROM business_marts.developer_performance_daily
),

buyer_comparison AS (

    SELECT
        date_key,
        developer_key,
        total_buyers,

        LAG(total_buyers)
        OVER (
            PARTITION BY developer_key
            ORDER BY date_key
        ) AS previous_day_buyers

    FROM developer_buyers
)

SELECT
    buyer_comparison.date_key,
    developer.developer_name,

    buyer_comparison.total_buyers
        AS current_day_buyers,

    buyer_comparison.previous_day_buyers,

    buyer_comparison.total_buyers
        - buyer_comparison.previous_day_buyers
        AS buyer_change,

    ROUND(
        100.0 *
        (
            buyer_comparison.total_buyers
            - buyer_comparison.previous_day_buyers
        )
        / NULLIF(
            buyer_comparison.previous_day_buyers,
            0
        ),
        2
    ) AS buyer_change_percentage

FROM buyer_comparison

JOIN core_data_model.dim_developer AS developer
    ON buyer_comparison.developer_key = developer.developer_key

WHERE buyer_comparison.previous_day_buyers IS NOT NULL

ORDER BY buyer_change ASC

LIMIT 20;