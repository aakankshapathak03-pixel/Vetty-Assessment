
   /* 1. CREATE TABLES */
   

CREATE TABLE transactions (
    buyer_id INT,
    purchase_time DATETIME,
    refund_time DATETIME NULL,
    store_id VARCHAR(5),
    item_id VARCHAR(5),
    gross_transaction_value INT
);

CREATE TABLE items (
    store_id VARCHAR(5),
    item_id VARCHAR(5),
    item_category VARCHAR(50),
    item_name VARCHAR(100)
);

/* 
   2. INSERT DATA */

INSERT INTO transactions 
(buyer_id, purchase_time, refund_time, store_id, item_id, gross_transaction_value)
VALUES
(3, '2019-09-19 21:19:06.544', NULL, 'a', 'a1', 58),
(12, '2019-12-10 20:10:14.324', '2019-12-15 23:19:06.544', 'b', 'b2', 475),
(3, '2020-09-01 23:59:46.561', '2020-09-02 21:22:06.331', 'f', 'f9', 33),
(2, '2020-04-30 21:19:06.544', NULL, 'd', 'd3', 250),
(1, '2020-10-22 22:20:06.531', NULL, 'f', 'f2', 91),
(8, '2020-04-16 21:10:22.214', NULL, 'e', 'e7', 24),
(5, '2019-09-23 12:09:35.542', '2019-09-27 02:55:02.114', 'g', 'g6', 61);

INSERT INTO items (store_id, item_id, item_category, item_name)
VALUES
('a', 'a1', 'pants', 'denim pants'),
('a', 'a2', 'tops', 'blouse'),
('f', 'f1', 'table', 'coffee table'),
('f', 'f5', 'chair', 'lounge chair'),
('f', 'f6', 'chair', 'armchair'),
('d', 'd2', 'jewelry', 'bracelet'),
('b', 'b4', 'earphone', 'airpods');


/*s SQL ANSWERS */


/* 1. Count of purchases per month (excluding refunds) */

SELECT 
    DATE_FORMAT(purchase_time, '%Y-%m') AS month,
    COUNT(*) AS total_purchases
FROM transactions
WHERE refund_time IS NULL
GROUP BY DATE_FORMAT(purchase_time, '%Y-%m')
ORDER BY month;



/* 2. Stores with at least 5 valid purchases in Oct 2020 */

SELECT store_id, COUNT(*) AS order_count
FROM transactions
WHERE purchase_time BETWEEN '2020-10-01' AND '2020-10-31 23:59:59'
  AND refund_time IS NULL
GROUP BY store_id
HAVING COUNT(*) >= 5;



/* 3. Shortest refund interval for each store (minutes)  */

SELECT 
    store_id,
    MIN(TIMESTAMPDIFF(MINUTE, purchase_time, refund_time)) AS min_refund_interval
FROM transactions
WHERE refund_time IS NOT NULL
GROUP BY store_id;



/* 4. First order value for every store */

SELECT t.store_id, t.gross_transaction_value
FROM transactions t
JOIN (
    SELECT store_id, MIN(purchase_time) AS first_order_time
    FROM transactions
    GROUP BY store_id
) x
ON t.store_id = x.store_id AND t.purchase_time = x.first_order_time;





/* 6. Refund allowed flag (within 72 hours) */

SELECT 
    *,
    CASE
        WHEN refund_time IS NOT NULL 
             AND TIMESTAMPDIFF(HOUR, purchase_time, refund_time) <= 72
            THEN 'REFUND_ALLOWED'
        ELSE 'NOT_ALLOWED'
    END AS refund_flag
FROM transactions;



