# Data Dictionary

## 1. Dataset Overview

Dataset eCommerce Events History in Cosmetics Shop  
Source Kaggle – REES46 Marketing Platform  
Period October 2019 – February 2020  
Domain E-commerce  Cosmetics

This dataset contains behavioral event data from a medium-sized online cosmetics store. Each row represents an individual user interaction with a product on the website.

The dataset captures customer activity throughout the shopping journey, including product views, cart additions, cart removals, and purchases.

## 2. Dataset Structure

The original dataset contains nine columns

 Column  Description 
------
 `event_time`  Timestamp indicating when the event occurred (UTC). 
 `event_type`  Type of user interaction with a product. 
 `product_id`  Unique identifier of the product. 
 `category_id`  Identifier of the product category. 
 `category_code`  Hierarchical product category name, when available. 
 `brand`  Brand name associated with the product. May contain missing values. 
 `price`  Product price recorded at the time of the event. 
 `user_id`  Permanent identifier assigned to a user. 
 `user_session`  Identifier of a user's browsing session. 

## 3. Event Types

The dataset contains four types of behavioral events

 Event  Description 
------
 `view`  A user viewed a product. 
 `cart`  A user added a product to the shopping cart. 
 `remove_from_cart`  A user removed a product from the shopping cart. 
 `purchase`  A user purchased a product. 

## 4. Important Data Characteristics

- Event-based structure Each record represents an individual interaction rather than a complete transaction or customer profile.
- User identification `user_id` identifies a user across multiple sessions.
- Session identification `user_session` identifies a browsing session and can change when a user returns after a period of inactivity.
- Missing values Some product attributes, particularly `brand` and `category_code`, may be missing.
- Multiple purchase events A single session may contain multiple purchase events associated with one order.

## 5. Dataset Size

The original dataset used in this project contains 20,692,840 event records covering the period from October 1, 2019, to February 29, 2020.

The data was subsequently prepared and analyzed using PostgreSQL.

## 6. Source and Attribution

Dataset [eCommerce Events History in Cosmetics Shop – Kaggle](httpswww.kaggle.comdatasetsmkechinovecommerce-events-history-in-cosmetics-shop)

Original data provider [REES46 Marketing Platform](httpsrees46.com)

The dataset is used for educational and portfolio purposes, with attribution to the original source.