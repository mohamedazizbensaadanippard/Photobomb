import { useEffect, useRef, useState } from "react";
import { useAuth } from "../context/AuthContext.jsx";
import { useToast } from "../context/ToastContext.jsx";
import { listerAlbums, creerAlbum, supprimerAlbum, changerCouverture } from "../api/albums.js";
import AlbumPellicule from "../components/AlbumPellicule/AlbumPellicule.jsx";
import Squelettes from "../components/Squelettes/Squelettes.jsx";
import Icon from "../components/Icon/Icon.jsx";

// Fonds de couverture pour les albums sans photo (couleurs du logo)
const COUVERTURES = [
  "linear-gradient(135deg, #3cc8aa, #1aa6a6)",
  "linear-gradient(135deg, #2f7fb8, #173a6b)",
  "linear-gradient(135deg, #f7b45a, #f39a2b)",
  "linear-gradient(135deg, #8fb8c9, #4f7f9a)",
];

function Albums() {
  const { user } = useAuth();
  const notifier = useToast();
  const [albums, setAlbums] = useState([]);
  const [erreur, setErreur] = useState("");
  const [chargement, setChargement] = useState(true);

  // Carte "+ Nouvel album" : on clique dessus, elle devient un petit formulaire
  const [creation, setCreation] = useState(false);
  const [nom, setNom] = useState("");

  // Changer la couverture : un seul champ fichier cache pour toute la page
  const inputCouverture = useRef(null);
  const [albumCouverture, setAlbumCouverture] = useState(null);

  async function charger() {
    try {
      setAlbums(await listerAlbums(user.id));
    } catch (err) {
      setErreur(err.message);
    } finally {
      setChargement(false);
    }
  }

  useEffect(() => { charger(); }, []);

  // Creer un album (formulaire de la derniere carte)
  async function handleSubmit(e) {
    e.preventDefault();
    if (!nom.trim()) return;
    try {
      await creerAlbum(user.id, nom.trim());
      setNom("");
      setCreation(false);
      notifier("Album créé");
      charger();
    } catch (err) {
      setErreur(err.message);
    }
  }

  async function supprimer(id) {
    if (!confirm("Supprimer cet album ? (les photos sont gardées)")) return;
    await supprimerAlbum(id);
    notifier("Album supprimé");
    charger();
  }

  function choisirCouverture(e, albumId) {
    e.preventDefault(); // le bouton est dans un lien : on n'ouvre pas l'album
    e.stopPropagation();
    setAlbumCouverture(albumId);
    inputCouverture.current.click();
  }

  async function nouvelleCouverture(e) {
    const fichier = e.target.files[0];
    e.target.value = "";
    if (!fichier || !albumCouverture) return;
    try {
      await changerCouverture(albumCouverture, fichier);
      notifier("Couverture mise à jour");
      charger();
    } catch (err) {
      notifier(err.message, "erreur");
    }
  }

  // total des photos rangees dans les albums
  const totalPhotos = albums.reduce((somme, a) => somme + a.photoCount, 0);

  return (
    <>
      <div className="entete">
        <div>
          <h1>Mes albums</h1>
          <p className="sous-titre">
            {albums.length} album{albums.length > 1 ? "s" : ""} · {totalPhotos} photo{totalPhotos > 1 ? "s" : ""}
          </p>
        </div>
      </div>

      {erreur && <p className="erreur">{erreur}</p>}
      {chargement && <Squelettes type="album" />}

      <input ref={inputCouverture} type="file" accept="image/*" hidden onChange={nouvelleCouverture} />

      {!chargement && (
        <div className="grille-albums">
          {albums.map((a, i) => (
            <AlbumPellicule key={a.id} album={a} index={i}
                            fondVide={COUVERTURES[a.id % COUVERTURES.length]}
                            onCouverture={choisirCouverture} onSupprimer={supprimer} />
          ))}

          {/* derniere carte : creer un album */}
          {creation ? (
            <form className="album-nouveau" onSubmit={handleSubmit}>
              <input autoFocus value={nom} onChange={(e) => setNom(e.target.value)} placeholder="Nom de l'album" />
              <div className="ligne">
                <button className="btn btn-petit" type="submit">Créer</button>
                <button className="lien" type="button" onClick={() => { setCreation(false); setNom(""); }}>Annuler</button>
              </div>
            </form>
          ) : (
            <button className="album-nouveau" onClick={() => setCreation(true)}>
              <Icon name="plus" />
              Nouvel album
            </button>
          )}
        </div>
      )}
    </>
  );
}
export default Albums;
