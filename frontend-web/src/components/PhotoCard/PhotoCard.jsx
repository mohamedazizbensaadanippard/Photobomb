import { useRef, useState } from "react";
import { urlFichier } from "../../api/client.js";
import { useSurvol } from "../../utils/survol.js";
import Tags from "../Tags/Tags.jsx";

// Carte d'une photo.
// albums + onAlbum : (facultatif) le menu "Ajouter a un album"
// onOpen : (facultatif) clic sur l'image = ouvrir la visionneuse
function PhotoCard(props) {
  const photo = props.photo;
  const albums = props.albums || [];
  const [edition, setEdition] = useState(false);
  const [description, setDescription] = useState(photo.description || "");
  const [motsCles, setMotsCles] = useState(photo.motsCles || "");
  const [imageCassee, setImageCassee] = useState(false);
  const carte = useRef(null);

  // Survol : la carte monte de 8 px et grandit de 3 %, doucement (1,6 s)
  useSurvol(carte, (p) => {
    const el = carte.current;
    if (!el) return;
    el.style.transform = p > 0.001 ? `translateY(${-8 * p}px) scale(${1 + 0.03 * p})` : "";
    el.style.boxShadow = p > 0.001 ? `0 ${18 * p}px ${34 * p}px rgba(20, 40, 75, ${0.16 * p})` : "";
    el.style.zIndex = p > 0.001 ? "2" : "";
  });

  async function enregistrer() {
    await props.onSave(photo.id, description, motsCles);
    setEdition(false);
  }

  return (
    <div ref={carte} className="photo" style={{ "--i": props.index || 0 }} data-photo-id={photo.id}>
      <div className={props.onOpen ? "photo-img cliquable" : "photo-img"} onClick={() => props.onOpen && props.onOpen(photo.id)}>
        {imageCassee ? (
          <span className="photo-nom">{photo.nomFichier}</span>
        ) : (
          <img src={urlFichier(photo.nomFichier)} alt={photo.description || photo.nomFichier}
               loading="lazy" onError={() => setImageCassee(true)} />
        )}
      </div>

      {edition ? (
        <div className="photo-info">
          <input value={description} onChange={(e) => setDescription(e.target.value)} placeholder="Description" />
          <input value={motsCles} onChange={(e) => setMotsCles(e.target.value)} placeholder="Mots-clés (plage, été)" />
          <div className="ligne">
            <button className="btn btn-petit" onClick={enregistrer}>Enregistrer</button>
            <button className="lien" onClick={() => setEdition(false)}>Annuler</button>
          </div>
        </div>
      ) : (
        <div className="photo-info">
          <p>{photo.description || <em>Pas de description</em>}</p>
          <Tags motsCles={photo.motsCles} />
          {props.onAlbum && (
            <select className="choix-album" value={photo.album ? photo.album.id : ""}
                    onChange={(e) => props.onAlbum(photo.id, e.target.value ? Number(e.target.value) : null)}>
              <option value="">Aucun album</option>
              {albums.map((a) => <option key={a.id} value={a.id}>{a.nom}</option>)}
            </select>
          )}
          {/* Sprint 3 : pas de boutons sur un album partage (lecture seule) */}
          {!props.lectureSeule && (
            <div className="ligne">
              <button className="lien" onClick={() => setEdition(true)}>Modifier</button>
              <button className="lien danger" onClick={() => props.onDelete(photo.id)}>Supprimer</button>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
export default PhotoCard;
