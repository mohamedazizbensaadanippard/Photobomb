import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { albumsPartages } from "../api/albums.js";
import { urlFichier } from "../api/client.js";

// Sprint 3 : les albums que d'autres utilisateurs ont partages avec moi (lecture seule)
function AlbumsPartages() {
  const [albums, setAlbums] = useState([]);
  const [erreur, setErreur] = useState("");
  const [chargement, setChargement] = useState(true);

  // Charge la liste au demarrage de la page
  useEffect(() => {
    charger();
  }, []);

  async function charger() {
    try {
      setAlbums(await albumsPartages());
    } catch (err) {
      setErreur(err.message);
    } finally {
      setChargement(false);
    }
  }

  return (
    <>
      <div className="entete">
        <div>
          <h1>Partagés avec moi</h1>
          <p className="sous-titre">Les albums que d'autres utilisateurs vous ont partagés</p>
        </div>
      </div>

      {erreur && <p className="erreur">{erreur}</p>}
      {chargement && <p className="sous-titre">Chargement...</p>}
      {!chargement && !erreur && albums.length === 0 && (
        <div className="vide"><p>Personne ne vous a encore partagé d'album.</p></div>
      )}

      <div className="grille">
        {albums.map((a) => (
          <Link key={a.id} to={"/albums/" + a.id} className="carte album-partage">
            {a.couverture ? (
              <img src={urlFichier(a.couverture)} alt={a.nom} />
            ) : (
              <div className="album-partage-vide">Album vide</div>
            )}
            <strong>{a.nom}</strong>
            <small>
              Partagé par {a.proprietaire.alias || a.proprietaire.nom} · {a.photoCount} photo{a.photoCount > 1 ? "s" : ""}
            </small>
          </Link>
        ))}
      </div>
    </>
  );
}
export default AlbumsPartages;
