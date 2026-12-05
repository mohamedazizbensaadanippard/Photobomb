import { api } from "./client.js";

export const TAILLE_PAGE = 24;

export const listerPhotos = (page = 0, size = TAILLE_PAGE) => api(`/photos?page=${page}&size=${size}`);

export const chercherPhotos = (mot, page = 0, size = TAILLE_PAGE) =>
  api(`/photos/search?mot=${encodeURIComponent(mot)}&page=${page}&size=${size}`);

export const modifierPhoto = (id, description, motsCles) =>
  api(`/photos/${id}`, { method: "PUT", body: JSON.stringify({ description, motsCles }) });

export const supprimerPhoto = (id) => api(`/photos/${id}`, { method: "DELETE" });

// Upload d'UNE photo (multipart/form-data). Pour plusieurs photos, l'appeler en boucle.
export function uploadPhoto(fichier, { description, motsCles, datePriseDeVue } = {}) {
  const form = new FormData();
  form.append("fichier", fichier);
  if (description) form.append("description", description);
  if (motsCles) form.append("motsCles", motsCles);
  if (datePriseDeVue) form.append("datePriseDeVue", datePriseDeVue);
  return api("/photos", { method: "POST", body: form });
}
