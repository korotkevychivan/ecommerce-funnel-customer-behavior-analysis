WITH user_groups AS (
    SELECT
        user_id,
        MAX(
            CASE
                WHEN event_type = 'purchase' THEN 1
                ELSE 0
            END
        ) AS has_purchase
    FROM cosm.events_prepared
    GROUP BY user_id
),

user_groups_labeled AS (
    SELECT
        user_id,
        CASE
            WHEN has_purchase = 1 THEN 'buyer'
            ELSE 'non-buyer'
        END AS user_group
    FROM user_groups
),

user_views AS (
    SELECT
        ugl.user_id,
        ugl.user_group,
        COUNT(*) AS total_views,
        COUNT(DISTINCT ep.product_id) AS unique_products_viewed
    FROM user_groups_labeled ugl
    JOIN cosm.events_prepared ep
        ON ugl.user_id = ep.user_id
    WHERE ep.event_type = 'view'
    GROUP BY
        ugl.user_id,
        ugl.user_group
)

SELECT
    user_group,

    SUM(total_views) AS total_views,
    SUM(unique_products_viewed) AS total_unique_product_views,

    ROUND(AVG(total_views), 2) AS avg_views,
    PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY total_views) AS median_views,

    ROUND(AVG(unique_products_viewed), 2) AS avg_unique_products,
    PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY unique_products_viewed) AS median_unique_products

FROM user_views
GROUP BY user_group
ORDER BY user_group;

-------------------------------

WITH user_groups AS (
    SELECT
        user_id,
        MAX(
            CASE
                WHEN event_type = 'purchase' THEN 1
                ELSE 0
            END
        ) AS has_purchase
    FROM cosm.events_prepared
    GROUP BY user_id
),

user_groups_labeled AS (
    SELECT
        user_id,
        CASE
            WHEN has_purchase = 1 THEN 'buyer'
            ELSE 'non-buyer'
        END AS user_group
    FROM user_groups
),

repeat_views AS (
    SELECT
        user_id,
        product_id,
        COUNT(*) AS product_views
    FROM cosm.events_prepared
    WHERE event_type = 'view'
    GROUP BY
        user_id,
        product_id
    HAVING COUNT(*) >= 2
)

SELECT
    ugl.user_group,
    COUNT(DISTINCT rv.user_id) AS users_with_repeat_views
FROM repeat_views rv
JOIN user_groups_labeled ugl
    ON rv.user_id = ugl.user_id
GROUP BY ugl.user_group
ORDER BY ugl.user_group;