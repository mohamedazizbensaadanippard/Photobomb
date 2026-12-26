import { useEffect, useState } from "react";
import { useSearchParams } from "react-router-dom";
import { useAuth } from "../context/AuthContext.jsx";
import { useToast } from "../context/ToastContext.jsx";
import { listerPhotos, chercherPhotos, modifierPhoto, supprimerPhoto, changerAlbum } from "../api/photos.js";
import { listerAlbums } from "../api/albums.js";
import { urlFichier } from "../api/client.js";
import { envolerVers, developper } from "../utils/animations.js";
import PhotoCard from "../components/PhotoCard/PhotoCard.jsx";
import PhotoViewer from "../components/PhotoViewer/PhotoViewer.jsx";
import Squelettes from "../components/Squelettes/Squelettes.jsx";

// Regroupe les photos par date (date de prise de vue, sinon date d'upload)
function grouperParDate(photos) {
  const groupes = {};
  for (const p of photos) {
    const date = p.datePriseDeVue || (p.dateUpload || "").slice(0, 10);
    if (!groupes[date]) groupes[date] = [];
    groupes[date].push(p);
  }
  return Object.entries(groupes).sort((a, b) => b[0].localeCompare(a[0]));
}

// Toutes les photos, rangees par date (et resultats de la barre de recherche)
function Photos() {
  const { user } = useAuth();
  const notifier = useToast();
  const [params] = useSearchParams();
  const mot = params.get("q") || ""; // vient de la barre de recherche (Shell.jsx)
  const [photos, setPhotos] = useState([]);
  const [albums, setAlbums] = useState([]);
  const [erreur, setErreur] = useState("");
  const [chargement, setChargement] = useState(true);
  const [ouverte, setOuverte] = useState(null);   // index de la photo ouverte dans la visionneuse
  const [arrivees, setArrivees] = useState(null); // photos qui viennent d'etre envoyees

  async function charger() {
    try {
      setErreur("");
      const liste = mot ? await chercherPhotos(user.id, mot) : await listerPhotos(user.id);
      setPhotos(liste);
    } catch (err) {
      setErreur(err.message);
    } finally {
      setChargement(false);
    }
  }

  // recharger quand la recherche change
  useEffect(() => { charger(); }, [mot]);

  // la liste des albums sert au menu "Ajouter a un album"
  useEffect(() => { listerAlbums(user.id).then(setAlbums).catch(() => {}); }, []);

  // Apres un upload (Shell.jsx) : on recharge, puis on anime les nouvelles photos
  useEffect(() => {
    async function apresUpload(e) {
      await charger();
      if (e.detail && e.detail.nouvelles.length > 0) setArrivees(e.detail);
    }
    window.addEventListener("photos-changees", apresUpload);
    return () => window.removeEventListener("photos-changees", apresUpload);
  }, [mot]);

  // Chaque nouvelle photo vole du bouton "Ajouter des photos" vers sa place, puis "se developpe"
  useEffect(() => {
    if (!arrivees) return;
    arrivees.nouvelles.forEach((id, i) => {
      const cible = document.querySelector(`[data-photo-id="${id}"] .photo-img`);
      const photo = photos.find((p) => p.id === id);
      if (!cible || !photo) return;
      cible.style.visibility = "hidden";
      setTimeout(() => {
        envolerVers(arrivees.depart, cible, urlFichier(photo.nomFichier)).then(() => {
          cible.style.visibility = "";
          developper(cible);
        });
      }, i * 250);
    });
    setArrivees(null);
  }, [photos, arrivees]);

  async function sauvegarder(id, description, motsCles) {
    await modifierPhoto(id, description, motsCles);
    notifier("Photo modifiée");
    charger();
  }

  async function supprimer(id) {
    if (!confirm("Supprimer cette photo ?")) return;
    await supprimerPhoto(id);
    notifier("Photo supprimée");
    charger();
  }

  async function mettreDansAlbum(photoId, albumId) {
    try {
      await changerAlbum(photoId, albumId);
      notifier(albumId ? "Photo ajoutée à l'album" : "Photo retirée de l'album");
      charger();
    } catch (err) {
      setErreur(err.message);
    }
  }

  // Meme ordre que l'affichage (par date) : sert aux fleches de la visionneuse
  const groupes = grouperParDate(photos);
  const ordre = groupes.flatMap(([, liste]) => liste);
  const ouvrir = (id) => setOuverte(ordre.findIndex((p) => p.id === id));

  return (
    <>
      <div className="entete">
        <div>
          <h1>{mot ? `Résultats pour "${mot}"` : "Toutes les photos"}</h1>
          <p className="sous-titre">{photos.length} photo{photos.length > 1 ? "s" : ""}</p>
        </div>
      </div>

      {erreur && <p className="erreur">{erreur}</p>}
      {chargement && <Squelettes />}
      {!chargement && !erreur && photos.length === 0 && (
        <div className="vide">
          <p>{mot ? `Aucune photo ne correspond à "${mot}".` : "Aucune photo pour le moment. Cliquez sur « Ajouter des photos » pour commencer."}</p>
        </div>
      )}

      {groupes.map(([date, liste]) => (
        <section key={date}>
          <h2>{date ? new Date(date).toLocaleDateString("fr-FR", { dateStyle: "long" }) : "Sans date"}</h2>
          <div className="grille">
            {liste.map((p, i) => (
              <PhotoCard key={p.id} index={Math.min(i, 12)} photo={p} onSave={sauvegarder} onDelete={supprimer}
                         albums={albums} onAlbum={mettreDansAlbum} onOpen={ouvrir} />
            ))}
          </div>
        </section>
      ))}

      {ouverte !== null && ouverte >= 0 && (
        <PhotoViewer photos={ordre} index={ouverte} onIndex={setOuverte} onClose={() => setOuverte(null)} />
      )}
    </>
  );
}
export default Photos;
