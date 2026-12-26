import { useEffect, useRef, useState } from "react";
import { urlFichier } from "../../api/client.js";
import Commentaires from "../Commentaires/Commentaires.jsx";
import Tags from "../Tags/Tags.jsx";
import { mouvementReduit } from "../../utils/animations.js";

// Miniature d'une photo dans la grille (pour partir de la et y revenir)
const miniature = (id) => document.querySelector(`[data-photo-id="${id}"] .photo-img`);

// Deplacement + taille (meme echelle en largeur et hauteur : la photo n'est pas deformee)
function depuis(mini, cadre) {
  const dx = (mini.left + mini.width / 2) - (cadre.left + cadre.width / 2);
  const dy = (mini.top + mini.height / 2) - (cadre.top + cadre.height / 2);
  const echelle = Math.max(mini.width / cadre.width, mini.height / cadre.height);
  return `translate(${dx}px, ${dy}px) scale(${echelle})`;
}

// Visionneuse : la photo entiere (pas coupee, pas de zoom), qui grandit depuis sa place dans la grille.
// Fleches gauche/droite pour changer de photo, Echap ou clic dehors pour fermer.
function PhotoViewer(props) {
  const photos = props.photos;
  const index = props.index;
  const photo = photos[index];
  const cadre = useRef(null);
  const premiere = useRef(true);
  const [pret, setPret] = useState(false);
  const [fermeture, setFermeture] = useState(false);
  const [cassee, setCassee] = useState(false);

  useEffect(() => { setPret(false); setCassee(false); }, [index]);

  // Quand l'image est chargee on connait sa vraie taille : on lance l'animation
  function animerOuverture() {
    const el = cadre.current;
    if (!el) return;
    if (mouvementReduit()) { premiere.current = false; return setPret(true); }

    const mini = miniature(photo.id);
    let animation;
    if (premiere.current && mini) {
      animation = el.animate(
        [{ transform: depuis(mini.getBoundingClientRect(), el.getBoundingClientRect()), opacity: 0.6 },
         { transform: "none", opacity: 1 }],
        { duration: 550, easing: "cubic-bezier(.2,.8,.2,1)" }
      );
    } else {
      animation = el.animate([{ opacity: 0, transform: "scale(.97)" }, { opacity: 1, transform: "none" }], { duration: 280 });
    }
    premiere.current = false;
    animation.finished.then(() => setPret(true)).catch(() => {});
  }

  // Fermeture : la photo retourne a sa place dans la grille
  function fermer() {
    if (fermeture) return;
    setFermeture(true);
    setPret(false);
    const el = cadre.current;
    const mini = photo && miniature(photo.id);
    if (!el || !mini || mouvementReduit()) return props.onClose();
    el.animate(
      [{ transform: "none", opacity: 1 }, { transform: depuis(mini.getBoundingClientRect(), el.getBoundingClientRect()), opacity: 0.4 }],
      { duration: 400, easing: "cubic-bezier(.4,0,.2,1)", fill: "forwards" }
    ).finished.then(props.onClose).catch(props.onClose);
  }

  const precedente = () => props.onIndex((index - 1 + photos.length) % photos.length);
  const suivante = () => props.onIndex((index + 1) % photos.length);

  // Clavier + pas de defilement de la page derriere
  useEffect(() => {
    function touche(e) {
      if (e.target.tagName === "INPUT") return; // on ecrit un commentaire : les touches ne changent pas de photo
      if (e.key === "Escape") fermer();
      if (e.key === "ArrowLeft" && photos.length > 1) precedente();
      if (e.key === "ArrowRight" && photos.length > 1) suivante();
    }
    window.addEventListener("keydown", touche);
    const avant = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => {
      window.removeEventListener("keydown", touche);
      document.body.style.overflow = avant;
    };
  });

  if (!photo) return null;

  return (
    <div className={`visionneuse ${fermeture ? "visionneuse-sortie" : ""}`} role="dialog" aria-modal="true"
         aria-label={photo.description || photo.nomFichier} onClick={fermer}>
      <div className="visionneuse-cadre" ref={cadre} onClick={(e) => e.stopPropagation()}>
        {cassee ? (
          <div className="visionneuse-vide">{photo.nomFichier}</div>
        ) : (
          <img key={photo.id} src={urlFichier(photo.nomFichier)} alt={photo.description || photo.nomFichier}
               onLoad={animerOuverture} onError={() => { setCassee(true); setPret(true); }} />
        )}
      </div>

      <div className={`visionneuse-legende ${pret ? "visible" : ""}`} onClick={(e) => e.stopPropagation()}>
        <p>{photo.description || "Sans description"}</p>
        <Tags motsCles={photo.motsCles} />
        {photos.length > 1 && <small>{index + 1} / {photos.length}</small>}
      </div>

      {/* Sprint 3 : commentaires de la photo, a droite */}
      <div className={`visionneuse-commentaires ${pret ? "visible" : ""}`} onClick={(e) => e.stopPropagation()}>
        <Commentaires photoId={photo.id} />
      </div>

      <button className="visionneuse-btn fermer" onClick={(e) => { e.stopPropagation(); fermer(); }} aria-label="Fermer">✕</button>
      {photos.length > 1 && (
        <>
          <button className="visionneuse-btn gauche" onClick={(e) => { e.stopPropagation(); precedente(); }} aria-label="Photo précédente">‹</button>
          <button className="visionneuse-btn droite" onClick={(e) => { e.stopPropagation(); suivante(); }} aria-label="Photo suivante">›</button>
        </>
      )}
    </div>
  );
}
export default PhotoViewer;
