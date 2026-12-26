import { Link } from "react-router-dom";

// Logo officiel PhotoBOMB! (image dans frontend-web/public)
// props.vers : la page ouverte au clic (l'accueil par defaut)
function Logo(props) {
  return (
    <Link to={props.vers || "/"} className="logo" aria-label="PhotoBOMB! - accueil">
      <img src="/photobomb-logo.png" alt="PhotoBOMB! Capture. Organize. Share." className="logo-complet" />
    </Link>
  );
}
export default Logo;
