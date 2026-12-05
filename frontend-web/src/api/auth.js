import { api } from "./client.js";

export const register = (user) =>
  api("/auth/register", { method: "POST", body: JSON.stringify(user) });

export const login = (email, motDePasse) =>
  api("/auth/login", { method: "POST", body: JSON.stringify({ email, motDePasse }) });
