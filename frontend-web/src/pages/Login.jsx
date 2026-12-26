import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../context/AuthContext.jsx";
import { useToast } from "../context/ToastContext.jsx";
import Bouton from "../components/Bouton/Bouton.jsx";
import Scene from "../components/Scene/Scene.jsx";

function Login() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const notifier = useToast();
  const [envoi, setEnvoi] = useState(false);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [erreur, setErreur] = useState({});

  async function handleSubmit(e) {
    e.preventDefault();

    // Validation : une erreur par champ, rangee dans un objet
    let newerreur = {};
    if (email === "") {
      newerreur.email = "Veuillez indiquer votre email";
    } else if (!/\S+@\S+\.\S+/.test(email)) {
      newerreur.email = "Veuillez introduire un email valide";
    }
    if (password === "") {
      newerreur.password = "Veuillez introduire votre mot de passe";
    }

    if (Object.keys(newerreur).length > 0) {
      setErreur(newerreur);
      return;
    }

    // Pas d'erreur : on envoie au backend
    setErreur({});
    setEnvoi(true);
    try {
      await login(email, password);
      notifier("Bienvenue !");
      navigate("/dashboard");
    } catch (err) {
      setErreur({ general: err.message }); // ex : "Identifiants incorrects"
    } finally {
      setEnvoi(false);
    }
  }

  return (
    <Scene>
      <form className="carte formulaire carte-auth" onSubmit={handleSubmit} noValidate>
        <img src="/photobomb-logo.png" alt="PhotoBOMB!" className="carte-auth-logo" />
        <h1>Connexion</h1>
        {erreur.general && <p className="erreur">{erreur.general}</p>}
        <label htmlFor="email">Email
          <input type="email"
                 name="email"
                 id="email"
                 value={email}
                 onChange={(e) => setEmail(e.target.value)}
          />
          {erreur.email && (<span className="erreur-champ">{erreur.email}</span>)}
        </label>
        <label htmlFor="password">Mot de passe
          <input type="password"
                 name="password"
                 id="password"
                 value={password}
                 onChange={(e) => setPassword(e.target.value)}
          />
          {erreur.password && (<span className="erreur-champ">{erreur.password}</span>)}
        </label>
        <Bouton type="submit" className="btn btn-orange" chargement={envoi}>Se connecter</Bouton>
        <p className="bas">Pas de compte ? <Link to="/register">Créer un compte</Link></p>
        <Link to="/" className="bas petit">Retour à l'accueil</Link>
      </form>
    </Scene>
  );
}
export default Login;
