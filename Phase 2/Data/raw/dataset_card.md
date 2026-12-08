# Dataset Card: `dairyTrack_raw_dataset.csv`

## 1. Dataset Overview
* **File Name:** `dairyTrack_raw_dataset.csv`
* **Location (Immutable Raw Copy):** `data/raw/dairyTrack_raw_dataset.csv` (stored as generated; never modified in place)
* **Source & License:** Synthetically constructed retail and home-delivery transaction log modeled on Rwanda neighborhood dairy shop operations (`dairyTrack`) for academic educational use in **INSY 8311** at AUCA.
* **Format:** CSV (Comma-Separated Values, UTF-8)
* **Size & Record Count:** 565 data records (plus 1 header row = 566 lines total), exceeding the minimum 500-record requirement.
* **Date Collected / Generated:** November 2026 (covering transaction timestamps from `2026-09-01` through `2026-10-30`).
* **What One Record Represents:** A single dairy transaction or doorstep home-delivery log entry (either a counter walk-in purchase or a monthly subscriber delivery attempt), capturing transaction metadata, anonymized customer info, product details, quantity, pricing/amount, sales channel, payment method, fulfillment status, inventory batch ID, and supplier ID.
* **Anonymization & Privacy:** No real personal names, phone numbers, email addresses, or national ID numbers are present; customers are identified solely by anonymized codes (`CUST-001` through `CUST-085`).

## 2. Schema / Columns in Raw File (16 Columns)
* `transaction_id`: Transaction identifier (e.g., `TXN-10001`).
* `transaction_date`: Date and time of the transaction (`YYYY-MM-DD HH:MM`).
* `customer_id`: Anonymized customer identifier (`CUST-001` to `CUST-085`).
* `customer_type`: Customer classification (`Walk-In` or `Monthly Subscriber`).
* `sector`: Kigali sector name (raw text with casing/whitespace variations).
* `product_id`: Dairy product identifier (`PROD-01` to `PROD-05`).
* `product_name`: Product name and pack size (e.g., `Fresh Milk 1L`, `Ikivuguto 500ml`, `Dairy Butter 250g`).
* `unit`: Unit of measurement (`Liter`, `Bottle`, `Cup`, `Pack`).
* `quantity`: Quantity of items in the record.
* `unit_price`: Unit price in RWF (sometimes stored with `" RWF"` suffix).
* `total_amount`: Total line amount in RWF (sometimes stored with `" RWF"` suffix).
* `channel`: Sales channel (`Walk-In Retail` or `Home Delivery`).
* `payment_method`: Payment type (`Cash`, `MoMo`, or `Monthly Invoice`).
* `status`: Transaction/delivery status (`Completed`, `Delivered`, `Missed`, `Cancelled`).
* `batch_id`: Daily incoming stock batch code (`BATCH-YYYYMMDD-XX`).
* `supplier_id`: Dairy supplier identifier (`SUP-KIGALI-01`, `SUP-NYAGATARE-02`, `SUP-RWAMAGANA-03`).

## 3. Data Quality Audit Results (Unfixed — For Phase IV Cleaning)
No values in `data/raw/dairyTrack_raw_dataset.csv` have been altered; all issues below are preserved for cleaning in Phase IV:
* **Missing `transaction_date` values:** `24` rows
* **Exact duplicate rows:** `11` rows
* **Prices/amounts stored with text (`" RWF"`):** `81` rows (`unit_price` and/or `total_amount`)
* **Non-positive quantities (`0` or `-1`):** `18` rows
* **Missing `payment_method` values:** `10` rows
* **Inconsistent sector casing/whitespace variants:** `16` distinct raw strings across 5 sectors (`Kimironko`, `Kacyiru`, `Remera`, `Nyarugenge`, `Gisozi`)