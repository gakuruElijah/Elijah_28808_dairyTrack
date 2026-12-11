# dairyTrack Phase IV Data Dictionary

**Author:** Gakuru Elijah | **Student ID:** 28808 | **Group:** Group C | **PDB:** `C_28808_ELIJAH_DAIRYTRACK_DB`

## Table Justifications & 3NF Normalization

* **SUPPLIERS:** Stores milk and dairy suppliers delivering stock to the shop. In 3NF because every non-key attribute (`supplier_name`, `phone`, `sector`, `status`, `created_at`) depends solely on `supplier_id`. Surrogate key `supplier_id` avoids relying on mutable phone numbers as primary keys while enforcing uniqueness on `phone`.
* **PRODUCTS:** Stores dairy products sold by the shop (such as fresh milk, fermented milk/ikivuguto, and yogurt). In 3NF because `unit`, `unit_price`, and `status` depend only on `product_id`. Surrogate key `product_id` keeps foreign keys compact and protects historical records if a product name is edited.
* **CUSTOMERS:** Stores both walk-in buyers and recurring home-delivery subscribers. In 3NF because `full_name`, `phone`, `customer_type`, `sector`, `status`, and `registered_date` depend solely on `customer_id`. Surrogate key `customer_id` handles repeat customers cleanly while keeping `phone` unique.
* **SUBSCRIPTIONS:** Stores recurring home-delivery plans linking a customer to a product and daily quantity. In 3NF because `daily_qty`, `delivery_time`, `start_date`, `end_date`, and `status` depend on `subscription_id` and not on customer or product attributes; a composite unique rule on `(customer_id, product_id, start_date)` prevents duplicate overlapping start entries.
* **DAILY_INVENTORY:** Stores daily intake batches per product and supplier so stock availability and batch traceability are tracked accurately. In 3NF because `supplier_id`, `product_id`, `intake_date`, `initial_qty`, `remaining_qty`, and `batch_status` depend solely on `batch_id` (resolving repeating batch entries per day/product).
* **SALES_TRANSACTIONS:** Stores each retail or home-delivery sale header (`WALK_IN` or `HOME_DELIVERY`), payment method, and status. In 3NF because `customer_id`, `subscription_id`, `tx_date`, `channel`, `payment_method`, and `status` depend only on `transaction_id`, avoiding transitive dependencies on customer or subscription details.
* **TRANSACTION_ITEMS:** Resolves the many-to-many relationship between `SALES_TRANSACTIONS` and `DAILY_INVENTORY` batches, storing per-line `quantity` and `unit_price` at the time of sale. In 3NF because `quantity` and `unit_price` depend on `item_id` (and the historical price is preserved even if `PRODUCTS.unit_price` changes later).

---

## Column Dictionaries

### 1. `SUPPLIERS`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `supplier_id` | `NUMBER(10)` | No | `PK` (`pk_suppliers`) | Surrogate identity key uniquely identifying each dairy supplier. |
| `supplier_name` | `VARCHAR2(120)` | No | `NOT NULL` (`nn_suppliers_name`) | Business or individual name of the milk/dairy supplier. |
| `phone` | `VARCHAR2(25)` | No | `NOT NULL`, `UQ` (`uq_suppliers_phone`) | Contact number; unique so duplicate supplier records are prevented. |
| `sector` | `VARCHAR2(80)` | No | `NOT NULL` (`nn_suppliers_sector`) | Administrative sector/location of the supplier for logistics tracking. |
| `status` | `VARCHAR2(20)` | No | `DEFAULT 'ACTIVE'`, `CK` (`ck_suppliers_status`) | Restricts status to `ACTIVE` or `INACTIVE` and defaults new suppliers to active. |
| `created_at` | `DATE` | No | `DEFAULT SYSDATE`, `CK` / `NOT NULL` | Timestamp when the supplier record was added to the system. |

### 2. `PRODUCTS`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `product_id` | `NUMBER(10)` | No | `PK` (`pk_products`) | Surrogate identity key uniquely identifying each dairy product. |
| `product_name` | `VARCHAR2(100)` | No | `NOT NULL`, `UQ` (`uq_products_name`) | Product title (e.g., Fresh Milk, Ikivuguto); unique to avoid duplicate SKUs. |
| `unit` | `VARCHAR2(20)` | No | `DEFAULT 'LITER'`, `CK` (`ck_products_unit`) | Measurement unit (`LITER`, `BOTTLE`, `CUP`, `KG`), defaulting to `LITER`. |
| `unit_price` | `NUMBER(10,2)` | No | `NOT NULL`, `CK` (`ck_products_unit_price > 0`) | Current price per unit in RWF; must be strictly positive. |
| `status` | `VARCHAR2(20)` | No | `DEFAULT 'AVAILABLE'`, `CK` (`ck_products_status`) | Controls whether the product is `AVAILABLE` or `DISCONTINUED`. |

