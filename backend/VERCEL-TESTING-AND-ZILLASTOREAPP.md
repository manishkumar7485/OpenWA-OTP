# OpenWA-OTP — Vercel temporary testing patch

## Fix included

`src/whatsapp.js` previously wrote Baileys credentials to `backend/auth_info`
even on Vercel. That caused `EROFS` because the deployed function filesystem
is read-only. The patched code uses `/tmp/openwa-otp/auth_info` on Vercel.
`src/store.js` already uses `/tmp/openwa-otp/data` for its JSON store.

## Vercel limitation

This is only a temporary testing workaround. `/tmp` is writable but ephemeral
and instance-local. Vercel can discard it between invocations, cold starts,
deployments, or separate function instances. Baileys also requires a
long-lived WebSocket and in-memory socket. Pairing may work in a warm instance,
but connected senders and sessions are not reliably persistent on Vercel.
Do not use this setup for production OTP delivery or real customer traffic.
For reliable sessions, use an always-on host with persistent disk or the
official WhatsApp Business Cloud API.

## Vercel environment variables

Configure in Vercel Project → Settings → Environment Variables:

- `NODE_ENV=production`
- `ADMIN_PASSWORD=<strong unique password>`
- `JWT_SECRET=<long random secret>`
- `PUBLIC_BASE_URL=https://openwa-otp-api.vercel.app`
- `ALLOWED_ORIGINS=https://<your-tomcat-host>,http://localhost:2025`
- `WHATSAPP_PROVIDER=baileys`
- `DEV_MODE=false`

Do not point `OPENWA_AUTH_DIR` at `/var/task`. On Vercel the code selects
`/tmp/openwa-otp/auth_info` automatically. Set `ALLOWED_ORIGINS` to the exact
ZILLASTOREAPP origin, including scheme and port. For local Tomcat, for example:
`ALLOWED_ORIGINS=http://localhost:8080,http://localhost:2025`

## ZILLASTOREAPP integration

Set the dashboard REST API base URL to:

`https://openwa-otp-api.vercel.app`

Do not use `https://open-wa-otp-orcin.vercel.app` as the REST API base URL;
that is the separate console deployment. The dashboard must send the token
returned by `/api/admin/auth/login` in `Authorization: Bearer <token>`.

The backend provides the dashboard routes for health, admin login/status,
overview, sender list/create/pair/update/delete, settings, apps, and logs.

## Deployment

1. Replace the corresponding backend files with the files in this package.
2. Commit and push to the Git repository connected to Vercel.
3. If the repository contains `backend/` at its root, set Vercel Root Directory
   to `backend`.
4. Keep the included `vercel.json` deployment configuration.
5. Redeploy and test `https://openwa-otp-api.vercel.app/api/health`.
6. Sign in through ZILLASTOREAPP and test sender pairing once.

## Security warning

The uploaded archive included `.env` and WhatsApp `auth_info` session files.
This output intentionally excludes `.env`, `auth_info`, `node_modules`, and
`data/db.json`. If the original archive was shared with anyone else, rotate
the admin password and JWT secret, and unlink/re-pair the exposed WhatsApp
session from WhatsApp → Linked devices.
