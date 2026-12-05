// Seul fichier qui parle au backend. Si l'URL change, on la change ici.
const API_URL = import.meta.env.VITE_API_URL || "http://localhost:8080/api";

// Les images sont servies par le backend : http://localhost:8080/uploads/<nomFichier>
export const urlPhoto = (nomFichier) => `${API_URL.replace(/\/api\/?$/, "")}/uploads/${nomFichier}`;

export async function api(path, options = {}) {
  // Pour un upload (FormData) le navigateur choisit lui-même le Content-Type
  const estUnFormulaire = options.body instanceof FormData;
  const headers = { ...(estUnFormulaire ? {} : { "Content-Type": "application/json" }), ...options.headers };

  // Le token JWT est envoyé automatiquement s'il existe
  const token = localStorage.getItem("token");
  if (token) headers.Authorization = `Bearer ${token}`;

  let res;
  try {
    res = await fetch(API_URL + path, { ...options, headers });
  } catch {
    throw new Error("Impossible de contacter le serveur");
  }

  // Session expirée : on nettoie et on renvoie vers la connexion (sauf pour /auth : mauvais identifiants)
  if (res.status === 401 && !path.startsWith("/auth")) {
    localStorage.removeItem("token");
    localStorage.removeItem("user");
    window.location.replace("/login?expiree=1");
    throw new Error("Session expirée, veuillez vous reconnecter");
  }

  if (res.status === 204) return null;

  const data = await res.json().catch(() => null);
  if (!res.ok) throw new Error(data?.message || "Erreur du serveur");
  return data;
}
