import { useState } from "react";
import { Link, NavLink, useNavigate } from "react-router-dom";
import { useAuth } from "../context/AuthContext.jsx";
import { useToast } from "../context/ToastContext.jsx";
import Icon from "./Icon.jsx";
import UploadModal from "./UploadModal.jsx";
import { urlPhoto } from "../api/client.js";

// Le cadre des pages connectees : menu a gauche + barre du haut
export default function Shell({ children }) {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const notifier = useToast();
  const [q, setQ] = useState("");
  const [upload, setUpload] = useState(false);

  function chercher(e) {
    e.preventDefault();
    navigate(`/dashboard?q=${encodeURIComponent(q.trim())}`);
  }

  function sortir() {
    logout();
    navigate("/login");
    notifier("Vous êtes déconnecté");
  }

  const initiales = (user.alias || user.nom || "?").slice(0, 2).toUpperCase();

  return (
    <div className="shell">
      <aside className="sidebar">
        <Link to="/" className="marque">
          <span className="marque-icone"><Icon name="camera" /></span>Photobomb
        </Link>

        <nav>
          <NavLink to="/albums"><Icon name="album" />Albums</NavLink>
          <NavLink to="/dashboard"><Icon name="images" />Toutes les photos</NavLink>
          {/* TODO : pas encore dans le backend */}
          <span className="desactive" title="Bientôt"><Icon name="heart" />Favoris</span>
          <span className="desactive" title="Bientôt"><Icon name="users" />Partages</span>
        </nav>

        <div className="moi">
          <Link to="/profil" className="moi-infos">
            <span className="avatar">
              {user.photoProfil ? <img src={urlPhoto(user.photoProfil)} alt="Photo de profil" /> : initiales}
            </span>
            <span><strong>{user.nom}</strong><small>{user.email}</small></span>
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
            <input value={q} onChange={(e) => setQ(e.target.value)} placeholder="Rechercher une photo, un mot-clé..." aria-label="Rechercher" />
          </form>
          <Link to="/albums" className="btn btn-clair"><Icon name="folder" />Nouvel album</Link>
          <button className="btn btn-plein" onClick={() => setUpload(true)}><Icon name="upload" />Uploader</button>
        </header>
        <main className="page">{children}</main>
      </div>

      {upload && (
        <UploadModal
          onClose={() => setUpload(false)}
          onDone={() => {
            navigate("/dashboard");                              // on montre les nouvelles photos
            window.dispatchEvent(new Event("photos:changed"));  // et le Dashboard se recharge
          }}
        />
      )}
    </div>
  );
}
