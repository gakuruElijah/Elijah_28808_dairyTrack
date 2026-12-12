# dairyTrack — Milk Sales and Home Delivery Management System

## 1. Identity
- **Project Title:** dairyTrack (Milk Sales and Home Delivery Management System)
- **Student Name:** Gakuru Elijah
- **Student ID:** 28808
- **Group:** Group C
- **Course:** INSY 8311 — Database Development with PL/SQL (Academic Year 2026–2027, Semester I)
- **Institution:** Adventist University of Central Africa (AUCA)
- **Pluggable Database (PDB):** `C_28808_ELIJAH_DAIRYTRACK_DB`
- **Schema Owner:** `ELIJAH_ADMIN`

---

## 2. Problem and Objectives

### Problem Statement
Small and medium dairy collection and distribution centers often rely on manual paper ledgers and disconnected spreadsheets to track daily raw milk intake from suppliers, batch quality checks, perishable stock levels, retail shop sales, and recurring home-delivery subscriptions. This leads to frequent stockouts or spoilage, billing discrepancies on recurring deliveries, and a lack of enforceable audit controls over who modifies financial records and when.

### Main Objective
Design, implement, secure, and deploy an end-to-end relational database and PL/SQL application (`dairyTrack`) on Oracle Database 21c that automates inventory tracking, subscription billing, compliance auditing, and live operational monitoring.

### Specific Objectives
1. Model and normalize the dairy operations workflow from Unnormalized Form (UNF) to Third Normal Form (3NF) across 7 core relational entities (`docs/design/`).
2. Provision a dedicated Oracle 21c Pluggable Database (`C_28808_ELIJAH_DAIRYTRACK_DB`), custom tablespaces, and least-privilege user governance (`database/setup/`).
3. Build a repeatable staging, data cleaning, and parent-first ETL loading pipeline (`data/`, `database/`).
4. Centralize core business rules inside Oracle PL/SQL functions, procedures, a cohesive package (`pkg_dairytrack_ops`), bulk operations (`BULK COLLECT` / `FORALL`), and window-function analytics (`plsql/`).
5. Enforce weekday and upcoming-month public holiday DML restrictions using simple and compound triggers paired with autonomous transaction auditing (`AUDIT_LOG`), bind-variable SQL injection defense, and TKPROF performance profiling (`plsql/triggers/`, `trace/`).
6. Deliver a live interactive Next.js web console (`innovation/`) connected directly to `C_28808_ELIJAH_DAIRYTRACK_DB` via `node-oracledb` in Thin Mode.

---

## 3. Data Source
- **Dataset Origin:** Structured dairy collection, supplier intake, customer subscription, and retail/delivery transaction records tailored to local dairy operations in Kigali, Rwanda.
- **License & Usage:** Educational capstone dataset (CC BY 4.0 / Academic Use, INSY 8311).
- **Size & Structure:** Multi-table relational dataset covering suppliers, dairy product SKUs, customer profiles, recurring delivery subscriptions, daily milk intake batches, sales headers, and sales line items.
- **Dataset Card:** See [`data/dataset_card.md`](data/dataset_card.md) for row counts, column profiles, null/duplicate audits, and cleaning transformations.

---

## 4. Business Process (Phase I)
- **Modeling Tool:** `draw.io` (BPMN Swimlane Diagram)
- **Process Flow:** Supplier Milk Intake & Quality Inspection $\rightarrow$ Daily Batch Inventory Registration $\rightarrow$ Shop Counter Sale or Automated Home-Delivery Subscription Dispatch $\rightarrow$ Real-Time Stock Deduction & Billing Calculation $\rightarrow$ Trigger-Based Compliance Check & Autonomous Audit Logging.
- **Published Diagram:** See [`docs/business_process/`](docs/business_process/).

---

## 5. Database Design (Phase II)
The schema is normalized to **3NF** to eliminate update, insertion, and deletion anomalies while preserving strict referential integrity across 7 core tables (`SUPPLIERS`, `PRODUCTS`, `CUSTOMERS`, `SUBSCRIPTIONS`, `DAILY_INVENTORY`, `SALES_TRANSACTIONS`, `TRANSACTION_ITEMS`) plus governance tables (`HOLIDAYS`, `AUDIT_LOG`).

https://github.com/gakuruElijah/Elijah_28808_dairyTrack/blob/57b6822daad3d26e5772ae9c7b1a6a605969cc3c/Phase%204/Design/dairytrack_erd.drawio.png

- **Normalization Proof (UNF $\rightarrow$ 3NF):** [`docs/design/normalization.md`](docs/design/normalization.md)
- **Data Dictionary:** [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md)

---

## 6. Repository Structure