### 3. `CUSTOMERS`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `customer_id` | `NUMBER(10)` | No | `PK` (`pk_customers`) | Surrogate identity key uniquely identifying each customer. |
| `full_name` | `VARCHAR2(120)` | No | `NOT NULL` (`nn_customers_name`) | Customer's full name for receipts and monthly delivery billing. |
| `phone` | `VARCHAR2(25)` | No | `NOT NULL`, `UQ` (`uq_customers_phone`) | Unique phone number used for contact, MoMo/Spenn reference, and deduplication. |
| `customer_type` | `VARCHAR2(20)` | No | `NOT NULL`, `CK` (`ck_customers_type`) | Distinguishes `WALK_IN` single-payment buyers from `SUBSCRIBER` delivery clients. |
| `sector` | `VARCHAR2(80)` | No | `NOT NULL` (`nn_customers_sector`) | Customer sector/area for delivery planning and customer segmentation. |
| `status` | `VARCHAR2(20)` | No | `DEFAULT 'ACTIVE'`, `CK` (`ck_customers_status`) | Account lifecycle status (`ACTIVE`, `SUSPENDED`, or `CLOSED`). |
| `registered_date` | `DATE` | No | `DEFAULT TRUNC(SYSDATE)` | Date the customer was first registered in `dairyTrack`. |

### 4. `SUBSCRIPTIONS`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `subscription_id` | `NUMBER(10)` | No | `PK` (`pk_subscriptions`) | Surrogate identity key uniquely identifying each delivery subscription. |
| `customer_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_subscriptions_customer`) | References the subscribed customer (`NO ACTION` on delete to protect history). |
| `product_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_subscriptions_product`) | References the subscribed dairy product (`NO ACTION` on delete). |
| `daily_qty` | `NUMBER(8,2)` | No | `NOT NULL`, `CK` (`ck_subscriptions_daily_qty > 0`) | Scheduled daily delivery volume; must be greater than zero. |
| `delivery_time` | `VARCHAR2(20)` | No | `DEFAULT 'MORNING'`, `CK` (`ck_subscriptions_delivery_time`) | Preferred delivery slot (`MORNING` or `EVENING`). |
| `start_date` | `DATE` | No | `NOT NULL`, `UQ` part (`uq_subscriptions_cust_prod_start`) | Date recurring deliveries begin. |
| `end_date` | `DATE` | Yes | `CK` (`ck_subscriptions_dates`) | Optional end date; when populated, must be on or after `start_date`. |
| `status` | `VARCHAR2(20)` | No | `DEFAULT 'ACTIVE'`, `CK` (`ck_subscriptions_status`) | Subscription state (`ACTIVE`, `PAUSED`, or `CANCELLED`). |

### 5. `DAILY_INVENTORY`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `batch_id` | `NUMBER(10)` | No | `PK` (`pk_daily_inventory`) | Surrogate identity key uniquely identifying each daily stock batch. |
| `supplier_id` | `NUMBER(10)` | Yes | `FK` (`fk_daily_inv_supplier`, `ON DELETE SET NULL`) | Optional supplier reference; nullable and set to `NULL` if a supplier is removed while keeping stock batch history. |
| `product_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_daily_inv_product`) | References the product in the batch (`NO ACTION` on delete). |
| `intake_date` | `DATE` | No | `DEFAULT TRUNC(SYSDATE)` | Date the stock batch arrived at the dairy shop. |
| `initial_qty` | `NUMBER(10,2)` | No | `NOT NULL`, `CK` (`ck_daily_inv_initial_qty > 0`) | Quantity received at intake; must be strictly positive. |
| `remaining_qty` | `NUMBER(10,2)` | No | `NOT NULL`, `CK` (`ck_daily_inv_remaining_qty`) | Unsold quantity remaining; must be between `0` and `initial_qty`. |
| `batch_status` | `VARCHAR2(20)` | No | `DEFAULT 'OPEN'`, `CK` (`ck_daily_inv_status`) | Tracks whether the batch is `OPEN`, `DEPLETED`, or `EXPIRED`. |

### 6. `SALES_TRANSACTIONS`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `transaction_id` | `NUMBER(10)` | No | `PK` (`pk_sales_transactions`) | Surrogate identity key uniquely identifying each sale transaction. |
| `customer_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_sales_tx_customer`) | Links the sale to its customer (`NO ACTION` so sales history is preserved). |
| `subscription_id` | `NUMBER(10)` | Yes | `FK` (`fk_sales_tx_subscription`, `ON DELETE SET NULL`) | Links home-delivery sales to a subscription; `NULL` for walk-in sales or if subscription is removed. |
| `tx_date` | `DATE` | No | `DEFAULT SYSDATE` | Date and time when the sale occurred. |
| `channel` | `VARCHAR2(20)` | No | `NOT NULL`, `CK` (`ck_sales_tx_channel`) | Sales channel (`WALK_IN` or `HOME_DELIVERY`). |
| `payment_method` | `VARCHAR2(20)` | No | `NOT NULL`, `CK` (`ck_sales_tx_pay_method`) | Payment mode (`CASH`, `MOMO`, `BANK`, or `MONTHLY_BILL`). |
| `status` | `VARCHAR2(20)` | No | `DEFAULT 'COMPLETED'`, `CK` (`ck_sales_tx_status`) | Transaction state (`PENDING`, `COMPLETED`, or `CANCELLED`). |

