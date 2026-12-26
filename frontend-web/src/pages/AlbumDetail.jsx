import { useEffect, useRef, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { useAuth } from "../context/AuthContext.jsx";
import { useToast } from "../context/ToastContext.jsx";
import { listerAlbums, photosDeLAlbum, renommerAlbum, changerCouverture, retirerCouverture,
         trouverAlbum, partagerAlbum, retirerPartage } from "../api/albums.js";
import { modifierPhoto, supprimerPhoto, changerAlbum, uploaderPhoto } from "../api/photos.js";
import PhotoCard from "../components/PhotoCard/PhotoCard.jsx";
import PhotoViewer from "../components/PhotoViewer/PhotoViewer.jsx";
import Squelettes from "../components/Squelettes/Squelettes.jsx";

// Page d'un album : ses photos, renommer, changer la couverture, ajouter des photos, partager.
// Si l'album a ete partage avec moi, je le vois en lecture seule.
function AlbumDetail() {
  const { id } = useParams();
  const { user } = useAuth();
  const notifier = useToast();
  const [album, setAlbum] = useState(null);
  const [albums, setAlbums] = useState([]); // tous les albums (pour deplacer une photo)
  const [photos, setPhotos] = useState([]);
  const [nom, setNom] = useState("");
  const [renommage, setRenommage] = useState(false);
  const [erreur, setErreur] = useState("");
  const [chargement, setChargement] = useState(true);
  const [ouverte, setOuverte] = useState(null); // index de la photo ouverte dans la visionneuse
  const inputCouverture = useRef(null);
  const inputPhotos = useRef(null);
  const [envoi, setEnvoi] = useState(false);
  // Sprint 3 : partage
  const [email, setEmail] = useState("");
  const [erreurPartage, setErreurPartage] = useState({});

  // vrai si je suis le proprietaire (sinon l'album est partage avec moi)
  const estProprietaire = album !== null && album.proprietaire.id === user.id;

  async function charger() {
    try {
      setErreur("");
      const courant = await trouverAlbum(id);
      setAlbum(courant);
      setNom(courant.nom);
      setPhotos(await photosDeLAlbum(id));
      // mes albums, pour pouvoir deplacer une photo (seulement si l'album est a moi)
      if (courant.proprietaire.id === user.id) {
        setAlbums(await listerAlbums(user.id));
      }
    } catch (err) {
      setErreur(err.message);
    } finally {
      setChargement(false);
    }
  }

  useEffect(() => { charger(); }, [id]);

  // Renommer l'album (formulaire du haut)
  async function handleSubmit(e) {
    e.preventDefault();
    try {
      await renommerAlbum(id, nom);
      notifier("Album renommé");
      setRenommage(false);
      charger();
    } catch (err) {
      setErreur(err.message);
    }
  }

  async function nouvelleCouverture(e) {
    const fichier = e.target.files[0];
    e.target.value = "";
    if (!fichier) return;
    try {
      await changerCouverture(id, fichier);
      notifier("Couverture mise à jour");
      charger();
    } catch (err) {
      notifier(err.message, "erreur");
    }
  }

  async function couvertureAuto() {
    try {
      await retirerCouverture(id);
      notifier("Couverture automatique");
      charger();
    } catch (err) {
      notifier(err.message, "erreur");
    }
  }

  async function sauvegarder(photoId, description, motsCles) {
    await modifierPhoto(photoId, description, motsCles);
    notifier("Photo modifiée");
    charger();
  }

  async function supprimer(photoId) {
    if (!confirm("Supprimer cette photo ?")) return;
    await supprimerPhoto(photoId);
    notifier("Photo supprimée");
    charger();
  }

  async function mettreDansAlbum(photoId, albumId) {
    try {
      await changerAlbum(photoId, albumId);
      notifier(albumId ? "Photo déplacée" : "Photo retirée de l'album");
      charger();
    } catch (err) {
      setErreur(err.message);
    }
  }

  // Ajouter des photos directement dans cet album
  async function ajouterPhotos(e) {
    const fichiers = Array.from(e.target.files);
    e.target.value = "";
    if (fichiers.length === 0) return;
    setEnvoi(true);
    try {
      for (const fichier of fichiers) {
        await uploaderPhoto(user.id, fichier, () => {}, id);
      }
      notifier(fichiers.length > 1 ? fichiers.length + " photos ajoutées" : "Photo ajoutée");
      charger();
    } catch (err) {
      notifier(err.message, "erreur");
    } finally {
      setEnvoi(false);
    }
  }

  // Sprint 3 : partager l'album avec quelqu'un (par son email)
  async function handleSubmitPartage(e) {
    e.preventDefault();

    let newerreur = {};
    if (email === "") {
      newerreur.email = "Veuillez indiquer un email";
    } else if (!/\S+@\S+\.\S+/.test(email)) {
      newerreur.email = "Veuillez introduire un email valide";
    }
    if (Object.keys(newerreur).length > 0) {
      setErreurPartage(newerreur);
      return;
    }

    setErreurPartage({});
    try {
      await partagerAlbum(id, email);
      notifier("Album partagé avec " + email);
      setEmail("");
      charger();
    } catch (err) {
      setErreurPartage({ email: err.message }); // ex : "Aucun utilisateur avec cet email"
    }
  }

  // Sprint 3 : ne plus partager avec cette personne
  async function arreterPartage(inviteId) {
    try {
      await retirerPartage(id, inviteId);
      notifier("Partage retiré");
      charger();
    } catch (err) {
      notifier(err.message, "erreur");
    }
  }

  function ouvrir(photoId) {
    setOuverte(photos.findIndex((p) => p.id === photoId));
  }

  return (
    <>
      {estProprietaire || album === null ? (
        <Link to="/albums" className="retour">&larr; Mes albums</Link>
      ) : (
        <Link to="/partages" className="retour">&larr; Partagés avec moi</Link>
      )}

      <div className="entete">
        <div>
          {renommage ? (
            <form className="ligne" onSubmit={handleSubmit}>
              <input value={nom} onChange={(e) => setNom(e.target.value)} required />
              <button className="btn btn-petit" type="submit">Enregistrer</button>
              <button className="lien" type="button" onClick={() => { setRenommage(false); setNom(album.nom); }}>Annuler</button>
            </form>
          ) : (
            <h1>{album ? album.nom : "Album"}</h1>
          )}
          <p className="sous-titre">
            {photos.length} photo{photos.length > 1 ? "s" : ""}
            {album && !estProprietaire && " · partagé par " + (album.proprietaire.alias || album.proprietaire.nom)}
          </p>
        </div>

        {estProprietaire && !renommage && (
          <div className="ligne">
            <input ref={inputPhotos} type="file" accept="image/*" multiple hidden onChange={ajouterPhotos} />
            <button className="btn btn-orange" onClick={() => inputPhotos.current.click()} disabled={envoi}>
              {envoi ? "Envoi..." : "Ajouter des photos"}
            </button>
            <button className="btn btn-clair" onClick={() => setRenommage(true)}>Renommer</button>
            <input ref={inputCouverture} type="file" accept="image/*" hidden onChange={nouvelleCouverture} />
            <button className="btn btn-clair" onClick={() => inputCouverture.current.click()}>Changer la couverture</button>
            {album.couverturePerso && <button className="lien" onClick={couvertureAuto}>Couverture automatique</button>}
          </div>
        )}
      </div>

      {erreur && <p className="erreur">{erreur}</p>}
      {chargement && <Squelettes />}
      {!chargement && !erreur && photos.length === 0 && (
        <div className="vide">
          <p>{estProprietaire
            ? "Cet album est vide. Cliquez sur « Ajouter des photos » ou utilisez le menu de chaque photo dans « Toutes les photos »."
            : "Cet album est vide."}</p>
        </div>
      )}

      <div className="grille">
        {photos.map((p, i) => (
          <PhotoCard key={p.id} index={Math.min(i, 12)} photo={p} onSave={sauvegarder} onDelete={supprimer}
                     albums={albums} onAlbum={estProprietaire ? mettreDansAlbum : null} onOpen={ouvrir}
                     lectureSeule={!estProprietaire} />
        ))}
      </div>

      {/* Sprint 3 : partage (seulement pour le proprietaire) */}
      {estProprietaire && (
        <div className="carte partage">
          <h2>Partager l'album</h2>
          <form className="ligne" onSubmit={handleSubmitPartage} noValidate>
            <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="Email de la personne" />
            <button className="btn btn-petit" type="submit">Partager</button>
          </form>
          {erreurPartage.email && (<span className="erreur-champ">{erreurPartage.email}</span>)}

          {album.partageAvec.length === 0 ? (
            <p className="sous-titre">Cet album n'est partagé avec personne.</p>
          ) : (
            <ul className="liste-partage">
              {album.partageAvec.map((u) => (
                <li key={u.id}>
                  <span>{u.alias || u.nom} <small>({u.email})</small></span>
                  <button className="lien danger" onClick={() => arreterPartage(u.id)}>Retirer</button>
                </li>
              ))}
            </ul>
          )}
        </div>
      )}

      {ouverte !== null && ouverte >= 0 && (
        <PhotoViewer photos={photos} index={ouverte} onIndex={setOuverte} onClose={() => setOuverte(null)} />
      )}
    </>
  );
}
export default AlbumDetail;
