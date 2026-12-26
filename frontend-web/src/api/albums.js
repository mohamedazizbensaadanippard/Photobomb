import { api } from "./client.js";

export const listerAlbums = (userId) => api(`/albums?userId=${userId}`);

export const creerAlbum = (userId, nom) =>
  api(`/albums?userId=${userId}`, { method: "POST", body: JSON.stringify({ nom }) });

export const renommerAlbum = (id, nom) =>
  api(`/albums/${id}`, { method: "PUT", body: JSON.stringify({ nom }) });

export const photosDeLAlbum = (id) => api(`/albums/${id}/photos`);

// Couverture choisie par l'utilisateur (image separee des photos de l'album)
export function changerCouverture(id, fichier) {
  const formData = new FormData();
  formData.append("file", fichier);
  return api(`/albums/${id}/cover`, { method: "POST", body: formData });
}

export const retirerCouverture = (id) => api(`/albums/${id}/cover`, { method: "DELETE" });

export const supprimerAlbum = (id) => api(`/albums/${id}`, { method: "DELETE" });

// ---------- Sprint 3 : partage d'un album ----------

// Un album (marche aussi pour un album partage avec moi)
export const trouverAlbum = (id) => api("/albums/" + id);

// Les albums que les autres ont partages avec moi
export const albumsPartages = () => api("/albums/partages");

export const partagerAlbum = (id, email) =>
  api("/albums/" + id + "/partager", { method: "POST", body: JSON.stringify({ email: email }) });

export const retirerPartage = (id, inviteId) =>
  api("/albums/" + id + "/partager/" + inviteId, { method: "DELETE" });
