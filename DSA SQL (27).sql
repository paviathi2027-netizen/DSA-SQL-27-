WITH payments AS (
  SELECT 
    merchant_id, 
    EXTRACT(EPOCH FROM transaction_timestamp - 
      LAG(transaction_timestamp) OVER(
        PARTITION BY merchant_id, credit_card_id, amount 
        ORDER BY transaction_timestamp)
    )/60 AS minute_difference 
  FROM transactions) 

SELECT COUNT(merchant_id) AS payment_count
FROM payments 
WHERE minute_difference <= 10;

#or 

WITH identical_transaction AS (
SELECT transaction_id
  merchant_id, 
  credit_card_id, 
  amount, 
  transaction_timestamp as current_transaction,
  LAG(transaction_timestamp) OVER(PARTITION BY merchant_id, credit_card_id, amount ORDER BY transaction_timestamp) AS previous_transaction
FROM transactions
)

SELECT COUNT(merchant_id) as payment_count
FROM identical_transaction
WHERE current_transaction-previous_transaction <= INTERVAL '10 minutes'