import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { register } from "../api/auth.js";
import { useToast } from "../context/ToastContext.jsx";
import Bouton from "../components/Bouton/Bouton.jsx";
import Scene from "../components/Scene/Scene.jsx";

function Register() {
  const navigate = useNavigate();
  const notifier = useToast();
  const [envoi, setEnvoi] = useState(false);
  const [nom, setNom] = useState("");
  const [alias, setAlias] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [confirmation, setConfirmation] = useState("");
  const [erreur, setErreur] = useState({});

  async function handleSubmit(e) {
    e.preventDefault();

    // Validation cote client : une erreur par champ (le backend verifie aussi)
    let newerreur = {};
    if (nom === "") {
      newerreur.nom = "Veuillez indiquer votre nom";
    }
    if (alias === "") {
      newerreur.alias = "Veuillez choisir un nom d'utilisateur";
    }
    if (email === "") {
      newerreur.email = "Veuillez indiquer votre email";
    } else if (!/\S+@\S+\.\S+/.test(email)) {
      newerreur.email = "Veuillez introduire un email valide";
    }
    if (password === "") {
      newerreur.password = "Veuillez introduire votre mot de passe";
    } else if (password.length < 8) {
      newerreur.password = "Le mot de passe doit contenir au moins 8 caractères";
    } else if (!/[A-Z]/.test(password)) {
      newerreur.password = "Le mot de passe doit contenir au moins une majuscule";
    } else if (!/[0-9]/.test(password)) {
      newerreur.password = "Le mot de passe doit contenir au moins un chiffre";
    }
    if (confirmation !== password) {
      newerreur.confirmation = "Les mots de passe ne sont pas identiques";
    }

    if (Object.keys(newerreur).length > 0) {
      setErreur(newerreur);
      return;
    }

    // Pas d'erreur : on cree le compte
    setErreur({});
    setEnvoi(true);
    try {
      await register({ nom: nom, alias: alias, email: email, motDePasse: password });
      notifier("Compte créé, vous pouvez vous connecter");
      navigate("/login");
    } catch (err) {
      setErreur({ general: err.message }); // ex : "Cet email est deja utilise"
    } finally {
      setEnvoi(false);
    }
  }

  return (
    <Scene>
      <form className="carte formulaire carte-auth" onSubmit={handleSubmit} noValidate>
        <img src="/photobomb-logo.png" alt="PhotoBOMB!" className="carte-auth-logo" />
        <h1>Inscription</h1>
        {erreur.general && <p className="erreur">{erreur.general}</p>}
        <label htmlFor="nom">Nom
          <input id="nom" name="nom" value={nom} onChange={(e) => setNom(e.target.value)} />
          {erreur.nom && (<span className="erreur-champ">{erreur.nom}</span>)}
        </label>
        <label htmlFor="alias">Nom d'utilisateur
          <input id="alias" name="alias" value={alias} onChange={(e) => setAlias(e.target.value)} />
          {erreur.alias && (<span className="erreur-champ">{erreur.alias}</span>)}
        </label>
        <label htmlFor="email">Email
          <input type="email" id="email" name="email" value={email} onChange={(e) => setEmail(e.target.value)} />
          {erreur.email && (<span className="erreur-champ">{erreur.email}</span>)}
        </label>
        <label htmlFor="password">Mot de passe
          <input type="password" id="password" name="password" value={password}
                 onChange={(e) => setPassword(e.target.value)} />
          {erreur.password && (<span className="erreur-champ">{erreur.password}</span>)}
        </label>
        <label htmlFor="confirmation">Confirmation
          <input type="password" id="confirmation" name="confirmation" value={confirmation}
                 onChange={(e) => setConfirmation(e.target.value)} />
          {erreur.confirmation && (<span className="erreur-champ">{erreur.confirmation}</span>)}
        </label>
        <Bouton type="submit" className="btn btn-orange" chargement={envoi}>Créer le compte</Bouton>
        <p className="bas">Déjà inscrit ? <Link to="/login">Se connecter</Link></p>
        <Link to="/" className="bas petit">Retour à l'accueil</Link>
      </form>
    </Scene>
  );
}
export default Register;
