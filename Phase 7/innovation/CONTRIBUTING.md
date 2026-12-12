# Contributing to dairyTrack Innovation

## Development Setup

1. Fork the repository (if working on a team)
2. Clone your fork:
   ```powershell
   git clone <your-fork-url>
   cd innovation
   ```

3. Install dependencies:
   ```powershell
   npm install
   ```

4. Create `.env.local` from `.env.example`:
   ```powershell
   Copy-Item .env.example .env.local
   ```

5. Start development server:
   ```powershell
   npm run dev
   ```

## Code Style

### TypeScript
- Use TypeScript for all new files
- Enable strict mode
- Define proper types (avoid `any`)
- Use interfaces for data shapes

### React Components
- Use functional components with hooks
- Mark interactive components with `"use client"`
- Keep components focused (single responsibility)
- Extract reusable logic into custom hooks

### CSS/Tailwind
- Use Tailwind utility classes
- Follow existing color palette (black/white/slate)
- Keep responsive design (mobile-first)
- No inline styles

### Naming Conventions
- **Files**: PascalCase for components (`RuleBanner.tsx`), kebab-case for routes (`rule-status`)
- **Variables**: camelCase (`totalRevenue`)
- **Constants**: UPPER_SNAKE_CASE (`ORACLE_USER`)
- **Types/Interfaces**: PascalCase (`KPI`, `AuditEntry`)

## Git Workflow

### Branch Naming
- `feature/description` → New features
- `fix/description` → Bug fixes
- `docs/description` → Documentation updates
- `refactor/description` → Code refactoring

### Commit Messages
Follow conventional commits:
```
feat: add customer search filter
fix: resolve connection pool leak
docs: update deployment guide
refactor: extract oracle helpers
```

### Pull Request Process
1. Create feature branch from `main`
2. Make changes with descriptive commits
3. Test locally (run `npm run build`)
4. Push and create PR with description
5. Wait for review/approval

## Testing Guidelines

### Manual Testing Checklist
- [ ] Test on latest Chrome/Edge/Firefox
- [ ] Test responsive layout (mobile/tablet/desktop)
- [ ] Verify API endpoints return correct data
- [ ] Test error scenarios (invalid input, DB errors)
- [ ] Check accessibility (keyboard navigation)

### Database Testing
- [ ] Verify triggers fire correctly
- [ ] Check audit log entries
- [ ] Test on weekday vs weekend
- [ ] Validate SQL injection prevention

## Documentation

When adding new features:
1. Update `README.md` if setup changes
2. Document new API routes in code comments
3. Update `ARCHITECTURE.md` for structural changes
4. Add examples in `QUICKSTART.md` if relevant

## Security Guidelines

### Database Security
- Always use bind variables (never string concatenation)
- Never log sensitive data (passwords, tokens)
- Use least-privilege database accounts
- Validate input before database calls

### Environment Variables
- Never commit `.env.local`
- Use `.env.example` as template
- Document all required variables
- Rotate credentials regularly

### Code Security
- Keep dependencies updated (`npm audit`)
- Sanitize user inputs
- Use HTTPS in production
- Implement rate limiting for APIs

## Performance Best Practices

### Database
- Use connection pooling
- Limit result sets (FETCH FIRST n ROWS)
- Create indexes for frequent queries
- Monitor slow queries

### Frontend
- Lazy load components when possible
- Optimize images (next/image)
- Minimize client-side state
- Use React.memo for expensive renders

### API Routes
- Cache responses when appropriate
- Use streaming for large datasets
- Implement pagination
- Monitor response times

## Questions?

For questions or clarifications:
- Open an issue on the repository
- Contact: Gakuru Elijah (Student ID: 28808)
- Email: [your-email]@students.auca.ac.rw

---

Thank you for contributing to dairyTrack Innovation! 🚀
