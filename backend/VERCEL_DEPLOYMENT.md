# OpenWA-OTP backend Vercel deployment

## Vercel project settings
- Root Directory: `backend`
- Framework Preset: Other
- Install Command: `npm install`
- Build Command: leave empty
- Output Directory: leave empty
- Node.js: 20 or newer

The backend root contains `vercel.json` and `api/index.js`. The Vercel route sends requests to the Express application in `src/index.js`.

## Environment variables
Set `NODE_ENV=production`, `ADMIN_PASSWORD`, `JWT_SECRET` (at least 16 characters; use a long random value), and `ALLOWED_ORIGINS` with your exact frontend origin(s). Set `PUBLIC_BASE_URL` to the backend deployment URL if the API returns absolute URLs.

## Important persistence limitation
The code uses `/tmp/openwa-otp` as a writable fallback on Vercel. Vercel `/tmp` is ephemeral and instance-local. It is only a crash-prevention fallback, not durable storage. Admin data, OTP state, logs, JWT fallback secret, and WhatsApp auth sessions can disappear or differ between instances. Use a managed database/object storage for durable data. Run the Baileys WhatsApp connection on an always-on Windows server/VPS; do not rely on Vercel serverless functions to maintain a persistent WhatsApp socket.

## Test
- `GET /`
- `GET /health`
- `GET /api/health`
- `GET /api/admin/auth/status`

If a function still returns 500, inspect Vercel Runtime Logs for the first module-load exception. Do not publish `.env`, `auth_info`, or session files.


## Read-only filesystem fix

On Vercel, `src/store.js` and `src/auth.js` now force runtime data to
`/tmp/openwa-otp` and ignore `OPENWA_DATA_DIR` / `OPENWA_AUTH_DIR`.
Remove any Vercel environment variables named `OPENWA_DATA_DIR` or
`OPENWA_AUTH_DIR` that point to `/var/task`, the project root, or another
deployment directory. Vercel `/tmp` is temporary and is not durable storage;
use a managed database and an always-on host for persistent WhatsApp sessions.
