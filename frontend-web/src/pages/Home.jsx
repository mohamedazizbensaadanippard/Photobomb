import { Link } from "react-router-dom";
import Scene from "../components/Scene/Scene.jsx";

// Page publique : la premiere chose qu'on voit avant de se connecter
function Home() {
  return (
    <Scene>
      <div className="accueil">
        <img src="/photobomb-icone.png" alt="" className="accueil-icone" />

        {/* le titre apparait lettre par lettre (animation "apparait" dans App.css) */}
        <h1 className="accueil-titre" aria-label="PhotoBOMB!">
          {"Photo".split("").map((lettre, i) => (
            <span key={i} style={{ animationDelay: `${i * 70}ms` }} aria-hidden="true">{lettre}</span>
          ))}
          {"BOMB!".split("").map((lettre, i) => (
            <span key={i} className="orange" style={{ animationDelay: `${(i + 5) * 70}ms` }} aria-hidden="true">{lettre}</span>
          ))}
        </h1>

        <p className="accueil-slogan">Capture. Organize. Share.</p>

        <div className="accueil-boutons">
          <Link to="/login" className="btn btn-orange">Se connecter</Link>
          <Link to="/register" className="btn btn-verre">Créer un compte</Link>
        </div>
      </div>
    </Scene>
  );
}
export default Home;
