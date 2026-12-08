# Phase II: Logical Data Dictionary (`dairyTrack`)

*Note: Physical Oracle data types and column sizes are intentionally omitted in Phase II and will be defined in Phase IV.*

## 1. `SUPPLIERS`
Stores milk cooperatives and farms supplying daily inventory batches.

| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `supplier_id` | PK | Yes | Yes | Unique identifier for each dairy supplier (e.g., `SUP-KIGALI-01`). |
| `supplier_name` | — | Yes | Yes | Official name of the dairy farm or cooperative. |
| `phone_number` | — | No | Yes | Contact phone number for batch intake coordination. |
| `location` | — | Yes | No | District or milk collection zone of the supplier. |

## 2. `PRODUCTS`
Catalog of dairy items sold at the counter and via monthly subscriptions.

| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `product_id` | PK | Yes | Yes | Unique identifier for each dairy product (e.g., `PROD-03`). |
| `product_name` | — | Yes | Yes | Descriptive name and package size (e.g., `Ikivuguto 500ml`). |
| `unit` | — | Yes | No | Unit of measure (`Bottle`, `Pack`, `Liter`). |
| `unit_price` | — | Yes | No | Current standard retail price per unit in RWF. |

## 3. `DAILY_INVENTORY`
Tracks incoming daily dairy stock batches for FIFO/expiry control and low-stock alerts.

| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `batch_id` | PK | Yes | Yes | Unique identifier for an incoming stock batch (e.g., `BATCH-20260901-03`). |
| `supplier_id` | FK | Yes | No | References `SUPPLIERS(supplier_id)` identifying who supplied the batch. |
| `product_id` | FK | Yes | No | References `PRODUCTS(product_id)` identifying which product was stocked. |
| `intake_date` | — | Yes | No | Date the dairy batch arrived at the shop. |
| `initial_qty` | — | Yes | No | Total units received in the batch at morning intake. |
| `remaining_qty` | — | Yes | No | Current unsold/undelivered units left in the batch. |

## 4. `CUSTOMERS`
Stores anonymized profiles for walk-in buyers and monthly home-delivery subscribers.

| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `customer_id` | PK | Yes | Yes | Anonymized unique customer identifier (e.g., `CUST-028`). |
| `customer_type` | — | Yes | No | Distinguishes `'Walk-In'` buyers from `'Monthly Subscriber'` clients. |
| `sector` | — | Yes | No | Normalized Kigali administrative sector for delivery routing and sales analytics. |
| `customer_code` | — | No | Yes | Optional shop-assigned account tag for recurring monthly billing. |

## 5. `SUBSCRIPTIONS`
Defines recurring daily doorstep milk delivery standing orders for monthly clients.

| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `subscription_id` | PK | Yes | Yes | Unique identifier for each customer standing delivery plan. |
| `customer_id` | FK | Yes | No | References `CUSTOMERS(customer_id)` for the subscribing client. |
| `product_id` | FK | Yes | No | References `PRODUCTS(product_id)` for the subscribed dairy item. |
| `daily_qty` | — | Yes | No | Standing quantity scheduled for daily morning delivery. |
| `status` | — | Yes | No | Current subscription state (`'Active'`, `'Paused'`, `'Cancelled'`). |

## 6. `SALES_TRANSACTIONS`
Records header details for every walk-in POS sale and home-delivery event.

| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `transaction_id` | PK | Yes | Yes | Unique identifier for each sale or delivery event (e.g., `TXN-10001`). |
| `customer_id` | FK | Yes | No | References `CUSTOMERS(customer_id)` who placed or received the order. |
| `transaction_date` | — | Yes | No | Date and timestamp when the retail sale or delivery occurred. |
| `channel` | — | Yes | No | Sales channel (`'Walk-In Retail'` or `'Home Delivery'`). |
| `payment_method` | — | Yes | No | Settlement method (`'Cash'`, `'MoMo'`, or `'Monthly Invoice'`). |
| `status` | — | Yes | No | Fulfillment outcome (`'Completed'`, `'Delivered'`, `'Failed'`). |

## 7. `TRANSACTION_ITEMS`
Junction table resolving the many-to-many relationship between transactions and products.

| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `transaction_id` | PK, FK | Yes | No | References `SALES_TRANSACTIONS(transaction_id)` (part of composite PK). |
| `product_id` | PK, FK | Yes | No | References `PRODUCTS(product_id)` (part of composite PK). |
| `batch_id` | FK | Yes | No | References `DAILY_INVENTORY(batch_id)` from which stock was deducted. |
| `quantity` | — | Yes | No | Number of units sold or delivered in this line item (must be > 0). |
| `unit_price_at_sale` | — | Yes | No | Historical unit price in RWF captured at the moment of the transaction. |