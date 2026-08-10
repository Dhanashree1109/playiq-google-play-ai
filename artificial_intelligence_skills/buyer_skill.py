from database_connection import get_database_connection


def get_buyer_summary(date_key):

    query = """
        SELECT
            SUM(total_buyers) AS total_buyers,
            SUM(new_buyers) AS new_buyers,
            SUM(returning_buyers) AS returning_buyers,
            ROUND(SUM(total_spend_usd), 2) AS total_spend_usd
        FROM business_marts.buyer_daily
        WHERE date_key = %s;
    """

    connection = get_database_connection()

    try:

        cursor = connection.cursor()

        cursor.execute(
            query,
            (date_key,)
        )

        result = cursor.fetchone()

        cursor.close()

        return {
            "date_key": date_key,
            "total_buyers": result[0],
            "new_buyers": result[1],
            "returning_buyers": result[2],
            "total_spend_usd": float(result[3]) if result[3] else 0
        }

    finally:

        connection.close()


if __name__ == "__main__":

    result = get_buyer_summary(20260807)

    print(result)