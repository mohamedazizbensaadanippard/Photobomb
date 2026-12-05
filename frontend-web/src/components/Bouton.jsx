// Bouton qui affiche une petite roue pendant l'envoi
export default function Bouton({ chargement, children, className = "", ...props }) {
  return (
    <button className={className} disabled={chargement || props.disabled} {...props}>
      {chargement && <span className="spinner" />}
      {children}
    </button>
  );
}
