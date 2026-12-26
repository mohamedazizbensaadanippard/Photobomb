import { useRef } from "react";
import { Link } from "react-router-dom";
import { urlFichier } from "../../api/client.js";
import { useSurvol } from "../../utils/survol.js";
import Icon from "../Icon/Icon.jsx";

// Couleurs des cases de la pellicule quand l'album n'a pas encore de photos
const TEINTES = ["#1aa6a6", "#f39a2b", "#173a6b", "#3cc8aa", "#6b7cae", "#e5b45a"];

// Carte d'album "pellicule" : au survol, toute la carte monte et une bande de film
// monte depuis le bas de la couverture en faisant defiler les photos de l'album.
function AlbumPellicule(props) {
  const album = props.album;
  const carte = useRef(null);
  const bande = useRef(null);
  const defile = useRef(null);
  const image = useRef(null);

  // Les cases : les vraies photos de l'album, sinon des couleurs. Au moins 6 cases.
  const photos = album.apercu && album.apercu.length > 0 ? album.apercu : null;
  const source = photos || TEINTES;
  const suite = [];
  while (suite.length < 6) suite.push(...source);
  const cases = [...suite, ...suite, ...suite]; // 3 fois la suite pour boucler sans saut

  // Defilement du film : on avance un peu a chaque image tant que la souris est sur la carte
  const film = useRef({ x: 0, actif: false, image: 0 });

  function rouler() {
    const f = film.current;
    const tour = defile.current.scrollWidth / 3; // largeur d'une suite
    f.x -= 0.35;
    if (-f.x >= tour) f.x += tour;
    defile.current.style.transform = `translateX(${f.x}px)`;
    if (f.actif) f.image = requestAnimationFrame(rouler);
  }

  function demarrerFilm() {
    film.current.actif = true;
    cancelAnimationFrame(film.current.image);
    film.current.image = requestAnimationFrame(rouler);
  }

  function arreterFilm() {
    film.current.actif = false;
  }

  // Survol : la carte monte, la pellicule sort, la couverture zoome un peu (1,4 s)
  useSurvol(carte, (p) => {
    if (!carte.current) return;
    const actif = p > 0.001;
    carte.current.style.transform = actif ? `translateY(${-8 * p}px) scale(${1 + 0.025 * p})` : "";
    carte.current.style.boxShadow = actif ? `0 ${18 * p}px ${34 * p}px rgba(20, 40, 75, ${0.16 * p})` : "";
    carte.current.style.zIndex = actif ? "2" : "";
    bande.current.style.transform = `translateY(${110 * (1 - p)}%)`;
    if (image.current) image.current.style.transform = `scale(${1 + 0.05 * p})`;
  }, 1400, demarrerFilm, arreterFilm);

  return (
    <article ref={carte} className="album" style={{ "--i": Math.min(props.index, 12) }}>
      <Link to={`/albums/${album.id}`} className="album-lien">
        <div className="album-couverture">
          {album.couverture ? (
            <img ref={image} src={urlFichier(album.couverture)} alt={album.nom} className="couverture-image" />
          ) : (
            <div ref={image} className="couverture-image" style={{ background: props.fondVide }} />
          )}

          {/* la pellicule, cachee sous le bord de la couverture au repos */}
          <div className="pellicule" ref={bande} aria-hidden="true">
            <div className="pellicule-images" ref={defile}>
              {cases.map((c, i) =>
                photos ? <img key={i} src={urlFichier(c)} alt="" loading="lazy" />
                       : <span key={i} style={{ background: c }} />
              )}
            </div>
          </div>

          <button className="bouton-couverture" onClick={(e) => props.onCouverture(e, album.id)}
                  title="Changer la couverture" aria-label={`Changer la couverture de ${album.nom}`}>
            <Icon name="camera" />
          </button>
        </div>

        <div className="album-bas">
          <h3>{album.nom}</h3>
          <small>{album.photoCount} photo{album.photoCount > 1 ? "s" : ""}</small>
        </div>
      </Link>
      <button className="lien danger album-supprimer" onClick={() => props.onSupprimer(album.id)}>Supprimer</button>
    </article>
  );
}
export default AlbumPellicule;
