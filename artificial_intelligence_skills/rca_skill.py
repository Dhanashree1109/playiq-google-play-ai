from database_connection import get_database_connection


# ============================================================
# 1. RCA SUMMARY
# ============================================================

def get_rca_summary(date_key):

    query = """
        SELECT
            full_date,

            total_buyers,
            previous_day_buyers,
            buyer_change,
            buyer_change_percentage,

            total_spend_usd,
            previous_day_spend_usd,
            spend_change_usd,
            spend_change_percentage,

            anomaly_status,

            transaction_failure_rate,
            install_failure_rate,
            crash_rate,

            failed_pipeline_runs,
            sla_breaches,
            maximum_freshness_delay_minutes,

            preliminary_root_cause_category,
            business_rca_ready

        FROM monitoring.rca_summary

        WHERE date_key = %s;
    """

    connection = get_database_connection()

    try:
        cursor = connection.cursor()

        cursor.execute(query, (date_key,))

        result = cursor.fetchone()

        cursor.close()

        if result is None:
            return {
                "date_key": date_key,
                "anomaly_found": False,
                "message": "No anomaly was detected for this date."
            }

        return {
            "date_key": date_key,
            "full_date": str(result[0]),

            "total_buyers": int(result[1]) if result[1] is not None else 0,
            "previous_day_buyers": int(result[2]) if result[2] is not None else 0,
            "buyer_change": int(result[3]) if result[3] is not None else 0,
            "buyer_change_percentage": float(result[4]) if result[4] is not None else 0,

            "total_spend_usd": float(result[5]) if result[5] is not None else 0,
            "previous_day_spend_usd": float(result[6]) if result[6] is not None else 0,
            "spend_change_usd": float(result[7]) if result[7] is not None else 0,
            "spend_change_percentage": float(result[8]) if result[8] is not None else 0,

            "anomaly_status": result[9],

            "transaction_failure_rate": float(result[10]) if result[10] is not None else 0,
            "install_failure_rate": float(result[11]) if result[11] is not None else 0,
            "crash_rate": float(result[12]) if result[12] is not None else 0,

            "failed_pipeline_runs": int(result[13]) if result[13] is not None else 0,
            "sla_breaches": int(result[14]) if result[14] is not None else 0,
            "maximum_freshness_delay_minutes": int(result[15]) if result[15] is not None else 0,

            "preliminary_root_cause_category": result[16],
            "business_rca_ready": result[17],

            "anomaly_found": True
        }

    finally:
        connection.close()


# ============================================================
# 2. COUNTRY + DEVICE SPEND RCA
# ============================================================

def get_spend_dimension_rca(date_key):

    query = """
        WITH current_spend AS (

            SELECT
                country_key,
                device_key,
                SUM(successful_spend_usd) AS spend_usd

            FROM business_marts.spend_daily

            WHERE date_key = %s

            GROUP BY
                country_key,
                device_key
        ),

        previous_spend AS (

            SELECT
                country_key,
                device_key,
                SUM(successful_spend_usd) AS spend_usd

            FROM business_marts.spend_daily

            WHERE date_key = (
                SELECT MAX(date_key)
                FROM business_marts.spend_daily
                WHERE date_key < %s
            )

            GROUP BY
                country_key,
                device_key
        )

        SELECT
            country.country_name,
            device.device_name,

            ROUND(
                COALESCE(previous_spend.spend_usd, 0),
                2
            ) AS previous_spend_usd,

            ROUND(
                COALESCE(current_spend.spend_usd, 0),
                2
            ) AS current_spend_usd,

            ROUND(
                COALESCE(current_spend.spend_usd, 0)
                - COALESCE(previous_spend.spend_usd, 0),
                2
            ) AS spend_change_usd

        FROM current_spend

        FULL OUTER JOIN previous_spend
            ON current_spend.country_key = previous_spend.country_key
            AND current_spend.device_key = previous_spend.device_key

        JOIN core_data_model.dim_country AS country
            ON COALESCE(
                current_spend.country_key,
                previous_spend.country_key
            ) = country.country_key

        JOIN core_data_model.dim_device AS device
            ON COALESCE(
                current_spend.device_key,
                previous_spend.device_key
            ) = device.device_key

        ORDER BY spend_change_usd ASC

        LIMIT 10;
    """

    connection = get_database_connection()

    try:
        cursor = connection.cursor()

        cursor.execute(
            query,
            (date_key, date_key)
        )

        rows = cursor.fetchall()

        cursor.close()

        contributors = []

        for row in rows:
            contributors.append({
                "country": row[0],
                "device": row[1],
                "previous_spend_usd": float(row[2]),
                "current_spend_usd": float(row[3]),
                "spend_change_usd": float(row[4])
            })

        return contributors

    finally:
        connection.close()


# ============================================================
# 3. GAME + DEVELOPER RCA
# ============================================================

def get_game_developer_rca(date_key):

    query = """
        WITH current_performance AS (

            SELECT
                game_key,
                SUM(revenue_usd) AS revenue_usd

            FROM business_marts.game_performance_daily

            WHERE date_key = %s

            GROUP BY game_key
        ),

        previous_performance AS (

            SELECT
                game_key,
                SUM(revenue_usd) AS revenue_usd

            FROM business_marts.game_performance_daily

            WHERE date_key = (
                SELECT MAX(date_key)
                FROM business_marts.game_performance_daily
                WHERE date_key < %s
            )

            GROUP BY game_key
        )

        SELECT
            game.game_name,
            developer.developer_name,

            ROUND(
                COALESCE(previous_performance.revenue_usd, 0),
                2
            ) AS previous_revenue_usd,

            ROUND(
                COALESCE(current_performance.revenue_usd, 0),
                2
            ) AS current_revenue_usd,

            ROUND(
                COALESCE(current_performance.revenue_usd, 0)
                - COALESCE(previous_performance.revenue_usd, 0),
                2
            ) AS revenue_change_usd

        FROM current_performance

        FULL OUTER JOIN previous_performance
            ON current_performance.game_key =
               previous_performance.game_key

        JOIN core_data_model.dim_game AS game
            ON COALESCE(
                current_performance.game_key,
                previous_performance.game_key
            ) = game.game_key

        JOIN core_data_model.dim_developer AS developer
            ON game.developer_id = developer.developer_id

        ORDER BY revenue_change_usd ASC

        LIMIT 10;
    """

    connection = get_database_connection()

    try:
        cursor = connection.cursor()

        cursor.execute(
            query,
            (date_key, date_key)
        )

        rows = cursor.fetchall()

        cursor.close()

        results = []

        for row in rows:
            results.append({
                "game": row[0],
                "developer": row[1],
                "previous_revenue_usd": float(row[2]),
                "current_revenue_usd": float(row[3]),
                "revenue_change_usd": float(row[4])
            })

        return results

    finally:
        connection.close()


# ============================================================
# TEST RCA SKILL
# ============================================================

if __name__ == "__main__":

    date_key = 20260523

    print("\n========================================")
    print("RCA SUMMARY")
    print("========================================")

    summary = get_rca_summary(date_key)

    print(summary)


    print("\n========================================")
    print("TOP SPEND DECLINE CONTRIBUTORS")
    print("========================================")

    contributors = get_spend_dimension_rca(date_key)

    for contributor in contributors:
        print(contributor)


    print("\n========================================")
    print("TOP GAME / DEVELOPER DECLINE CONTRIBUTORS")
    print("========================================")

    game_developer_results = get_game_developer_rca(date_key)

    for result in game_developer_results:
        print(result)