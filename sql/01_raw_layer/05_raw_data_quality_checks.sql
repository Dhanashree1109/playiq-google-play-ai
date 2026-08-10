-- Check duplicate user IDs
SELECT user_id, COUNT(*)
FROM raw_data.users
GROUP BY user_id
HAVING COUNT(*) > 1;


-- Check duplicate transaction IDs
SELECT transaction_id, COUNT(*)
FROM raw_data.transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;


-- Check null user IDs
SELECT COUNT(*) AS null_user_ids
FROM raw_data.users
WHERE user_id IS NULL;


-- Check invalid transaction amounts
SELECT COUNT(*) AS invalid_transaction_amounts
FROM raw_data.transactions
WHERE amount_usd < 0;