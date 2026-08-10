from database_connection import get_database_connection


def get_top_games(date_key, limit=10):

    query = """
        SELECT
            game.game_name,
            developer.developer_name,

            performance.buyers,
            performance.revenue_usd,

            performance.total_installs,
            performance.failed_installs,
            performance.install_failure_rate,

            performance.total_sessions,
            performance.crashes,
            performance.crash_rate

        FROM business_marts.game_performance_daily AS performance

        JOIN core_data_model.dim_game AS game
            ON performance.game_key = game.game_key

        JOIN core_data_model.dim_developer AS developer
            ON game.developer_id = developer.developer_id

        WHERE performance.date_key = %s

        ORDER BY performance.revenue_usd DESC

        LIMIT %s;
    """

    connection = get_database_connection()

    try:
        cursor = connection.cursor()

        cursor.execute(
            query,
            (date_key, limit)
        )

        rows = cursor.fetchall()

        cursor.close()

        results = []

        for row in rows:

            results.append({
                "game": row[0],
                "developer": row[1],
                "buyers": int(row[2]) if row[2] is not None else 0,
                "revenue_usd": float(row[3]) if row[3] is not None else 0,

                "total_installs": int(row[4]) if row[4] is not None else 0,
                "failed_installs": int(row[5]) if row[5] is not None else 0,
                "install_failure_rate": float(row[6]) if row[6] is not None else 0,

                "total_sessions": int(row[7]) if row[7] is not None else 0,
                "crashes": int(row[8]) if row[8] is not None else 0,
                "crash_rate": float(row[9]) if row[9] is not None else 0
            })

        return results

    finally:
        connection.close()


if __name__ == "__main__":

    results = get_top_games(20260807)

    print("\nTOP GAMES")

    for result in results:
        print(result)