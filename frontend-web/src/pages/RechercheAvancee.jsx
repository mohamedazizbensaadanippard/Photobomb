import { useState } from "react";
import { useAuth } from "../context/AuthContext.jsx";
import { chercherParMetadonnees } from "../api/photos.js";
import { urlFichier } from "../api/client.js";

// Taille du fichier lisible : 245 Ko, 1.2 Mo...
function afficherTaille(octets) {
  if (!octets) return "Taille inconnue";
  if (octets < 1024 * 1024) return Math.round(octets / 1024) + " Ko";
  return (octets / (1024 * 1024)).toFixed(1) + " Mo";
}

// Recherche par metadonnees : une periode et un format de fichier
function RechercheAvancee() {
  const { user } = useAuth();
  const [dateDebut, setDateDebut] = useState("");
  const [dateFin, setDateFin] = useState("");
  const [format, setFormat] = useState("");
  const [erreur, setErreur] = useState({});
  const [resultats, setResultats] = useState([]);
  const [recherche, setRecherche] = useState(false); // vrai apres la premiere recherche

  async function handleSubmit(e) {
    e.preventDefault();

    let newerreur = {};
    if (dateDebut === "" && dateFin === "" && format === "") {
      newerreur.general = "Choisissez au moins une date ou un format";
    }
    if (dateDebut !== "" && dateFin !== "" && dateDebut > dateFin) {
      newerreur.dateFin = "La date de fin doit être après la date de début";
    }
    if (Object.keys(newerreur).length > 0) {
      setErreur(newerreur);
      return;
    }

    setErreur({});
    try {
      const photos = await chercherParMetadonnees(user.id, dateDebut, dateFin, format);
      setResultats(photos);
      setRecherche(true);
    } catch (err) {
      setErreur({ general: err.message });
    }
  }

  return (
    <>
      <div className="entete">
        <div>
          <h1>Recherche avancée</h1>
          <p className="sous-titre">Retrouver une photo par sa date ou son format</p>
        </div>
      </div>

      <form className="carte formulaire meta-form" onSubmit={handleSubmit} noValidate>
        {erreur.general && <p className="erreur">{erreur.general}</p>}
        <div className="meta-champs">
          <label htmlFor="dateDebut">Du
            <input type="date" id="dateDebut" value={dateDebut} onChange={(e) => setDateDebut(e.target.value)} />
          </label>
          <label htmlFor="dateFin">Au
            <input type="date" id="dateFin" value={dateFin} onChange={(e) => setDateFin(e.target.value)} />
            {erreur.dateFin && (<span className="erreur-champ">{erreur.dateFin}</span>)}
          </label>
          <label htmlFor="format">Format
            <select id="format" value={format} onChange={(e) => setFormat(e.target.value)}>
              <option value="">Tous</option>
              <option value="jpg">JPG</option>
              <option value="jpeg">JPEG</option>
              <option value="png">PNG</option>
              <option value="gif">GIF</option>
              <option value="webp">WEBP</option>
            </select>
          </label>
        </div>
        <button className="btn btn-orange" type="submit">Rechercher</button>
      </form>

      {recherche && resultats.length === 0 && (
        <div className="vide"><p>Aucune photo ne correspond à ces critères.</p></div>
      )}

      {resultats.length > 0 && (
        <>
          <p className="sous-titre">{resultats.length} photo{resultats.length > 1 ? "s" : ""} trouvée{resultats.length > 1 ? "s" : ""}</p>
          <div className="grille">
            {resultats.map((p) => (
              <div key={p.id} className="carte meta-photo">
                <img src={urlFichier(p.nomFichier)} alt={p.description} />
                <strong>{p.description}</strong>
                <small>
                  {(p.datePriseDeVue || p.dateUpload || "").slice(0, 10)}
                  {" · "}{(p.format || "").toUpperCase()}
                  {" · "}{afficherTaille(p.taille)}
                </small>
              </div>
            ))}
          </div>
        </>
      )}
    </>
  );
}
export default RechercheAvancee;
