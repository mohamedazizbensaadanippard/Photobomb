import { api } from "./client.js";

export const getMoi = () => api("/users/me");

// Renvoie { token, user } (nouveau token)
export const modifierProfil = ({ nom, alias, email }) =>
  api("/users/me", { method: "PUT", body: JSON.stringify({ nom, alias, email }) });

export const changerMotDePasse = (ancienMotDePasse, nouveauMotDePasse) =>
  api("/users/me/mot-de-passe", { method: "PUT", body: JSON.stringify({ ancienMotDePasse, nouveauMotDePasse }) });

// Upload de la photo de profil. Le navigateur choisit le Content-Type multipart.
export function uploadPhotoProfil(fichier) {
  const form = new FormData();
  form.append("fichier", fichier);
  return api("/users/me/photo-profil", { method: "POST", body: form });
}
