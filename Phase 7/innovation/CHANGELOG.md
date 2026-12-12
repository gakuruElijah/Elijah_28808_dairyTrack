# Changelog

All notable changes to dairyTrack Innovation will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-12

### Added
- Initial release of dairyTrack Innovation Phase VII
- Next.js 14 App Router with TypeScript
- Oracle Database integration via oracledb thin mode
- Rule-based write protection (weekday/holiday blocking)
- KPI dashboard (revenue, subscriptions, stock)
- Sale recording form with PL/SQL procedure integration
- Safe customer lookup with SQL injection prevention demo
- Daily inventory table viewer
- Recent sales transactions viewer
- Audit log viewer with filtering (ALL/ALLOWED/DENIED)
- Minimalist monochrome UI (black/white/slate palette)
- Lucide React icons throughout
- Connection pool management
- Clean error message handling
- API health check endpoint
- Comprehensive documentation (README, QUICKSTART, DEPLOYMENT, ARCHITECTURE)

### Database Integration
- `fn_is_restricted_day(DATE)` → Rule status checking
- `fn_calc_line_total(NUMBER, NUMBER)` → Price calculation
- `fn_validate_batch_stock(NUMBER, NUMBER)` → Stock validation
- `prc_record_sale(...)` → Transaction recording with OUT params
- `prc_safe_find_customer(...)` → Parameterized customer lookup
- `prc_write_audit_log(...)` → Autonomous audit logging
- `trg_sales_tx_guard_stmt` → Simple trigger blocking weekday writes
- `trg_tx_items_compound` → Compound trigger with logging

### API Routes
- `GET /api/health` → Database connection verification
- `GET /api/rule-status` → Write operation status
- `GET /api/overview` → KPIs + inventory + recent sales
- `POST /api/sales` → Record sale transaction
- `GET /api/customers/lookup` → Safe customer search
- `GET /api/audit-log` → Filtered audit log query

### Components
- `RuleBanner` → Write status indicator
- `KPIStrip` → Three-card metrics display
- `RecordSaleForm` → Interactive sale submission
- `SafeLookup` → Customer search with injection test
- `InventoryTable` → Daily inventory grid
- `RecentSales` → Transaction history table
- `AuditLog` → Filterable audit viewer with refresh

### Security
- Bind variable usage for all queries
- SQL injection prevention demonstrated
- Environment-based credential management
- No hardcoded passwords
- Clean error messages (strip ORA- codes)

### Documentation
- README.md → Setup and usage guide
- QUICKSTART.md → PowerShell command reference
- DEPLOYMENT.md → Production deployment guide
- ARCHITECTURE.md → Technical architecture documentation
- CONTRIBUTING.md → Development guidelines
- CHANGELOG.md → This file
- LICENSE → MIT License

### Configuration
- TypeScript 5.5+ strict mode
- Tailwind CSS 3.4 with custom palette
- Next.js external package config for oracledb
- PostCSS with autoprefixer
- ESLint with Next.js rules

## [Unreleased]

### Planned
- Jest unit tests for API routes
- React Testing Library component tests
- End-to-end tests with Playwright
- Performance monitoring dashboard
- Redis caching layer
- WebSocket for real-time updates
- Advanced filtering and sorting
- Export functionality (CSV/Excel)
- Multi-language support (EN/FR)
- Mobile-optimized PWA version

---

**Author**: Gakuru Elijah  
**Student ID**: 28808  
**Group**: C  
**Project**: dairyTrack – Phase VII Innovation
