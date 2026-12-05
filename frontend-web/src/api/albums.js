import { api } from "./client.js";

export const listerAlbums = () => api("/albums");

export const creerAlbum = (nom) => api("/albums", { method: "POST", body: JSON.stringify({ nom }) });

export const supprimerAlbum = (id) => api(`/albums/${id}`, { method: "DELETE" });