### 7. `TRANSACTION_ITEMS`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `item_id` | `NUMBER(10)` | No | `PK` (`pk_transaction_items`) | Surrogate identity key uniquely identifying each line item. |
| `transaction_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_tx_items_sales_tx`, `ON DELETE CASCADE`) | Parent transaction; line items cascade-delete if a transaction header is deleted. |
| `batch_id` | `NUMBER(10)` | Yes | `FK` (`fk_tx_items_daily_inv`, `ON DELETE SET NULL`) | Inventory batch fulfilled; set to `NULL` if batch record is cleared while preserving line item. |
| `quantity` | `NUMBER(10,2)` | No | `NOT NULL`, `CK` (`ck_tx_items_qty > 0`) | Quantity sold on this line; must be positive. |
| `unit_price` | `NUMBER(10,2)` | No | `NOT NULL`, `CK` (`ck_tx_items_unit_price > 0`) | Snapshot unit price at sale time; must be positive. |

---

## Referential Actions (Delete & Update Rules)

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
| :--- | :--- | :--- | :--- |
| `ON DELETE CASCADE` | Supported | Deleting a parent row automatically deletes all matching child rows. | Use when child rows cannot exist meaningfully without the parent record (e.g., `TRANSACTION_ITEMS` belonging to a deleted `SALES_TRANSACTIONS` row). |
| `ON DELETE SET NULL` | Supported (FK column must be nullable) | Deleting a parent row sets the nullable FK column in child rows to `NULL`. | Use when child records must stay in history even if a linked optional/reference parent (such as a `SUPPLIER`, `SUBSCRIPTION`, or `DAILY_INVENTORY` batch) is removed. |
| `NO ACTION` / `RESTRICT` | `NO ACTION` is Oracle's default (no clause written). `RESTRICT` is not supported in Oracle. | Oracle blocks deleting a parent row if matching child rows still exist (`ORA-02292`). | Use for core master/audit entities (`CUSTOMERS`, `PRODUCTS`, `SUBSCRIPTIONS`) so financial or sales history cannot be orphaned accidentally. |
| `ON UPDATE CASCADE` | Not supported in Oracle | Not supported natively; key updates must be handled intentionally rather than cascaded automatically. | Because Oracle lacks `ON UPDATE CASCADE`, we use immutable surrogate `NUMBER` primary keys (`*_id`) and enforce business uniqueness on natural/business columns (`phone`, `product_name`) with `UNIQUE` constraints instead of updating primary keys. If a key ever needs to change in non-surrogate cases, we update child references explicitly within a single transaction or rebuild/re-link cleanly. |

### Foreign-Key Decision Table

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
| :--- | :--- | :--- | :--- | :--- |
| `fk_subscriptions_customer` | `SUBSCRIPTIONS` | `CUSTOMERS` | `NO ACTION` | Preserve subscription history and prevent deleting a customer with active/historical plans. |
| `fk_subscriptions_product` | `SUBSCRIPTIONS` | `PRODUCTS` | `NO ACTION` | Protect subscription records linked to a product from accidental deletion. |
| `fk_daily_inv_supplier` | `DAILY_INVENTORY` | `SUPPLIERS` | `ON DELETE SET NULL` | Keep daily inventory batches even if a supplier record is deleted. |
| `fk_daily_inv_product` | `DAILY_INVENTORY` | `PRODUCTS` | `NO ACTION` | Prevent deleting a product that still has inventory batch history. |
| `fk_sales_tx_customer` | `SALES_TRANSACTIONS` | `CUSTOMERS` | `NO ACTION` | Sales history must never be lost or orphaned when a customer record is checked. |
| `fk_sales_tx_subscription` | `SALES_TRANSACTIONS` | `SUBSCRIPTIONS` | `ON DELETE SET NULL` | Retain delivery sales history even if a subscription is deleted later. |
| `fk_tx_items_sales_tx` | `TRANSACTION_ITEMS` | `SALES_TRANSACTIONS` | `ON DELETE CASCADE` | Line items belong strictly to their parent sale transaction and are removed with it. |
| `fk_tx_items_daily_inv` | `TRANSACTION_ITEMS` | `DAILY_INVENTORY` | `ON DELETE SET NULL` | Preserve line-item sales records while clearing the batch link if a batch row is deleted. |