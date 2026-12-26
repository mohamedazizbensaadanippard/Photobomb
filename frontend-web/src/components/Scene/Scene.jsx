// Fond anime de l'accueil, de la connexion et de l'inscription :
// des colonnes de "photos" qui defilent en diagonale, dans des sens opposes.
const TEINTES = [
  "#1aa6a6", "#173a6b", "#f39a2b", "#3cc8aa", "#5f8f80",
  "#6b7cae", "#2f7fb8", "#e5b45a", "#0f8f9a", "#8fb8c9",
];

function Colonne(props) {
  // chaque colonne contient 2 fois la meme suite de tuiles, pour boucler sans saut
  const tuiles = [];
  for (let tour = 0; tour < 2; tour++) {
    for (let k = 0; k < 6; k++) {
      tuiles.push(
        <div key={`${tour}-${k}`} className="scene-tuile"
             style={{ background: TEINTES[(props.numero * 3 + k) % TEINTES.length], height: k % 2 ? 210 : 160 }} />
      );
    }
  }
  return <div className="scene-colonne">{tuiles}</div>;
}

function Scene(props) {
  return (
    <div className="scene">
      <div className="scene-collage" aria-hidden="true">
        {[0, 1, 2, 3, 4, 5, 6].map((n) => <Colonne key={n} numero={n} />)}
      </div>
      <div className="scene-voile" />
      <div className="scene-contenu">{props.children}</div>
    </div>
  );
}
export default Scene;