```text
elijah_28808_dairyTrack/
├── README.md
├── data/
│   ├── raw/
│   └── dataset_card.md
├── docs/
│   ├── research/
│   │   └── research_log.md
│   ├── proposal/
│   ├── business_process/
│   ├── design/
│   │   ├── normalization.md
│   │   ├── erd.png
│   │   └── data_dictionary.md
│   ├── pipeline/
│   │   └── data_pipeline.png
│   ├── presentation/
│   │   └── GroupC_28808_Elijah_dairyTrack_presentation.pptx
│   └── phase6_report.pdf
├── database/
│   └── setup/
│       └── 01_create_pdb.sql ... 05_verify.sql
├── plsql/
│   ├── README.md
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   ├── analytics/
│   └── triggers/
├── queries/
├── tests/
├── trace/
│   ├── tx1_single.prf
│   └── tx2_multi.prf
├── innovation/
│   ├── src/
│   ├── package.json
│   ├── .env.example
│   ├── README.md
│   └── screenshots/
└── screenshots/
```

---

## 7. How to Run (Step-by-Step Execution Order)

1. **Provision PDB, Tablespaces, and Admin User (Phase III):**
   Connect as `SYSDBA` and run the setup scripts in order:
   ```sql
   @database/setup/01_create_pdb.sql
   @database/setup/02_tablespaces.sql
   @database/setup/03_admin_user.sql
   @database/setup/04_grants.sql
   @database/setup/05_verify.sql
   ```
2. **Create Core Tables & Load Cleaned Data (Phase IV):**
   Connect to `C_28808_ELIJAH_DAIRYTRACK_DB` as `ELIJAH_ADMIN` and execute the DDL and ETL scripts (`01_create_tables.sql` through `07_load_tables.sql`).
3. **Compile PL/SQL Functions, Procedures, Package & Analytics (Phase V):**
   ```sql
   @plsql/functions/fn_calc_line_total.sql
   @plsql/functions/fn_validate_batch_stock.sql
   @plsql/procedures/prc_record_sale.sql
   @plsql/procedures/prc_update_subscription_qty.sql
   @plsql/procedures/prc_bulk_generate_deliveries.sql
   @plsql/packages/pkg_dairytrack_ops.sql
   @plsql/analytics/window_analytics.sql
   ```
4. **Deploy Phase VI Holidays, Autonomous Auditing, Triggers & Security:**
   ```sql
   @plsql/triggers/01_holidays_audit_and_func.sql
   @plsql/triggers/02_audit_and_triggers.sql
   @plsql/triggers/03_security_and_safe_lookup.sql
   ```
5. **Run Verification Tests & Audit Queries:**
   ```sql
   @tests/01_phase6_tests.sql
   @queries/01_audit_queries.sql
   ```
6. **Launch the Live Next.js Innovation Console (Phase VII):**
   See [`innovation/README.md`](innovation/README.md) for environment setup and `npm run dev`.

---

## 8. PL/SQL, Triggers, Auditing, and Security Summary

- **Functions & Procedures (`plsql/`):**
  - `fn_calc_line_total` & `fn_validate_batch_stock`: Compute line totals and verify available batch stock and quality approval before sale completion.
  - `prc_record_sale`: Validates batch stock, creates `SALES_TRANSACTIONS` and `TRANSACTION_ITEMS` records, and deducts sold quantity from `DAILY_INVENTORY`.
  - `prc_bulk_generate_deliveries`: Uses `BULK COLLECT` and `FORALL` to generate daily home-delivery dispatches for active subscribers.
  - `pkg_dairytrack_ops`: Encapsulates batch restocking, subscription adjustments, and operational reporting.
- **Compliance Triggers & Autonomous Auditing (`plsql/triggers/`):**
  - `fn_is_restricted_day`: Blocks DML on weekdays (Monday–Friday) and on public holidays falling within the upcoming calendar month (`ADD_MONTHS(TRUNC(d, 'MM'), 1)` to `LAST_DAY(...)`).
  - `trg_sales_tx_guard_stmt` (Simple Statement Trigger) & `trg_tx_items_compound` (Compound Trigger): Enforce the restriction window across single-row and multi-row DML without mutating-table (`ORA-04091`) conflicts.
  - `prc_write_audit_log`: Uses `PRAGMA AUTONOMOUS_TRANSACTION` so `DENIED` attempts remain permanently committed in `AUDIT_LOG` even when `RAISE_APPLICATION_ERROR(-20101, ...)` rolls back the attempted DML.
- **Access Control & SQL Injection Defense:**
  - Least-privilege grants block unauthorized users with `ORA-01031`.
  - `prc_safe_find_customer` and all Next.js Route Handlers strictly use Oracle bind variables (`:b_phone`), neutralizing `' OR '1'='1` injection payloads.
