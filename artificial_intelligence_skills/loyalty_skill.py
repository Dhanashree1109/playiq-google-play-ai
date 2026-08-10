from database_connection import get_database_connection


def get_loyalty_summary():

    query = """
        SELECT
            loyalty_status,

            COUNT(*) AS total_users,

            ROUND(
                SUM(lifetime_spend_usd),
                2
            ) AS total_lifetime_spend_usd,

            ROUND(
                AVG(total_purchases),
                2
            ) AS average_purchases,

            ROUND(
                AVG(lifetime_spend_usd),
                2
            ) AS average_lifetime_spend_usd,

            ROUND(
                AVG(days_since_last_purchase),
                2
            ) AS average_days_since_last_purchase

        FROM business_marts.user_loyalty

        GROUP BY loyalty_status

        ORDER BY total_users DESC;
    """

    connection = get_database_connection()

    try:
        cursor = connection.cursor()

        cursor.execute(query)

        rows = cursor.fetchall()

        cursor.close()

        results = []

        for row in rows:

            results.append({
                "loyalty_status": row[0],
                "total_users": int(row[1]),
                "total_lifetime_spend_usd": float(row[2]) if row[2] is not None else 0,
                "average_purchases": float(row[3]) if row[3] is not None else 0,
                "average_lifetime_spend_usd": float(row[4]) if row[4] is not None else 0,
                "average_days_since_last_purchase": float(row[5]) if row[5] is not None else 0
            })

        return results

    finally:
        connection.close()


if __name__ == "__main__":

    results = get_loyalty_summary()

    print("\nLOYALTY SUMMARY")

    for result in results:
        print(result)