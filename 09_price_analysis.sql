WITH product_prices AS (
    SELECT
        product_id,
        MAX(price) AS price
    FROM cosm.events_sequences
    GROUP BY product_id
    HAVING MAX(price) > 0
),
price_segments AS (
    SELECT
        product_id,
        price,
        NTILE(4) OVER (ORDER BY price) AS price_segment
    FROM product_prices
)
SELECT
    price_segment,
    COUNT(*) AS products,
    MIN(price) AS min_price,
    MAX(price) AS max_price
FROM price_segments
GROUP BY price_segment
ORDER BY price_segment;


---------------------------------

WITH product_prices AS (
    SELECT
        product_id,
        MAX(price) AS price
    FROM cosm.events_sequences
    GROUP BY product_id
    HAVING MAX(price) > 0
),
price_segments AS (
    SELECT
        product_id,
        NTILE(4) OVER (ORDER BY price) AS price_segment
    FROM product_prices
),
segment_events AS (
    SELECT
        ps.price_segment,
        COUNT(*) FILTER (WHERE e.event_type = 'view') AS view_events,
        COUNT(*) FILTER (WHERE e.event_type = 'cart') AS cart_events,
        COUNT(*) FILTER (WHERE e.event_type = 'purchase') AS purchase_events
    FROM cosm.events_sequences e
    JOIN price_segments ps
        ON e.product_id = ps.product_id
    GROUP BY ps.price_segment
),
segment_conversions AS (
    SELECT
        price_segment,
        ROUND(cart_events * 100.0 / NULLIF(view_events, 0), 2) AS view_to_cart,
        ROUND(purchase_events * 100.0 / NULLIF(cart_events, 0), 2) AS cart_to_purchase
    FROM segment_events
)
SELECT
    price_segment,
    view_to_cart,
    cart_to_purchase,

    ROUND(
        (view_to_cart - FIRST_VALUE(view_to_cart) OVER (ORDER BY price_segment))
        * 100.0
        / NULLIF(FIRST_VALUE(view_to_cart) OVER (ORDER BY price_segment), 0),
        2
    ) AS view_to_cart_difference_pct,

    ROUND(
        (cart_to_purchase - FIRST_VALUE(cart_to_purchase) OVER (ORDER BY price_segment))
        * 100.0
        / NULLIF(FIRST_VALUE(cart_to_purchase) OVER (ORDER BY price_segment), 0),
        2
    ) AS cart_to_purchase_difference_pct

FROM segment_conversions
ORDER BY price_segment;


-----------------------------

WITH product_prices AS (
    SELECT
        product_id,
        MAX(price) AS price
    FROM cosm.events_sequences
    GROUP BY product_id
),
price_groups AS (
    SELECT
        product_id,
        CASE
            WHEN price < 0 THEN 'Negative'
            WHEN price = 0 THEN 'Zero'
            ELSE 'Positive'
        END AS price_group
    FROM product_prices
)
SELECT
    pg.price_group,
    COUNT(*) FILTER (WHERE e.event_type = 'view') AS view_events,
    COUNT(*) FILTER (WHERE e.event_type = 'cart') AS cart_events,
    COUNT(*) FILTER (WHERE e.event_type = 'purchase') AS purchase_events
FROM cosm.events_sequences e
JOIN price_groups pg ON e.product_id = pg.product_id
GROUP BY pg.price_group
ORDER BY pg.price_group;