# Phase II: Normalization & Field Mapping (`dairyTrack`)

## 1. 3NF Entity Overview
The flat raw transaction log (`dairyTrack_raw_dataset.csv`) is decomposed into **7 Third Normal Form (3NF) tables** to eliminate repeating groups, partial dependencies, and transitive dependencies:
1. **`SUPPLIERS`**: Dairy cooperative and farm sources supplying daily milk batches.
2. **`PRODUCTS`**: Standardized dairy catalog (`Fresh Milk`, `Ikivuguto`, `Dairy Butter`, etc.) and official unit prices.
3. **`DAILY_INVENTORY`**: Incoming daily milk stock batches linked to suppliers and products.
4. **`CUSTOMERS`**: Walk-in retail buyers and monthly home-delivery subscribers with normalized Kigali sectors.
5. **`SUBSCRIPTIONS`**: Recurring daily home-delivery standing orders for monthly customers.
6. **`SALES_TRANSACTIONS`**: Header records for both counter POS sales and home-delivery events.
7. **`TRANSACTION_ITEMS`**: Junction/line-item table resolving the many-to-many relationship between transactions, products, and inventory batches.

---

## 2. Step-by-Step Transformation Using Real Dataset Rows

### Stage A: Unnormalized Form (UNF)
Five sample rows taken directly from `data/raw/dairyTrack_raw_dataset.csv` (note repeating customer/product attributes, inconsistent sector casing, and raw multi-attribute dependency in one flat structure):

| transaction_id | transaction_date | customer_id | customer_type | sector | product_id | product_name | unit | quantity | unit_price | total_amount | channel | payment_method | status | batch_id | supplier_id |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| TXN-10001 | 2026-09-01 14:56 | CUST-068 | Walk-In | Kimironko | PROD-03 | Ikivuguto 500ml | Bottle | 4 | 700 | 2800 | Walk-In Retail | Cash | Completed | BATCH-20260901-03 | SUP-RWAMAGANA-03 |
| TXN-10002 | 2026-09-05 09:22 | CUST-079 | Walk-In | Kimironko | PROD-05 | Dairy Butter 250g | Pack | 1 | 2500 | 2500 | Walk-In Retail | Cash | Completed | BATCH-20260905-01 | SUP-KIGALI-01 |
| TXN-10003 | 2026-09-13 15:12 | CUST-028 | Monthly Subscriber | kacyiru | PROD-02 | Fresh Milk 500ml | Bottle | 2 | 500 | 1000 | Home Delivery | Monthly Invoice | Delivered | BATCH-20260913-01 | SUP-KIGALI-01 |
| TXN-10004 | 2026-09-27 19:46 | CUST-054 | Walk-In | Kacyiru | PROD-03 | Ikivuguto 500ml | Bottle | 6 | 700 | 4200 | Walk-In Retail | Cash | Completed | BATCH-20260927-02 | SUP-NYAGATARE-02 |
| TXN-10005 | 2026-10-13 16:01 | CUST-003 | Monthly Subscriber | remera | PROD-03 | Ikivuguto 500ml | Bottle | 4 | 700 | 2800 | Home Delivery | Monthly Invoice | Delivered | BATCH-20261013-01 | SUP-KIGALI-01 |

---

### Stage B: First Normal Form (1NF)
**Rule applied:** Every attribute holds a single atomic value, derived totals (`total_amount`) are removed to avoid update anomalies, and a composite primary key **`(transaction_id, product_id)`** uniquely identifies each line item across multi-item orders.

**`SALES_LINE_1NF`** *(PK: `transaction_id`, `product_id`)*

| transaction_id (PK) | product_id (PK) | transaction_date | customer_id | customer_type | sector | product_name | unit | quantity | unit_price | channel | payment_method | status | batch_id | supplier_id |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| TXN-10001 | PROD-03 | 2026-09-01 14:56 | CUST-068 | Walk-In | Kimironko | Ikivuguto 500ml | Bottle | 4 | 700 | Walk-In Retail | Cash | Completed | BATCH-20260901-03 | SUP-RWAMAGANA-03 |
| TXN-10002 | PROD-05 | 2026-09-05 09:22 | CUST-079 | Walk-In | Kimironko | Dairy Butter 250g | Pack | 1 | 2500 | Walk-In Retail | Cash | Completed | BATCH-20260905-01 | SUP-KIGALI-01 |
| TXN-10003 | PROD-02 | 2026-09-13 15:12 | CUST-028 | Monthly Subscriber | Kacyiru | Fresh Milk 500ml | Bottle | 2 | 500 | Home Delivery | Monthly Invoice | Delivered | BATCH-20260913-01 | SUP-KIGALI-01 |
| TXN-10004 | PROD-03 | 2026-09-27 19:46 | CUST-054 | Walk-In | Kacyiru | Ikivuguto 500ml | Bottle | 6 | 700 | Walk-In Retail | Cash | Completed | BATCH-20260927-02 | SUP-NYAGATARE-02 |
| TXN-10005 | PROD-03 | 2026-10-13 16:01 | CUST-003 | Monthly Subscriber | Remera | Ikivuguto 500ml | Bottle | 4 | 700 | Home Delivery | Monthly Invoice | Delivered | BATCH-20261013-01 | SUP-KIGALI-01 |

