// Cartes grises qui "brillent" pendant le chargement
function Squelettes(props) {
  const cartes = [0, 1, 2, 3, 4, 5];
  return (
    <div className={props.type === "album" ? "grille-albums" : "grille"}>
      {cartes.map((i) => <div key={i} className="squelette" />)}
    </div>
  );
}
export default Squelettes;
