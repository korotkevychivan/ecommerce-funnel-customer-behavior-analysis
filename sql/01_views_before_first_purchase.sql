WITH first_purchase AS (
    SELECT
        user_id,
        MIN(event_time) AS first_purchase
    FROM cosm.events_prepared
    WHERE event_type = 'purchase'
    GROUP BY user_id
),

user_views AS (
    SELECT
        fp.user_id,
        COUNT(ep.event_time) AS views_before_purchase
    FROM first_purchase fp
    LEFT JOIN cosm.events_prepared ep
        ON fp.user_id = ep.user_id
        AND ep.event_type = 'view'
        AND ep.event_time < fp.first_purchase
    GROUP BY fp.user_id
)

SELECT
    ROUND(AVG(views_before_purchase), 2) AS avg_views,
    PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY views_before_purchase) AS median_views
FROM user_views;
