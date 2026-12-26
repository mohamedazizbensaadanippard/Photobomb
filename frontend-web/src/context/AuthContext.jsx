import { createContext, useContext, useState } from "react";
import * as authApi from "../api/auth.js";

const AuthContext = createContext(null);

// Garde l'utilisateur connecte et son token, meme apres un refresh
export function AuthProvider(props) {
  const [user, setUser] = useState(() => {
    const saved = localStorage.getItem("user");
    return saved ? JSON.parse(saved) : null;
  });

  async function login(email, motDePasse) {
    const data = await authApi.login(email, motDePasse);
    const { token, ...utilisateur } = data; // le token JWT est garde a part de l'utilisateur
    if (token) localStorage.setItem("token", token);
    localStorage.setItem("user", JSON.stringify(utilisateur));
    setUser(utilisateur);
  }

  // Apres une modification du profil : on garde les nouvelles infos (memes si on rafraichit la page)
  function mettreAJour(nouveau) {
    const { motDePasse, ...utilisateur } = { ...user, ...nouveau };
    localStorage.setItem("user", JSON.stringify(utilisateur));
    setUser(utilisateur);
  }

  function logout() {
    localStorage.removeItem("token");
    localStorage.removeItem("user");
    setUser(null);
  }

  return (
    <AuthContext.Provider value={{ user, login, logout, mettreAJour }}>
      {props.children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => useContext(AuthContext);
