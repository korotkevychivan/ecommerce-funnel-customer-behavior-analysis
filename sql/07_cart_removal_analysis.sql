SELECT
    COUNT(*) AS total_remove_events,
    COUNT(DISTINCT user_id) AS unique_users,
    COUNT(DISTINCT product_id) AS unique_products
FROM cosm.events_sequences
WHERE event_type = 'remove_from_cart';


--------------------------------------------------

SELECT
    AVG(remove_events) AS avg_remove_events_per_user
FROM (
    SELECT
        user_id,
        COUNT(*) AS remove_events
    FROM cosm.events_sequences
    WHERE event_type = 'remove_from_cart'
    GROUP BY user_id
) AS user_removals;


----------------------------------------------------
WITH user_purchases AS (
    SELECT
        user_id,
        MIN(event_time) AS first_purchase_time
    FROM cosm.events_sequences
    WHERE event_type = 'purchase'
    GROUP BY user_id
)
SELECT
    COUNT(DISTINCT up.user_id) AS users_with_purchase_after_removal
FROM user_purchases up
WHERE EXISTS (
    SELECT 1
    FROM cosm.events_sequences r
    WHERE r.user_id = up.user_id
      AND r.event_type = 'remove_from_cart'
      AND r.event_time < up.first_purchase_time
);



---------------------------------------

WITH removals AS (
    SELECT
        user_id,
        product_id,
        event_time AS remove_time
    FROM cosm.events_sequences
    WHERE event_type = 'remove_from_cart'
),
views_after AS (
    SELECT
        user_id,
        product_id,
        event_time AS view_time
    FROM cosm.events_sequences
    WHERE event_type = 'view'
)
SELECT
    COUNT(DISTINCT r.user_id) AS users_returned_to_product,
    COUNT(DISTINCT (r.user_id, r.product_id)) AS user_product_pairs
FROM removals r
JOIN views_after v
    ON r.user_id = v.user_id
    AND r.product_id = v.product_id
    AND v.view_time > r.remove_time;


--------------------------------------------------------

WITH user_flags AS (
    SELECT
        user_id,
        MAX(CASE
            WHEN event_type = 'remove_from_cart' THEN 1
            ELSE 0
        END) AS has_removal,
        MAX(CASE
            WHEN event_type = 'purchase' THEN 1
            ELSE 0
        END) AS has_purchase
    FROM cosm.events_sequences
    GROUP BY user_id
),
user_groups AS (
    SELECT
        has_removal,
        has_purchase,
        COUNT(*) AS users
    FROM user_flags
    GROUP BY has_removal, has_purchase
)
SELECT
    has_removal,
    has_purchase,
    users,
    ROUND(
        users * 100.0 / SUM(users) OVER (),
        2
    ) AS share_of_all_users
FROM user_groups
ORDER BY has_removal DESC, has_purchase DESC;