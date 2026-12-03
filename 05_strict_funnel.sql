
WITH funnel_events AS (
    SELECT
        user_id,
        user_session,
        event_time,
        event_type
    FROM cosm.events_sequences
    WHERE event_type IN ('view', 'cart', 'purchase')
),

first_view AS (
    SELECT
        user_id,
        user_session,
        MIN(event_time) AS view_time
    FROM funnel_events
    WHERE event_type = 'view'
    GROUP BY user_id, user_session
),

first_cart AS (
    SELECT
        fv.user_id,
        fv.user_session,
        fv.view_time,
        MIN(fe.event_time) AS cart_time
    FROM first_view fv
    LEFT JOIN funnel_events fe
        ON fv.user_id = fe.user_id
        AND fv.user_session = fe.user_session
        AND fe.event_type = 'cart'
        AND fe.event_time > fv.view_time
    GROUP BY
        fv.user_id,
        fv.user_session,
        fv.view_time
),

first_purchase AS (
    SELECT
        fc.user_id,
        fc.user_session,
        fc.view_time,
        fc.cart_time,
        MIN(fe.event_time) AS purchase_time
    FROM first_cart fc
    LEFT JOIN funnel_events fe
        ON fc.user_id = fe.user_id
        AND fc.user_session = fe.user_session
        AND fe.event_type = 'purchase'
        AND fe.event_time > fc.cart_time
    GROUP BY
        fc.user_id,
        fc.user_session,
        fc.view_time,
        fc.cart_time
),

session_funnel AS (
    SELECT
        user_id,
        user_session,

        1 AS reached_view,

        CASE
            WHEN cart_time IS NOT NULL THEN 1
            ELSE 0
        END AS reached_cart,

        CASE
            WHEN purchase_time IS NOT NULL THEN 1
            ELSE 0
        END AS reached_purchase

    FROM first_purchase
),

funnel_counts AS (
    SELECT
        COUNT(DISTINCT user_id) AS view_users,
        COUNT(DISTINCT CASE
            WHEN reached_cart = 1 THEN user_id
        END) AS cart_users,
        COUNT(DISTINCT CASE
            WHEN reached_purchase = 1 THEN user_id
        END) AS purchase_users
    FROM session_funnel
),

funnel_steps AS (
    SELECT 1 AS step_number, 'VIEW' AS step, view_users AS users
    FROM funnel_counts

    UNION ALL

    SELECT 2, 'CART', cart_users
    FROM funnel_counts

    UNION ALL

    SELECT 3, 'PURCHASE', purchase_users
    FROM funnel_counts
),

funnel_with_previous AS (
    SELECT
        step_number,
        step,
        users,
        LAG(users) OVER (ORDER BY step_number) AS previous_users
    FROM funnel_steps
)

SELECT
    step_number,
    step,
    users,
    previous_users,
    previous_users - users AS absolute_dropoff,
    ROUND(
        (previous_users - users)::numeric
        / NULLIF(previous_users, 0) * 100,
        2
    ) AS dropoff_rate
FROM funnel_with_previous
ORDER BY step_number;

-------------------------------

DROP TABLE IF EXISTS tmp_events;

CREATE TEMP TABLE tmp_events AS
SELECT
    user_id,
    user_session,
    event_time,
    event_type
FROM cosm.events_sequences;