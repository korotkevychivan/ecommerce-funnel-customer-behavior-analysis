SELECT
    category_clean,
    COUNT(*) AS view_events
FROM cosm.events_sequences
WHERE event_type = 'view'
GROUP BY category_clean
ORDER BY view_events DESC;
-----------------------------------
SELECT
    category_clean,
    COUNT(*) FILTER (WHERE event_type = 'view') AS view_events,
    COUNT(*) FILTER (WHERE event_type = 'cart') AS cart_events,
    COUNT(*) FILTER (WHERE event_type = 'purchase') AS purchase_events
FROM cosm.events_sequences
WHERE category_clean != 'Unknown category'
GROUP BY category_clean
ORDER BY view_events DESC;

--------------------------------------

WITH category_sessions AS (
    SELECT
        user_id,
        user_session,
        category_clean,

        MIN(event_time) FILTER (
            WHERE event_type = 'view'
        ) AS first_view,

        MIN(event_time) FILTER (
            WHERE event_type = 'cart'
        ) AS first_cart,

        MIN(event_time) FILTER (
            WHERE event_type = 'purchase'
        ) AS first_purchase

    FROM cosm.events_sequences
    WHERE category_clean != 'Unknown category'
    GROUP BY
        user_id,
        user_session,
        category_clean
)

SELECT
    category_clean,

    COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
    ) AS view_sessions,

    COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
          AND first_cart > first_view
    ) AS cart_sessions,

    COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
          AND first_cart > first_view
          AND first_purchase > first_cart
    ) AS purchase_sessions,

    ROUND(
    COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
          AND first_cart > first_view
    ) * 100.0
    / NULLIF(COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
    ), 0),
    2
) AS view_to_cart_conversion,

ROUND(
    COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
          AND first_cart > first_view
          AND first_purchase > first_cart
    ) * 100.0
    / NULLIF(COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
    ), 0),
    2
) AS view_to_purchase_conversion
FROM category_sessions
GROUP BY category_clean
ORDER BY view_sessions DESC;


--------------------------------------

SELECT
    brand_clean,
    COUNT(*) AS view_events
FROM cosm.events_sequences
WHERE event_type = 'view'
  AND brand_clean != 'Unknown brand'
GROUP BY brand_clean
ORDER BY view_events DESC
LIMIT 20;


-----------------------------------

SELECT
    brand_clean,
    COUNT(*) FILTER (WHERE event_type = 'view') AS view_events,
    COUNT(*) FILTER (WHERE event_type = 'cart') AS cart_events,
    COUNT(*) FILTER (WHERE event_type = 'purchase') AS purchase_events
FROM cosm.events_sequences
WHERE brand_clean IN (
    'runail', 'grattol', 'irisk', 'masura', 'estel',
    'kapous', 'ingarden', 'jessnail', 'bpw.style',
    'concept', 'uno', 'italwax', 'cnd', 'freedecor',
    'bluesky', 'pole', 'haruyama', 'domix', 'milv', 'oniq'
)
GROUP BY brand_clean
ORDER BY view_events DESC;

--------------------------------

WITH brand_sessions AS (
    SELECT
        user_id,
        user_session,
        brand_clean,

        MIN(event_time) FILTER (
            WHERE event_type = 'view'
        ) AS first_view,

        MIN(event_time) FILTER (
            WHERE event_type = 'cart'
        ) AS first_cart,

        MIN(event_time) FILTER (
            WHERE event_type = 'purchase'
        ) AS first_purchase

    FROM cosm.events_sequences
    WHERE brand_clean IN (
        'runail', 'grattol', 'irisk', 'masura', 'estel',
        'kapous', 'ingarden', 'jessnail', 'bpw.style',
        'concept', 'uno', 'italwax', 'cnd', 'freedecor',
        'bluesky', 'pole', 'haruyama', 'domix', 'milv', 'oniq'
    )
    GROUP BY
        user_id,
        user_session,
        brand_clean
)

SELECT
    brand_clean,

    COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
    ) AS view_sessions,

    COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
          AND first_cart > first_view
    ) AS cart_sessions,

    COUNT(*) FILTER (
        WHERE first_view IS NOT NULL
          AND first_cart > first_view
          AND first_purchase > first_cart
    ) AS purchase_sessions,

    ROUND(
        COUNT(*) FILTER (
            WHERE first_view IS NOT NULL
              AND first_cart > first_view
        ) * 100.0
        / NULLIF(COUNT(*) FILTER (
            WHERE first_view IS NOT NULL
        ), 0),
        2
    ) AS view_to_cart_conversion,

    ROUND(
        COUNT(*) FILTER (
            WHERE first_view IS NOT NULL
              AND first_cart > first_view
              AND first_purchase > first_cart
        ) * 100.0
        / NULLIF(COUNT(*) FILTER (
            WHERE first_view IS NOT NULL
        ), 0),
        2
    ) AS view_to_purchase_conversion

FROM brand_sessions
GROUP BY brand_clean
ORDER BY view_sessions DESC;