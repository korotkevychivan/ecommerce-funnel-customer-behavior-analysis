# E-commerce Funnel & Customer Behavior Analysis

**An end-to-end e-commerce analytics project using PostgreSQL and an interactive HTML dashboard.**

This project analyzes customer behavior, shopping funnel performance, cart activity, brand performance, and product price segments using e-commerce event data from a cosmetics online store.

The goal is to identify where users drop off during the purchase journey, understand differences between new and returning customers, and explore behavioral patterns that may affect conversion.

---

## Project Overview

| Property | Details |
|---|---|
| **Project** | E-commerce Funnel & Customer Behavior Analysis |
| **Domain** | E-commerce / Product Analytics |
| **Database** | PostgreSQL |
| **Languages** | SQL, HTML, CSS, JavaScript |
| **Dashboard** | Interactive HTML dashboard (GitHub Pages) |
| **Dataset period** | October 2019 – February 2020 |

### Dataset at a glance

- **20.7M** original event records
- **1.64M** unique users
- **4.54M** sessions
- **4** event types: view, cart, remove_from_cart, purchase

---

## Business Questions

The analysis focuses on the following questions:

1. How do customers interact with products before their first purchase?
2. How many users move from product views to cart additions and purchases?
3. How does behavior differ between new and returning sessions?
4. How is cart removal activity associated with purchasing behavior?
5. Which brands and product categories attract the most attention and generate purchases?
6. How do product price segments relate to views, cart activity, and purchases?

---

## Dataset

The project uses the **eCommerce Events History in Cosmetics Shop** dataset published by REES46 on Kaggle.

