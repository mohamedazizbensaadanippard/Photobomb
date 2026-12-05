import { useState } from "react";
import { useAuth } from "../context/AuthContext.jsx";
import { uploadPhotoProfil, modifierProfil, changerMotDePasse } from "../api/users.js";
import { urlPhoto } from "../api/client.js";
import { useToast } from "../context/ToastContext.jsx";
import Bouton from "../components/Bouton.jsx";

const EMAIL_VALIDE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export default function Profile() {
  const { user, mettreAJourUser, remplacerSession } = useAuth();
  const notifier = useToast();
  const [erreur, setErreur] = useState("");
  const [envoi, setEnvoi] = useState(false);

  const [form, setForm] = useState({ nom: user.nom || "", alias: user.alias || "", email: user.email || "" });
  const [erreurProfil, setErreurProfil] = useState("");
  const [envoiProfil, setEnvoiProfil] = useState(false);

  const videMdp = { ancien: "", nouveau: "", confirmation: "" };
  const [mdp, setMdp] = useState(videMdp);
  const [erreurMdp, setErreurMdp] = useState("");
  const [envoiMdp, setEnvoiMdp] = useState(false);

  async function changerPhoto(e) {
    const fichier = e.target.files?.[0];
    if (!fichier) return;

    setErreur("");
    setEnvoi(true);
    try {
      const userModifie = await uploadPhotoProfil(fichier);
      mettreAJourUser(userModifie);
      notifier("Photo de profil mise à jour");
    } catch (err) {
      setErreur(err.message);
    } finally {
      setEnvoi(false);
      e.target.value = "";
    }
  }

  async function enregistrerProfil(e) {
    e.preventDefault();
    const nom = form.nom.trim();
    const alias = form.alias.trim();
    const email = form.email.trim();
    const probleme =
      (!nom && "Le nom est obligatoire") ||
      (!alias && "L'alias est obligatoire") ||
      (!email && "L'email est obligatoire") ||
      (!EMAIL_VALIDE.test(email) && "L'email n'est pas valide") ||
      "";
    setErreurProfil(probleme);
    if (probleme) return;

    setEnvoiProfil(true);
    try {
      remplacerSession(await modifierProfil({ nom, alias, email }));
      notifier("Profil mis à jour");
    } catch (err) {
      setErreurProfil(err.message);
    } finally {
      setEnvoiProfil(false);
    }
  }

  async function enregistrerMotDePasse(e) {
    e.preventDefault();
    const probleme =
      (!mdp.ancien && "L'ancien mot de passe est obligatoire") ||
      (mdp.nouveau.length < 8 && "Le mot de passe doit contenir au moins 8 caractères") ||
      (mdp.nouveau !== mdp.confirmation && "Les mots de passe ne sont pas identiques") ||
      "";
    setErreurMdp(probleme);
    if (probleme) return;

    setEnvoiMdp(true);
    try {
      await changerMotDePasse(mdp.ancien, mdp.nouveau);
      setMdp(videMdp);
      notifier("Mot de passe modifié");
    } catch (err) {
      setErreurMdp(err.message);
    } finally {
      setEnvoiMdp(false);
    }
  }

  const initiales = (user.alias || user.nom || "?").slice(0, 2).toUpperCase();

  return (
    <div className="carte">
      <h1>Mon profil</h1>
      <div className="photo-profil">
        <span className="avatar avatar-grande">
          {user.photoProfil ? <img src={urlPhoto(user.photoProfil)} alt="Photo de profil de l'utilisateur" /> : initiales}
        </span>
        <label className="btn btn-clair">
          {envoi ? "Envoi..." : "Changer la photo"}
          <input type="file" accept="image/jpeg,image/png,image/gif,image/webp" onChange={changerPhoto} disabled={envoi} hidden />
        </label>
      </div>
      {erreur && <p className="erreur">{erreur}</p>}

      <form className="formulaire formulaire-profil" onSubmit={enregistrerProfil} noValidate>
        <h2>Mes informations</h2>
        {erreurProfil && <p className="erreur">{erreurProfil}</p>}
        <label>Nom <input value={form.nom} maxLength={100} onChange={(e) => setForm({ ...form, nom: e.target.value })} /></label>
        <label>Alias <input value={form.alias} maxLength={50} onChange={(e) => setForm({ ...form, alias: e.target.value })} /></label>
        <label>Email <input type="email" value={form.email} onChange={(e) => setForm({ ...form, email: e.target.value })} /></label>
        <Bouton type="submit" chargement={envoiProfil}>Enregistrer</Bouton>
      </form>

      <form className="formulaire formulaire-profil" onSubmit={enregistrerMotDePasse} noValidate>
        <h2>Changer le mot de passe</h2>
        {erreurMdp && <p className="erreur">{erreurMdp}</p>}
        <label>Ancien mot de passe <input type="password" value={mdp.ancien} autoComplete="current-password" onChange={(e) => setMdp({ ...mdp, ancien: e.target.value })} /></label>
        <label>Nouveau mot de passe <input type="password" value={mdp.nouveau} autoComplete="new-password" onChange={(e) => setMdp({ ...mdp, nouveau: e.target.value })} /></label>
        <label>Confirmation <input type="password" value={mdp.confirmation} autoComplete="new-password" onChange={(e) => setMdp({ ...mdp, confirmation: e.target.value })} /></label>
        <Bouton type="submit" chargement={envoiMdp}>Changer le mot de passe</Bouton>
      </form>
    </div>
  );
}