---

### Stage C: Second Normal Form (2NF)
**Rule applied:** Remove partial dependencies on the composite key `(transaction_id, product_id)`—attributes depending solely on `transaction_id` move to `SALES_TRANSACTIONS`, attributes depending solely on `product_id` move to `PRODUCTS`, and attributes depending on the full composite key remain in `TRANSACTION_ITEMS`.

**1. `SALES_TRANSACTIONS_2NF`** *(PK: `transaction_id`)*
| transaction_id (PK) | transaction_date | customer_id | customer_type | sector | channel | payment_method | status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| TXN-10001 | 2026-09-01 14:56 | CUST-068 | Walk-In | Kimironko | Walk-In Retail | Cash | Completed |
| TXN-10002 | 2026-09-05 09:22 | CUST-079 | Walk-In | Kimironko | Walk-In Retail | Cash | Completed |
| TXN-10003 | 2026-09-13 15:12 | CUST-028 | Monthly Subscriber | Kacyiru | Home Delivery | Monthly Invoice | Delivered |
| TXN-10004 | 2026-09-27 19:46 | CUST-054 | Walk-In | Kacyiru | Walk-In Retail | Cash | Completed |
| TXN-10005 | 2026-10-13 16:01 | CUST-003 | Monthly Subscriber | Remera | Home Delivery | Monthly Invoice | Delivered |

**2. `PRODUCTS`** *(PK: `product_id`)*
| product_id (PK) | product_name | unit | unit_price |
| :--- | :--- | :--- | :--- |
| PROD-02 | Fresh Milk 500ml | Bottle | 500 |
| PROD-03 | Ikivuguto 500ml | Bottle | 700 |
| PROD-05 | Dairy Butter 250g | Pack | 2500 |

**3. `TRANSACTION_ITEMS`** *(PK: `transaction_id`, `product_id`; FK: `batch_id`)*
| transaction_id (PK, FK) | product_id (PK, FK) | batch_id (FK) | quantity | unit_price_at_sale |
| :--- | :--- | :--- | :--- | :--- |
| TXN-10001 | PROD-03 | BATCH-20260901-03 | 4 | 700 |
| TXN-10002 | PROD-05 | BATCH-20260905-01 | 1 | 2500 |
| TXN-10003 | PROD-02 | BATCH-20260913-01 | 2 | 500 |
| TXN-10004 | PROD-03 | BATCH-20260927-02 | 6 | 700 |
| TXN-10005 | PROD-03 | BATCH-20261013-01 | 4 | 700 |

---

### Stage D: Third Normal Form (3NF)
**Rule applied:** Remove transitive dependencies—`customer_type` and `sector` depend on `customer_id` (not `transaction_id`), so they move to `CUSTOMERS`, while `supplier_id` and `product_id` for a batch depend on `batch_id`, separating `DAILY_INVENTORY` and `SUPPLIERS` cleanly.

**1. `CUSTOMERS`** *(PK: `customer_id`)*
| customer_id (PK) | customer_type | sector |
| :--- | :--- | :--- |
| CUST-003 | Monthly Subscriber | Remera |
| CUST-028 | Monthly Subscriber | Kacyiru |
| CUST-054 | Walk-In | Kacyiru |
| CUST-068 | Walk-In | Kimironko |
| CUST-079 | Walk-In | Kimironko |

**2. `SALES_TRANSACTIONS`** *(PK: `transaction_id`; FK: `customer_id`)*
| transaction_id (PK) | customer_id (FK) | transaction_date | channel | payment_method | status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| TXN-10001 | CUST-068 | 2026-09-01 14:56 | Walk-In Retail | Cash | Completed |
| TXN-10002 | CUST-079 | 2026-09-05 09:22 | Walk-In Retail | Cash | Completed |
| TXN-10003 | CUST-028 | 2026-09-13 15:12 | Home Delivery | Monthly Invoice | Delivered |
| TXN-10004 | CUST-054 | 2026-09-27 19:46 | Walk-In Retail | Cash | Completed |
| TXN-10005 | CUST-003 | 2026-10-13 16:01 | Home Delivery | Monthly Invoice | Delivered |