**Source:** [Kaggle – eCommerce Events History in Cosmetics Shop](https://www.kaggle.com/datasets/mkechinov/ecommerce-events-history-in-cosmetics-shop)

The dataset contains user interaction events from a cosmetics online store between October 2019 and February 2020.

### Main fields

- `event_time` — timestamp of the event
- `event_type` — type of user interaction
- `product_id` — product identifier
- `category_id` — category identifier
- `category_code` — product category
- `brand` — product brand
- `price` — product price
- `user_id` — user identifier
- `user_session` — session identifier

The original dataset is not included in this repository because of its size. It can be downloaded directly from Kaggle.

---

## Tools & Technologies

- **PostgreSQL** — data preparation, transformations, and analytical queries
- **SQL** — behavioral analysis, aggregations, segmentation, and conversion metrics
- **HTML / CSS / JavaScript** — interactive dashboard
- **GitHub** — project documentation and version control

---

## Data Preparation

The original dataset contains approximately 20.7 million event records.

The preparation process included:

- Reviewing the structure and quality of the source data
- Checking missing values and data consistency
- Handling empty brand and category values by assigning `Unknown`
- Comparing analyses based on raw and deduplicated event data
- Preparing event sequences for behavioral analysis
- Creating analytical queries and smaller export tables for dashboard visualization

After deduplication, the dataset contained **19,583,741 records**.

Both raw and deduplicated versions were retained for comparison and analysis.

---

## Analysis & Key Findings

### 1. Product Viewing Behavior

This part examines product views before a user's first purchase and repeated views of the same product.

The objective is to understand how much browsing activity takes place before purchasing and whether users repeatedly return to products.

### 2. Purchase Funnel

A strict session-based funnel was used to examine the progression from product views to cart additions and purchases.

| Funnel Stage | Users | Conversion |
|---|---:|---:|
| View | 1,597,754 | 100% |
| Cart | 319,889 | 20.02% |
| Purchase | 78,313 | 24.48% |

**Overall View-to-Purchase conversion: 4.90%.**

The largest drop-off occurs between product views and cart additions. This suggests that getting users to add products to their carts is the main challenge in the analyzed funnel.

### 3. New vs. Returning Sessions

Sessions were classified according to their chronological order for each user.

| Metric | New Sessions | Returning Sessions |
|---|---:|---:|
| View | 1,571,830 | 541,412 |
| Cart | 221,111 | 152,102 |
| Purchase | 30,741 | 51,106 |
| View → Cart | 14.07% | 28.09% |
| Cart → Purchase | 13.90% | 33.60% |
| View → Purchase | 1.96% | 9.44% |

**Key finding:** Returning sessions demonstrate substantially stronger conversion performance. Their View-to-Purchase conversion is approximately 4.8 times higher than that of new sessions.

*Note: segmentation is performed at the session level. The same user can therefore appear in both groups across different sessions.*

### 4. Cart Removal Analysis

The analysis examines the relationship between cart removal events and purchases within user sessions.

| Behavior | Users | Share |
|---|---:|---:|
| Removed items and purchased | 87,790 | 5.36% |
| Removed items, no purchase | 95,442 | 5.82% |
| No removal, purchased | 22,728 | 1.39% |
| No removal, no purchase | 1,433,398 | 87.44% |

The results show that cart removal activity is present in both purchasing and non-purchasing sessions.

These findings describe behavioral patterns and do not establish a causal relationship between cart removals and purchases.

### 5. Brand & Category Analysis

Brand and category performance was evaluated using session-level views, cart activity, purchases, and conversion rates.

Key findings:

- **Runail** generated the highest number of view sessions among the analyzed brands: 371,273.
- **Domix** achieved the highest View-to-Purchase rate among the analyzed brands: 2.98%.
- Other brands with relatively strong View-to-Purchase rates included Italwax (2.66%), Runail (2.37%), Ingarden (2.33%), and BPW.Style (2.33%).
- The analysis also identifies the most frequently viewed product categories and compares their conversion performance.

### 6. Price Analysis

Products were divided into four price segments using quartiles based on their maximum observed positive price.

| Segment | Price Range |
|---|---:|
| S1 | $0.08–$2.70 |
| S2 | $2.70–$4.78 |
| S3 | $4.79–$8.41 |
| S4 | $8.43–$327.78 |

Key observations:

- The lowest price segment generated the highest number of cart and purchase events.
- The highest price segment had the largest number of views but a lower View-to-Cart event ratio.
- Cart-to-Purchase event ratios were relatively similar across the four segments.

*Important: these are event-level ratios, not sequential funnel conversion rates. Cart events may exceed view events. Price segments are based on maximum observed product prices, not necessarily the price at the time of each event.*

---

## Interactive Dashboard

The project includes an interactive dashboard with six views covering the main analytical results.

### Dashboard Preview

![Dashboard Page 1](dashboard/page_1.png)

![Dashboard Page 2](dashboard/page_2.png)

![Dashboard Page 3](dashboard/page_3.png)

![Dashboard Page 4](dashboard/page_4.png)

![Dashboard Page 5](<dashboard/page_5(1).png>)

![Dashboard Page 5](<dashboard/page_5(2).png>)

### Live Interactive Dashboard

The dashboard is publicly available through GitHub Pages and can be accessed directly in a web browser.

**[Open the Interactive Dashboard](https://korotkevychivan.github.io/ecommerce-funnel-customer-behavior-analysis/dashboard/ecommerce_dashboard_fixed.html#overview)**

The dashboard is built as a standalone HTML application and includes interactive visualizations of the project's key analytical results.

---

## Repository Structure

ecommerce-funnel-customer-behavior-analysis/
│
├── README.md
│
├── sql/
│   ├── 01_views_before_first_purchase.sql
│   ├── 02_repeat_product_views.sql
│   ├── 03_buyers_vs_non_buyers.sql
│   ├── 04_user_behavior_sequences_raw.sql
│   ├── 04_user_behavior_sequences_deduplicated.sql
│   ├── 05_strict_funnel.sql
│   ├── 06_new_vs_returning_funnel.sql
│   ├── 07_cart_removal_analysis.sql
│   ├── 08_category_and_brand_analysis.sql
│   └── 09_price_analysis.sql
│
├── data/
│   ├── funnel.csv
│   ├── new_vs_returning.csv
│   ├── cart_analysis.csv
│   ├── brand_analysis.csv
│   └── price_analysis.csv
│
├── dashboard/
│   ├── ecommerce_dashboard_fixed.html
│   ├── page_1.png
│   ├── page_2.png
│   ├── page_3.png
│   ├── page_4.png
│   ├── page_5(1).png
│   └── page_5(2).png
│
└── docs/
    ├── data_dictionary.md
    ├── methodology.md
    └── key_findings.md

---

## Project Documentation

Additional documentation is available in the `docs/` directory:

- **[Data Dictionary](docs/data_dictionary.md)** — dataset fields and their descriptions
- **[Methodology](docs/methodology.md)** — data preparation and analytical methodology
- **[Key Findings](docs/key_findings.md)** — summary of the main analytical results

---

## Limitations

- The dataset represents a specific cosmetics e-commerce store and observation period.
- Event-based behavior does not necessarily reflect the complete customer journey.
- Session-level analysis and user-level analysis have different counting rules.
- New and returning segmentation is based on session order.
- Cart removals and purchases are analyzed as observed behaviors, not causal relationships.
- Price segments use maximum observed positive product prices.
- Event-level ratios should not be interpreted as sequential conversion rates.

---

## Conclusion

This project demonstrates an end-to-end analytical workflow, from exploring and preparing a large event dataset in PostgreSQL to building an interactive dashboard and documenting business insights.

The analysis highlights differences between new and returning sessions, identifies the largest purchase funnel drop-off, examines cart behavior, and compares brand, category, and price-segment performance.

**The project combines SQL-based product analytics with data interpretation, business-oriented findings, and interactive visualization.**
