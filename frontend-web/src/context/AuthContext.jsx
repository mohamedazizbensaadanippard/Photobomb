import { createContext, useContext, useState } from "react";
import * as authApi from "../api/auth.js";

const AuthContext = createContext(null);

// Garde l'utilisateur connecté et son token JWT même après un refresh
export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => {
    try {
      const saved = localStorage.getItem("user");
      return saved && localStorage.getItem("token") ? JSON.parse(saved) : null;
    } catch {
      return null;
    }
  });

  // Enregistre { token, user } (réponse de login, register ou modification du profil)
  function remplacerSession({ token, user: utilisateur }) {
    localStorage.setItem("token", token);
    localStorage.setItem("user", JSON.stringify(utilisateur));
    setUser(utilisateur);
  }

  async function login(email, motDePasse) {
    remplacerSession(await authApi.login(email, motDePasse));
  }

  // Après l'inscription l'utilisateur est directement connecté
  async function register(form) {
    remplacerSession(await authApi.register(form));
  }

  // Utilisé après la modification de la photo de profil pour garder le menu à jour.
  function mettreAJourUser(utilisateur) {
    localStorage.setItem("user", JSON.stringify(utilisateur));
    setUser(utilisateur);
  }

  function logout() {
    localStorage.removeItem("token");
    localStorage.removeItem("user");
    setUser(null);
  }

  return (
    <AuthContext.Provider value={{ user, login, register, logout, remplacerSession, mettreAJourUser }}>
      {children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => useContext(AuthContext);
