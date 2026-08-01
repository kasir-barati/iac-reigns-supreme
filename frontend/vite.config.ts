import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  preview: {
    host: "0.0.0.0",
    port: 3000,
    // Preview server has an anti-DNS-rebinding allowlist. In production the
    // request hits the frontend by its public IP — Vite blocks any Host it
    // does not recognise. Setting it to `true` allows any host.
    allowedHosts: true,
  },
});
