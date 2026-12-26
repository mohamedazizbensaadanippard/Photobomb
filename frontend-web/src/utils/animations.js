// Petites fonctions d'animation (Web Animations API, sans librairie)

// Les animations sont toujours jouees, meme si l'ordinateur demande moins d'animations.
// Pour respecter ce reglage plus tard, remettre :
//   window.matchMedia("(prefers-reduced-motion: reduce)").matches
export const mouvementReduit = () => false;

// Fait voler une miniature depuis un rectangle de depart (le bouton Uploader)
// jusqu'a un element de la page (la carte de la photo). Renvoie une promesse.
export function envolerVers(depart, cible, src) {
  if (!depart || !cible || mouvementReduit()) return Promise.resolve();
  const arrivee = cible.getBoundingClientRect();

  const vol = document.createElement("div");
  vol.className = "vol-photo";
  if (src) {
    const img = document.createElement("img");
    img.src = src;
    img.alt = "";
    vol.appendChild(img);
  }
  document.body.appendChild(vol);

  const debut = { left: depart.left, top: depart.top, width: depart.width, height: depart.height };
  const fin = { left: arrivee.left, top: arrivee.top, width: arrivee.width, height: arrivee.height };
  const milieu = { left: debut.left - 80, top: debut.top + 90, width: 110, height: 110 };
  const px = (r) => ({ left: r.left + "px", top: r.top + "px", width: r.width + "px", height: r.height + "px" });

  const animation = vol.animate(
    [
      { ...px(debut), opacity: 0.2, transform: "scale(.6)" },
      { ...px(milieu), opacity: 1, transform: "rotate(-10deg) scale(1.1)", offset: 0.35 },
      { ...px(fin), opacity: 1, transform: "none" },
    ],
    { duration: 850, easing: "cubic-bezier(.3,.7,.2,1)" }
  );
  return animation.finished.catch(() => {}).then(() => vol.remove());
}

// La photo "se developpe" : du noir et blanc delave vers la couleur
export function developper(element) {
  if (!element || mouvementReduit()) return;
  element.animate(
    [
      { filter: "grayscale(1) brightness(1.8) contrast(.6)" },
      { filter: "grayscale(.4) brightness(1.15)", offset: 0.6 },
      { filter: "none" },
    ],
    { duration: 1400, easing: "ease-out" }
  );
}
