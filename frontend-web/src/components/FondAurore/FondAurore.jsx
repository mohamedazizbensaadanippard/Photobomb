// Fond "aurore" : 4 grandes taches de couleur floues (couleurs du logo)
// qui bougent tres lentement derriere les pages. Tout est en CSS (App.css).
function FondAurore() {
  return (
    <div className="aurore" aria-hidden="true">
      <span className="aurore-tache tache-1" />
      <span className="aurore-tache tache-2" />
      <span className="aurore-tache tache-3" />
      <span className="aurore-tache tache-4" />
    </div>
  );
}
export default FondAurore;
