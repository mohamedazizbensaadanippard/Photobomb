import { useRef, useState } from "react";
import { useAuth } from "../context/AuthContext.jsx";
import { useToast } from "../context/ToastContext.jsx";
import { modifierProfil, changerMotDePasse, changerPhotoProfil } from "../api/users.js";
import Avatar from "../components/Avatar/Avatar.jsx";
import Icon from "../components/Icon/Icon.jsx";

// Mon profil : photo, informations, mot de passe
function Profile() {
  const { user, mettreAJour } = useAuth();
  const notifier = useToast();
  const inputPhoto = useRef(null);

  // Informations
  const [nom, setNom] = useState(user.nom || "");
  const [alias, setAlias] = useState(user.alias || "");
  const [email, setEmail] = useState(user.email || "");
  const [bio, setBio] = useState(user.bio || "");
  const [erreur, setErreur] = useState({});

  // Mot de passe
  const [ancien, setAncien] = useState("");
  const [nouveau, setNouveau] = useState("");
  const [confirmation, setConfirmation] = useState("");
  const [erreurMdp, setErreurMdp] = useState({});

  // Nouvelle photo de profil
  async function nouvellePhoto(e) {
    const fichier = e.target.files[0];
    e.target.value = "";
    if (!fichier) return;
    try {
      const resultat = await changerPhotoProfil(user.id, fichier);
      mettreAJour(resultat);
      notifier("Photo de profil mise à jour");
    } catch (err) {
      notifier(err.message, "erreur");
    }
  }

  // Enregistrer nom, nom d'utilisateur, email, bio
  async function handleSubmit(e) {
    e.preventDefault();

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
    if (Object.keys(newerreur).length > 0) {
      setErreur(newerreur);
      return;
    }

    setErreur({});
    try {
      const resultat = await modifierProfil(user.id, { nom: nom, alias: alias, email: email, bio: bio });
      mettreAJour(resultat);
      notifier("Profil enregistré");
    } catch (err) {
      setErreur({ general: err.message });
    }
  }

  // Changer le mot de passe
  async function handleSubmitMdp(e) {
    e.preventDefault();

    let newerreur = {};
    if (ancien === "") {
      newerreur.ancien = "Veuillez introduire votre mot de passe actuel";
    }
    if (nouveau.length < 8) {
      newerreur.nouveau = "Le mot de passe doit contenir au moins 8 caractères";
    } else if (!/[A-Z]/.test(nouveau)) {
      newerreur.nouveau = "Le mot de passe doit contenir au moins une majuscule";
    } else if (!/[0-9]/.test(nouveau)) {
      newerreur.nouveau = "Le mot de passe doit contenir au moins un chiffre";
    }
    if (confirmation !== nouveau) {
      newerreur.confirmation = "Les mots de passe ne sont pas identiques";
    }
    if (Object.keys(newerreur).length > 0) {
      setErreurMdp(newerreur);
      return;
    }

    setErreurMdp({});
    try {
      await changerMotDePasse(user.id, ancien, nouveau);
      setAncien("");
      setNouveau("");
      setConfirmation("");
      notifier("Mot de passe modifié");
    } catch (err) {
      setErreurMdp({ general: err.message }); // ex : "Ancien mot de passe incorrect"
    }
  }

  return (
    <>
      <div className="entete">
        <div>
          <h1>Mon profil</h1>
          <p className="sous-titre">Vos informations et votre photo</p>
        </div>
      </div>

      <div className="profil-grille">
        {/* Carte de gauche : photo + apercu */}
        <div className="carte profil-carte">
          <button className="profil-photo" onClick={() => inputPhoto.current.click()} title="Changer la photo">
            <Avatar user={user} grand={true} />
            <span className="profil-photo-bouton"><Icon name="camera" /></span>
          </button>
          <input ref={inputPhoto} type="file" accept="image/*" hidden onChange={nouvellePhoto} />
          <h3>{user.alias || user.nom}</h3>
          <small>{user.email}</small>
          {user.bio && <p className="profil-bio">{user.bio}</p>}
        </div>

        <div className="profil-formulaires">
          {/* Informations */}
          <form className="carte formulaire profil-form" onSubmit={handleSubmit} noValidate>
            <h2>Informations</h2>
            {erreur.general && <p className="erreur">{erreur.general}</p>}
            <label htmlFor="nom">Nom
              <input id="nom" value={nom} onChange={(e) => setNom(e.target.value)} />
              {erreur.nom && (<span className="erreur-champ">{erreur.nom}</span>)}
            </label>
            <label htmlFor="alias">Nom d'utilisateur
              <input id="alias" value={alias} onChange={(e) => setAlias(e.target.value)} />
              {erreur.alias && (<span className="erreur-champ">{erreur.alias}</span>)}
            </label>
            <label htmlFor="email">Email
              <input type="email" id="email" value={email} onChange={(e) => setEmail(e.target.value)} />
              {erreur.email && (<span className="erreur-champ">{erreur.email}</span>)}
            </label>
            <label htmlFor="bio">Bio
              <textarea id="bio" value={bio} onChange={(e) => setBio(e.target.value)} rows={3} maxLength={500}
                        placeholder="Quelques mots sur vous" />
            </label>
            <button className="btn btn-orange" type="submit">Enregistrer</button>
          </form>

          {/* Mot de passe */}
          <form className="carte formulaire profil-form" onSubmit={handleSubmitMdp} noValidate>
            <h2>Mot de passe</h2>
            {erreurMdp.general && <p className="erreur">{erreurMdp.general}</p>}
            <label htmlFor="ancien">Ancien mot de passe
              <input type="password" id="ancien" value={ancien} onChange={(e) => setAncien(e.target.value)} />
              {erreurMdp.ancien && (<span className="erreur-champ">{erreurMdp.ancien}</span>)}
            </label>
            <label htmlFor="nouveau">Nouveau mot de passe
              <input type="password" id="nouveau" value={nouveau} onChange={(e) => setNouveau(e.target.value)} />
              {erreurMdp.nouveau && (<span className="erreur-champ">{erreurMdp.nouveau}</span>)}
            </label>
            <label htmlFor="confirmation">Confirmation
              <input type="password" id="confirmation" value={confirmation}
                     onChange={(e) => setConfirmation(e.target.value)} />
              {erreurMdp.confirmation && (<span className="erreur-champ">{erreurMdp.confirmation}</span>)}
            </label>
            <button className="btn btn-clair" type="submit">Changer le mot de passe</button>
          </form>
        </div>
      </div>
    </>
  );
}
export default Profile;