**3. `SUPPLIERS`** *(PK: `supplier_id`)*
| supplier_id (PK) | supplier_name | location |
| :--- | :--- | :--- |
| SUP-KIGALI-01 | Kigali Central Dairy Coop | Kigali |
| SUP-NYAGATARE-02 | Nyagatare Fresh Milk Farmers | Nyagatare |
| SUP-RWAMAGANA-03 | Rwamagana Dairy Hub | Rwamagana |

**4. `DAILY_INVENTORY`** *(PK: `batch_id`; FK: `supplier_id`, `product_id`)*
| batch_id (PK) | supplier_id (FK) | product_id (FK) | intake_date |
| :--- | :--- | :--- | :--- |
| BATCH-20260901-03 | SUP-RWAMAGANA-03 | PROD-03 | 2026-09-01 |
| BATCH-20260905-01 | SUP-KIGALI-01 | PROD-05 | 2026-09-05 |
| BATCH-20260913-01 | SUP-KIGALI-01 | PROD-02 | 2026-09-13 |
| BATCH-20260927-02 | SUP-NYAGATARE-02 | PROD-03 | 2026-09-27 |
| BATCH-20261013-01 | SUP-KIGALI-01 | PROD-03 | 2026-10-13 |

*(Plus `PRODUCTS`, `TRANSACTION_ITEMS`, and `SUBSCRIPTIONS` as shown in the 3NF schema.)*

---

## 3. Raw-to-3NF Field Mapping & Phase IV Cleaning Checklist

| Raw CSV Column | Target 3NF Table | Target Column | Phase IV Transformation / Cleaning Rule |
| :--- | :--- | :--- | :--- |
| `transaction_id` | `SALES_TRANSACTIONS` & `TRANSACTION_ITEMS` | `transaction_id` | Deduplicate `11` exact duplicate rows before loading. |
| `transaction_date` | `SALES_TRANSACTIONS` | `transaction_date` | Parse `YYYY-MM-DD HH24:MI` to timestamp; impute or flag `24` missing dates. |
| `customer_id` | `CUSTOMERS` & `SALES_TRANSACTIONS` | `customer_id` | Extract distinct customer records (`CUST-001`..`CUST-085`). |
| `customer_type` | `CUSTOMERS` | `customer_type` | Standardize to `'Walk-In'` or `'Monthly Subscriber'`. |
| `sector` | `CUSTOMERS` | `sector` | Apply `TRIM(INITCAP(sector))` to normalize `16` casing/whitespace variants into 5 clean sectors. |
| `product_id` | `PRODUCTS`, `DAILY_INVENTORY`, `TRANSACTION_ITEMS` | `product_id` | Extract distinct product master rows. |
| `product_name` | `PRODUCTS` | `product_name` | Trim whitespace and map 1:1 to `product_id`. |
| `unit` | `PRODUCTS` | `unit` | Standardize unit labels (`Bottle`, `Pack`, `Liter`). |
| `quantity` | `TRANSACTION_ITEMS` | `quantity` | Convert to integer; filter/reject `18` rows where `quantity <= 0`. |
| `unit_price` | `PRODUCTS` & `TRANSACTION_ITEMS` | `unit_price` / `unit_price_at_sale` | Strip `" RWF"` text and commas from `81` rows; convert to numeric. |
| `total_amount` | *(Dropped — Derived)* | *(Computed via View/Query)* | Dropped from 3NF (`quantity * unit_price_at_sale`) to prevent update anomalies. |
| `channel` | `SALES_TRANSACTIONS` | `channel` | Constrain to `'Walk-In Retail'` or `'Home Delivery'`. |
| `payment_method` | `SALES_TRANSACTIONS` | `payment_method` | Populate `10` missing values (`'Monthly Invoice'` for delivery or `'Cash'`/`'MoMo'`). |
| `status` | `SALES_TRANSACTIONS` | `status` | Standardize status (`'Completed'`, `'Delivered'`, `'Failed'`). |
| `batch_id` | `DAILY_INVENTORY` & `TRANSACTION_ITEMS` | `batch_id` | Derive `intake_date` from batch code (`BATCH-YYYYMMDD-XX`). |
| `supplier_id` | `SUPPLIERS` & `DAILY_INVENTORY` | `supplier_id` | Extract distinct supplier master records. |