# Architecture Documentation – dairyTrack Innovation

## System Overview

```
┌─────────────────────────────────────────────────────────────┐
│                        Browser Client                        │
│  (React Components + Tailwind CSS + Lucide Icons)          │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTP/HTTPS
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                    Next.js 14 App Router                     │
│                                                              │
│  ┌────────────────┐          ┌─────────────────────────┐   │
│  │  Pages/        │          │  API Route Handlers     │   │
│  │  Components    │◄─────────┤  (Server-side only)     │   │
│  │  (Client)      │          │  - /api/health          │   │
│  └────────────────┘          │  - /api/rule-status     │   │
│                              │  - /api/overview         │   │
│                              │  - /api/sales            │   │
│                              │  - /api/customers/lookup │   │
│                              │  - /api/audit-log        │   │
│                              └───────────┬──────────────┘   │
│                                          │                   │
└──────────────────────────────────────────┼───────────────────┘
                                           │
                                           ▼
                              ┌────────────────────────┐
                              │  Oracle Connection     │
                              │  Pool (oracledb)       │
                              │  - Thin Mode           │
                              │  - poolMin: 2          │
                              │  - poolMax: 10         │
                              └───────────┬────────────┘
                                          │
                                          ▼
┌─────────────────────────────────────────────────────────────┐
│          Oracle Database 19c/21c (PDB)                      │
│          c_28808_elijah_dairytrack_db                       │
│                                                              │
│  Schema: ELIJAH_ADMIN                                       │
│                                                              │
│  Tables:                                                     │
│  - suppliers, products, customers                           │
│  - subscriptions, daily_inventory                           │
│  - sales_transactions, transaction_items                    │
│  - holidays, audit_log                                      │
│                                                              │
│  PL/SQL Objects:                                            │
│  - fn_is_restricted_day(DATE) → VARCHAR2                   │
│  - fn_calc_line_total(NUMBER, NUMBER) → NUMBER             │
│  - fn_validate_batch_stock(NUMBER, NUMBER) → VARCHAR2      │
│  - prc_record_sale(...) → procedure                        │
│  - prc_safe_find_customer(...) → procedure                 │
│  - prc_write_audit_log(...) → autonomous txn               │
│                                                              │
│  Triggers:                                                   │
│  - trg_sales_tx_guard_stmt (simple)                        │
│  - trg_tx_items_compound (compound)                        │
└─────────────────────────────────────────────────────────────┘
```

## Technology Stack

### Frontend
- **Framework**: Next.js 14 (App Router)
- **Language**: TypeScript 5.5+
- **Styling**: Tailwind CSS 3.4
- **Icons**: Lucide React 0.400
- **UI Pattern**: Server Components + Client Components (use client directive)

### Backend
- **Runtime**: Node.js 20+
- **Framework**: Next.js Route Handlers (no Express/NestJS)
- **Database Driver**: oracledb 6.5+ (thin mode)
- **Connection**: Pool-based (server-only)

### Database
- **DBMS**: Oracle Database 19c/21c
- **Architecture**: Pluggable Database (PDB)
- **Schema**: ELIJAH_ADMIN
- **Features**: PL/SQL, Triggers, Autonomous Transactions

## Directory Structure

