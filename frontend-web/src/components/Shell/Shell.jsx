import { useEffect, useRef, useState } from "react";
import { Link, NavLink, useNavigate } from "react-router-dom";
import { useAuth } from "../../context/AuthContext.jsx";
import { useToast } from "../../context/ToastContext.jsx";
import { uploaderPhoto } from "../../api/photos.js";
import Icon from "../Icon/Icon.jsx";
import Logo from "../Logo/Logo.jsx";
import FondAurore from "../FondAurore/FondAurore.jsx";
import Avatar from "../Avatar/Avatar.jsx";

// Le cadre des pages connectees : menu a gauche + barre du haut + fond anime
function Shell(props) {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const notifier = useToast();
  const [q, setQ] = useState("");
  const inputFichier = useRef(null);
  const boutonUpload = useRef(null);

  // Barre de progression de l'upload :
  // null = cachee, sinon { numero, total, pourcent, etat: "envoi" | "fini" | "erreur", message }
  const [progression, setProgression] = useState(null);
  const envoiEnCours = progression !== null && progression.etat === "envoi";

  // Mode sombre ou clair : le choix est garde dans le navigateur
  const [sombre, setSombre] = useState(localStorage.getItem("theme") === "sombre");

  // A chaque changement, on ajoute ou on enleve la classe "sombre" sur la page
  useEffect(() => {
    if (sombre) {
      document.body.classList.add("sombre");
      localStorage.setItem("theme", "sombre");
    } else {
      document.body.classList.remove("sombre");
      localStorage.setItem("theme", "clair");
    }
  }, [sombre]);

  function chercher(e) {
    e.preventDefault();
    navigate("/photos?q=" + encodeURIComponent(q.trim()));
  }

  function sortir() {
    logout();
    navigate("/");
  }

  // Upload : les images choisies sont envoyees une par une
  async function uploader(e) {
    const fichiers = Array.from(e.target.files);
    e.target.value = ""; // pour pouvoir choisir encore les memes fichiers
    if (fichiers.length === 0) return;

    navigate("/photos"); // les nouvelles photos arrivent dans "Toutes les photos"
    const depart = boutonUpload.current.getBoundingClientRect();
    const nouvelles = []; // ids des photos envoyees

    try {
      for (let i = 0; i < fichiers.length; i++) {
        const photo = await uploaderPhoto(user.id, fichiers[i], (part) => {
          // part = avancement du fichier en cours (0 a 1)
          const pourcent = Math.round(((i + part) / fichiers.length) * 100);
          setProgression({ numero: i + 1, total: fichiers.length, pourcent, etat: "envoi" });
        });
        nouvelles.push(photo.id);
      }
      setProgression({ numero: fichiers.length, total: fichiers.length, pourcent: 100, etat: "fini" });
      notifier(fichiers.length > 1 ? `${fichiers.length} photos envoyées` : "Photo envoyée");
      setTimeout(() => setProgression(null), 1600);
    } catch (err) {
      setProgression({ numero: 0, total: fichiers.length, pourcent: 100, etat: "erreur", message: err.message });
      notifier(err.message, "erreur");
      setTimeout(() => setProgression(null), 4000);
    }

    // Dashboard.jsx ecoute cet evenement : il recharge et anime les nouvelles photos
    window.dispatchEvent(new CustomEvent("photos-changees", { detail: { nouvelles, depart } }));
  }

  return (
    <div className="shell">
      <FondAurore />

      <aside className="sidebar">
        <Logo vers="/dashboard" />

        <nav>
          <NavLink to="/dashboard"><Icon name="folder" />Tableau de bord</NavLink>
          <NavLink to="/photos"><Icon name="images" />Toutes les photos</NavLink>
          <NavLink to="/albums"><Icon name="album" />Albums</NavLink>
          <NavLink to="/partages"><Icon name="users" />Partagés avec moi</NavLink>
          <NavLink to="/recherche"><Icon name="search" />Recherche avancée</NavLink>
        </nav>

        <button className="theme-btn" onClick={() => setSombre(!sombre)}>
          {sombre ? "☀ Mode clair" : "☾ Mode sombre"}
        </button>

        <div className="moi">
          <Link to="/profil" className="moi-infos">
            <Avatar user={user} />
            <span>
              <strong>{user.alias || user.nom}</strong>
              <small>Mon profil</small>
            </span>
          </Link>
          <button className="icone-btn" onClick={sortir} title="Déconnexion" aria-label="Déconnexion">
            <Icon name="logout" />
          </button>
        </div>
      </aside>

      <div className="contenu">
        <header className="topbar">
          <form onSubmit={chercher} className="recherche">
            <Icon name="search" />
            <input value={q} onChange={(e) => setQ(e.target.value)}
                   placeholder="Rechercher une photo, un mot-clé..." aria-label="Rechercher" />
          </form>

          <input ref={inputFichier} type="file" accept="image/*" multiple hidden onChange={uploader} />
          <button ref={boutonUpload} className="btn btn-orange" disabled={envoiEnCours}
                  onClick={() => inputFichier.current.click()}>
            <Icon name="upload" />{envoiEnCours ? "Envoi..." : "Ajouter des photos"}
          </button>
        </header>

        {progression && (
          <div className={`progression progression-${progression.etat}`} role="status">
            <div className="progression-texte">
              <span>
                {progression.etat === "envoi" && `Envoi ${progression.numero}/${progression.total}`}
                {progression.etat === "fini" && "Terminé"}
                {progression.etat === "erreur" && progression.message}
              </span>
              <span>{progression.pourcent}%</span>
            </div>
            <div className="progression-piste">
              <div className="progression-barre" style={{ width: `${progression.pourcent}%` }} />
            </div>
          </div>
        )}

        <main className="page">{props.children}</main>
      </div>
    </div>
  );
}
export default Shell;
