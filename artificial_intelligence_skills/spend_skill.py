from database_connection import get_database_connection


def get_spend_summary(date_key):

    query = """
        SELECT
            SUM(successful_spend_usd) AS successful_spend_usd,
            SUM(successful_transactions) AS successful_transactions,
            SUM(failed_transactions) AS failed_transactions,
            SUM(refunded_transactions) AS refunded_transactions,
            SUM(total_transaction_attempts) AS total_transaction_attempts
        FROM business_marts.spend_daily
        WHERE date_key = %s;
    """

    connection = get_database_connection()

    try:
        cursor = connection.cursor()

        cursor.execute(query, (date_key,))

        result = cursor.fetchone()

        total_attempts = int(result[4]) if result[4] else 0
        successful_transactions = int(result[1]) if result[1] else 0
        failed_transactions = int(result[2]) if result[2] else 0
        refunded_transactions = int(result[3]) if result[3] else 0

        transaction_success_rate = (
            round(
                successful_transactions / total_attempts * 100,
                2
            )
            if total_attempts > 0
            else 0
        )

        refund_rate = (
            round(
                refunded_transactions / total_attempts * 100,
                2
            )
            if total_attempts > 0
            else 0
        )

        cursor.close()

        return {
            "date_key": date_key,
            "successful_spend_usd": float(result[0]) if result[0] else 0,
            "successful_transactions": successful_transactions,
            "failed_transactions": failed_transactions,
            "refunded_transactions": refunded_transactions,
            "transaction_success_rate": transaction_success_rate,
            "refund_rate": refund_rate
        }

    finally:
        connection.close()


if __name__ == "__main__":

    result = get_spend_summary(20260807)

    print(result)