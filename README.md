# secure-nginx-proxy

A hardened Nginx reverse proxy with TLS, OWASP security headers, rate limiting, and Docker container security best practices.

## Architecture

```
Internet
   │ HTTPS :443 / HTTP :80 (→301)
   ▼
┌──────────────┐
│  nginx:alpine │  non-root · read-only FS · seccomp · no-new-privileges
│  (reverse    │
│   proxy)     │
└──────┬───────┘
       │ http://backend:3000
       ▼
┌──────────────┐
│ node:20-alpine│  upstream backend stub
└──────────────┘
```

## Security Headers

| Header | Value | Protection |
|---|---|---|
| `Strict-Transport-Security` | max-age=63072000; includeSubDomains; preload | Force HTTPS, MITM |
| `X-Frame-Options` | SAMEORIGIN | Clickjacking |
| `X-Content-Type-Options` | nosniff | MIME sniffing |
| `X-XSS-Protection` | 1; mode=block | Reflected XSS (legacy) |
| `Referrer-Policy` | strict-origin-when-cross-origin | Info disclosure |
| `Content-Security-Policy` | default-src 'self'; … | XSS, injection |
| `Permissions-Policy` | camera=(), microphone=(), … | Feature abuse |

## Threat Model

| Threat | Mitigation |
|---|---|
| MITM / downgrade | TLS 1.2/1.3 only, HSTS preload, strong ciphers |
| Clickjacking | `X-Frame-Options: SAMEORIGIN` + CSP `frame-ancestors 'none'` |
| DoS / flood | `limit_req` (10r/s burst 20), `limit_conn` (20 conns), timeouts |
| Info disclosure | `server_tokens off`, `X-Powered-By` hidden |
| Container breakout | non-root user, read-only FS, cap_drop ALL, seccomp, no-new-privileges |

## Quick Start

```bash
# Generate TLS certificate
bash certs/generate.sh

# Build and run
docker compose up --build -d

# Verify
curl -sk https://localhost/
```

## Test Checklist

- [ ] `bash scripts/check-headers.sh` — verify OWASP headers
- [ ] `make scan` — Trivy CVE scan (requires trivy installed)
- [ ] `bash scripts/bench.sh` — Docker Bench Security audit
- [ ] `curl -sk -I https://localhost/` — check TLS + headers
- [ ] `docker exec nginx whoami` — should return `appuser`
- [ ] `docker inspect nginx --format '{{.HostConfig.ReadonlyRootfs}}'` — should return `true`
