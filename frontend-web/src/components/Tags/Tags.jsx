import { useNavigate } from "react-router-dom";

// Sprint 3 : les mots-cles d'une photo affiches comme des tags (#plage #ete).
// Un clic sur un tag lance la recherche de ce mot.
function Tags(props) {
  const navigate = useNavigate();
  if (!props.motsCles) return null;

  // "plage, ete" -> ["plage", "ete"]
  const liste = props.motsCles.split(",").map((mot) => mot.trim()).filter((mot) => mot !== "");

  return (
    <div className="tags">
      {liste.map((mot) => (
        <button key={mot} type="button" className="tag" onClick={() => navigate("/photos?q=" + encodeURIComponent(mot))}>
          #{mot}
        </button>
      ))}
    </div>
  );
}
export default Tags;
