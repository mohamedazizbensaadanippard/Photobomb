import { useState } from "react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { useAuth } from "../context/AuthContext.jsx";
import { useToast } from "../context/ToastContext.jsx";
import Bouton from "../components/Bouton.jsx";

export default function Login() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const notifier = useToast();
  const [params] = useSearchParams();
  const [envoi, setEnvoi] = useState(false);
  const [email, setEmail] = useState("");
  const [motDePasse, setMotDePasse] = useState("");
  const [erreur, setErreur] = useState("");

  async function envoyer(e) {
    e.preventDefault();
    setErreur("");
    setEnvoi(true);
    try {
      await login(email, motDePasse);
      notifier("Bienvenue !");
      navigate("/dashboard");
    } catch (err) {
      setErreur(err.message); // l'email tapé est conservé
    } finally {
      setEnvoi(false);
    }
  }

  return (
    <form className="carte formulaire" onSubmit={envoyer}>
      <h1>Connexion</h1>
      {params.get("expiree") && !erreur && <p className="erreur">Votre session a expiré, veuillez vous reconnecter.</p>}
      {erreur && <p className="erreur">{erreur}</p>}
      <label>Email
        <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} required />
      </label>
      <label>Mot de passe
        <input type="password" value={motDePasse} onChange={(e) => setMotDePasse(e.target.value)} required />
      </label>
      <Bouton type="submit" chargement={envoi}>Se connecter</Bouton>
      <p className="bas">Pas de compte ? <Link to="/register">Créer un compte</Link></p>
    </form>
  );
}
