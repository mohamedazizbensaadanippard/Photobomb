// Cartes grises qui "brillent" pendant le chargement
export default function Squelettes({ type = "photo" }) {
  return (
    <div className={type === "album" ? "grille-albums" : "grille"}>
      {Array.from({ length: 6 }, (_, i) => <div key={i} className="squelette" />)}
    </div>
  );
}
