import "dotenv/config";
import app from "./src/index.js";
import { initWhatsApp } from "./src/whatsapp.js";

const PORT = Number(process.env.PORT || 3000);
const HOST = process.env.HOST || "0.0.0.0";

const server = app.listen(PORT, HOST, () => {
  console.log(`OpenWA-OTP API listening on http://${HOST}:${PORT}`);
  initWhatsApp().catch((error) => {
    console.error("WhatsApp startup failed:", error);
  });
});

function shutdown(signal) {
  console.log(`${signal} received. Shutting down OpenWA-OTP...`);
  server.close(() => process.exit(0));
  setTimeout(() => process.exit(1), 10000).unref();
}

process.on("SIGINT", () => shutdown("SIGINT"));
process.on("SIGTERM", () => shutdown("SIGTERM"));
