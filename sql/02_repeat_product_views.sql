WITH daily_active AS (
    SELECT
        event_time::date AS event_date,
        COUNT(DISTINCT user_id) AS dau
    FROM cosm.events_prepared
    WHERE event_type IN ('view', 'cart', 'purchase')
    GROUP BY event_time::date
),

weekly_active AS (
    SELECT
        DATE_TRUNC('week', event_time)::date AS week_start,
        COUNT(DISTINCT user_id) AS wau
    FROM cosm.events_prepared
    WHERE event_type IN ('view', 'cart', 'purchase')
    GROUP BY DATE_TRUNC('week', event_time)
),

monthly_active AS (
    SELECT
        DATE_TRUNC('month', event_time)::date AS month_start,
        COUNT(DISTINCT user_id) AS mau
    FROM cosm.events_prepared
    WHERE event_type IN ('view', 'cart', 'purchase')
    GROUP BY DATE_TRUNC('month', event_time)
),

average_dau AS (
    SELECT
        DATE_TRUNC('month', event_date)::date AS month_start,
        ROUND(AVG(dau), 2) AS avg_dau
    FROM daily_active
    GROUP BY DATE_TRUNC('month', event_date)
),

monthly_stickiness AS (
    SELECT
        a.month_start,
        a.avg_dau,
        m.mau,
        ROUND(
            100.0 * a.avg_dau / NULLIF(m.mau, 0),
            2
        ) AS stickiness_pct
    FROM average_dau a
    JOIN monthly_active m
        ON a.month_start = m.month_start
)

SELECT
    month_start,
    avg_dau,
    mau,
    stickiness_pct
FROM monthly_stickiness
ORDER BY month_start;