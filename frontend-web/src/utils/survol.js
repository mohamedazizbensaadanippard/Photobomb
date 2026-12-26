import { useEffect } from "react";

// Courbe "easy ease" : demarre doucement, accelere, puis ralentit a la fin
export const ease = (t) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);

// Hook pour animer un element au survol de la souris.
// - ref : l'element a surveiller
// - dessiner(p) : fonction appelee a chaque image avec p entre 0 (repos) et 1 (survol complet)
// - duree : duree d'un mouvement complet en millisecondes
// - onEntrer / onSortir : (facultatif) appeles quand la souris entre / sort
export function useSurvol(ref, dessiner, duree = 1600, onEntrer, onSortir) {
  useEffect(() => {
    const el = ref.current;
    if (!el) return;

    let p = 0;      // avancement actuel (0 a 1)
    let image = 0;  // numero de l'animation en cours (pour pouvoir l'arreter)

    function aller(cible) {
      const depart = p;
      const debut = performance.now();
      // si on est deja a mi-chemin, le retour est plus court
      const temps = duree * Math.max(Math.abs(cible - depart), 0.15);
      cancelAnimationFrame(image);

      function etape(maintenant) {
        const t = Math.min(1, (maintenant - debut) / temps);
        p = depart + (cible - depart) * ease(t);
        dessiner(p);
        if (t < 1) image = requestAnimationFrame(etape);
      }
      image = requestAnimationFrame(etape);
    }

    function entrer(e) {
      if (e.pointerType === "touch") return; // pas de survol sur telephone
      aller(1);
      if (onEntrer) onEntrer();
    }
    function sortir(e) {
      if (e.pointerType === "touch") return;
      aller(0);
      if (onSortir) onSortir();
    }

    el.addEventListener("pointerenter", entrer);
    el.addEventListener("pointerleave", sortir);
    return () => {
      el.removeEventListener("pointerenter", entrer);
      el.removeEventListener("pointerleave", sortir);
      cancelAnimationFrame(image);
    };
  }, []);
}