```
innovation/
├── src/
│   ├── app/                    # Next.js App Router
│   │   ├── layout.tsx         # Root layout (metadata, HTML wrapper)
│   │   ├── page.tsx           # Home page (main UI)
│   │   ├── globals.css        # Tailwind imports
│   │   └── api/               # API Route Handlers (server-side)
│   │       ├── health/
│   │       │   └── route.ts   # GET /api/health
│   │       ├── rule-status/
│   │       │   └── route.ts   # GET /api/rule-status
│   │       ├── overview/
│   │       │   └── route.ts   # GET /api/overview
│   │       ├── sales/
│   │       │   └── route.ts   # POST /api/sales
│   │       ├── customers/
│   │       │   └── lookup/
│   │       │       └── route.ts # GET /api/customers/lookup
│   │       └── audit-log/
│   │           └── route.ts   # GET /api/audit-log
│   ├── components/            # React Components (client-side)
│   │   ├── RuleBanner.tsx    # Write status indicator
│   │   ├── KPIStrip.tsx      # Revenue/subs/stock cards
│   │   ├── RecordSaleForm.tsx # Sale submission form
│   │   ├── SafeLookup.tsx    # Customer lookup + SQL injection test
│   │   ├── InventoryTable.tsx # Daily inventory table
│   │   ├── RecentSales.tsx   # Recent transactions table
│   │   └── AuditLog.tsx      # Audit log viewer with filters
│   └── lib/
│       └── oracle.ts          # Database connection pool & helpers
├── public/                     # Static assets
├── .env.example               # Environment template (committed)
├── .env.local                 # Actual credentials (gitignored)
├── .gitignore                 # Git exclusions
├── package.json               # Dependencies & scripts
├── tsconfig.json              # TypeScript config
├── tailwind.config.ts         # Tailwind customization
├── postcss.config.mjs         # PostCSS plugins
├── next.config.mjs            # Next.js config (oracledb external)
├── README.md                  # Setup & usage guide
├── QUICKSTART.md              # PowerShell command reference
├── DEPLOYMENT.md              # Production deployment guide
└── ARCHITECTURE.md            # This file
```

## Component Architecture

### Server Components (Default)
- `app/layout.tsx` → Root HTML wrapper
- `app/page.tsx` → Main page (can fetch initial data)

### Client Components (use client)
All components in `src/components/` are marked with `"use client"` for interactivity:
- State management (`useState`)
- Effect hooks (`useEffect`)
- Event handlers (`onClick`, `onSubmit`)

### API Route Handlers (Server-Only)
- Execute database queries
- Call PL/SQL procedures/functions
- Return JSON responses
- Handle errors with clean messages

## Data Flow

### 1. Rule Status Check

```
Browser → GET /api/rule-status
         ↓
Route Handler → SELECT fn_is_restricted_day(SYSDATE) FROM DUAL
              ↓
Oracle → Returns 'ALLOWED_DAY' | 'WEEKDAY' | 'UPCOMING_MONTH_HOLIDAY'
       ↓
Route Handler → { status, allowed: boolean }
              ↓
Browser → RuleBanner component displays result
```

### 2. Record Sale Flow

```
Browser → POST /api/sales { channel, paymentMethod, batchId, quantity, unitPrice }
         ↓
Route Handler → Validate input
              ↓
              Call prc_record_sale with bind variables
              ↓
Oracle → Check fn_validate_batch_stock
       → Check triggers (trg_sales_tx_guard_stmt)
       → If weekday/holiday → RAISE_APPLICATION_ERROR(-20101, ...)
       → Else → INSERT sales_transactions, transaction_items
              ↓
Route Handler → Success: { transactionId, lineTotal, batchId, statusMsg }
              → Error: HTTP 409 { message: "Operation INSERT on..." }
              ↓
Browser → RecordSaleForm displays success box or error alert
```

### 3. Safe Customer Lookup

```
Browser → GET /api/customers/lookup?phone=' OR '1'='1
         ↓
Route Handler → Call prc_safe_find_customer(:p_phone, :p_full_name, :p_cust_type)
              ↓
Oracle → EXECUTE IMMEDIATE 'SELECT ... WHERE phone = :b_phone' USING p_phone
       → Bind variable treats input as DATA, not SQL
       → No results for injection string
              ↓
Route Handler → HTTP 404 { message: "No customer found..." }
              ↓
Browser → SafeLookup displays error (SQL injection prevented)
```

### 4. Audit Log Query

```
Browser → GET /api/audit-log?status=DENIED
         ↓
Route Handler → SELECT * FROM audit_log WHERE status = :status ORDER BY audit_id DESC
              ↓
Oracle → Returns rows with bind parameter
       ↓
Route Handler → { logs: [...] }
              ↓
Browser → AuditLog table component renders data
```

## Security Architecture

### 1. SQL Injection Prevention
- **Never** concatenate user input into SQL strings
- **Always** use bind variables via `oracledb` binds
- Example:
  ```typescript
  // ❌ UNSAFE
  const sql = `SELECT * FROM customers WHERE phone = '${userInput}'`;
  
  // ✅ SAFE
  const sql = `SELECT * FROM customers WHERE phone = :phone`;
  executeQuery(sql, { phone: userInput });
  ```

