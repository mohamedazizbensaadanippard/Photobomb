import { api, API_URL } from "./client.js";

export const listerPhotos = (userId) => api(`/photos?userId=${userId}`);

export const chercherPhotos = (userId, mot) =>
  api(`/photos/search?userId=${userId}&mot=${encodeURIComponent(mot)}`);

export const modifierPhoto = (id, description, motsCles) =>
  api(`/photos/${id}`, { method: "PUT", body: JSON.stringify({ description, motsCles }) });

// albumId = null pour sortir la photo de son album
export const changerAlbum = (id, albumId) =>
  api(`/photos/${id}/album`, { method: "PUT", body: JSON.stringify({ albumId }) });

export const supprimerPhoto = (id) => api(`/photos/${id}`, { method: "DELETE" });

// Upload avec progression : fetch ne donne pas l'avancement de l'envoi,
// donc on utilise XMLHttpRequest. onProgression recoit un nombre entre 0 et 1.
// albumId (facultatif) : la photo est ajoutee directement dans cet album
export function uploaderPhoto(userId, fichier, onProgression = () => {}, albumId = null) {
  return new Promise((resolve, reject) => {
    const formData = new FormData();
    formData.append("file", fichier);

    const xhr = new XMLHttpRequest();
    let url = API_URL + "/photos?userId=" + userId;
    if (albumId) {
      url = url + "&albumId=" + albumId;
    }
    xhr.open("POST", url);
    const token = localStorage.getItem("token");
    if (token) xhr.setRequestHeader("Authorization", `Bearer ${token}`);

    xhr.upload.onprogress = (e) => {
      if (e.lengthComputable) onProgression(e.loaded / e.total);
    };
    xhr.onload = () => {
      let data = null;
      try { data = JSON.parse(xhr.responseText); } catch { /* reponse vide */ }
      if (xhr.status === 401) {
        localStorage.removeItem("token");
        localStorage.removeItem("user");
        window.location.href = "/";
        return reject(new Error("Session expiree, reconnectez-vous"));
      }
      if (xhr.status >= 200 && xhr.status < 300) resolve(data);
      else reject(new Error(data?.message || "Erreur lors de l'envoi"));
    };
    xhr.onerror = () => reject(new Error("Le serveur ne repond pas"));
    xhr.send(formData);
  });
}

// Recherche par metadonnees (Sprint 2) : les champs vides ne sont pas envoyes
export function chercherParMetadonnees(userId, dateDebut, dateFin, format) {
  let url = "/photos/metadonnees?userId=" + userId;
  if (dateDebut !== "") {
    url = url + "&dateDebut=" + dateDebut;
  }
  if (dateFin !== "") {
    url = url + "&dateFin=" + dateFin;
  }
  if (format !== "") {
    url = url + "&format=" + format;
  }
  return api(url);
}
