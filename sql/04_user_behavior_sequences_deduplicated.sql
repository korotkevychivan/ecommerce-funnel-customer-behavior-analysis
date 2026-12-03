WITH event_sequences AS (
    SELECT
        user_id,
        user_session,
        product_id,
        event_time,
        event_type,

        ROW_NUMBER() OVER (
            PARTITION BY user_id, user_session, product_id
            ORDER BY event_time
        ) AS event_number,

        LAG(event_type, 1) OVER (
            PARTITION BY user_id, user_session, product_id
            ORDER BY event_time
        ) AS previous_event,

        LAG(event_type, 2) OVER (
            PARTITION BY user_id, user_session, product_id
            ORDER BY event_time
        ) AS previous_event_2,

        LEAD(event_type, 1) OVER (
            PARTITION BY user_id, user_session, product_id
            ORDER BY event_time
        ) AS next_event,

        LEAD(event_type, 2) OVER (
            PARTITION BY user_id, user_session, product_id
            ORDER BY event_time
        ) AS next_event_2

    FROM cosm.events_sequences
),

classified_events AS (
    SELECT
        *,

        CASE
            WHEN event_type = 'cart'
             AND previous_event = 'view'
             AND next_event = 'purchase'
            THEN 1 ELSE 0
        END AS scenario_1,

        CASE
            WHEN event_type = 'cart'
             AND previous_event = 'view'
             AND previous_event_2 = 'view'
             AND next_event = 'purchase'
            THEN 1 ELSE 0
        END AS scenario_2,

        CASE
            WHEN event_type = 'cart'
             AND previous_event = 'view'
             AND next_event = 'remove_from_cart'
            THEN 1 ELSE 0
        END AS scenario_3,

        CASE
            WHEN event_type = 'cart'
             AND previous_event = 'view'
             AND next_event = 'view'
             AND next_event_2 = 'purchase'
            THEN 1 ELSE 0
        END AS scenario_4

    FROM event_sequences
)

SELECT
    COUNT(CASE WHEN scenario_1 = 1 THEN 1 END) AS scenario_1_count,
    COUNT(CASE WHEN scenario_2 = 1 THEN 1 END) AS scenario_2_count,
    COUNT(CASE WHEN scenario_3 = 1 THEN 1 END) AS scenario_3_count,
    COUNT(CASE WHEN scenario_4 = 1 THEN 1 END) AS scenario_4_count

FROM classified_events;