### 2. Environment Variables
- Credentials in `.env.local` (gitignored)
- Never hardcode passwords in source code
- Production uses secure secret management

### 3. Database Triggers
- `trg_sales_tx_guard_stmt` → Blocks weekday/holiday writes
- `trg_tx_items_compound` → Logs all attempts (ALLOWED/DENIED)
- Autonomous transaction for audit log (persists even on rollback)

### 4. Least Privilege
- Application connects as `ELIJAH_ADMIN`
- Only required grants (SELECT, INSERT, UPDATE, EXECUTE)
- No DROP, TRUNCATE, or DDL permissions

### 5. Input Validation
- TypeScript type checking
- Next.js request validation
- Oracle CHECK constraints
- PL/SQL custom validations (e.g., `fn_validate_batch_stock`)

## Performance Considerations

### 1. Connection Pooling
```typescript
poolMin: 2,     // Minimum connections always open
poolMax: 10,    // Maximum concurrent connections
poolIncrement: 1 // Grow by 1 when pool exhausted
```

### 2. Query Optimization
- Use indexes on `PRIMARY KEY`, `UNIQUE` constraints
- `FETCH FIRST n ROWS ONLY` for pagination
- Avoid `SELECT *` in production (specify columns)

### 3. Caching Strategy
- Server Components cache by default (Next.js)
- API routes can use `revalidate` for time-based cache
- Client-side state prevents redundant API calls

### 4. Database Partitioning (Future)
- Partition `sales_transactions` by month
- Partition `audit_log` by quarter
- Archive old data to separate tablespace

## Error Handling

### 1. Oracle Errors
```typescript
export function cleanOracleError(error: any): string {
  const message = error?.message || String(error);
  const match = message.match(/ORA-\d+:\s*(.+)/);
  return match ? match[1].trim() : message;
}
```

### 2. HTTP Status Codes
- `200` → Success
- `400` → Bad request (missing fields)
- `404` → Not found (customer lookup)
- `409` → Conflict (business rule violation)
- `500` → Server error (database connection)

### 3. User-Friendly Messages
- Strip `ORA-20101:` prefixes
- Display clean PL/SQL messages
- Show context-specific guidance

## Scalability Path

### Phase 1 (Current)
- Single Next.js instance
- Oracle connection pool
- Up to ~100 concurrent users

### Phase 2 (Horizontal Scaling)
- Multiple Next.js instances behind load balancer
- Shared Oracle RAC or read replicas
- Up to ~1,000 concurrent users

### Phase 3 (Advanced)
- Kubernetes deployment
- Redis cache layer
- CDN for static assets
- Up to ~10,000 concurrent users

## Development Workflow

```powershell
# 1. Clone/pull repository
git pull origin main

# 2. Install dependencies
npm install

# 3. Configure environment
Copy-Item .env.example .env.local
# Edit .env.local with credentials

# 4. Start dev server
npm run dev

# 5. Make changes
# Edit files in src/

# 6. Test locally
# Browse http://localhost:3000

# 7. Build for production
npm run build

# 8. Commit changes
git add .
git commit -m "feature: description"
git push origin main
```

## Testing Strategy

### 1. Manual Testing
- UI interaction (forms, tables, filters)
- API endpoints (curl/Postman)
- Database triggers (attempt weekday writes)

### 2. Integration Testing (Future)
- Jest + React Testing Library
- API route tests with mock database
- End-to-end tests with Playwright

### 3. Database Testing
- SQL*Plus scripts for trigger verification
- Sample data insertion
- Audit log validation

## Documentation Standards

### Code Comments
```typescript
// Brief description of what the function does
export async function executeQuery<T>(sql: string, binds: any = {}): Promise<T[]> {
  // Implementation details if complex
}
```

### API Documentation
Each route includes:
- HTTP method
- Parameters
- Response format
- Error cases

### Database Documentation
- Data dictionary in Phase 4
- ERD diagram
- Trigger/function descriptions

---

**Architecture v1.0** – Phase VII Innovation  
Author: Gakuru Elijah (28808)  
Last Updated: December 2026
