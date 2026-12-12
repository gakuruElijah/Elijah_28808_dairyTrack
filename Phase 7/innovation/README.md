# dairyTrack Innovation – Phase VII

A clean, minimalist Next.js web application demonstrating the live Oracle Database for the **C_28808_ELIJAH_DAIRYTRACK_DB** capstone project.

## Stack

- **Next.js 14** (App Router + TypeScript)
- **Tailwind CSS** (monochrome black/white/slate palette)
- **Lucide Icons**
- **oracledb** (thin mode, no thick client required)
- **Oracle Database** (PDB: `c_28808_elijah_dairytrack_db`, schema: `ELIJAH_ADMIN`)

## Features

1. **Rule Status Banner** – Shows whether write operations are allowed or blocked (weekdays/holidays).
2. **KPI Strip** – Total completed revenue, active subscriptions, available batch stock.
3. **Record Sale Form** – Calls `prc_record_sale` with bind variables; displays transaction details or clean PL/SQL error messages.
4. **Safe Customer Lookup** – Calls `prc_safe_find_customer` using bind variables to prevent SQL injection.
5. **Inventory & Recent Sales Tables** – Live data from `DAILY_INVENTORY` and `SALES_TRANSACTIONS`.
6. **Audit Log** – Live table of `AUDIT_LOG` with `ALL` / `ALLOWED` / `DENIED` filters.

## Setup

### 1. Install Dependencies

```powershell
cd innovation
npm install
```

### 2. Configure Environment

Copy `.env.example` to `.env.local` and update with your Oracle credentials:

```powershell
Copy-Item .env.example .env.local
```

Edit `.env.local`:

```
ORACLE_USER=ELIJAH_ADMIN
ORACLE_PASSWORD=<your_password>
ORACLE_CONNECT_STRING=localhost:1521/c_28808_elijah_dairytrack_db
```

Replace `<your_password>` with your actual password (e.g., `Elijah#28808`).

### 3. Run Development Server

```powershell
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

## Live Demo Walkthrough

### Health Check

Navigate to [http://localhost:3000/api/health](http://localhost:3000/api/health) to verify the Oracle connection:

```json
{
  "ok": true,
  "pdb": "C_28808_ELIJAH_DAIRYTRACK_DB"
}
```

### Rule Status

The top banner shows the current write-operation status:

- **Allowed** (weekend/non-holiday) → white banner with checkmark
- **Blocked** (weekday/upcoming-month holiday) → black banner with alert icon and reason

### Record Sale

1. Fill the form with:
   - **Channel**: `SHOP` or `HOME_DELIVERY`
   - **Payment Method**: `CASH`, `MOBILE_MONEY`, or `CARD`
   - **Batch ID**: Optional (integer)
   - **Quantity**: e.g., `10`
   - **Unit Price**: e.g., `1500`

2. Click **Record Sale**:
   - **Success** → shows transaction ID, line total, batch ID, and status message
   - **Blocked** → shows clean PL/SQL error (e.g., "Operation INSERT on SALES_TRANSACTIONS is not allowed on weekdays...")

### Safe Customer Lookup

1. Enter a valid phone number (e.g., from your `CUSTOMERS` table).
2. Click **Lookup** → shows customer name and type.
3. Click **Test SQL Injection** → auto-fills `' OR '1'='1` → safely returns "No customer found" (not a list of all customers).

### Audit Log

- Filter by `ALL`, `ALLOWED`, or `DENIED`.
- Click **Refresh** to reload.
- Each row shows audit ID, DB user, event timestamp, table name, operation, status, and reason.

## Project Structure

```
innovation/
├── package.json
├── tsconfig.json
├── tailwind.config.ts
├── postcss.config.mjs
├── next.config.mjs
├── .env.example
├── .gitignore
├── README.md
├── src/
│   ├── app/
│   │   ├── layout.tsx
│   │   ├── page.tsx
│   │   ├── globals.css
│   │   └── api/
│   │       ├── health/route.ts
│   │       ├── rule-status/route.ts
│   │       ├── overview/route.ts
│   │       ├── audit-log/route.ts
│   │       ├── sales/route.ts
│   │       └── customers/lookup/route.ts
│   ├── components/
│   │   ├── RuleBanner.tsx
│   │   ├── KPIStrip.tsx
│   │   ├── RecordSaleForm.tsx
│   │   ├── SafeLookup.tsx
│   │   ├── InventoryTable.tsx
│   │   ├── RecentSales.tsx
│   │   └── AuditLog.tsx
│   └── lib/
│       └── oracle.ts
```

## Notes

- **No ORM**: Raw SQL with bind variables for security.
- **No Auth**: This is a demo MVP.
- **No Docker**: Local Oracle setup assumed.
- **No Backend Server**: Next.js Route Handlers (API routes) only.
- **Thin Mode**: `oracledb` runs in thin mode (no Instant Client required).

## Testing Against Oracle

Ensure your Oracle Database is running and the PDB `c_28808_elijah_dairytrack_db` is open:

```sql
ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb FROM DUAL;
```

Seed data should exist in `SUPPLIERS`, `PRODUCTS`, `CUSTOMERS`, `SUBSCRIPTIONS`, `DAILY_INVENTORY`, `SALES_TRANSACTIONS`, `TRANSACTION_ITEMS`, `HOLIDAYS`, and `AUDIT_LOG`.

---

**Author**: Gakuru Elijah  
**Student ID**: 28808  
**Group**: C  
**Project**: dairyTrack – Phase VII Innovation