- **Performance Profiling (`trace/`):**
  - Extended SQL Trace + `TKPROF` reports (`tx1_single.prf` and `tx2_multi.prf`) documented in [`docs/phase6_report.pdf`](docs/phase6_report.pdf).

---

## 9. Innovation (Phase VII)
- **What It Does:** An interactive web console connected live to `C_28808_ELIJAH_DAIRYTRACK_DB` that displays real-time revenue, subscription, and batch inventory KPIs, submits sales through `prc_record_sale`, tests bind-variable customer lookup (`prc_safe_find_customer`), and monitors `AUDIT_LOG` (`ALLOWED` and `DENIED` events) in real time.
- **Tech Stack:** Next.js (App Router, TypeScript, Tailwind CSS) + `node-oracledb` (Thin Mode).
- **Documentation & Source:** [`innovation/`](innovation/README.md)

---

## 10. Data Pipeline, Challenges, and Future Work

![dairyTrack Data Pipeline](docs/pipeline/data_pipeline.png)

### Data Pipeline Stages (1 to 8)
1. **Data Source (Phases 0, II):** Raw supplier, product, customer, and sales datasets stored in `data/raw/` and profiled in `data/dataset_card.md`.
2. **Quality Check & Design (Phase II):** Null/duplicate resolution, normalization from UNF to 3NF, Crow's-Foot ERD (`erd.png`), and Data Dictionary.
3. **Database Provisioning (Phase III):** Oracle 21c PDB `C_28808_ELIJAH_DAIRYTRACK_DB`, dedicated tablespaces, and `ELIJAH_ADMIN` schema.
4. **Cleaning & Loading (Phase IV):** Staging tables, SQL standardization (`TRIM`, `UPPER`, date/numeric validation), and parent-first FK loading.
5. **Business Logic & Analytics (Phase V):** PL/SQL functions, procedures, `pkg_dairytrack_ops`, bulk processing, and SQL window functions.
6. **Rules, Security & Auditing (Phase VI):** Weekday/holiday restriction triggers, autonomous `AUDIT_LOG`, bind-variable SQLi protection, and TKPROF profiling.
7. **Live Innovation Layer (Phase VII):** Next.js web application connected to Oracle 21c via `node-oracledb` Thin Mode, delegating all business rules to PL/SQL.
8. **Final Results & Decisions (Phase VII):** Live KPIs, enforced weekday/holiday compliance, immutable audit trail, and batch replenishment decisions.

### Challenges Faced and How They Were Solved
- **Persisting Audit Records on Trigger Rollback:** When a trigger raises `RAISE_APPLICATION_ERROR`, standard DML inserts roll back with the failed transaction. Solved by isolating `prc_write_audit_log` with `PRAGMA AUTONOMOUS_TRANSACTION` and an explicit `COMMIT`.
- **Avoiding Mutating-Table Errors (`ORA-04091`):** Multi-row operations on `TRANSACTION_ITEMS` required statement-level rule checks alongside per-row counting. Solved by implementing a compound trigger (`trg_tx_items_compound`) coordinating `BEFORE STATEMENT`, `AFTER EACH ROW`, and `AFTER STATEMENT`.
- **Month-End and Year-End Holiday Rollover:** Checking holidays in the upcoming calendar month across December-to-January transitions was solved using `ADD_MONTHS(TRUNC(p_check_date, 'MM'), 1)` and `LAST_DAY(...)`.
- **SQL Trace Isolation & TKPROF Formatting:** Locating session trace files in `V$DIAG_INFO` and formatting distinct workloads in Windows PowerShell was solved by copying `.trc` snapshots per run and passing positional arguments to `tkprof`.

### Future Work
1. **Automated Scheduled Alerts (`DBMS_SCHEDULER`):** Add nightly jobs to flag batches nearing expiration and automatically notify managers of low-stock thresholds.
2. **Delivery Route Optimization & Mobile Driver View:** Extend subscription generation with zone-based delivery manifests and proof-of-delivery confirmation.
3. **Predictive Demand Forecasting:** Leverage historical seasonal sales trends in Oracle to recommend daily supplier intake volumes.

---

## 11. References (APA Format)
- Coronel, C., & Morris, S. (2022). *Database systems: Design, implementation, & management* (14th ed.). Cengage Learning.
- Feuerstein, S., & Pribyl, B. (2014). *Oracle PL/SQL programming* (6th ed.). O'Reilly Media.
- Oracle Corporation. (2021). *Oracle Database PL/SQL language reference, 21c*. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/
- Oracle Corporation. (2024). *node-oracledb documentation (Thin and Thick modes)*. https://node-oracledb.readthedocs.io/