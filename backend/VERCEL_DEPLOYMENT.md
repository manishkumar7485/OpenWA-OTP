# OpenWA-OTP backend deployment

## Vercel project settings
- Root Directory: `backend` (the folder containing this package.json and vercel.json)
- Framework Preset: Other
- Install Command: `npm install`
- Build Command: leave empty
- Output Directory: leave empty
- Node.js: 20.x or newer

## Environment variables
Set `NODE_ENV=production`, `ADMIN_PASSWORD`, `JWT_SECRET` (at least 16 characters), and `ALLOWED_ORIGINS` with the exact frontend origin(s). Set `PUBLIC_BASE_URL` to this backend deployment URL if absolute URLs are returned.

## Important WhatsApp architecture
This Vercel deployment intentionally does not import the Baileys runtime. It serves the dashboard and stateless/admin APIs. WhatsApp sender pairing and OTP sending return HTTP 503 on Vercel because serverless functions cannot reliably maintain the persistent Baileys socket. Run `server.js` on an always-on Windows server/VPS for the WhatsApp gateway. Point the frontend to that gateway if OTP sending is required.

## Persistence
The JSON store and JWT fallback secret use `/tmp/openwa-otp` on Vercel. This is temporary and instance-local. It is not durable production storage. Use a managed database for app records, keys, logs, OTPs and settings; configure a stable `JWT_SECRET` in Vercel.

## Test
- `GET /`
- `GET /health`
- `GET /api/health`
- `GET /api/admin/auth/status`
