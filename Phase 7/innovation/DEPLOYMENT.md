# Deployment Guide – dairyTrack Innovation

## Production Checklist

### 1. Environment Variables

Ensure `.env.local` (or production environment) has:

```env
ORACLE_USER=ELIJAH_ADMIN
ORACLE_PASSWORD=<secure_password>
ORACLE_CONNECT_STRING=<production_host>:1521/<pdb_name>
```

**Security Notes:**
- Never commit `.env.local` to git
- Use environment variable management (AWS Secrets Manager, Azure Key Vault, etc.) in production
- Rotate passwords regularly

### 2. Database Preparation

```sql
-- Verify PDB is open
ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SELECT name, open_mode FROM v$pdbs;

-- Verify all objects are compiled
SELECT object_type, object_name, status 
FROM user_objects 
WHERE status != 'VALID';

-- Verify triggers are enabled
SELECT trigger_name, status 
FROM user_triggers 
WHERE trigger_name LIKE 'TRG_%';

-- Seed holidays if needed
SELECT COUNT(*) FROM holidays;

-- Check audit log table
SELECT COUNT(*) FROM audit_log;
```

### 3. Build Application

```powershell
# Install production dependencies only
npm ci --production

# Build Next.js application
npm run build

# Verify build
Test-Path .next
```

### 4. Network & Firewall

- Oracle Database: Port `1521` accessible from app server
- Web Application: Port `3000` (or custom port)
- Configure firewall rules for secure access
- Use HTTPS in production (consider nginx/Apache reverse proxy)

### 5. Performance Optimization

**Oracle Connection Pool:**
```typescript
// Adjust in src/lib/oracle.ts based on load
poolMin: 5,
poolMax: 50,
poolIncrement: 5,
```

**Next.js Optimizations:**
- Enable compression
- Configure caching headers
- Use CDN for static assets

### 6. Monitoring

**Application Logs:**
```powershell
# View Next.js logs
npm start > app.log 2>&1
```

**Database Monitoring:**
```sql
-- Active sessions
SELECT username, program, status 
FROM v$session 
WHERE username = 'ELIJAH_ADMIN';

-- Connection pool stats (from app perspective)
SELECT * FROM v$resource_limit WHERE resource_name LIKE '%processes%';
```

### 7. Health Checks

Configure automated health checks:
- **Endpoint**: `GET /api/health`
- **Expected**: `{"ok": true, "pdb": "..."}`
- **Frequency**: Every 60 seconds
- **Timeout**: 10 seconds

### 8. Backup & Recovery

**Database:**
- Regular RMAN backups
- Archive log mode enabled
- Test restore procedures

**Application:**
- Git repository backup
- Node modules documented in `package.json`
- Environment configuration documented

### 9. Security Hardening

**Database:**
- Principle of least privilege (grant only required permissions)
- Connection encryption (TLS/SSL)
- Regular security patches

**Application:**
- Keep dependencies updated: `npm audit fix`
- Rate limiting on API routes
- Input validation (already using bind variables)

### 10. Scaling Considerations

**Horizontal Scaling:**
- Next.js supports multiple instances
- Shared Oracle connection pool
- Load balancer distribution

**Vertical Scaling:**
- Increase Oracle connection pool size
- More memory/CPU for Node.js process

## Production Start

### Option A: Direct Node.js

```powershell
$env:NODE_ENV="production"
npm start
```

### Option B: PM2 Process Manager

```powershell
npm install -g pm2

# Start with PM2
pm2 start npm --name "dairytrack-innovation" -- start

# View logs
pm2 logs dairytrack-innovation

# Monitor
pm2 monit

# Auto-restart on reboot
pm2 startup
pm2 save
```

### Option C: Windows Service

```powershell
# Using NSSM (Non-Sucking Service Manager)
nssm install DairyTrackInnovation "C:\Program Files\nodejs\node.exe"
nssm set DairyTrackInnovation AppDirectory "d:\Auca\PLSQL\Elijah_28808_dairyTrack\innovation"
nssm set DairyTrackInnovation AppParameters ".next\server.js"
nssm start DairyTrackInnovation
```

## Reverse Proxy (Optional)

### Nginx Configuration

```nginx
server {
    listen 80;
    server_name dairytrack.example.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

## Troubleshooting Production Issues

### High Memory Usage

```powershell
# Increase Node.js memory limit
$env:NODE_OPTIONS="--max-old-space-size=4096"
npm start
```

### Oracle Connection Exhaustion

```sql
-- Check active connections
SELECT COUNT(*) FROM v$session WHERE username = 'ELIJAH_ADMIN';

-- Kill hanging sessions if needed
ALTER SYSTEM KILL SESSION 'sid,serial#';
```

### Next.js Build Failures

```powershell
# Clear cache and rebuild
Remove-Item -Recurse -Force .next
npm run build
```

## Post-Deployment Verification

```powershell
# Health check
curl http://your-domain/api/health

# Rule status
curl http://your-domain/api/rule-status

# Overview data
curl http://your-domain/api/overview
```

---

**Production Deployment Complete!** 🚀

For support: Contact Gakuru Elijah (Student ID: 28808)
