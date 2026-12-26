// Seul fichier qui parle au backend. Si l'URL change, on la change ici.
export const API_URL = import.meta.env.VITE_API_URL || "http://localhost:8080/api";

export async function api(path, options = {}) {
  let headers = {};
  // Pour un upload (FormData) le navigateur ajoute lui-meme le Content-Type
  if (!(options.body instanceof FormData)) {
    headers["Content-Type"] = "application/json";
  }

  // JWT : le jeton recu a la connexion est envoye dans chaque appel
  const token = localStorage.getItem("token");
  if (token) {
    headers["Authorization"] = "Bearer " + token;
  }

  const res = await fetch(API_URL + path, { method: options.method, body: options.body, headers: headers });
  if (res.status === 204) {
    return null;
  }

  // JWT : jeton expire ou invalide -> on vide la session et on revient a l'accueil
  if (res.status === 401 && !path.startsWith("/auth/")) {
    localStorage.removeItem("token");
    localStorage.removeItem("user");
    window.location.href = "/";
    throw new Error("Session expiree, reconnectez-vous");
  }

  let data = null;
  try {
    data = await res.json();
  } catch (e) {
    data = null; // reponse vide
  }
  if (!res.ok) {
    throw new Error(data && data.message ? data.message : "Erreur du serveur");
  }
  return data;
}

// Adresse d'une image : les fichiers sont servis par le backend dans /uploads
export const urlFichier = (nomFichier) =>
  API_URL.replace(/\/api\/?$/, "") + "/uploads/" + nomFichier;
