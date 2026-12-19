import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// /api idzie do FastAPI na porcie 8000
export default defineConfig({
  plugins: [react()],
  server: {
    proxy: { "/api": "http://localhost:8000" }
  }
});
