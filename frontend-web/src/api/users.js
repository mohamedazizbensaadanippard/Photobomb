import { api } from "./client.js";

// Profil de l'utilisateur connecte
export const voirProfil = (id) => api(`/users/${id}`);

export const modifierProfil = (id, profil) =>
  api(`/users/${id}`, { method: "PUT", body: JSON.stringify(profil) });

export const changerMotDePasse = (id, ancien, nouveau) =>
  api(`/users/${id}/password`, { method: "PUT", body: JSON.stringify({ ancien, nouveau }) });

export function changerPhotoProfil(id, fichier) {
  const formData = new FormData();
  formData.append("file", fichier);
  return api(`/users/${id}/photo`, { method: "POST", body: formData });
}
