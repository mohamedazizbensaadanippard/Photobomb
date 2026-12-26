// Bouton qui affiche une petite roue pendant l'envoi
function Bouton(props) {
  return (
    <button type={props.type} className={props.className} disabled={props.chargement}>
      {props.chargement && <span className="spinner" />}
      {props.children}
    </button>
  );
}
export default Bouton;
