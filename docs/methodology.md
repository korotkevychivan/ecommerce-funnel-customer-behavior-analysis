# Data Preparation and Methodology

## 1. Data Preparation

The original dataset was imported into PostgreSQL for data exploration and further analysis.

The initial dataset contained 20,692,840 event records covering the period from October 1, 2019, to February 29, 2020.

The preparation process included:

- Inspecting the dataset structure, column types, and event distribution.
- Analyzing missing and empty values in product attributes.
- Replacing empty brand and category values with `Unknown` in the prepared dataset.
- Reviewing duplicate event records.
- Examining non-positive product prices without automatically removing them.

The prepared dataset was stored in the `events_prepared` table.

## 2. Duplicate Handling

Duplicate event records were examined to understand their potential impact on behavioral analysis.

Two versions of event sequences were considered:

- **Raw event sequences:** retaining duplicate records.
- **Deduplicated event sequences:** removing duplicate records according to the applied deduplication logic.

The original dataset contained 20,692,840 records, while the deduplicated version contained 19,583,741 records.

The comparison allowed the impact of duplicate records on behavioral metrics to be evaluated.

The deduplicated event sequences were used for the analyses based on the prepared event sequences where duplicate records could distort the results.

## 3. Product Viewing Behavior

The first part of the analysis focused on product viewing patterns.

It included:

- The number of product views before a user's first purchase.
- The distribution of repeated views of the same product.
- Behavioral differences between buyers and non-buyers.

These analyses were used to explore how users interacted with products before purchasing.

## 4. Funnel Analysis

A strict session-based funnel was constructed using three event types:

1. `view`
2. `cart`
3. `purchase`

An eligible sequence required the corresponding events to occur within the same user session and in the required order.

Users were counted once at each funnel stage if they completed the corresponding sequence in at least one session.

The main metrics included:

- View-to-Cart Conversion
- Cart-to-Purchase Conversion
- View-to-Purchase Conversion

The analysis focused on identifying the largest drop-off between consecutive funnel stages.

## 5. New vs Returning Analysis

User sessions were classified according to their chronological order for each user.

- **New:** the user's first observed session.
- **Returning:** subsequent observed sessions.

The analysis compared funnel performance between these two session segments.

This classification is performed at the session level rather than the permanent user level. Therefore, the same user can appear in both segments if they have multiple sessions during the observation period.

## 6. Cart Removal Analysis

Cart behavior was examined by identifying whether users had removed products from their carts and whether they had completed a purchase.

Users were grouped into four categories:

- Removed items and purchased.
- Removed items without purchasing.
- Did not remove items and purchased.
- Did not remove items and did not purchase.

The analysis describes the relationship between observed cart removal behavior and purchasing activity.

It does not establish a causal relationship between removing products and purchasing decisions.

## 7. Brand and Category Analysis

Brand and category performance was examined using session-level behavioral metrics.

The analysis included:

- View sessions.
- Cart sessions.
- Purchase sessions.
- View-to-Cart rate.
- View-to-Purchase rate.

Records with unknown brand or category values were excluded from the respective comparisons.

The results were used to compare activity and observed conversion performance across identifiable brands and product categories.

## 8. Price Analysis

Products were divided into four price segments using quartiles based on their maximum recorded positive price during the observation period.

The analysis compared:

- View events.
- Cart events.
- Purchase events.
- View-to-Cart event ratio.
- Cart-to-Purchase event ratio.

These metrics were calculated using event counts rather than a sequential user-level or session-level funnel.

Consequently, cart events may exceed view events. The View-to-Cart ratio should therefore not be interpreted as a conventional conversion rate.

Non-positive prices were examined separately and excluded from the positive-price quartile segmentation.

## 9. Analytical Limitations

The following limitations should be considered when interpreting the results:

- The dataset covers a limited observation period from October 2019 to February 2020.
- The analysis is based on observed website events and does not necessarily represent complete customer journeys.
- New vs Returning classification is based on the chronological order of observed sessions within the available dataset.
- The strict funnel captures qualifying behavior within the same session.
- Brand and category metrics are calculated at the session level.
- Price segments are based on the maximum recorded positive product price during the observation period, not necessarily the price at the time of each event.
- Price-related event ratios do not represent sequential conversion rates.
- Observed behavioral patterns do not establish causality.

## 10. Tools and Technologies

The project was developed using:

- **PostgreSQL** — data preparation and analytical queries.
- **SQL** — data exploration, behavioral analysis, segmentation, and metric calculation.
- **HTML, CSS, JavaScript** — interactive dashboard development.