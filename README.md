# OpenWA-OTP — Separate Frontend and Backend

This project is split into two independently deployable applications.

## Structure

- `frontend/`: React + Vite dashboard. Deploy this folder to Vercel.
- `backend/`: Express API and WhatsApp/Baileys gateway. Run this on an always-on Windows server or VPS.
- `scripts/`: Windows setup and development scripts.

## Requirements

- Node.js 20+
- npm
- A persistent Windows server/VPS for the Baileys gateway
- A persistent writable disk for backend `data/` and `auth_info/`

## Local Windows setup

1. Run `scripts\\install.bat`.
2. Copy `frontend\\.env.example` to `frontend\\.env.local`.
3. Copy `backend\\.env.example` to `backend\\.env`.
4. Set `VITE_API_BASE_URL=http://localhost:3000` in `frontend\\.env.local`.
5. Set a strong `ADMIN_PASSWORD` and random `JWT_SECRET` in `backend\\.env`.
6. Run `scripts\\dev.bat`.

Frontend: http://localhost:5173  
Backend: http://localhost:3000  
Health: http://localhost:3000/api/health

## Deploy frontend to Vercel

Create a Vercel project from this repository and set **Root Directory** to `frontend`.

- Framework: Vite
- Build command: `npm run build`
- Output directory: `dist`
- Install command: `npm install`

Set this Vercel environment variable:

`VITE_API_BASE_URL=https://YOUR-BACKEND-HOST`

Redeploy after changing environment variables.

## Deploy backend

Deploy the `backend/` folder to an always-on Windows server or VPS. Do not deploy the Baileys gateway as a Vercel serverless function: Baileys needs a persistent process and durable filesystem.

From `backend/`:

```bash
npm install
npm start
```

Configure the backend environment variables from `.env.example`. Set:

- `PORT` (for example `3000`)
- `ADMIN_PASSWORD`
- `JWT_SECRET` (long random secret)
- `ALLOWED_ORIGINS` (comma-separated exact frontend origins)
- `OPENWA_DATA_DIR` (persistent directory for JSON database and JWT secret)
- `OPENWA_AUTH_DIR` (persistent directory for Baileys credentials)

Example production values:

```env
NODE_ENV=production
PORT=3000
HOST=0.0.0.0
ADMIN_PASSWORD=REPLACE_WITH_STRONG_PASSWORD
JWT_SECRET=REPLACE_WITH_LONG_RANDOM_SECRET
ALLOWED_ORIGINS=https://YOUR-FRONTEND.vercel.app,http://localhost:5173
OPENWA_DATA_DIR=D:/ZILLASTOREAPP_RUNTIME/data
OPENWA_AUTH_DIR=D:/ZILLASTOREAPP_RUNTIME/auth_info
WHATSAPP_PROVIDER=baileys
```

Keep `data/` and `auth_info/` backed up. Do not commit `.env`, credentials, or WhatsApp session files.

## ZILLASTOREAPP integration

In `wApiController.jsp`, set the iframe URL to the deployed frontend URL, not the backend API URL.

The backend must allow the ZILLASTOREAPP browser origin in `ALLOWED_ORIGINS`. The frontend itself must be configured with `VITE_API_BASE_URL` pointing to the backend.

If the frontend and backend use different domains, browser authentication should use the Bearer token returned by the login endpoint. Cross-site cookies may be restricted by browser SameSite policies.

## API routes

Existing routes are retained under `/api`, including:

- `GET /api/health`
- `GET /api/admin/auth/status`
- `POST /api/admin/auth/login`
- `GET /api/admin/overview`
- `GET /api/admin/apps`
- `GET /api/admin/senders`
- `GET /api/admin/settings`
- `GET /api/admin/logs`
- `POST /api/v1/apps/:slug/send-otp`
- `POST /api/v1/apps/:slug/verify-otp`

## Security

- Never commit `.env`, `data/`, or `auth_info/`.
- Rotate any secrets or WhatsApp session material previously exposed in a public repository.
- Use HTTPS for both frontend and backend in production.
- Restrict CORS to exact trusted frontend and ZILLASTOREAPP origins.
- Use a persistent backend host for Baileys. Vercel is only the frontend host in this split architecture.
