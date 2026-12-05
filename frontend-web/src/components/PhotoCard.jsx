import { useState } from "react";
import { urlPhoto } from "../api/client.js";

export default function PhotoCard({ photo, onSave, onDelete, index = 0 }) {
  const [edition, setEdition] = useState(false);
  const [imageCassee, setImageCassee] = useState(false); // fichier absent du serveur (anciennes données de test)
  const [description, setDescription] = useState(photo.description || "");
  const [motsCles, setMotsCles] = useState(photo.motsCles || "");
  const [erreur, setErreur] = useState("");

  async function enregistrer() {
    setErreur("");
    try {
      await onSave(photo.id, description, motsCles);
      setEdition(false);
    } catch (err) {
      setErreur(err.message); // on reste en mode édition
    }
  }

  function annuler() {
    setDescription(photo.description || "");
    setMotsCles(photo.motsCles || "");
    setErreur("");
    setEdition(false);
  }

  return (
    <div className="photo" style={{ "--i": index }}>
      <div className="photo-img">
        {imageCassee ? (
          photo.nomFichier
        ) : (
          <img src={urlPhoto(photo.nomFichier)} alt={photo.description || "Photo"} loading="lazy" onError={() => setImageCassee(true)} />
        )}
      </div>

      {edition ? (
        <div className="photo-info">
          <input value={description} maxLength={255} onChange={(e) => setDescription(e.target.value)} placeholder="Description" />
          <input value={motsCles} maxLength={255} onChange={(e) => setMotsCles(e.target.value)} placeholder="Mots-clés (plage, été)" />
          {erreur && <p className="erreur">{erreur}</p>}
          <div className="ligne">
            <button onClick={enregistrer}>Enregistrer</button>
            <button className="lien" onClick={annuler}>Annuler</button>
          </div>
        </div>
      ) : (
        <div className="photo-info">
          <p>{photo.description || <em>Pas de description</em>}</p>
          {photo.motsCles && <small>{photo.motsCles}</small>}
          <div className="ligne">
            <button className="lien" onClick={() => setEdition(true)}>Modifier</button>
            <button className="lien danger" onClick={() => onDelete(photo.id)}>Supprimer</button>
          </div>
        </div>
      )}
    </div>
  );
}
