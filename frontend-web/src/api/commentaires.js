import { api } from "./client.js";

// Sprint 3 : commentaires d'une photo
export const listerCommentaires = (photoId) => api("/photos/" + photoId + "/commentaires");

export const ajouterCommentaire = (photoId, texte) =>
  api("/photos/" + photoId + "/commentaires", { method: "POST", body: JSON.stringify({ texte: texte }) });

export const supprimerCommentaire = (id) => api("/commentaires/" + id, { method: "DELETE" });
