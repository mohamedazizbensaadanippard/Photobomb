import { useEffect, useState } from "react";
import { listerAlbums, creerAlbum, supprimerAlbum } from "../api/albums.js";
import { useToast } from "../context/ToastContext.jsx";
import Bouton from "../components/Bouton.jsx";
import Squelettes from "../components/Squelettes.jsx";

// Couvertures de remplacement, en attendant les vraies photos (Sprint 2)
const COUVERTURES = [
  "linear-gradient(135deg,#e8a87c,#b5523b)",
  "linear-gradient(135deg,#8fb8a8,#3d6b5e)",
  "linear-gradient(135deg,#e9c46a,#c1673a)",
  "linear-gradient(135deg,#a8b5d6,#4a5a8a)",
  "linear-gradient(135deg,#d9a5b3,#8a3f55)",
];

export default function Albums() {
  const [albums, setAlbums] = useState([]);
  const [nom, setNom] = useState("");
  const [erreur, setErreur] = useState("");
  const [chargement, setChargement] = useState(true);
  const [envoi, setEnvoi] = useState(false);
  const notifier = useToast();

  async function charger() {
    try { setAlbums(await listerAlbums()); }
    catch (err) { setErreur(err.message); }
    finally { setChargement(false); }
  }

  useEffect(() => { charger(); }, []);

  async function creer(e) {
    e.preventDefault();
    setErreur("");
    setEnvoi(true);
    try {
      await creerAlbum(nom);
      setNom("");
      notifier("Album créé");
      charger();
    } catch (err) { setErreur(err.message); }
    finally { setEnvoi(false); }
  }

  async function supprimer(id) {
    if (!confirm("Supprimer cet album ? (les photos sont gardées)")) return;
    try {
      await supprimerAlbum(id);
      notifier("Album supprimé");
      charger();
    } catch (err) {
      notifier(err.message, "erreur");
    }
  }

  return (
    <>
      <div className="entete">
        <div>
          <h1>Mes albums</h1>
          <p className="sous-titre">{albums.length} album{albums.length > 1 ? "s" : ""}</p>
        </div>
        <form className="nouveau" onSubmit={creer}>
          <input value={nom} onChange={(e) => setNom(e.target.value)} placeholder="Nom du nouvel album" required />
          <Bouton className="btn btn-plein" type="submit" chargement={envoi}>Créer</Bouton>
        </form>
      </div>

      {erreur && <p className="erreur">{erreur}</p>}
      {chargement && <Squelettes type="album" />}
      {!chargement && !erreur && albums.length === 0 && <p>Aucun album pour le moment.</p>}

      {/* TODO : cliquer sur un album pour voir ses photos, afficher la vraie couverture */}
      <div className="grille-albums">
        {albums.map((a, i) => (
          <article key={a.id} className="album" style={{ "--i": Math.min(i, 12) }}>
            <div className="album-couverture">
              <div style={{ background: COUVERTURES[a.id % COUVERTURES.length] }} />
            </div>
            <div className="album-bas">
              <h3>{a.nom}</h3>
              <button className="lien danger" onClick={() => supprimer(a.id)}>Supprimer</button>
            </div>
            {Array.isArray(a.photos) && <small>{a.photos.length} photos</small>}
          </article>
        ))}
      </div>
    </>
  );
}
