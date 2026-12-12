# dairyTrack — Phase VII Live Web Console (`innovation/`)

## 1. Overview
This Next.js web application provides an interactive operational and compliance console connected directly to the live Oracle 21c Pluggable Database **`C_28808_ELIJAH_DAIRYTRACK_DB`** (`ELIJAH_ADMIN`).

All business rules, inventory deductions, weekday/upcoming-holiday restrictions, and audit logging remain centralized inside Oracle PL/SQL procedures and triggers. The web application acts strictly as a thin client executing parameterized queries and stored procedure calls.

## 2. Technology Stack & Versions
- **Framework:** Next.js 15+ (App Router, TypeScript, Tailwind CSS)
- **Database Driver:** `oracledb` 6+ (Thin Mode — no Oracle Instant Client required)
- **Runtime:** Node.js 20+
- **Target Database:** Oracle Database 21c (`localhost:1521/c_28808_elijah_dairytrack_db`)

## 3. Security & Architecture Rules
- **PL/SQL-First Governance:** Sales creation calls `ELIJAH_ADMIN.prc_record_sale`; customer lookup calls `ELIJAH_ADMIN.prc_safe_find_customer`.
- **Live Trigger Enforcement:** Attempting to record a sale on a restricted weekday (Monday–Friday) or upcoming-month public holiday triggers `ORA-20101` inside Oracle, surfaces the exact PL/SQL message in the UI, and writes a `DENIED` row to `AUDIT_LOG`.
- **Bind Variables Only:** All SQL queries and PL/SQL calls use bind variables; no user input is concatenated into SQL strings.
- **No Committed Secrets:** Connection credentials are loaded from `.env.local` (git-ignored).

## 4. Setup & How to Run

1. **Navigate to the `innovation/` folder and install dependencies:**
   ```powershell
   cd innovation
   npm install
   ```

2. **Create `.env.local` from `.env.example`:**
   ```powershell
   Copy-Item .env.example .env.local
   ```
   Update `.env.local` with your local Oracle credentials (never commit `.env.local`):
   ```env
   ORACLE_USER=ELIJAH_ADMIN
   ORACLE_PASSWORD=<your_password>
   ORACLE_CONNECT_STRING=localhost:1521/c_28808_elijah_dairytrack_db
   ```

3. **Start the development server:**
   ```powershell
   npm run dev
   ```

4. **Open in browser:**
   Navigate to `http://localhost:3000`.

## 5. Live Demonstration Flow
1. **Overview & KPIs:** Verify live connection to `C_28808_ELIJAH_DAIRYTRACK_DB`, active rule status banner, revenue KPIs, `DAILY_INVENTORY` batches, and recent `SALES_TRANSACTIONS`.
2. **Record Sale (`prc_record_sale`):** Submit a sale (`SHOP` or `HOME_DELIVERY`, optional `batch_id`, `quantity`, `unit_price`). On weekends/non-restricted days, the sale commits and logs `ALLOWED`; on weekdays/holidays, Oracle blocks it with `ORA-20101` and logs `DENIED`.
3. **Safe Customer Lookup (`prc_safe_find_customer`):** Enter a normal phone number or click **Test SQL Injection** (`' OR '1'='1`) to verify bind-variable parameterization returns zero unauthorized records.
4. **Audit Log (`AUDIT_LOG`):** Filter by `ALL`, `ALLOWED`, and `DENIED` and click **Refresh** to inspect real-time audit entries captured by Oracle triggers.