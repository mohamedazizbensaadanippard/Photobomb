import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { useAuth } from "../context/AuthContext.jsx";
import { listerPhotos } from "../api/photos.js";
import { listerAlbums, albumsPartages } from "../api/albums.js";
import { urlFichier } from "../api/client.js";

// Tableau de bord : quelques chiffres, les dernieres photos et le nombre de photos par jour
function TableauDeBord() {
  const { user } = useAuth();
  const [photos, setPhotos] = useState([]);
  const [nbAlbums, setNbAlbums] = useState(0);
  const [nbPartages, setNbPartages] = useState(0);
  const [erreur, setErreur] = useState("");
  const [chargement, setChargement] = useState(true);

  // Charge les photos et les albums au demarrage de la page
  useEffect(() => {
    charger();
  }, []);

  async function charger() {
    try {
      const listePhotos = await listerPhotos(user.id);
      const albums = await listerAlbums(user.id);
      const partages = await albumsPartages();
      setPhotos(listePhotos);
      setNbAlbums(albums.length);
      setNbPartages(partages.length);
    } catch (err) {
      setErreur(err.message);
    } finally {
      setChargement(false);
    }
  }

  // Nombre de photos ajoutees ce mois-ci
  const moisActuel = new Date().toISOString().slice(0, 7); // ex : "2026-12"
  let photosDuMois = 0;
  for (const p of photos) {
    if ((p.dateUpload || "").startsWith(moisActuel)) {
      photosDuMois = photosDuMois + 1;
    }
  }

  // Nombre de photos par jour : { "2026-12-21": 3, "2026-12-18": 1, ... }
  const parJour = {};
  for (const p of photos) {
    const jour = p.datePriseDeVue || (p.dateUpload || "").slice(0, 10);
    if (parJour[jour]) {
      parJour[jour] = parJour[jour] + 1;
    } else {
      parJour[jour] = 1;
    }
  }
  // les jours les plus recents en premier
  const jours = Object.keys(parJour).sort().reverse();

  // la liste arrive triee de la plus recente a la plus ancienne
  const dernieres = photos.slice(0, 6);

  return (
    <>
      <div className="entete">
        <div>
          <h1>Tableau de bord</h1>
          <p className="sous-titre">Bonjour {user.alias || user.nom}, voici un résumé de vos photos</p>
        </div>
      </div>

      {erreur && <p className="erreur">{erreur}</p>}
      {chargement && <p className="sous-titre">Chargement...</p>}

      {!chargement && (
        <>
          <div className="stats">
            <div className="stat"><strong>{photos.length}</strong><span>Photos</span></div>
            <div className="stat"><strong>{nbAlbums}</strong><span>Albums</span></div>
            <div className="stat"><strong>{nbPartages}</strong><span>Albums partagés avec moi</span></div>
            <div className="stat"><strong>{photosDuMois}</strong><span>Ajoutées ce mois-ci</span></div>
          </div>

          <div className="bloc-titre">
            <h2>Dernières photos</h2>
            <Link to="/photos">Voir toutes les photos</Link>
          </div>
          {dernieres.length === 0 ? (
            <div className="vide"><p>Aucune photo pour le moment.</p></div>
          ) : (
            <div className="dernieres">
              {dernieres.map((p) => (
                <Link key={p.id} to="/photos" className="derniere">
                  <img src={urlFichier(p.nomFichier)} alt={p.description || p.nomFichier} />
                </Link>
              ))}
            </div>
          )}

          {jours.length > 0 && (
            <>
              <h2>Photos par date</h2>
              <table className="carte table-jours">
                <thead>
                  <tr><th>Date</th><th>Nombre de photos</th></tr>
                </thead>
                <tbody>
                  {jours.slice(0, 10).map((jour) => (
                    <tr key={jour}>
                      <td>{new Date(jour).toLocaleDateString("fr-FR", { dateStyle: "long" })}</td>
                      <td>{parJour[jour]}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </>
          )}
        </>
      )}
    </>
  );
}
export default TableauDeBord;
