import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../context/AuthContext.jsx";
import { useToast } from "../context/ToastContext.jsx";
import Bouton from "../components/Bouton.jsx";

const EMAIL_VALIDE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export default function Register() {
  const { register } = useAuth();
  const navigate = useNavigate();
  const notifier = useToast();
  const [envoi, setEnvoi] = useState(false);
  const [form, setForm] = useState({ nom: "", alias: "", email: "", motDePasse: "", confirmation: "" });
  const [erreur, setErreur] = useState("");

  const changer = (champ) => (e) => setForm({ ...form, [champ]: e.target.value });

  // Mêmes règles et mêmes messages que le backend
  function valider() {
    if (!form.nom.trim()) return "Le nom est obligatoire";
    if (!form.alias.trim()) return "L'alias est obligatoire";
    if (!form.email.trim()) return "L'email est obligatoire";
    if (!EMAIL_VALIDE.test(form.email.trim())) return "L'email n'est pas valide";
    if (form.motDePasse.length < 8) return "Le mot de passe doit contenir au moins 8 caractères";
    if (form.motDePasse !== form.confirmation) return "Les mots de passe ne sont pas identiques";
    return "";
  }

  async function envoyer(e) {
    e.preventDefault();
    const probleme = valider();
    setErreur(probleme);
    if (probleme) return;

    setEnvoi(true);
    try {
      const { confirmation, ...user } = form; // la confirmation n'est pas envoyée
      await register({ ...user, nom: user.nom.trim(), alias: user.alias.trim(), email: user.email.trim() });
      notifier("Compte créé, bienvenue !");
      navigate("/dashboard");
    } catch (err) {
      setErreur(err.message);
    } finally {
      setEnvoi(false);
    }
  }

  return (
    <form className="carte formulaire" onSubmit={envoyer} noValidate>
      <h1>Inscription</h1>
      {erreur && <p className="erreur">{erreur}</p>}
      <label>Nom <input value={form.nom} onChange={changer("nom")} maxLength={100} /></label>
      <label>Alias <input value={form.alias} onChange={changer("alias")} maxLength={50} /></label>
      <label>Email <input type="email" value={form.email} onChange={changer("email")} /></label>
      <label>Mot de passe <input type="password" value={form.motDePasse} onChange={changer("motDePasse")} /></label>
      <label>Confirmation <input type="password" value={form.confirmation} onChange={changer("confirmation")} /></label>
      <Bouton type="submit" chargement={envoi}>Créer le compte</Bouton>
      <p className="bas">Déjà inscrit ? <Link to="/login">Se connecter</Link></p>
    </form>
  );
}
