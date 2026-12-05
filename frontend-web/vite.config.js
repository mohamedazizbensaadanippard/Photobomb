import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// Le port 5173 est deja autorise dans CorsConfig.java (backend)
export default defineConfig({
  plugins: [react()],
  server: { port: 5173 },
});
